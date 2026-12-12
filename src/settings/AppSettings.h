#ifndef APPSETTINGS_H
#define APPSETTINGS_H

#include <QObject>
#include <QStandardPaths>

struct DownloadSettings
{
    QString SavePath =
        QStandardPaths::writableLocation
            (QStandardPaths::DownloadLocation);
    QString DefConnections = "8";
};

#endif // APPSETTINGS_H
