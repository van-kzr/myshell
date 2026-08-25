import Quickshell
import Quickshell.Wayland
import QtQuick

PanelWindow {
    id: root

    property var modelData

    screen: modelData

    // =================================
    // OVERLAY LAYER
    // =================================

    WlrLayershell.layer: WlrLayer.Overlay

    WlrLayershell.namespace: "quickshell-test-overlay"


    // =================================
    // WINDOW
    // =================================

    implicitWidth: 300
    implicitHeight: 100

    anchors {
        top: true
        left: true
    }

    margins {
        top: 0
        left: 100
    }

    exclusiveZone: 0

    focusable: false

    color: "transparent"


    // =================================
    // TEST BOX
    // =================================

    Rectangle {
        anchors.fill: parent

        color: "#ff0000"

        opacity: 0.8

        border.width: 3

        border.color: "#ffffff"


        Text {
            anchors.centerIn: parent

            text: "OVERLAY TEST"

            color: "white"

            font.pixelSize: 20

            font.bold: true
        }
    }
}
