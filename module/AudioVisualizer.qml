
import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: visualizer

    // ==========================================
    // CONFIGURATION
    // ==========================================

    property int barCount: 16
    property int barWidth: 3
    property int barSpacing: 3

    property int minBarHeight: 2
    property int animationDuration: 80

    property color gradientBottom: "#80CBC4"
    property color gradientMiddle: "#4FC3F7"
    property color gradientTop: "#BA68C8"

    property var levels: Array(barCount).fill(0)

    implicitWidth: barCount * (barWidth + barSpacing) - barSpacing
    implicitHeight: 28

    width: implicitWidth
    height: implicitHeight

    // ==========================================
    // CAVA PROCESS
    // ==========================================

    Process {
        id: cavaProcess

        command: [
            "cava",
            "-p",
            Quickshell.shellDir + "/data/cava.conf"
        ]

        running: true

        stdout: SplitParser {
            splitMarker: "\n"

            onRead: data => {
                const line = data.trim()

                if (!line)
                    return

                const values = line.split(";")

                // Pastikan seluruh bar tersedia.
                if (values.length < visualizer.barCount)
                    return

                const nextLevels = []

                for (let i = 0; i < visualizer.barCount; i++) {
                    let value = Number(values[i])

                    if (!Number.isFinite(value))
                        return

                    value = Math.max(0, Math.min(100, value))

                    nextLevels.push(value)
                }

                visualizer.levels = nextLevels
            }
        }
    }

    // ==========================================
    // SPECTRUM BARS
    // ==========================================

    Row {
        anchors.fill: parent
        spacing: visualizer.barSpacing

        Repeater {
            model: visualizer.barCount

            delegate: Item {
                required property int index

                width: visualizer.barWidth
                height: visualizer.height

                Rectangle {
                    anchors.bottom: parent.bottom

                    width: parent.width

                    height: Math.max(
                        visualizer.minBarHeight,
                        parent.height * visualizer.levels[index] / 100
                    )

                    radius: 2

                    gradient: Gradient {
                        orientation: Gradient.Vertical

                        GradientStop {
                            position: 0.0
                            color: visualizer.gradientTop
                        }

                        GradientStop {
                            position: 0.5
                            color: visualizer.gradientMiddle
                        }

                        GradientStop {
                            position: 1.0
                            color: visualizer.gradientBottom
                        }
                    }

                    Behavior on height {
                        NumberAnimation {
                            duration: visualizer.animationDuration
                            easing.type: Easing.OutCubic
                        }
                    }
                }
            }
        }
    }

    // ==========================================
    // CLEANUP
    // ==========================================

    Component.onDestruction: {
        cavaProcess.running = false
    }
}
