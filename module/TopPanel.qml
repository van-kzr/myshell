import QtQuick

Item {
    id: panel

    property string timeStr: ""
    property string barState: "autoHide"
    property var parentWindow

    // State awal harus hidden
    property bool panelVisible: false


    // ==================================================
    // PANEL
    // ==================================================

    Rectangle {
        id: barRect

        anchors.fill: parent

        color: "#272727"


        // ==================================================
        // SLIDE
        // ==================================================

        transform: Translate {
            id: slideTransform

            y: panel.panelVisible
                ? 0
                : -barRect.height

            Behavior on y {

                NumberAnimation {
                    duration: 100

                    easing.type:
                        Easing.InOutQuad
                }
            }
        }


        // ==================================================
        // TIME
        // ==================================================

        Text {
            anchors.centerIn: parent

            color: "#e9e9e9"

            font.pixelSize: 14

            text: panel.timeStr

            layer.enabled: true
        }


        // ==================================================
        // RIGHT CONTAINER
        // ==================================================

        Rectangle {
            id: rightContainer

            width: 100

            height: parent.height

            color: "transparent"


            anchors {
                right: parent.right

                rightMargin: 15

                verticalCenter:
                    parent.verticalCenter
            }


            Row {

                anchors {
                    right: parent.right

                    verticalCenter:
                        parent.verticalCenter
                }

                spacing: 10

                height:
                    parent.height * 0.9


                WallpaperModule {
                    parentWindow: panel.parentWindow
                    topPanelHeight: panel.height
                }


                SystemStatsModule {}

                SystemTrayModule {
                    parentWindow: panel.parentWindow
                }


                WifiModule {
                    parentWindow: panel.parentWindow
                    topPanelHeight: panel.height
                }


                PowerModule {
                    
                }


                AudioModule {}

                BrightnessModule {}

                BatteryModule {}
            }
        }
    }


    // ==================================================
    // HOVER
    // ==================================================

    HoverHandler {

        enabled:
            panel.barState === "autoHide"


        onHoveredChanged: {

            if (hovered) {

                panel.panelVisible = true

            } else {

                panel.panelVisible = false
            }
        }
    }


    // ==================================================
    // BAR STATE
    // ==================================================

    onBarStateChanged: {

        if (panel.barState === "alwaysOn") {

            panel.panelVisible = true

        } else {

            panel.panelVisible = false
        }
    }


    // ==================================================
    // INITIAL STATE
    // ==================================================

    Component.onCompleted: {

        panel.panelVisible =
            panel.barState === "alwaysOn"
    }
}