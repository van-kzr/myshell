import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Controls

Rectangle {
    id: wifiModule
    color: "transparent"

    anchors.verticalCenter: parent.verticalCenter

    width: wifiText.implicitWidth + 20
    height: (parent ? parent.height : 30) * 0.9

    //     border.width: 2
    // border.color: "#00ff00"

    property string ssid: "No Wi-Fi"
    property int signal: 0
    property bool connected: false
    property string icon: "󰤭" // default no connection

    // Timer: update setiap 5 detik
    Timer {
        interval: 5000
        running: true
        repeat: true
        onTriggered: wifiProc.running = true
    }

    // Ambil data Wi-Fi via nmcli
    Process {
        id: wifiProc
        command: ["bash", "-c", "nmcli -t -f ACTIVE,SSID,SIGNAL dev wifi | grep '^yes'"]
        stdout: StdioCollector {
            onStreamFinished: {
                var line = text.trim()
                if (line.length === 0) {
                    wifiModule.connected = false
                    wifiModule.ssid = "Disconnected"
                    wifiModule.signal = 0
                    wifiModule.icon = "󰤭" // disconnected
                } else {
                    var parts = line.split(":")
                    if (parts.length >= 3) {
                        wifiModule.connected = true
                        wifiModule.ssid = parts[1]
                        wifiModule.signal = parseInt(parts[2])

                        if (wifiModule.signal >= 80)
                            wifiModule.icon = "󰤨"
                        else if (wifiModule.signal >= 60)
                            wifiModule.icon = "󰤥"
                        else if (wifiModule.signal >= 40)
                            wifiModule.icon = "󰤢"
                        else if (wifiModule.signal >= 20)
                            wifiModule.icon = "󰤟"
                        else
                            wifiModule.icon = "󰤯"
                    }
                }
            }
        }
    }

    // Tampilan teks di bar
    Row {
        id: content
        anchors.centerIn: parent
        spacing: 6

        Text {
            text: wifiModule.icon
            color: wifiModule.connected ? "#00bfff" : "#ff5555"
            font.pixelSize: 14
        }

        Text {
            id: wifiText
            text: wifiModule.connected ? `${wifiModule.ssid} (${wifiModule.signal}%)` : "No Wi-Fi"
            color: wifiModule.connected ? "#e9e9e9" : "#777"
            font.pixelSize: 13
        }
    }

    // Jalankan langsung saat pertama kali muncul
    Component.onCompleted: wifiProc.running = true
}
