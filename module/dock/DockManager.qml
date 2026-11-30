
import QtQuick
import QtQuick.Window
import Quickshell

Window {
    id: root

    required property var dockConfig

    width: 700
    height: 700

    minimumWidth: 550
    minimumHeight: 600

    visible: false
    title: "Dock Manager"
    color: "#202020"

    property string searchText: ""
    property string currentPage: "applications"

    readonly property var filteredApplications: {
        var apps = DesktopEntries.applications.values
        var query = root.searchText.trim().toLowerCase()
        var result = []

        for (var i = 0; i < apps.length; i++) {
            var app = apps[i]
            var appName = (app.name || "").toLowerCase()
            var appId = (app.id || "").toLowerCase()

            if (
                query.length === 0 ||
                appName.indexOf(query) !== -1 ||
                appId.indexOf(query) !== -1
            ) {
                result.push(app)
            }
        }

        return result
    }

    function toggleApplication(appId) {
        if (!root.dockConfig)
            return

        var ids = root.dockConfig.applicationIds.slice()
        var index = ids.indexOf(appId)

        if (index !== -1)
            ids.splice(index, 1)
        else
            ids.push(appId)

        root.dockConfig.setApplications(ids)
    }

    function moveApplication(fromIndex, toIndex) {
        if (!root.dockConfig)
            return

        var ids = root.dockConfig.applicationIds.slice()

        if (
            fromIndex < 0 ||
            toIndex < 0 ||
            fromIndex >= ids.length ||
            toIndex >= ids.length ||
            fromIndex === toIndex
        )
            return

        var movedId = ids.splice(fromIndex, 1)[0]
        ids.splice(toIndex, 0, movedId)

        root.dockConfig.setApplications(ids)

        console.info(
            "[DockManager] Application reordered:",
            ids
        )
    }

    Rectangle {
        anchors.fill: parent
        color: "#202020"
        radius: 12

        Column {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 14

            // Header
            Text {
                text: "Dock Manager"
                color: "#ffffff"
                font.pixelSize: 22
                font.bold: true
            }

            Text {
                text: "Kelola aplikasi dan tampilan Dock."
                color: "#aaaaaa"
                font.pixelSize: 13
            }

            // Navigation
            Row {
                width: parent.width
                height: 38
                spacing: 8

                Repeater {
                    model: [
                        { label: "Aplikasi", page: "applications" },
                        { label: "Tampilan", page: "appearance" }
                    ]

                    delegate: Rectangle {
                        required property var modelData

                        width: (parent.width - 8) / 2
                        height: 38
                        radius: 6

                        color: root.currentPage === modelData.page
                            ? "#454545"
                            : "#2c2c2c"

                        Text {
                            anchors.centerIn: parent
                            text: modelData.label
                            color: "#ffffff"
                            font.pixelSize: 13
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: root.currentPage = modelData.page
                        }
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 1
                color: "#383838"
            }

            // Shared page area: Aplikasi dan Tampilan memakai ruang yang sama.
            Item {
                id: pageContainer

                width: parent.width
                height: parent.height - y

                // Applications page
                Flickable {
                    id: applicationsPage
                    anchors.fill: parent

                    visible: root.currentPage === "applications"
                    clip: true

                    contentWidth: width
                    contentHeight: applicationContent.height
                    boundsBehavior: Flickable.StopAtBounds

                    Column {
                        id: applicationContent

                        width: parent.width
                        spacing: 12

                        // Application order title
                        Text {
                            text: "Urutan Aplikasi Dock"
                            color: "#ffffff"
                            font.pixelSize: 15
                            font.bold: true
                        }

                        Text {
                            text: "Geser aplikasi untuk mengubah urutannya."
                            color: "#999999"
                            font.pixelSize: 11
                        }

                        // Dock application order
                        Flickable {
                            width: parent.width
                            height: 76

                            clip: true
                            contentWidth: dockOrderRow.width
                            contentHeight: height

                            boundsBehavior: Flickable.StopAtBounds

                            Row {
                                id: dockOrderRow

                                height: parent.height
                                width: dockOrderRepeater.count * 94
                                spacing: 8

                                Repeater {
                                    id: dockOrderRepeater

                                    model: root.dockConfig
                                        ? root.dockConfig.applicationIds
                                        : []

                                    delegate: Rectangle {
                                        id: dockItem

                                        required property var modelData
                                        required property int index

                                        property int dockIndex: index

                                        width: 86
                                        height: 68

                                        radius: 7
                                        color: "#353535"
                                        border.color: "#555555"

                                        Drag.active: dragArea.drag.active
                                        Drag.source: dockItem
                                        Drag.hotSpot.x: width / 2
                                        Drag.hotSpot.y: height / 2

                                        Column {
                                            anchors.centerIn: parent
                                            width: parent.width - 8
                                            spacing: 5

                                            Text {
                                                width: parent.width
                                                text: "⠿"
                                                color: "#aaaaaa"
                                                font.pixelSize: 18
                                                horizontalAlignment: Text.AlignHCenter
                                            }

                                            Text {
                                                width: parent.width
                                                text: dockItem.modelData
                                                color: "#ffffff"
                                                font.pixelSize: 9
                                                horizontalAlignment: Text.AlignHCenter
                                                elide: Text.ElideMiddle
                                            }
                                        }

                                        MouseArea {
                                            id: dragArea

                                            anchors.fill: parent
                                            drag.target: dockItem
                                            drag.axis: Drag.XAxis

                                            cursorShape: pressed
                                                ? Qt.ClosedHandCursor
                                                : Qt.OpenHandCursor

                                            onReleased: dockItem.Drag.drop()
                                        }

                                        DropArea {
                                            anchors.fill: parent

                                            onDropped: function(drop) {
                                                if (drop.source && drop.source !== dockItem) {
                                                    root.moveApplication(
                                                        drop.source.dockIndex,
                                                        dockItem.dockIndex
                                                    )
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        // Application list title
                        Text {
                            text: "Daftar Aplikasi"
                            color: "#ffffff"
                            font.pixelSize: 15
                            font.bold: true
                        }

                        // Search input
                        Rectangle {
                            width: parent.width
                            height: 40

                            radius: 7
                            color: "#2c2c2c"
                            border.color: "#444444"

                            Text {
                                anchors.left: parent.left
                                anchors.leftMargin: 12
                                anchors.verticalCenter: parent.verticalCenter

                                text: "Cari aplikasi..."
                                color: "#777777"

                                visible: searchInput.text.length === 0
                                font.pixelSize: 13
                            }

                            TextInput {
                                id: searchInput

                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12

                                verticalAlignment: TextInput.AlignVCenter
                                color: "#ffffff"
                                font.pixelSize: 13
                                clip: true

                                onTextChanged: root.searchText = text
                            }
                        }

                        Text {
                            text: root.filteredApplications.length
                                + " aplikasi tersedia"

                            color: "#999999"
                            font.pixelSize: 12
                        }

                        // Available applications
                        Item {
                            width: parent.width
                            height: 500

                            Flickable {
                                anchors.fill: parent
                                clip: true

                                contentWidth: width
                                contentHeight: applicationList.height

                                boundsBehavior: Flickable.StopAtBounds

                                Column {
                                    id: applicationList

                                    width: parent.width
                                    spacing: 7

                                    Repeater {
                                        model: root.filteredApplications

                                        delegate: Rectangle {
                                            required property var modelData

                                            width: applicationList.width
                                            height: 58

                                            radius: 7
                                            color: "#292929"

                                            property bool isAdded:
                                                root.dockConfig
                                                && root.dockConfig.applicationIds
                                                    .indexOf(modelData.id) !== -1

                                            Row {
                                                anchors.fill: parent
                                                anchors.leftMargin: 12
                                                anchors.rightMargin: 10
                                                spacing: 10

                                                Column {
                                                    anchors.verticalCenter: parent.verticalCenter

                                                    width: parent.width - 100
                                                    spacing: 4

                                                    Text {
                                                        width: parent.width
                                                        text: modelData.name
                                                        color: "#ffffff"
                                                        font.pixelSize: 13
                                                        elide: Text.ElideRight
                                                    }

                                                    Text {
                                                        width: parent.width
                                                        text: modelData.id
                                                        color: "#888888"
                                                        font.pixelSize: 10
                                                        elide: Text.ElideRight
                                                    }
                                                }

                                                Item {
                                                    width: 1
                                                    height: 1
                                                }

                                                Rectangle {
                                                    anchors.verticalCenter: parent.verticalCenter

                                                    width: 76
                                                    height: 30
                                                    radius: 6

                                                    color: parent.parent.parent.isAdded
                                                        ? "#493333"
                                                        : "#304b3a"

                                                    Text {
                                                        anchors.centerIn: parent

                                                        text: parent.parent.parent.isAdded
                                                            ? "Hapus"
                                                            : "Tambah"

                                                        color: "#ffffff"
                                                        font.pixelSize: 11
                                                    }

                                                    MouseArea {
                                                        anchors.fill: parent

                                                        onClicked: root.toggleApplication(
                                                            modelData.id
                                                        )
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            Text {
                                anchors.centerIn: parent

                                visible: root.filteredApplications.length === 0

                                text: "Aplikasi tidak ditemukan."
                                color: "#888888"
                                font.pixelSize: 13
                            }
                        }
                    }
                }

                // Appearance page
                Flickable {
                    anchors.fill: parent

                    visible: root.currentPage === "appearance"
                    clip: true

                    contentWidth: width
                    contentHeight: appearanceContent.height
                    boundsBehavior: Flickable.StopAtBounds

                    Column {
                        id: appearanceContent

                        width: parent.width
                        spacing: 12

                        Text {
                            text: "Pengaturan Tampilan"
                            color: "#ffffff"
                            font.pixelSize: 15
                            font.bold: true
                        }

                        DockAppearance {
                            width: parent.width
                            dockConfig: root.dockConfig
                        }
                    }
                }
            }
        }
    }
}
