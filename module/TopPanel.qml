import QtQuick

Item {
    id: panel


    // ======================
    // PROPERTIES
    // ======================

    property string timeStr: ""

    property string barState: "autoHide"

    property var parentWindow

    property bool panelVisible: false


    // ======================
    // INITIAL STATE
    // ======================

    Component.onCompleted: {

        if (panel.barState === "alwaysOn") {

            panel.panelVisible = true

        } else {

            panel.panelVisible = false
        }
    }


    // ======================
    // HOVER
    // ======================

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
    // PANEL
    // ==================================================

    Rectangle {
        id: barRect

        anchors.fill: parent

        color: "#272727"


        // ======================
        // SLIDE
        // ======================

        transform: Translate {

            id: slideTransform

            y: 0
        }


        // ======================
        // STATES
        // ======================

        states: [

            State {

                name: "visible"

                PropertyChanges {

                    target: slideTransform

                    y: 0
                }
            },


            State {

                name: "hidden"

                PropertyChanges {

                    target: slideTransform

                    y: -barRect.height
                }
            }
        ]


        // ======================
        // TRANSITION
        // ======================

        transitions: [

            Transition {

                NumberAnimation {

                    target: slideTransform

                    property: "y"

                    duration: 100

                    easing.type:
                        Easing.InOutQuad
                }
            }
        ]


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


            // ==================================================
            // MODULES
            // ==================================================

            Row {

                anchors {

                    right: parent.right

                    verticalCenter:
                        parent.verticalCenter
                }


                spacing: 10

                height:
                    parent.height * 0.9


                SystemStatsModule {}

                SystemTrayModule {}


                WifiModule {
                    parentWindow: panel.parentWindow
                    topPanelHeight: panel.height
                }

                AudioModule {}

                BatteryModule {}
            }
        }
    }


    // ==================================================
    // VISIBILITY
    // ==================================================

    onPanelVisibleChanged: {

        if (panel.panelVisible) {

            barRect.state = "visible"

        } else {

            barRect.state = "hidden"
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
}