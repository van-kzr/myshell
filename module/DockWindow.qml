import Quickshell
import Quickshell.Widgets
import QtQuick

PanelWindow {
    id: root

    required property var modelData

    // ==================================================
    // PROPERTIES
    // ==================================================

    property int panelHeight: 35
    property int iconSize: 24
    property int itemWidth: 35
    property int spacing: 3
    property int horizontalPadding: 8
    property int radius: 8

    property int tooltipHeight: 26
    property int tooltipGap: 6

    property real iconHoverScale: 1.35
    property int hoverAnimationDuration: 180

    property var hoveredApp: null
    property real hoveredX: 0

    readonly property int dockHeight: panelHeight

    readonly property int applicationCount:
        DesktopEntries.applications.values.length

    property var sortedApplications: {
        var apps = DesktopEntries.applications.values.slice()
        apps.sort(function(a, b) {
            return a.name.localeCompare(b.name, undefined, {
                sensitivity: "base"
            })
        })
        return apps
    }

    // ==================================================
    // PANEL WINDOW
    // ==================================================

    screen: modelData

    anchors {
        bottom: true
        left: true
        right: true
    }

    implicitHeight: panelHeight + tooltipHeight + tooltipGap

    color: "transparent"
    exclusiveZone: panelHeight
    focusable: false

    // ==================================================
    // DOCK BACKGROUND
    // ==================================================

    Rectangle {
        id: dockBackground

        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
        }

        height: root.dockHeight

        color: "transparent"
        radius: root.radius

        // ==================================================
        // HORIZONTAL SCROLL
        // ==================================================

        Flickable {
            id: dockScroll

            anchors.fill: parent

            anchors.leftMargin: root.horizontalPadding
            anchors.rightMargin: root.horizontalPadding

            clip: true
            interactive: true

            flickableDirection: Flickable.HorizontalFlick
            boundsBehavior: Flickable.StopAtBounds

            contentWidth: Math.max(
                width,
                appRow.implicitWidth
            )

            contentHeight: height

            // ==================================================
            // APPLICATION ROW
            // ==================================================

            Row {
                id: appRow

                height: root.dockHeight
                spacing: root.spacing

                x: appRow.implicitWidth <= dockScroll.width
                    ? (dockScroll.width - appRow.implicitWidth) / 2
                    : 0

                anchors.verticalCenter: parent.verticalCenter

                // ==================================================
                // APPLICATIONS
                // ==================================================

                Repeater {
                    model: root.sortedApplications

                    delegate: Item {
                        id: appItem

                        required property var modelData

                        width: root.itemWidth
                        height: root.dockHeight

                        // ==========================================
                        // APP BACKGROUND
                        // ==========================================

                        Rectangle {
                            anchors.centerIn: parent

                            width: root.itemWidth
                            height: root.itemWidth

                            radius: 5
                            color: "#000000"
                            opacity: 0.30
                        }

                        // ==========================================
                        // HOVER BACKGROUND
                        // ==========================================

                        Rectangle {
                            id: hoverBackground

                            anchors.centerIn: parent

                            width: root.itemWidth
                            height: root.itemWidth

                            radius: 5
                            color: "#ffffff"

                            opacity: mouseArea.containsMouse
                                ? 0.12
                                : 0

                            scale: mouseArea.containsMouse
                                ? 1.12
                                : 1.0

                            Behavior on opacity {
                                NumberAnimation {
                                    duration: 100
                                    easing.type: Easing.OutCubic
                                }
                            }

                            Behavior on scale {
                                NumberAnimation {
                                    duration: root.hoverAnimationDuration
                                    easing.type: Easing.OutCubic
                                }
                            }
                        }

                        // ==========================================
                        // APP ICON WITH HOVER ANIMATION
                        // ==========================================

                        IconImage {
                            id: appIcon

                            anchors.centerIn: parent

                            width: root.iconSize
                            height: root.iconSize

                            source: appItem.modelData.icon
                                ? Quickshell.iconPath(
                                    appItem.modelData.icon,
                                    true
                                )
                                : ""

                            asynchronous: true
                            mipmap: true

                            scale: mouseArea.containsMouse
                                ? root.iconHoverScale
                                : 1.0

                            z: mouseArea.containsMouse ? 2 : 1

                            Behavior on scale {
                                NumberAnimation {
                                    duration: root.hoverAnimationDuration
                                    easing.type: Easing.OutCubic
                                }
                            }
                        }

                        // ==========================================
                        // MOUSE AREA
                        // ==========================================

                        MouseArea {
                            id: mouseArea

                            anchors.fill: parent

                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton

                            cursorShape: Qt.PointingHandCursor

                            onEntered: {
                                hideTooltipTimer.stop()

                                root.hoveredApp = appItem.modelData

                                var pos = appItem.mapToItem(
                                    root.contentItem,
                                    appItem.width / 2,
                                    0
                                )

                                root.hoveredX = pos.x
                            }

                            onExited: {
                                hideTooltipTimer.restart()
                            }

                            onClicked: {
                                appItem.modelData.execute()
                            }
                        }
                    }
                }
            }

            // ==================================================
            // MOUSE WHEEL / TOUCHPAD SCROLL
            // ==================================================

            WheelHandler {
                id: wheelHandler

                target: null

                onWheel: event => {
                    var delta = event.angleDelta.y

                    if (delta === 0)
                        delta = event.angleDelta.x

                    var maxX = Math.max(
                        0,
                        dockScroll.contentWidth - dockScroll.width
                    )

                    dockScroll.contentX = Math.max(
                        0,
                        Math.min(
                            maxX,
                            dockScroll.contentX - delta
                        )
                    )
                }
            }
        }
    }

    // ==================================================
    // TOOLTIP HIDE TIMER
    // ==================================================

    Timer {
        id: hideTooltipTimer

        interval: 150
        repeat: false

        onTriggered: {
            root.hoveredApp = null
        }
    }

    // ==================================================
    // TOOLTIP - SAME WINDOW AS THE DOCK
    // ==================================================

    Rectangle {
        id: tooltipBubble

        visible: root.hoveredApp !== null

        width: tooltipText.implicitWidth + 16
        height: root.tooltipHeight

        radius: 5
        color: "#272727"

        border.width: 1
        border.color: "#444444"

        x: Math.max(
            0,
            Math.min(
                root.width - width,
                root.hoveredX - width / 2
            )
        )

        y: root.height - root.panelHeight
            - root.tooltipGap - height

        z: 100

        Text {
            id: tooltipText

            anchors.centerIn: parent

            text: root.hoveredApp
                ? root.hoveredApp.name
                : ""

            color: "#ffffff"

            font.pixelSize: 11
            font.weight: Font.Medium

            maximumLineCount: 1
        }
    }
}