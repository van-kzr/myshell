import Quickshell
import QtQuick

PanelWindow {
    id: root

    required property var modelData

    property string timeStr: ""
    property string batteryStr: ""
    property string barState: "autoHide"

    property var dockManager

    property int panelHeight: 35
    property int screenHeight: 1080

    screen: modelData


    // ======================
    // FULLSCREEN WINDOW
    // ======================

    anchors {
        top: true
        left: true
        right: true
    }

    implicitHeight: screen.height


    // ======================
    // EXCLUSIVE AREA
    // ======================

    exclusiveZone: panelHeight


    // ======================
    // WINDOW
    // ======================

    color: "transparent"

    focusable: false

    // ==================================================
    // TOP PANEL
    // ==================================================

    TopPanel {
        id: topPanel

        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
        }

        height: root.panelHeight

        timeStr: root.timeStr
        
        parentWindow: root

        barState: root.barState

        dockManager: root.dockManager
    }

    // ==================================================
    // BATTERY WARNING
    // ==================================================

    BatteryWarning {
        id: batteryWarning

        anchors.fill: parent

        batteryStr: root.batteryStr

        z: 10
    }


    // ==================================================
    // INPUT REGION
    // ==================================================

    mask: Region {
        item: topPanel
    }
}