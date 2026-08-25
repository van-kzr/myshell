import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: root

    property string cpuUsage: "0%"
    property string memoryUsage: "0%"
    property string diskUsage: "0%"

    anchors.verticalCenter: parent.verticalCenter

    property real prevIdle: 0
    property real prevTotal: 0

    implicitWidth: statsRow.implicitWidth
    implicitHeight: statsRow.implicitHeight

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
                    user +
                    nice +
                    system +
                    idle +
                    iowait +
                    irq +
                    softirq

                if (root.prevTotal > 0) {
                    var totalDiff = total - root.prevTotal
                    var idleDiff = idle - root.prevIdle

                    if (totalDiff > 0) {
                        var usage =
                            100 * (totalDiff - idleDiff) / totalDiff

                        root.cpuUsage =
                            Math.round(usage) + "%"
                    }
                }

                root.prevTotal = total
                root.prevIdle = idle
            }
        }
    }

    Process {
        id: memoryProc

        command: [
            "bash",
            "-c",
            "free | awk '/^Mem:/ {printf \"%.0f\", ($3/$2)*100}'"
        ]

        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                root.memoryUsage = text.trim() + "%"
            }
        }
    }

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
                root.diskUsage = text.trim() + "%"
            }
        }
    }

    Row {
        id: statsRow

        anchors.verticalCenter: parent.verticalCenter
        spacing: 10

        Text {
            text: "CPU " + root.cpuUsage
            color: "#e9e9e9"
            font.pixelSize: 13
        }

        Text {
            text: "RAM " + root.memoryUsage
            color: "#e9e9e9"
            font.pixelSize: 13
        }

        Text {
            text: "DISK " + root.diskUsage
            color: "#e9e9e9"
            font.pixelSize: 13
        }
    }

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
