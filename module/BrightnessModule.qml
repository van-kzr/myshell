
import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io

Item {
    id: root

    property bool expanded: false
    property int brightness: 50

    width: expanded ? 200 : 24
    height: 35

    Behavior on width {
        NumberAnimation {
            duration: 150
            easing.type: Easing.OutCubic
        }
    }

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
    // INLINE CONTROL
    // ======================

    Rectangle {
        anchors.fill: parent
        radius: 7

        color: root.expanded
            ? "#353535"
            : iconMouse.containsMouse
                ? "#454545"
                : "transparent"

        // ----------------------
        // SLIDER
        // ----------------------

        Slider {
            id: brightnessSlider

            visible: root.expanded

            anchors {
                left: parent.left
                right: iconButton.left
                leftMargin: 9
                rightMargin: 5
                verticalCenter: parent.verticalCenter
            }

            height: 30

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

        // ----------------------
        // BRIGHTNESS ICON
        // ----------------------

        Rectangle {
            id: iconButton

            width: 24
            height: 35

            anchors {
                right: parent.right
                verticalCenter: parent.verticalCenter
            }

            color: "transparent"
            radius: 6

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
    }

    Component.onCompleted: {
        readProc.running = true
    }
}