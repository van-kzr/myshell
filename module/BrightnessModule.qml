
import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io

Item {
    id: root

    property bool expanded: false
    property int brightness: 50

    width: 24
    height: 35

    // ======================
    // READ BRIGHTNESS
    // ======================

    Process {
        id: readProc

        command: ["brightnessctl", "-m"]
        running: false

        stdout: StdioCollector {
            onStreamFinished: {
                var parts = text.trim().split(",")

                // brightnessctl -m:
                // device,class,name,current,max,percentage

                if (parts.length >= 6) {
                    var percent = parseInt(
                        parts[5].replace("%", "")
                    )

                    if (!isNaN(percent)) {
                        root.brightness = Math.max(
                            10,
                            Math.min(100, percent)
                        )
                    }
                }
            }
        }
    }

    // ======================
    // APPLY BRIGHTNESS
    // ======================

    Process {
        id: setProc

        command: [
            "brightnessctl",
            "set",
            Math.round(brightnessSlider.value) + "%"
        ]

        running: false
    }

    Timer {
        id: applyTimer

        interval: 100
        repeat: false

        onTriggered: {
            if (setProc.running) {
                restart()
            } else {
                setProc.running = true
            }
        }
    }

    // ======================
    // BRIGHTNESS ICON
    // ======================

    Rectangle {
        id: iconButton

        width: 24
        height: 35

        radius: 6
        color: iconMouse.containsMouse
            ? "#454545"
            : "transparent"

        anchors {
            left: parent.left
            verticalCenter: parent.verticalCenter
        }

        Text {
            anchors.centerIn: parent

            text: "☀"
            color: "#e9e9e9"
            font.pixelSize: 19
        }

        MouseArea {
            id: iconMouse

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor

            onClicked: {
                root.expanded = !root.expanded

                if (root.expanded) {
                    readProc.running = true
                }
            }
        }
    }

    // ======================
    // BRIGHTNESS POPUP
    // ======================

    PopupWindow {
        id: brightnessPopup

        anchor.item: iconButton

        // Popup muncul di bawah ikon,
        // dengan sisi kanan sejajar ikon.
        anchor.edges: Edges.Bottom | Edges.Right
        anchor.gravity: Edges.Bottom | Edges.Left

        width: 190
        height: 48

        visible: root.expanded
        color: "transparent"

        Rectangle {
            anchors.fill: parent

            radius: 8
            color: "#353535"

            border.width: 1
            border.color: "#454545"

            Slider {
                id: brightnessSlider

                anchors {
                    fill: parent
                    leftMargin: 12
                    rightMargin: 12
                    topMargin: 4
                    bottomMargin: 4
                }

                from: 10
                to: 100
                stepSize: 1

                value: root.brightness

                onMoved: {
                    root.brightness = Math.round(value)
                    applyTimer.restart()
                }

                onPressedChanged: {
                    if (!pressed) {
                        root.brightness = Math.round(value)
                        applyTimer.restart()
                    }
                }

                background: Rectangle {
                    x: brightnessSlider.leftPadding

                    y: brightnessSlider.topPadding
                        + brightnessSlider.availableHeight / 2
                        - height / 2

                    width: brightnessSlider.availableWidth
                    height: 4

                    radius: 2
                    color: "#555555"

                    Rectangle {
                        width: brightnessSlider.visualPosition
                            * parent.width

                        height: parent.height
                        radius: 2
                        color: "#f0c674"
                    }
                }

                handle: Rectangle {
                    x: brightnessSlider.leftPadding
                        + brightnessSlider.visualPosition
                        * brightnessSlider.availableWidth
                        - width / 2

                    y: brightnessSlider.topPadding
                        + brightnessSlider.availableHeight / 2
                        - height / 2

                    width: 12
                    height: 12
                    radius: 6

                    color: "#ffffff"
                    border.width: 2
                    border.color: "#f0c674"
                }
            }
        }
    }

    // ======================
    // INITIALIZATION
    // ======================

    Component.onCompleted: {
        readProc.running = true
    }
}
