import QtQuick

Item {
    id: root

    implicitWidth: 360
    implicitHeight: 120

    // ==================================================
    // TIME
    // ==================================================

    property string currentTime: ""
    property string currentDate: ""


    // ==================================================
    // CLOCK UPDATE
    // ==================================================

    Timer {
        interval: 1000

        running: true
        repeat: true

        triggeredOnStart: true

        onTriggered: {

            var now = new Date()

            // ============================
            // TIME
            // ============================

            root.currentTime =
                Qt.formatTime(
                    now,
                    "HH:mm:ss"
                )


            // ============================
            // DATE
            // ============================

            var day =
                String(now.getDate())
                    .padStart(2, "0")

            var monthNames = [
                "JANUARI",
                "FEBRUARI",
                "MARET",
                "APRIL",
                "MEI",
                "JUNI",
                "JULI",
                "AGUSTUS",
                "SEPTEMBER",
                "OKTOBER",
                "NOVEMBER",
                "DESEMBER"
            ]

            var month =
                monthNames[
                    now.getMonth()
                ]

            var year =
                now.getFullYear()

            root.currentDate =
                day +
                " " +
                month +
                " " +
                year
        }
    }


    // ==================================================
    // CLOCK
    // ==================================================

    Text {
        id: clockText

        anchors {
            top: parent.top
            horizontalCenter:
                parent.horizontalCenter
        }

        text: root.currentTime

        color: "#415D79"

        font.family: "Port Lligat Slab"

        font.pixelSize: 100

        font.weight: Font.Medium

        horizontalAlignment:
            Text.AlignHCenter

        layer.enabled: true
    }


    // ==================================================
    // DATE
    // ==================================================

    Text {
        id: dateText

        anchors {
            top: clockText.bottom
            topMargin: 4

            horizontalCenter:
                parent.horizontalCenter
        }

        text: root.currentDate

        color: "#415D79"

        font.family: "Port Lligat Slab"

        font.pixelSize: 30

        font.weight: Font.Medium

        font.letterSpacing: 2

        horizontalAlignment:
            Text.AlignHCenter

        layer.enabled: true
    }
}