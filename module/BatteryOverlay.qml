import Quickshell
import Quickshell.Wayland
import QtQuick

PanelWindow {
    id: root

    required property var modelData

    property string batteryStr: ""

    screen: modelData


    // ======================
    // FULLSCREEN
    // ======================

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }


    // ======================
    // NO EXCLUSIVE AREA
    // ======================

    exclusiveZone: 0


    // ======================
    // OVERLAY LAYER
    // ======================

    WlrLayershell.layer: WlrLayer.Overlay


    // ======================
    // NO FOCUS
    // ======================

    focusable: false


    // ======================
    // CLICK THROUGH
    // ======================

    mask: Region {}


    // ======================
    // TRANSPARENT WINDOW
    // ======================

    color: "transparent"


    // ======================
    // TEST OVERLAY
    // ======================

    Rectangle {
        anchors.fill: parent

        color: "#ff0000"

        opacity: {
            var battery =
                Number(root.batteryStr.replace("%", ""))

            if (battery <= 70)
                return 0.20

            if (battery <= 20)
                return 0.10

            return 0
        }
    }
}