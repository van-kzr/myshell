import Quickshell
import Quickshell.Wayland
import QtQuick

PanelWindow {
    id: root

    required property var modelData

    screen: modelData

    anchors {
        bottom: true
        left: true
        right: true
    }

    implicitHeight: 35

    exclusiveZone: 35

    color: "transparent"

    focusable: false

    WlrLayershell.layer: WlrLayer.Top

    // ==================================================
    // BACKDROP BLUR
    // ==================================================

    BackgroundEffect.blurRegion: Region {
        item: dock.backgroundItem
    }

    Dock {
        anchors.fill: parent

        parentWindow: root
    }
}