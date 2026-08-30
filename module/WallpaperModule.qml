import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: wallpaperModule

    // ==================================================
    // PROPERTIES
    // ==================================================

    property var parentWindow

    property real topPanelHeight: 35

    property string wallpaperDir:
        "/home/vankzr/Pictures/Wallpapers"


    // ==================================================
    // SIZE
    // ==================================================

    implicitWidth: 28
    implicitHeight: 28


    // ==================================================
    // WALLPAPER ICON
    // ==================================================

    Rectangle {
        id: iconButton

        anchors.fill: parent

        radius: 6

        color:
            mouseArea.containsMouse
                ? "#3a3a3a"
                : "transparent"


        Text {
            anchors.centerIn: parent

            text: "󰸉"

            color: "#e9e9e9"

            font.pixelSize: 17
        }


        MouseArea {
            id: mouseArea

            anchors.fill: parent

            hoverEnabled: true

            cursorShape:
                Qt.PointingHandCursor

            onClicked: {

                if (popup.visible) {

                    popup.visible = false

                } else {

                    popup.visible = true

                    loadWallpapers()
                }
            }
        }
    }


    // ==================================================
    // WALLPAPER LIST
    // ==================================================

    property var wallpapers: []


    // ==================================================
    // READ WALLPAPER DIRECTORY
    // ==================================================

    function loadWallpapers() {

        wallpaperListProcess.running = true
    }


    Process {
        id: wallpaperListProcess

        command: [
            "bash",
            "-c",
            "find " +
            wallpaperModule.wallpaperDir +
            " -maxdepth 1 -type f " +
            "\\( -iname '*.jpg' " +
            "-o -iname '*.jpeg' " +
            "-o -iname '*.png' " +
            "-o -iname '*.webp' \\) " +
            "-printf '%f\\n' | sort"
        ]

        running: false


        stdout: StdioCollector {

            onStreamFinished: {

                var lines =
                    text
                    .trim()
                    .split("\n")

                if (
                    text.trim() === ""
                ) {

                    wallpaperModule.wallpapers = []

                } else {

                    wallpaperModule.wallpapers = lines
                }
            }
        }
    }


    // ==================================================
    // SET WALLPAPER
    // ==================================================

    function setWallpaper(filename) {
        var path =
            wallpaperModule.wallpaperDir +
            "/" +
            filename

        wallpaperProcess.command = [
            "awww",
            "img",
            path,
            "--transition-type",
            "fade",
            "--transition-duration",
            "0.5"
        ]

        wallpaperProcess.running = true

        popup.visible = false
    }


    Process {
        id: wallpaperProcess

        running: false
    }


    // ==================================================
    // POPUP
    // ==================================================

    Component {

        id: popupComponent


        PopupWindow {

            id: popup


            // ==================================================
            // SIZE
            // ==================================================

            implicitWidth: 360

            implicitHeight: 420


            // ==================================================
            // WINDOW
            // ==================================================

            visible: false

            color: "transparent"


            // ==================================================
            // ANCHOR
            // ==================================================

            anchor.window:
                wallpaperModule.parentWindow

            // ============================
            // CENTER SCREEN
            // ============================

            anchor.rect.x:
                (wallpaperModule.parentWindow.width -
                    popup.width) / 2

            anchor.rect.y:
                (wallpaperModule.parentWindow.height -
                    popup.height) / 2


            // ==================================================
            // BACKGROUND
            // ==================================================

            Rectangle {

                anchors.fill: parent

                radius: 10

                color: "#202020"

                border.width: 1

                border.color: "#454545"


                // ==================================================
                // TITLE
                // ==================================================

                Text {

                    id: title

                    anchors {

                        top: parent.top

                        left: parent.left

                        right: parent.right

                    }

                    height: 45

                    leftPadding: 15

                    verticalAlignment:
                        Text.AlignVCenter

                    text: "Wallpapers"

                    color: "#e9e9e9"

                    font.pixelSize: 15

                    font.bold: true
                }


                // ==================================================
                // WALLPAPER LIST
                // ==================================================

                GridView {
                    id: wallpaperGrid

                    anchors {
                        top: title.bottom
                        left: parent.left
                        right: parent.right
                        bottom: parent.bottom
                    }

                    anchors.margins: 10

                    clip: true

                    // 4 kolom
                    cellWidth: width / 4
                    cellHeight: 105

                    model: wallpaperModule.wallpapers

                    delegate: Rectangle {
                        width: wallpaperGrid.cellWidth - 8
                        height: wallpaperGrid.cellHeight - 8

                        radius: 8

                        color: "#292929"

                        clip: true


                        // ============================
                        // PREVIEW
                        // ============================

                        Image {
                            anchors.fill: parent

                            anchors.margins: 2

                            source:
                                "file://" +
                                wallpaperModule.wallpaperDir +
                                "/" +
                                modelData

                            fillMode: Image.PreserveAspectCrop

                            asynchronous: true

                            cache: true
                        }


                        // ============================
                        // OVERLAY
                        // ============================

                        Rectangle {
                            anchors.fill: parent

                            color: "#000000"

                            opacity:
                                wallpaperMouse.containsMouse
                                    ? 0.05
                                    : 0.25
                        }


                        // ============================
                        // FILE NAME
                        // ============================

                        Text {
                            anchors {
                                left: parent.left
                                right: parent.right
                                bottom: parent.bottom

                                margins: 6
                            }

                            text: modelData

                            color: "#ffffff"

                            font.pixelSize: 10

                            elide: Text.ElideMiddle
                        }


                        // ============================
                        // CLICK
                        // ============================

                        MouseArea {
                            id: wallpaperMouse

                            anchors.fill: parent

                            hoverEnabled: true

                            cursorShape:
                                Qt.PointingHandCursor

                            onClicked: {
                                wallpaperModule.setWallpaper(modelData)
                            }
                        }
                    }
                }


                // ==================================================
                // EMPTY
                // ==================================================

                Text {

                    anchors.centerIn: parent

                    visible:
                        wallpaperModule.wallpapers.length === 0

                    text:
                        "Tidak ada wallpaper"

                    color:
                        "#888888"

                    font.pixelSize: 14
                }
            }
        }
    }


    // ==================================================
    // CREATE POPUP
    // ==================================================

    Loader {

        id: popupLoader

        sourceComponent:
            popupComponent
    }


    // ==================================================
    // POPUP REFERENCE
    // ==================================================

    property var popup:
        popupLoader.item
}