import QtQuick 2.15
import QtQuick.Layouts
import Quantum
import "../components"

Item {
    id: root

    property color fillColor: Appearance.background
    property color borderColor: Appearance.surface
    property int currentPage: 0             // 0 for the downloads page, 1 for the settings page.
    property int currentCategory: 0

    signal newDownloadRequested()

    anchors.fill: parent

    // The main layout
    RowLayout {
        anchors.fill: parent

        spacing: 0

        // The sidebar
        ColumnLayout {
            id: sideBar

            spacing: 0

            Layout.preferredWidth: 240
            Layout.fillWidth: false
            Layout.fillHeight: true

            // Download Counter Box
            Rectangle {
                id: downloadCounterBox
                Layout.preferredHeight: 90
                Layout.fillHeight: false
                Layout.fillWidth: true

                color: fillColor

                border.color: borderColor
                border.width: 2

                RowLayout {
                    anchors.fill: parent
                    spacing: 20

                    Item {
                        Layout.fillWidth: true
                    }

                    // Completed
                    Counter {
                        id: completed

                        counterHeight: 70
                        counterWdith: 90

                        fillColor: Appearance.successBackground
                        borderColor: Appearance.success

                        counterText: backend.completedCount
                        titleText: "COMPLETED"
                    }

                    // Downloading
                    Counter {
                        id: downloading

                        counterHeight: 70
                        counterWdith: 90

                        fillColor: Appearance.dangerBackground
                        borderColor: Appearance.danger

                        counterText: backend.downloadCount
                        titleText: "DOWNLOADING"
                    }

                    Item {
                        Layout.fillWidth: true
                    }
                }
            }

            // Categories box
            Rectangle {
                id: categoriesBox
                Layout.fillHeight: true
                Layout.fillWidth: true

                color: fillColor

                // Left border
                Rectangle {
                    width: 2
                    height: parent.height

                    color: borderColor

                    anchors.left: parent.left
                    anchors.top: parent.top
                }

                // Right border
                Rectangle {
                    width: 2
                    height: parent.height

                    color: borderColor

                    anchors.right: parent.right
                    anchors.top: parent.top
                }

                ColumnLayout {
                    anchors.fill: parent

                    spacing: 0

                    Item {
                        Layout.preferredHeight: 3
                    }

                    FontLoader {
                        id: appFont
                        source: "qrc:/qml/assets/fonts/Lexend.ttf"
                    }

                    Text {
                        id: categoriesTitle

                        Layout.leftMargin: 10

                        text: "CATEGORIES"
                        font.family: appFont.name
                        font.pixelSize: 12
                        color: Appearance.textMuted
                    }

                    Item {
                        Layout.preferredHeight: 5
                    }

                    CategoryTab {
                        Layout.alignment: Qt.AlignRight

                        tabText: "All Downloads"
                        tabIcon: "qrc:/qml/assets/icons/download.svg"

                        isSelected: root.currentCategory == 0
                        onClicked: {
                            root.currentPage = 0
                            root.currentCategory = 0
                            backend.setCategory(0)
                        }
                    }

                    CategoryTab {
                        Layout.alignment: Qt.AlignRight

                        tabText: "Compressed"
                        tabIcon: "qrc:/qml/assets/icons/compressed.svg"

                        isSelected: root.currentCategory == 1
                        onClicked: {
                            root.currentPage = 0
                            root.currentCategory = 1
                            backend.setCategory(1)
                        }
                    }

                    CategoryTab {
                        Layout.alignment: Qt.AlignRight

                        tabText: "Documents"
                        tabIcon: "qrc:/qml/assets/icons/document.svg"

                        isSelected: root.currentCategory == 2
                        onClicked: {
                            root.currentPage = 0
                            root.currentCategory = 2
                            backend.setCategory(2)
                        }
                    }

                    CategoryTab {
                        Layout.alignment: Qt.AlignRight

                        tabText: "Music"
                        tabIcon: "qrc:/qml/assets/icons/music.svg"

                        isSelected: root.currentCategory == 3
                        onClicked: {
                            root.currentPage = 0
                            root.currentCategory = 3
                            backend.setCategory(3)
                        }
                    }

                    CategoryTab {
                        Layout.alignment: Qt.AlignRight

                        tabText: "Videos"
                        tabIcon: "qrc:/qml/assets/icons/video.svg"

                        isSelected: root.currentCategory == 4
                        onClicked: {
                            root.currentPage = 0
                            root.currentCategory = 4
                            backend.setCategory(4)
                        }
                    }

                    CategoryTab {
                        Layout.alignment: Qt.AlignRight

                        tabText: "Programs"
                        tabIcon: "qrc:/qml/assets/icons/program.svg"

                        isSelected: root.currentCategory == 5
                        onClicked: {
                            root.currentPage = 0
                            root.currentCategory = 5
                            backend.setCategory(5)
                        }
                    }

                    Item {
                        Layout.fillHeight: true
                    }
                }
            }

            // Settings box
            Rectangle {
                id: settingsBox
                Layout.preferredHeight: 50
                Layout.fillHeight: false
                Layout.fillWidth: true

                color: fillColor

                border.color: borderColor
                border.width: 2

                // Settings button
                UiButton {
                    id: settingsButton

                    anchors.centerIn: parent

                    buttonHeight: 32
                    buttonWidth: 215

                    // Change the default button colors for custom appearance.
                    fillColor: Appearance.background
                    borderColor: Appearance.surface

                    buttonText: "Settings"
                    buttonIcon: "qrc:/qml/assets/icons/setting.svg"

                    onClicked: {
                        root.currentPage = 1
                        root.currentCategory = -1
                    }
                }
            }
        }

        Loader {
            id: pageLoader

            Layout.fillHeight: true
            Layout.fillWidth: true

            sourceComponent: {
                if (currentPage === 1)
                    return settingsPage
                else
                    return downloadsPage        // Set the downloads page as the default for invalid indexes.
            }
        }

        Component {
            id: downloadsPage

            DownloadsPage {
                // Signals
                onNewDownloadRequested: {
                    root.newDownloadRequested()
                }
            }
        }

        Component {
            id: settingsPage

            SettingsPage {

            }
        }
    }
}
