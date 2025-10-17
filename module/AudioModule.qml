import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io

Rectangle {
    id: audioModule
    color: "transparent"
    anchors.verticalCenter: parent.verticalCenter
    // border.width: 2
    // border.color: "#00ff00"

    property int volume: 0
    property bool muted: false
    property string icon: "󰕾"
    property string deviceType: "default" // headphone, bluetooth, dsb

    width: volumeText.implicitWidth + 10
    height: parent ? parent.height * 0.8 : 25

    // 🔁 Update volume tiap 2 detik
    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: volumeProc.running = true
    }

    // 📡 Ambil volume dari pactl (PulseAudio)
    Process {
        id: volumeProc
        command: ["bash", "-c",
            "pactl get-sink-volume @DEFAULT_SINK@; pactl get-sink-mute @DEFAULT_SINK@; pactl info | grep 'Default Sink'"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                var lines = text.trim().split('\n')
                if (lines.length >= 3) {
                    // Baris 1: Volume (misal "Volume: front-left: 65536 / 100% / 0.00 dB")
                    var volMatch = lines[0].match(/([0-9]+)%/)
                    if (volMatch) audioModule.volume = parseInt(volMatch[1])

                    // Baris 2: Mute status
                    audioModule.muted = lines[1].includes("yes")

                    // Baris 3: Sink name untuk tipe device
                    var sinkName = lines[2].toLowerCase()
                    if (sinkName.includes("bluez")) audioModule.deviceType = "bluetooth"
                    else if (sinkName.includes("headphone")) audioModule.deviceType = "headphone"
                    else audioModule.deviceType = "default"

                    // Pilih ikon berdasarkan kondisi
                    if (audioModule.muted) {
                        audioModule.icon = "󰖁"
                    } else if (audioModule.deviceType === "bluetooth") {
                        audioModule.icon = "󰂰"
                    } else if (audioModule.deviceType === "headphone") {
                        audioModule.icon = ""
                    } else {
                        var icons = ["", "", "󰕾", ""]
                        var idx = Math.min(Math.floor(audioModule.volume / 33), 3)
                        audioModule.icon = icons[idx]
                    }
                }
            }
        }
    }

    // 🎧 Tampilan teks
    Text {
        id: volumeText
        anchors.centerIn: parent
        color: audioModule.muted ? '#eb8f8f' : "#e9e9e9"
        font.pixelSize: 13
        text: `${audioModule.icon} ${audioModule.muted ? "" : audioModule.volume + "%"}`
    }

    // 🖱️ Aksi klik dan scroll
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        hoverEnabled: true

        onClicked: (mouse) => {
            if (mouse.button === Qt.LeftButton) {
                // Klik kiri → toggle mute
                toggleMuteProc.running = true
            } else if (mouse.button === Qt.RightButton) {
                // Klik kanan → buka pavucontrol tab playback
                Qt.openUrlExternally("pavucontrol -t 3")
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

    // 🔈 Perintah volume kontrol
    Process { id: toggleMuteProc; command: ["bash", "-c", "pamixer --toggle-mute"] }
    Process { id: incVolumeProc; command: ["bash", "-c", "pamixer --allow-boost --increase 5"] }
    Process { id: decVolumeProc; command: ["bash", "-c", "pamixer --allow-boost --decrease 5"] }
}
