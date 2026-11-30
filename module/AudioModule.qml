
import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io

Rectangle {
    id: audioModule

    color: "transparent"

    anchors.verticalCenter: parent.verticalCenter

    // ==========================================
    // PROPERTIES
    // ==========================================

    property int volume: 0
    property bool muted: false
    property bool expanded: false

    property string icon: "󰕾"

    width: volumeText.implicitWidth + 10
    height: parent ? parent.height * 0.8 : 25

    // ==========================================
    // READ VOLUME
    // ==========================================

    Process {
        id: volumeProc

        command: [
            "wpctl",
            "get-volume",
            "@DEFAULT_AUDIO_SINK@"
        ]

        stdout: StdioCollector {
            onStreamFinished: {
                var result = text.trim()

                var volumeMatch = result.match(/Volume:\s*([0-9.]+)/)

                if (volumeMatch) {
                    audioModule.volume = Math.round(
                        parseFloat(volumeMatch[1]) * 100
                    )
                }

                audioModule.muted = result.includes("[MUTED]")

                // Update icon
                if (audioModule.muted) {
                    audioModule.icon = "󰖁"
                } else if (audioModule.volume <= 0) {
                    audioModule.icon = ""
                } else if (audioModule.volume <= 35) {
                    audioModule.icon = ""
                } else if (audioModule.volume <= 70) {
                    audioModule.icon = "󰕾"
                } else {
                    audioModule.icon = ""
                }
            }
        }
    }

    // ==========================================
    // VOLUME POLLING
    // ==========================================

    Timer {
        interval: 1000
        running: true
        repeat: true

        onTriggered: {
            if (!volumeSlider.pressed) {
                volumeProc.running = true
            }
        }
    }

    // ==========================================
    // SET VOLUME
    // ==========================================

    Process {
        id: setVolumeProc

        command: [
            "wpctl",
            "set-volume",
            "@DEFAULT_AUDIO_SINK@",
            Math.round(audioModule.volume) + "%"
        ]
    }

    Timer {
        id: applyTimer

        interval: 100
        repeat: false

        onTriggered: {
            setVolumeProc.running = true
        }
    }

    // ==========================================
    // INCREASE / DECREASE VOLUME
    // ==========================================

    Process {
        id: incVolumeProc

        command: [
            "wpctl",
            "set-volume",
            "@DEFAULT_AUDIO_SINK@",
            "5%+"
        ]

        onExited: {
            volumeProc.running = true
        }
    }

    Process {
        id: decVolumeProc

        command: [
            "wpctl",
            "set-volume",
            "@DEFAULT_AUDIO_SINK@",
            "5%-"
        ]

        onExited: {
            volumeProc.running = true
        }
    }

    // ==========================================
    // MUTE / UNMUTE
    // ==========================================

    Process {
        id: toggleMuteProc

        command: [
            "wpctl",
            "set-mute",
            "@DEFAULT_AUDIO_SINK@",
            "toggle"
        ]

        onExited: {
            volumeProc.running = true
        }
    }

    // ==========================================
    // PAVUCONTROL
    // ==========================================

    Process {
        id: pavucontrolProc

        command: [
            "pavucontrol",
            "-t",
            "3"
        ]
    }

    // ==========================================
    // VOLUME TEXT
    // ==========================================

    Text {
        id: volumeText

        anchors.centerIn: parent

        color: audioModule.muted
            ? "#eb8f8f"
            : "#e9e9e9"

        font.pixelSize: 13

        text: audioModule.icon + " " +
              (audioModule.muted ? "" : audioModule.volume + "%")
    }

    // ==========================================
    // MOUSE CONTROLS
    // ==========================================

    MouseArea {
        anchors.fill: parent

        acceptedButtons:
            Qt.LeftButton |
            Qt.RightButton |
            Qt.MiddleButton

        hoverEnabled: true

        cursorShape: Qt.PointingHandCursor

        onClicked: (mouse) => {
            if (mouse.button === Qt.LeftButton) {
                audioModule.expanded = !audioModule.expanded

                if (audioModule.expanded) {
                    volumeProc.running = true
                }
            }

            else if (mouse.button === Qt.RightButton) {
                pavucontrolProc.running = true
            }

            else if (mouse.button === Qt.MiddleButton) {
                toggleMuteProc.running = true
            }
        }

        onWheel: (wheel) => {
            if (wheel.angleDelta.y > 0) {
                incVolumeProc.running = true
            } else if (wheel.angleDelta.y < 0) {
                decVolumeProc.running = true
            }
        }
    }

    // ==========================================
    // VOLUME POPUP
    // ==========================================

    PopupWindow {
        id: volumePopup

        anchor.item: audioModule

        anchor.edges: Edges.Bottom | Edges.Right
        anchor.gravity: Edges.Bottom | Edges.Left

        width: 190
        height: 48

        visible: audioModule.expanded

        color: "transparent"

        Rectangle {
            anchors.fill: parent

            radius: 8

            color: "#353535"

            border.width: 1
            border.color: "#505050"

            Slider {
                id: volumeSlider

                anchors {
                    fill: parent
                    leftMargin: 12
                    rightMargin: 12
                }

                from: 0
                to: 100
                stepSize: 1

                value: audioModule.volume

                onMoved: {
                    audioModule.volume = Math.round(value)
                    applyTimer.restart()
                }

                onPressedChanged: {
                    if (!pressed) {
                        applyTimer.restart()
                    }
                }

                background: Rectangle {
                    x: volumeSlider.leftPadding

                    y: volumeSlider.topPadding +
                       volumeSlider.availableHeight / 2 -
                       height / 2

                    width: volumeSlider.availableWidth
                    height: 4

                    radius: 2

                    color: "#606060"

                    Rectangle {
                        width: volumeSlider.visualPosition *
                               parent.width

                        height: parent.height

                        radius: 2

                        color: "#e9e9e9"
                    }
                }

                handle: Rectangle {
                    x: volumeSlider.leftPadding +
                       volumeSlider.visualPosition *
                       (volumeSlider.availableWidth - width)

                    y: volumeSlider.topPadding +
                       volumeSlider.availableHeight / 2 -
                       height / 2

                    width: 14
                    height: 14

                    radius: 7

                    color: "#ffffff"

                    border.width: 1
                    border.color: "#cccccc"
                }
            }
        }
    }

    // ==========================================
    // INITIALIZATION
    // ==========================================

    Component.onCompleted: {
        volumeProc.running = true
    }
}
