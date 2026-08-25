import QtQuick

Item {
    id: root

    property string batteryStr: ""

    anchors.fill: parent


    // ======================
    // BATTERY LEVEL
    // ======================

    readonly property int batteryLevel: {
        var value = Number(
            root.batteryStr.replace("%", "")
        )

        return isNaN(value) ? 100 : value
    }


    // ======================
    // WARNING STATE
    // ======================

    readonly property bool warning:
        root.batteryLevel <= 20

    readonly property bool critical:
        root.batteryLevel <= 10


    // ======================
    // OVERLAY
    // ======================

    Rectangle {
        id: overlay

        anchors.fill: parent

        color: "#ff0000"

        opacity: root.warning
            ? (root.critical ? 0.40 : 0.30)
            : 0


        // ======================
        // CRITICAL ANIMATION
        // ======================

        SequentialAnimation on opacity {

            running: root.critical

            loops: Animation.Infinite

            NumberAnimation {
                from: 0.30
                to: 0.10
                duration: 500
            }

            NumberAnimation {
                from: 0.10
                to: 0.30
                duration: 500
            }
        }
    }
}