import Quickshell
import Quickshell.Wayland
import QtQuick

PanelWindow {
    id: root

    required property var modelData

    screen: modelData

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: "transparent"

    exclusiveZone: 0

    focusable: false

    WlrLayershell.layer: WlrLayer.Bottom


    DigitalClockModule {
        anchors {
            horizontalCenter: parent.horizontalCenter
            top: parent.top
            topMargin: 120
        }
    }


    // Tidak mengambil input mouse
    mask: Region {}
}