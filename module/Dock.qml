import Quickshell
import Quickshell.Widgets
import QtQuick

Item {
    id: root

    property int dockHeight: 35
    property int iconSize: 24
    property int itemWidth: 35
    property int spacing: 3
    property int horizontalPadding: 8
    property int radius: 8

    property var parentWindow

    property var hoveredApp: null
    property var hoveredItem: null
    property real hoveredX: 0

    property bool anyAppHovered: false

    readonly property int applicationCount:
        DesktopEntries.applications.values.length

    property real dynamicSpacing:
        applicationCount > 1
            ? Math.max(
                10,
                (width -
                applicationCount * root.itemWidth) /
                (applicationCount + 1)
            )
            : 0

    property alias backgroundItem: dockBackground

    // ==================================================
    // DOCK
    // ==================================================

    Rectangle {
        id: dockBackground

        anchors.centerIn: parent

        // width: appRow.implicitWidth + root.horizontalPadding * 2

        anchors.fill: parent

        height:
            root.dockHeight

        radius:
            root.radius

        color: "transparent"

        //border.width: 1
        //border.color: "#3a3a3a"


        Row {
            id: appRow

            anchors.centerIn: parent

            spacing: root.dynamicSpacing

            height:
                root.dockHeight


            Repeater {

                model:
                    DesktopEntries.applications


                delegate: Item {

                    id: appItem

                    required property var modelData

                    width:
                        root.itemWidth

                    height:
                        root.dockHeight

                    // ==================================================
                    // APP BACKGROUND
                    // ==================================================

                    Rectangle {
                        id: appBackground

                        anchors.centerIn: parent

                        width: parent.height + 10
                        height: parent.height

                        radius: 8

                        color: "#000000"

                        opacity: 0.70
                    }


                    // ==================================================
                    // HOVER BACKGROUND
                    // ==================================================

                    Rectangle {

                        anchors.centerIn: parent

                        width:
                            root.itemWidth + 10

                        height:
                            root.itemWidth

                        radius: 6

                        color: "#ffffff"

                        opacity:
                            mouseArea.containsMouse
                                ? 0.12
                                : 0

                        Behavior on opacity {

                            NumberAnimation {
                                duration: 100
                            }
                        }
                    }


                    // ==================================================
                    // ICON
                    // ==================================================

                    IconImage {

                        anchors.centerIn: parent

                        width:
                            root.iconSize

                        height:
                            root.iconSize

                        source:
                            appItem.modelData.icon
                                ? Quickshell.iconPath(
                                    appItem.modelData.icon,
                                    true
                                )
                                : ""

                        asynchronous: true

                        mipmap: true
                    }


                    // ==================================================
                    // MOUSE
                    // ==================================================

                    MouseArea {
                        id: mouseArea

                        anchors.fill: parent

                        hoverEnabled: true

                        cursorShape: Qt.PointingHandCursor

onEntered: {

    hideTooltipTimer.stop()

    root.anyAppHovered = true

    root.hoveredApp =
        appItem.modelData

    root.hoveredItem =
        appItem


    // ==================================================
    // GET APP POSITION INSIDE DOCK
    // ==================================================

    var pos =
        appItem.mapToItem(
            root,
            appItem.width / 2,
            0
        )


    // ==================================================
    // STORE X
    // ==================================================

    root.hoveredX =
        pos.x


    // ==================================================
    // SHOW TOOLTIP
    // ==================================================

    tooltipPopup.visible = true
}

                        onExited: {

                            root.anyAppHovered = false

                            hideTooltipTimer.restart()
                        }

                        onClicked: {
                            appItem.modelData.execute()
                        }
                    }

                    
                }
            }
        }
    }
    

    Timer {
        id: hideTooltipTimer

        interval: 100
        repeat: false

        onTriggered: {

            if (!root.anyAppHovered) {

                tooltipPopup.visible = false

                root.hoveredApp = null

                root.hoveredItem = null
            }
        }
    }


    // ==================================================
    // APPLICATION NAME POPUP
    // ==================================================

    PopupWindow {
    id: tooltipPopup

    visible:
        root.hoveredApp !== null

    color: "transparent"

    implicitWidth:
        tooltipText.implicitWidth + 16

    implicitHeight: 26

    anchor.window:
        root.parentWindow


    // ==================================================
    // HORIZONTAL POSITION
    // ==================================================

    anchor.rect.x:
        root.hoveredX -
        tooltipPopup.implicitWidth / 2


    // ==================================================
    // VERTICAL POSITION
    // ==================================================

    anchor.rect.y:
        -tooltipPopup.implicitHeight - 6


    Rectangle {
        anchors.fill: parent

        radius: 5

        color: "#272727"

        border.width: 1
        border.color: "#444444"


        Text {
            id: tooltipText

            anchors.centerIn: parent

            text:
                root.hoveredApp
                    ? root.hoveredApp.name
                    : ""

            color: "#ffffff"

            font.pixelSize: 11

            font.weight: Font.Medium

            maximumLineCount: 1
        }
    }
}
}