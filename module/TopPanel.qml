
import QtQuick
import QtQuick.Controls

Item {
    id: panel

    property string timeStr: ""
    property string barState: "autoHide"
    property var parentWindow
    property var dockManager

    // Status pointer
    property bool pointerHovered: false

    // Panel tampil jika alwaysOn atau pointer berada di area panel
    readonly property bool panelVisible:
        barState === "alwaysOn" || pointerHovered

    // ==========================================
    // PANEL BACKGROUND
    // ==========================================

    Rectangle {
        id: barRect

        anchors.fill: parent
        color: "#272727"

        transform: Translate {
            id: slideTransform

            y: panel.panelVisible ? 0 : -barRect.height

            Behavior on y {
                NumberAnimation {
                    duration: 180
                    easing.type: Easing.InOutCubic
                }
            }
        }

        // ==========================================
        // LEFT CONTAINER - SYSTEM INFO
        // ==========================================

        Rectangle {
            id: leftContainer

            width: systemInfo.implicitWidth +
                audioVisualizer.width + 15

            height: parent.height
            color: "transparent"

            anchors {
                left: parent.left
                leftMargin: 15
                verticalCenter: parent.verticalCenter
            }

            Row {
                anchors {
                    left: parent.left
                    verticalCenter: parent.verticalCenter
                }

                spacing: 15

                SystemStatsModule {
                    id: systemInfo
                }

                AppListModule {
                    id: appList

                    anchors.verticalCenter: parent.verticalCenter
                }

                AudioVisualizer {
                    id: audioVisualizer

                    anchors.verticalCenter: parent.verticalCenter

                    barCount: 16
                    barWidth: 3
                    barSpacing: 3

                    gradientBottom: "#80CBC4"
                    gradientMiddle: "#4FC3F7"
                    gradientTop: "#BA68C8"
                }
            }
        }

        // ==========================================
        // CLOCK
        // ==========================================

        Text {
            anchors.centerIn: parent
            color: "#e9e9e9"
            font.pixelSize: 14
            text: panel.timeStr
            layer.enabled: true
        }

        // ==========================================
        // RIGHT CONTAINER
        // ==========================================

        Rectangle {
            id: rightContainer

            width: 100
            height: parent.height
            color: "transparent"

            anchors {
                right: parent.right
                rightMargin: 15
                verticalCenter: parent.verticalCenter
            }

            Row {
                anchors {
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                }

                spacing: 10
                height: parent.height * 0.9

                // ==========================================
                // DOCK MANAGER BUTTON
                // ==========================================

                Rectangle {
                    id: dockManagerButton

                    width: 28
                    height: 28
                    radius: 6

                    color: buttonMouseArea.containsMouse
                        ? "#454545"
                        : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "▦"
                        color: "#e9e9e9"
                        font.pixelSize: 20
                    }

                    MouseArea {
                        id: buttonMouseArea

                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor

                        onClicked: {
                            if (panel.dockManager) {
                                panel.dockManager.visible = true
                                panel.dockManager.raise()
                            }
                        }
                    }

                    ToolTip.visible: buttonMouseArea.containsMouse
                    ToolTip.text: "Dock Manager"
                    ToolTip.delay: 500
                }

                // ==========================================
                // WALLPAPER
                // ==========================================

                WallpaperModule {
                    parentWindow: panel.parentWindow
                    topPanelHeight: panel.height
                }

                // ==========================================
                // SYSTEM MODULES
                // ==========================================

                SystemTrayModule {
                    parentWindow: panel.parentWindow
                }

                WifiModule {
                    parentWindow: panel.parentWindow
                    topPanelHeight: panel.height
                }

                PowerModule {}
                AudioModule {}
                BrightnessModule {}
                BatteryModule {}
            }
        }
    }

    // ==========================================
    // HOVER DETECTION
    // ==========================================

    HoverHandler {
        id: hoverHandler

        enabled: panel.barState === "autoHide"

        onHoveredChanged: {
            if (hovered) {
                hideTimer.stop()
                panel.pointerHovered = true
            } else {
                hideTimer.restart()
            }
        }
    }

    // ==========================================
    // DELAYED HIDE TIMER
    // ==========================================

    Timer {
        id: hideTimer

        interval: 400
        repeat: false

        onTriggered: {
            if (!hoverHandler.hovered &&
                panel.barState === "autoHide") {
                panel.pointerHovered = false
            }
        }
    }

    // ==========================================
    // BAR STATE CHANGES
    // ==========================================

    onBarStateChanged: {
        if (barState === "alwaysOn") {
            hideTimer.stop()
            pointerHovered = false
        } else {
            pointerHovered = hoverHandler.hovered

            if (pointerHovered) {
                hideTimer.stop()
            }
        }
    }

    Component.onCompleted: {
        pointerHovered = hoverHandler.hovered
    }
}
