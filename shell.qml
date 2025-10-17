import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Controls

import "module"

Scope {
    id: root
    property string timeStr: ""
    property string batteryStr: ""
    property string visibilityState: "hidden"
    property string barState: "autoHide"

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: toplevel
            required property var modelData
            screen: modelData

            implicitWidth: screen.width
            implicitHeight: 35

            anchors {
                top: true
                left: true
                right: true
            }

            color: "transparent"

            HoverHandler {
                id: hoverHandler
                enabled: root.barState === "autoHide"   // aktif cuma saat mode hover
                onHoveredChanged: {
                    if (hovered) root.visibilityState = "visible"
                    else root.visibilityState = "hidden"
                }
            }

            Rectangle {
                id: barRect
                anchors.fill: parent
                height: parent.implicitHeight
                color: "#272727"   // default abu-abu gelap

                transform: Translate { id: slideTransform; y: 0 }

                // 🌟 States
                states: [
                    State {
                        name: "visible"
                        PropertyChanges { target: slideTransform; y: 0 }
                    },
                    State {
                        name: "hidden"
                        PropertyChanges { target: slideTransform; y: -implicitHeight }
                    }
                ]

                // 🌟 Transitions
                transitions: [
                    Transition {
                        NumberAnimation {
                            target: slideTransform
                            property: "y"
                            duration: 100
                            easing.type: Easing.InOutQuad
                        }
                    }
                ]

                // 🕒 Waktu di tengah
                Text {
                    anchors.centerIn: parent
                    color: "#e9e9e9"
                    font.pixelSize: 14
                    text: root.timeStr
                    layer.enabled: true
                }

                Rectangle {
                    id: leftContainer
                    height: parent.height
                    width: 100
                    color: "transparent"
                    // border.width: 1
                    // border.color: "#00ff00"

                    anchors {
                        right: parent.right
                        rightMargin: 15     // jarak dari sisi kiri
                        verticalCenter: parent.verticalCenter
                    }

                    Row {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 10
                        height: parent.height * 0.9

                        SystemTrayModule {}                        
                        WifiModule {}
                        AudioModule {}
                        BatteryModule {}
                    }
                }

                // 🟢 Update state ketika root berubah
                Connections {
                    target: root
                    function onVisibilityStateChanged() {
                        barRect.state = root.visibilityState
                    }
                }
            }

            Component.onCompleted: {
                barRect.state = root.visibilityState
            }

        }
    }

    // ======================
    // Update waktu
    // ======================
    Process {
        id: dateProc
        command: ["date", "+%a, %d %b %Y %H:%M:%S"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: root.timeStr = text.trim()
        }
    }

    // ======================
    // Update baterai
    // ======================
    Process {
        id: batteryProc
        command: ["bash", "-c", "cat /sys/class/power_supply/BAT0/capacity"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: root.batteryStr = text.trim() + "%"
        }
    }

    Process {
        id: stateProc
        running: false
        command: ["cat", "/home/van-kzr/.cache/quickshell_bar_state"]
        stdout: StdioCollector {
            onStreamFinished: {
                var val = text.trim()
                if (val === "state1") { // auto-hide mode
                    if (root.barState !== "autoHide") {
                        root.barState = "autoHide"
                        root.visibilityState = "hidden" // hanya saat berganti mode
                    }
                } else if (val === "state2") { // always visible mode
                    if (root.barState !== "alwaysOn") {
                        root.barState = "alwaysOn"
                        root.visibilityState = "visible"
                    }
                }
            }
        }
    }


    Timer {
        interval: 500
        running: true
        repeat: true
        onTriggered: stateProc.running = true
    }

    // Timer untuk update waktu dan baterai
    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            dateProc.running = true
            batteryProc.running = true
        }
    }

    Component.onCompleted: {
        root.visibilityState = "hidden"
        root.barState = "autoHide"
    }
}
