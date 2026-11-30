
import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: root

    property string cpuUsage: "0%"
    property string memoryUsage: "0%"
    property string diskUsage: "0%"

    property real prevIdle: 0
    property real prevTotal: 0

    implicitWidth: statsRow.implicitWidth
    implicitHeight: statsRow.implicitHeight

    anchors.verticalCenter: parent.verticalCenter

    // CPU usage
    Process {
        id: cpuProc

        command: [
            "bash",
            "-c",
            "awk '/^cpu / {print $2, $3, $4, $5, $6, $7, $8}' /proc/stat"
        ]

        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                var values = text.trim().split(/\s+/)

                if (values.length < 7)
                    return

                var user = Number(values[0])
                var nice = Number(values[1])
                var system = Number(values[2])
                var idle = Number(values[3])
                var iowait = Number(values[4])
                var irq = Number(values[5])
                var softirq = Number(values[6])

                var total =
                    user + nice + system +
                    idle + iowait + irq + softirq

                if (root.prevTotal > 0) {
                    var totalDiff = total - root.prevTotal
                    var idleDiff = idle - root.prevIdle

                    if (totalDiff > 0) {
                        var usage =
                            100 * (totalDiff - idleDiff) / totalDiff

                        root.cpuUsage =
                            Math.round(Math.max(0, Math.min(100, usage))) + "%"
                    }
                }

                root.prevTotal = total
                root.prevIdle = idle
            }
        }
    }

    // Memory usage
    Process {
        id: memoryProc

        command: [
            "bash",
            "-c",
            "free | awk '/^Mem:/ {printf \"%.0f\", (1 - $7/$2)*100}'"
        ]

        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                var value = Number(text.trim())

                if (!isNaN(value))
                    root.memoryUsage =
                        Math.max(0, Math.min(100, value)) + "%"
            }
        }
    }

    // Root disk usage
    Process {
        id: diskProc

        command: [
            "bash",
            "-c",
            "df -P / | awk 'NR==2 {gsub(/%/, \"\", $5); print $5}'"
        ]

        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                var value = Number(text.trim())

                if (!isNaN(value))
                    root.diskUsage = value + "%"
            }
        }
    }

    Row {
        id: statsRow

        anchors.verticalCenter: parent.verticalCenter
        spacing: 13

        // CPU
        Row {
            spacing: 5
            anchors.verticalCenter: parent.verticalCenter

            Text {
                text: "󰻠"
                color: "#80cbc4"
                font.pixelSize: 15
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                text: root.cpuUsage
                color: "#e9e9e9"
                font.pixelSize: 12
                font.weight: Font.Medium
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        // RAM
        Row {
            spacing: 5
            anchors.verticalCenter: parent.verticalCenter

            Text {
                text: "󰍛"
                color: "#90caf9"
                font.pixelSize: 15
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                text: root.memoryUsage
                color: "#e9e9e9"
                font.pixelSize: 12
                font.weight: Font.Medium
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        // Disk
        Row {
            spacing: 5
            anchors.verticalCenter: parent.verticalCenter

            Text {
                text: "󰋊"
                color: "#ffcc80"
                font.pixelSize: 15
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                text: root.diskUsage
                color: "#e9e9e9"
                font.pixelSize: 12
                font.weight: Font.Medium
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }

    // Refresh statistics
    Timer {
        interval: 1000
        running: true
        repeat: true

        onTriggered: {
            cpuProc.running = true
            memoryProc.running = true
            diskProc.running = true
        }
    }

    Component.onCompleted: {
        cpuProc.running = true
        memoryProc.running = true
        diskProc.running = true
    }
}
