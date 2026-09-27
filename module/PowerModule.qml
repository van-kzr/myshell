import QtQuick
import Quickshell
import Quickshell.Wayland

Item {
    id: root

    property var parentWindow

    implicitWidth: 35
    implicitHeight: 35

    // ==================================================
    // POWER BUTTON
    // ==================================================

    Rectangle {
        id: powerButton

        anchors.centerIn: parent

        width: 35
        height: 35

        radius: 8

        color: powerMouse.containsMouse
            ? "#3a3a3a"
            : "transparent"

        Text {
            anchors.centerIn: parent

            text: "⏻"

            color: "#e9e9e9"

            font.pixelSize: 20
        }

        MouseArea {
            id: powerMouse

            anchors.fill: parent

            hoverEnabled: true

            onClicked: {
                powerPopup.visible =
                    !powerPopup.visible
            }
        }
    }


    // ==================================================
    // POWER POPUP
    // ==================================================

    PanelWindow {
        id: powerPopup

        visible: false

        screen: root.parentWindow
            ? root.parentWindow.screen
            : null

        anchors {
            top: true
            right: true
        }

        margins {
            top: 45
            right: 15
        }

        implicitWidth: 180
        implicitHeight: 100

        color: "transparent"

        WlrLayershell.layer:
            WlrLayer.Overlay

        WlrLayershell.keyboardFocus:
            WlrKeyboardFocus.OnDemand


        // ==================================================
        // BACKGROUND
        // ==================================================

        Rectangle {
            anchors.fill: parent

            radius: 12

            color: "#1a1a1a"


            Column {
                anchors.fill: parent

                anchors.margins: 8

                spacing: 4


                // ==================================================
                // SHUTDOWN
                // ==================================================

                Rectangle {
                    width: parent.width

                    height: 40

                    radius: 8

                    color:
                        shutdownMouse.containsMouse
                        ? "#3a3a3a"
                        : "transparent"


                    Text {
                        anchors.centerIn: parent

                        text: "⏻  Shutdown"

                        color: "#e9e9e9"

                        font.pixelSize: 14
                    }


                    MouseArea {
                        id: shutdownMouse

                        anchors.fill: parent

                        hoverEnabled: true

                        onClicked: {

                            powerPopup.visible =
                                false

                            Quickshell.execDetached([
                                "loginctl",
                                "poweroff"
                            ])
                        }
                    }
                }


                // ==================================================
                // REBOOT
                // ==================================================

                Rectangle {
                    width: parent.width

                    height: 40

                    radius: 8

                    color:
                        rebootMouse.containsMouse
                        ? "#3a3a3a"
                        : "transparent"


                    Text {
                        anchors.centerIn: parent

                        text: "↻  Reboot"

                        color: "#e9e9e9"

                        font.pixelSize: 14
                    }


                    MouseArea {
                        id: rebootMouse

                        anchors.fill: parent

                        hoverEnabled: true

                        onClicked: {

                            powerPopup.visible =
                                false

                            Quickshell.execDetached([
                                "loginctl",
                                "reboot"
                            ])
                        }
                    }
                }
            }
        }
    }
}