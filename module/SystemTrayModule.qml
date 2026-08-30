import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Services.SystemTray

Rectangle {
    id: systemTrayModule
    width: trayRow.implicitWidth
    height: parent.height
    color: "transparent"
    property real topPanelHeight: 35

    property int trayIconSize: 20
    property int trayItemSize: 28
    property int traySpacing: 6
    property var currentPopup: null
    property var childPopup: null
    property var parentWindow

    Row {
        id: trayRow
        anchors.verticalCenter: parent.verticalCenter
        spacing: traySpacing

        Repeater {
            model: SystemTray.items.values
            delegate: Rectangle {
                id: icontray
                width: trayItemSize
                height: trayItemSize
                color: "transparent"
                property var trayItem: modelData

                Image {
                    anchors.centerIn: parent
                    source: trayItem.icon
                    width: trayIconSize
                    height: trayIconSize
                    fillMode: Image.PreserveAspectFit
                }

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onClicked: (mouse) => {
                        if (mouse.button === Qt.RightButton) {
                            const rect = QsWindow.itemRect(icontray)
                            systemTrayModule.showPopup(rect, trayItem)
                        }
                    }
                }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        z: 99
        onClicked: (mouse) => {
            if (systemTrayModule.currentPopup && mouse.button === Qt.LeftButton) {
                systemTrayModule.currentPopup.visible = false
            }
            if (systemTrayModule.childPopup && mouse.button === Qt.RightButton) systemTrayModule.childPopup.visible = false
        }
    }

    function showPopup(rect, trayItem) {

    if (currentPopup) {
        currentPopup.destroy()
        currentPopup = null
    }

    currentPopup =
        popupComponent.createObject(null, {
            trayItem: trayItem,
            anchorX: rect.x,
            anchorWidth: rect.width
        })

    if (currentPopup) {
        currentPopup.visible = true
    }
}
   

    // === Fungsi untuk membuka submenu di samping ===
    function openSubMenu(subItem, mainmenu) {
        if (!subItem || !subItem.hasChildren) return

        if (childPopup) {
            childPopup.destroy()
            childPopup = null
        }

        // Gunakan mapToGlobal untuk dapatkan posisi global mainmenu
        const globalPos = mainmenu.mapToGlobal(0, 0)

        childPopup = subMenuComponent.createObject(null, {
            subItem: subItem,
            mainmenu: mainmenu,
            axis: globalPos.x,  // buka di samping kanan menu utama
            posY: globalPos.y  // atau sesuaikan vertikal
        })
        if (childPopup)
        childPopup.visible = true
    }

    // === Komponen Popup Menu Utama ===
    Component {
        id: popupComponent
        PopupWindow {

        id: mainPopup

        property var trayItem

        property real anchorX: 0
        property real anchorWidth: 0

        property int itemHeight: 30
        property int menuPadding: 12
        property int validCount: 0


        visible: false

        color: "transparent"


        // ==================================================
        // SIZE
        // ==================================================

        implicitWidth: 250

        implicitHeight:
            validCount > 0
                ? validCount *
                  (itemHeight + 4)
                  + 4
                  + menuPadding
                : 10


        // ==================================================
        // ANCHOR
        // ==================================================

        anchor.window:
            systemTrayModule.parentWindow

        anchor.rect.x:
            anchorX +
            (anchorWidth / 2) -
            (implicitWidth / 2)

        anchor.rect.y:
    systemTrayModule.topPanelHeight


        // ==================================================
        // MENU
        // ==================================================

        QsMenuOpener {

            id: opener

            menu:
                mainPopup.trayItem
                    ? mainPopup.trayItem.menu
                    : null

            onChildrenChanged: {

                const items =
                    opener.children.values

                const count =
                    items.filter(child => {

                        const text =
                            child.text
                                ? child.text.trim()
                                : ""

                        const label =
                            child.label
                                ? child.label.trim()
                                : ""

                        return (
                            text.length > 0 ||
                            label.length > 0
                        )

                    }).length

                mainPopup.validCount = count
            }
        }


        Rectangle {

            id: mainmenu

            anchors.fill: parent

            radius: 6

            color: "#2b2b2b"

            border.color: "#555"

            border.width: 1


            Column {

                anchors.fill: parent

                anchors.margins:
                    mainPopup.menuPadding

                spacing: 4


                Repeater {

                    model: opener.children

                    delegate: Rectangle {

                        id: menuItem

                        width: parent.width

                        height:
                            mainPopup.itemHeight

                        radius: 4

                        color:
                            mouse.containsMouse
                                ? "#3c3c3c"
                                : "transparent"


                        visible:
                            (
                                modelData.text &&
                                modelData.text.trim().length > 0
                            )
                            ||
                            (
                                modelData.label &&
                                modelData.label.trim().length > 0
                            )


                        Row {

                            anchors.fill: parent

                            anchors.margins: 6

                            spacing: 8


                            Image {

                                width: 16

                                height: 16

                                source:
                                    modelData.icon || ""

                                visible:
                                    !!modelData.icon

                                anchors.verticalCenter:
                                    parent.verticalCenter
                            }


                            Text {

                                text:
                                    modelData.text ||
                                    modelData.label ||
                                    "no label"

                                color:
                                    modelData.enabled !== false
                                        ? "white"
                                        : "#888"

                                font.pixelSize: 10

                                anchors.verticalCenter:
                                    parent.verticalCenter
                            }


                            Text {

                                visible:
                                    modelData.hasChildren

                                text: "▶"

                                color: "white"

                                anchors.verticalCenter:
                                    parent.verticalCenter
                            }
                        }


                        MouseArea {

                            id: mouse

                            anchors.fill: parent

                            hoverEnabled: true

                            onClicked: {

                                if (modelData.hasChildren) {

                                    systemTrayModule.openSubMenu(
                                        modelData,
                                        mainmenu
                                    )

                                } else {

                                    if (
                                        typeof modelData.activate ===
                                        "function"
                                    ) {
                                        modelData.activate()

                                    } else if (
                                        typeof modelData.triggered ===
                                        "function"
                                    ) {
                                        modelData.triggered()
                                    }

                                    mainPopup.visible = false
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    }

    // === Komponen Submenu (Popup di samping) ===
    Component {
        id: subMenuComponent
        PopupWindow {
            id: subPopup
            property var subItem
            property int itemHeight: 30
            property int menuPadding: 12
            property int validCount: 0
            property var mainmenu
            property bool autoClose: true
            property var axis 
            property var posY


            visible: false
            implicitWidth: 250
            
            anchor.window: toplevel
            anchor.rect.x: axis / 2 - 145
            anchor.rect.y: posY

            QsMenuOpener {
                id: subOpener
                menu: subPopup.subItem ? (subPopup.subItem.menu || subPopup.subItem) : null

                onChildrenChanged: {
                    const items = Object.values(subOpener.children)
                    const count = items.filter(child => {
                        const text = child.text ? child.text.trim() : ""
                        const label = child.label ? child.label.trim() : ""
                        return text.length > 0 || label.length > 0
                    }).length
                    subPopup.validCount = count
                }
            }


            implicitHeight: validCount > 0 ? validCount * (subPopup.itemHeight + 4) + subPopup.menuPadding : 400

            Rectangle {
                radius: 6
                color: "#2b2b2b"
                anchors.fill: parent
                width: parent.width
                border.color: "#555"
                border.width: 1

                MouseArea { 
                    anchors.fill: parent 
                    z: 99 
                    acceptedButtons: Qt.RightButton 
                    onClicked: (mouse) => {
                        if (mouse.button === Qt.RightButton) subPopup.visible = false
                    } 
                }

                Column {
                    anchors.fill: parent
                    anchors.margins: 8
                    spacing: 4

                    Repeater {
                        model: subOpener.children
                        delegate: Rectangle {
                            width: parent.width
                            height: 32
                            color: hover.containsMouse ? "#3c3c3c" : "transparent"

                            Text {
                                text: modelData.label || modelData.text || "untitled"
                                color: modelData.enabled !== false ? "white" : "#777"
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.leftMargin: 8
                            }

                            MouseArea {
                                id: hover
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: {
                                    if (typeof modelData.activate === "function") {
                                        modelData.activate()
                                        subPopup.visible = false
                                    } else if (typeof modelData.triggered === "function") {
                                        modelData.triggered()
                                        subPopup.visible = false
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
