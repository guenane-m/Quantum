const hostName = "com.mouloud_guenane.quantum";
let port = null;
let pendingResolvers = [];

// URLs we left to Firefox, so onCreated does not ask Quantum a second time
const handedBack = new Set();

// Content types Firefox displays itself; anything else becomes a download
const SHOWN = /^(text\/|image\/|video\/|audio\/|multipart\/|application\/(pdf|xhtml\+xml|xml|json|javascript|x-javascript|ecmascript|ogg|x-xpinstall|[\w.+-]+\+(xml|json))$)/;

function failPending(message) {
    pendingResolvers.forEach(r => r({ status: "error", message }));
    pendingResolvers = [];
}

function getPort() {
    if (port) return port;

    port = browser.runtime.connectNative(hostName);

    port.onMessage.addListener((response) => {
        console.log("Native host response:", response);
        const resolve = pendingResolvers.shift();
        if (resolve) resolve(response);
    });

    port.onDisconnect.addListener((p) => {
        console.log("Native host disconnected:", p.error?.message);
        port = null;
        failPending("disconnected");
    });

    return port;
}

function sendAndWaitForAck(message, timeoutMs = 5000) {
    return new Promise((resolve) => {
        const timer = setTimeout(() => {
            // Reconnect, so a late reply cannot answer the next request
            if (port) port.disconnect();
            port = null;
            failPending("timeout");
        }, timeoutMs);

        pendingResolvers.push((response) => {
            clearTimeout(timer);
            resolve(response);
        });

        try {
            getPort().postMessage(message);
        } catch (e) {
            failPending(e.message);
        }
    });
}

async function isEnabled() {
    const { isActive = false } = await browser.storage.local.get("isActive");
    return isActive;
}

// Returns true only if Quantum confirmed it received the download
async function sendToQuantum(url, referrer, cookieStoreId) {
    let cookies = "";
    try {
        const list = await browser.cookies.getAll({
            url,
            ...(cookieStoreId ? { storeId: cookieStoreId } : {})
        });
        cookies = list.map(c => `${c.name}=${c.value}`).join("; ");
    } catch (e) {
        console.warn("Could not read cookies for", url, e);
    }

    const ack = await sendAndWaitForAck({ url, referrer, cookies });
    console.log("Delivery result:", ack);
    return ack.status === "ok";
}

// 1) Catch the download from the response headers, before Firefox creates it
browser.webRequest.onHeadersReceived.addListener(
    async (d) => {
        if (d.method !== "GET" || d.statusCode !== 200) return {};
        if (!(await isEnabled())) return {};

        const header = (name) =>
            d.responseHeaders.find(h => h.name.toLowerCase() === name)?.value ?? "";

        const mime = header("content-type").split(";")[0].trim().toLowerCase();
        const isDownload = /^\s*attachment/i.test(header("content-disposition"))
            || (mime !== "" && !SHOWN.test(mime));
        if (!isDownload) return {};

        console.log("headers", d.url);
        if (await sendToQuantum(d.url, d.originUrl || "", d.cookieStoreId))
            return { cancel: true };

        handedBack.add(d.url);
        setTimeout(() => handedBack.delete(d.url), 120000);
        return {};
    },
    { urls: ["<all_urls>"], types: ["main_frame", "sub_frame"] },
    ["blocking", "responseHeaders"]
);

// 2) Fallback for downloads the header check did not see
browser.downloads.onCreated.addListener(async (item) => {
    if (handedBack.delete(item.url)) return;
    if (!/^https?:/i.test(item.url)) return;   // blob: and data: stay in Firefox
    if (!(await isEnabled())) return;

    console.log("onCreated", item.url);
    let paused = false;
    try {
        await browser.downloads.pause(item.id);
        paused = true;
    } catch (e) {
        // already finished, or cannot be paused
    }

    if (await sendToQuantum(item.url, item.referrer || "", item.cookieStoreId)) {
        await browser.downloads.cancel(item.id).catch(() => {});
        await browser.downloads.removeFile(item.id).catch(() => {});
        await browser.downloads.erase({ id: item.id });
    } else if (paused) {
        await browser.downloads.resume(item.id).catch(() => {});
    }
});