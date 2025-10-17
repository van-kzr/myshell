// BatteryModule.qml
import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Controls

Rectangle {
    id: batteryModule
    color: "transparent"
    anchors.verticalCenter: parent.verticalCenter

    width: batteryText.implicitWidth + 10
    height: parent ? parent.height * 0.8 : 25

    //     border.width: 2
    // border.color: "#00ff00"

    property string capacity: "--"
    property bool charging: false
    property string icon: "󰁹"

    Timer {
        interval: 5000
        running: true
        repeat: true
        onTriggered: batteryProc.running = true
    }

    Process {
        id: batteryProc
        command: ["bash", "-c",
            "cat /sys/class/power_supply/BAT0/capacity; cat /sys/class/power_supply/BAT0/status"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                var lines = text.trim().split('\n')
                if (lines.length >= 2) {
                    var cap = parseInt(lines[0])
                    var stat = lines[1]
                    batteryModule.capacity = cap
                    batteryModule.charging = stat === 'Charging'

                    // Pilih ikon
                    var icons = ["󰁺","󰁻","󰁼","󰁽","󰁾","󰁿","󰂀","󰂁","󰂂","󰁹"]
                    var index = Math.min(Math.floor(cap / 10), 9)
                    batteryModule.icon = batteryModule.charging ? "" : icons[index]
                }
            }
        }
    }

    Text {
        id: batteryText
        anchors.centerIn: parent
        color: "#00ff00"
        font.pixelSize: 13
        text: `${batteryModule.icon} ${batteryModule.capacity}%`
    }
}
