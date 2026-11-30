
import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland

Item {
    id: root

    implicitWidth: appRow.implicitWidth
    implicitHeight: appRow.implicitHeight

    Row {
        id: appRow

        anchors.verticalCenter: parent.verticalCenter
        spacing: 5

        Repeater {
            model: ToplevelManager.toplevels

            
            delegate: Item {
                id: appItem

                required property var modelData

                width: 28
                height: 28

                property var desktopEntry:
                    DesktopEntries.heuristicLookup(modelData.appId)

                property string appIcon:
                    desktopEntry && desktopEntry.icon
                        ? Quickshell.iconPath(desktopEntry.icon)
                        : Quickshell.iconPath("application-x-executable")

                Rectangle {
                    anchors.fill: parent
                    radius: 6

                    color: modelData.activated
                        ? "#454545"
                        : mouseArea.containsMouse
                            ? "#383838"
                            : "transparent"

                    Behavior on color {
                        ColorAnimation {
                            duration: 120
                        }
                    }
                }

                Image {
                    anchors.centerIn: parent

                    width: 19
                    height: 19

                    source: appItem.appIcon

                    fillMode: Image.PreserveAspectFit
                    smooth: true
                    asynchronous: true
                }

                MouseArea {
                    id: mouseArea

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        appItem.modelData.activate()
                    }
                }

                ToolTip.visible: mouseArea.containsMouse
                ToolTip.text: modelData.title || modelData.appId
                ToolTip.delay: 400
                ToolTip.timeout: 2500
            }

        }
    }
}
