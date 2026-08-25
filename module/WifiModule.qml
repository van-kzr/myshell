import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Rectangle {
    id: wifiModule

    width: wifiRow.implicitWidth + 10
    height: parent ? parent.height : 30

    color: "transparent"

    // ============================================================
    // PROPERTIES
    // ============================================================

    property string ssid: "No Wi-Fi"
    property int signal: 0
    property bool connected: false
    property string wifiIcon: "󰤭"
    property real topPanelHeight

    property var networks: []

    // Popup daftar Wi-Fi
    property var currentPopup: null

    // Window induk / PanelWindow bar
    property var parentWindow: null

    // Password window
    property var passwordPopup: null
    property string selectedSsid: ""

    // ============================================================
    // WIFI ICON
    // ============================================================

    function updateWifiIcon() {

        if (!connected) {
            wifiIcon = "󰤭"
            return
        }

        if (signal >= 80)
            wifiIcon = "󰤨"
        else if (signal >= 60)
            wifiIcon = "󰤥"
        else if (signal >= 40)
            wifiIcon = "󰤢"
        else if (signal >= 20)
            wifiIcon = "󰤟"
        else
            wifiIcon = "󰤯"
    }

    // ============================================================
    // CURRENT WIFI
    // ============================================================

    Process {
        id: currentWifiProc

        command: [
            "nmcli",
            "-t",
            "-f",
            "GENERAL.CONNECTION",
            "device",
            "show",
            "wlp2s0"
        ]

        running: false

        stdout: StdioCollector {

            onStreamFinished: {

                var value = text.trim()

                value = value.replace(
                    "GENERAL.CONNECTION:",
                    ""
                )

                if (
                    value === "" ||
                    value === "--"
                ) {

                    wifiModule.connected = false
                    wifiModule.ssid = "No Wi-Fi"
                    wifiModule.signal = 0

                } else {

                    wifiModule.connected = true
                    wifiModule.ssid = value
                }

                wifiModule.updateWifiIcon()
            }
        }
    }

    // ============================================================
    // CURRENT SIGNAL
    // ============================================================

    Process {
        id: currentSignalProc

        command: [
            "bash",
            "-c",
            "nmcli -t -f ACTIVE,SIGNAL dev wifi | " +
            "awk -F: '$1 == \"yes\" {print $2; exit}'"
        ]

        running: false

        stdout: StdioCollector {

            onStreamFinished: {

                var value = text.trim()

                if (value !== "")
                    wifiModule.signal = parseInt(value)
                else
                    wifiModule.signal = 0

                wifiModule.updateWifiIcon()
            }
        }
    }

    // ============================================================
    // SCAN WIFI
    // ============================================================

    Process {
        id: scanProc

        command: [
            "nmcli",
            "-t",
            "-f",
            "IN-USE,SSID,SIGNAL,SECURITY",
            "device",
            "wifi",
            "list"
        ]

        running: false

        stdout: StdioCollector {

            onStreamFinished: {

                var result = []

                var lines =
                    text.trim().split("\n")

                for (var i = 0;
                     i < lines.length;
                     i++) {

                    var line =
                        lines[i].trim()

                    if (line === "")
                        continue

                    var parts =
                        line.split(":")

                    if (parts.length < 4)
                        continue

                    var active =
                        parts[0] === "*"

                    var networkSsid =
                        parts[1]

                    var networkSignal =
                        parseInt(parts[2])

                    var security =
                        parts[3]

                    if (networkSsid === "")
                        networkSsid =
                            "<Hidden Network>"

                    result.push({
                        ssid: networkSsid,
                        signal: networkSignal,
                        security: security,
                        active: active
                    })
                }

                wifiModule.networks =
                    result
            }
        }
    }

    // ============================================================
    // CONNECT OPEN WIFI
    // ============================================================

    Process {
        id: connectOpenProc

        property string targetSsid: ""

        command: [
            "nmcli",
            "device",
            "wifi",
            "connect",
            targetSsid
        ]

        running: false

        stdout: StdioCollector {

            onStreamFinished: {

                currentWifiProc.running = true
                currentSignalProc.running = true

                wifiModule.closeWifiPopup()
            }
        }

        stderr: StdioCollector {

            onStreamFinished: {

                console.log(
                    "WiFi connect error:",
                    text.trim()
                )
            }
        }
    }

    // ============================================================
    // CONNECT SECURE WIFI
    // ============================================================

    Process {
        id: connectSecureProc

        property string targetSsid: ""
        property string targetPassword: ""

        command: [
            "nmcli",
            "device",
            "wifi",
            "connect",
            targetSsid,
            "password",
            targetPassword
        ]

        running: false

        stdout: StdioCollector {

            onStreamFinished: {

                console.log(
                    "WiFi connected:",
                    targetSsid
                )

                currentWifiProc.running = true
                currentSignalProc.running = true

                wifiModule.closePasswordPopup()
                wifiModule.closeWifiPopup()
            }
        }

        stderr: StdioCollector {

            onStreamFinished: {

                var errorText =
                    text.trim()

                console.log(
                    "WiFi password error:",
                    errorText
                )

                if (wifiModule.passwordPopup) {

                    wifiModule.passwordPopup.passwordError =
                        errorText
                }
            }
        }
    }

    // ============================================================
    // DISCONNECT
    // ============================================================

    Process {
        id: disconnectProc

        command: [
            "nmcli",
            "device",
            "disconnect",
            "wlp2s0"
        ]

        running: false

        stdout: StdioCollector {

            onStreamFinished: {

                wifiModule.connected =
                    false

                wifiModule.ssid =
                    "No Wi-Fi"

                wifiModule.signal =
                    0

                wifiModule.updateWifiIcon()

                currentWifiProc.running =
                    true

                currentSignalProc.running =
                    true

                wifiModule.scanWifi()
            }
        }

        stderr: StdioCollector {

            onStreamFinished: {

                console.log(
                    "WiFi disconnect error:",
                    text.trim()
                )
            }
        }
    }

    // ============================================================
    // SCAN
    // ============================================================

    function scanWifi() {

        if (!scanProc.running)
            scanProc.running = true
    }

    // ============================================================
    // CLOSE WIFI POPUP
    // ============================================================

    function closeWifiPopup() {

        if (currentPopup) {

            currentPopup.destroy()

            currentPopup = null
        }
    }

    // ============================================================
    // SHOW WIFI POPUP
    // ============================================================

    function showPopup(rect) {

        closeWifiPopup()

        currentPopup =
            wifiPopupComponent.createObject(
                null,
                {
                    popupX: rect.x,
                    popupY: rect.y
                }
            )

        if (currentPopup) {

            currentPopup.visible =
                true

            scanWifi()
        }
    }

    // ============================================================
    // CLOSE PASSWORD POPUP
    // ============================================================

    function closePasswordPopup() {

        if (passwordPopup) {

            passwordPopup.visible =
                false

            passwordPopup.destroy()

            passwordPopup = null
        }
    }

    // ============================================================
    // SHOW PASSWORD POPUP
    // ============================================================

    function showPasswordPopup(ssid) {

        console.log(
            "OPEN PASSWORD:",
            ssid
        )

        wifiModule.selectedSsid =
            ssid

        // Tutup popup daftar Wi-Fi terlebih dahulu
        closeWifiPopup()

        // Tutup password popup lama jika ada
        closePasswordPopup()

        // Buat password window
        passwordPopup =
            passwordPopupComponent.createObject(null)

        if (!passwordPopup) {

            console.log(
                "ERROR: cannot create password window"
            )

            return
        }

        passwordPopup.selectedSsid =
            ssid

        passwordPopup.visible =
            true

        // Tunggu window selesai dibuat
        Qt.callLater(function() {

            if (passwordPopup) {

                passwordPopup.focusPassword()

            }
        })
    }

    // ============================================================
    // BAR
    // ============================================================

    Row {
        id: wifiRow

        anchors.verticalCenter:
            parent.verticalCenter

        spacing: 5

        Text {

            text:
                wifiModule.wifiIcon

            color:
                wifiModule.connected
                ? "#00bfff"
                : "#ff5555"

            font.pixelSize: 15

            anchors.verticalCenter:
                parent.verticalCenter
        }

        Text {

            text:
                wifiModule.connected
                ? wifiModule.ssid +
                  " (" +
                  wifiModule.signal +
                  "%)"
                : "No Wi-Fi"

            color:
                wifiModule.connected
                ? "#e9e9e9"
                : "#777777"

            font.pixelSize: 13

            anchors.verticalCenter:
                parent.verticalCenter
        }
    }

    // ============================================================
    // WIFI CLICK
    // ============================================================

    MouseArea {

        id: wifiMouseArea

        anchors.fill:
            parent

        z: 100

        cursorShape:
            Qt.PointingHandCursor

        onClicked: {

            if (wifiModule.currentPopup) {

                wifiModule.closeWifiPopup()

            } else {

                var rect =
                    QsWindow.itemRect(
                        wifiModule
                    )

                wifiModule.showPopup(
                    rect
                )
            }
        }
    }

    // ============================================================
    // WIFI POPUP
    // ============================================================

    Component {

        id: wifiPopupComponent

        PopupWindow {

            id: popup

            property real popupX: 0
            property real popupY: 0

            visible: false

            color: "transparent"

            implicitWidth: 320
            implicitHeight: 430

            anchor.window:
                wifiModule.parentWindow

            anchor.rect.x:
                popup.popupX -
                (popup.implicitWidth / 2) +
                (wifiModule.width / 2)

            anchor.rect.y:
                wifiModule.topPanelHeight

            // ====================================================
            // BACKGROUND
            // ====================================================

            Rectangle {

                anchors.fill:
                    parent

                radius: 8

                color: "#242424"

                border.width: 1
                border.color: "#444444"

                // =================================================
                // MAIN
                // =================================================

                Column {

                    anchors.fill:
                        parent

                    anchors.margins: 10

                    spacing: 8

                    // =============================================
                    // HEADER
                    // =============================================

                    Row {

                        width:
                            parent.width

                        height: 32

                        Text {

                            text:
                                "Wi-Fi"

                            color:
                                "#ffffff"

                            font.pixelSize:
                                15

                            font.bold:
                                true

                            anchors.verticalCenter:
                                parent.verticalCenter
                        }

                        Item {

                            width:
                                parent.width -
                                refreshButton.width -
                                8

                            height: 1
                        }

                        Button {

                            id: refreshButton

                            width: 32
                            height: 28

                            text: "󰑐"

                            font.pixelSize: 15

                            onClicked: {

                                wifiModule.scanWifi()
                            }
                        }
                    }

                    // =============================================
                    // CURRENT CONNECTION
                    // =============================================

                    Rectangle {

                        width:
                            parent.width

                        height: 55

                        radius: 6

                        color: "#303030"

                        visible:
                            wifiModule.connected

                        Row {

                            anchors.fill:
                                parent

                            anchors.leftMargin:
                                10

                            anchors.rightMargin:
                                8

                            spacing: 8

                            Column {

                                width:
                                    parent.width -
                                    disconnectButton.width -
                                    20

                                anchors.verticalCenter:
                                    parent.verticalCenter

                                spacing: 2

                                Text {

                                    width:
                                        parent.width

                                    text:
                                        wifiModule.ssid

                                    color:
                                        "#ffffff"

                                    font.pixelSize:
                                        12

                                    font.bold:
                                        true

                                    elide:
                                        Text.ElideRight
                                }

                                Text {

                                    text:
                                        "Signal " +
                                        wifiModule.signal +
                                        "%"

                                    color:
                                        "#888888"

                                    font.pixelSize:
                                        10
                                }
                            }

                            Button {

                                id: disconnectButton

                                width: 90
                                height: 30

                                text:
                                    "Disconnect"

                                anchors.verticalCenter:
                                    parent.verticalCenter

                                onClicked: {

                                    disconnectProc.running =
                                        true
                                }
                            }
                        }
                    }

                    // =============================================
                    // TITLE
                    // =============================================

                    Text {

                        width:
                            parent.width

                        height: 20

                        text:
                            "Available Networks"

                        color:
                            "#888888"

                        font.pixelSize:
                            11
                    }

                    // =============================================
                    // WIFI LIST
                    // =============================================

                    ScrollView {

                        width:
                            parent.width

                        height:
                            wifiModule.connected
                            ? 280
                            : 340

                        clip:
                            true

                        Column {

                            width:
                                parent.width

                            spacing: 3

                            Repeater {

                                model:
                                    wifiModule.networks

                                delegate:
                                    Rectangle {

                                    width:
                                        parent.width

                                    height:
                                        48

                                    radius:
                                        5

                                    color:
                                        modelData.active
                                        ? "#383838"
                                        : networkMouse.containsMouse
                                          ? "#303030"
                                          : "transparent"

                                    Row {

                                        anchors.fill:
                                            parent

                                        anchors.leftMargin:
                                            10

                                        anchors.rightMargin:
                                            10

                                        spacing: 8

                                        Text {

                                            width: 25

                                            text: {

                                                var s =
                                                    modelData.signal

                                                if (s >= 80)
                                                    return "󰤨"

                                                if (s >= 60)
                                                    return "󰤥"

                                                if (s >= 40)
                                                    return "󰤢"

                                                if (s >= 20)
                                                    return "󰤟"

                                                return "󰤯"
                                            }

                                            color:
                                                modelData.active
                                                ? "#00bfff"
                                                : "#dddddd"

                                            font.pixelSize:
                                                17

                                            anchors.verticalCenter:
                                                parent.verticalCenter
                                        }

                                        Column {

                                            width:
                                                205

                                            anchors.verticalCenter:
                                                parent.verticalCenter

                                            spacing: 2

                                            Text {

                                                width:
                                                    parent.width

                                                text:
                                                    modelData.active
                                                    ? "● " +
                                                      modelData.ssid
                                                    : modelData.ssid

                                                color:
                                                    "#ffffff"

                                                font.pixelSize:
                                                    12

                                                elide:
                                                    Text.ElideRight
                                            }

                                            Text {

                                                text:
                                                    modelData.signal +
                                                    "%   " +
                                                    (
                                                        modelData.security !== "--"
                                                        ? "󰌾"
                                                        : "Open"
                                                    )

                                                color:
                                                    "#777777"

                                                font.pixelSize:
                                                    10
                                            }
                                        }

                                        Text {

                                            text:
                                                modelData.active
                                                ? "✓"
                                                : ""

                                            color:
                                                "#00bfff"

                                            font.pixelSize:
                                                16

                                            anchors.verticalCenter:
                                                parent.verticalCenter
                                        }
                                    }

                                    MouseArea {

                                        id: networkMouse

                                        anchors.fill:
                                            parent

                                        hoverEnabled:
                                            true

                                        cursorShape:
                                            Qt.PointingHandCursor

                                        onClicked: {

                                            if (modelData.active)
                                                return

                                            var secure =
                                                modelData.security !== "--" &&
                                                modelData.security !== ""

                                            if (secure) {

                                                wifiModule.showPasswordPopup(
                                                    modelData.ssid
                                                )

                                            } else {

                                                connectOpenProc.targetSsid =
                                                    modelData.ssid

                                                connectOpenProc.running =
                                                    true
                                            }
                                        }
                                    }
                                }
                            }

                            Text {

                                width:
                                    parent.width

                                text:
                                    scanProc.running
                                    ? "Scanning..."
                                    : "No Wi-Fi found"

                                color:
                                    "#777777"

                                horizontalAlignment:
                                    Text.AlignHCenter

                                visible:
                                    !scanProc.running &&
                                    wifiModule.networks.length === 0
                            }
                        }
                    }
                }
            }
        }
    }

    // ============================================================
    // PASSWORD WINDOW
    // ============================================================

    Component {

        id: passwordPopupComponent

        PanelWindow {

            id: passwordWindow

            property string selectedSsid: ""
            property string passwordError: ""

            // ----------------------------------------------------
            // BASIC WINDOW
            // ----------------------------------------------------

            visible: false

            screen:
                wifiModule.parentWindow
                ? wifiModule.parentWindow.screen
                : null

            implicitWidth: 320
            implicitHeight: 190

            color: "transparent"

            // ----------------------------------------------------
            // KEYBOARD FOCUS
            // ----------------------------------------------------

            focusable: true

            WlrLayershell.keyboardFocus:
                WlrKeyboardFocus.OnDemand

            // ----------------------------------------------------
            // POSITION
            // ----------------------------------------------------

            anchors {
                top: true
                right: true
            }

            margins {
                top: 45
                right: 20
            }

            // ----------------------------------------------------
            // FUNCTION: FOCUS PASSWORD
            // ----------------------------------------------------

            function focusPassword() {

                passwordField.forceActiveFocus()

                console.log(
                    "PASSWORD FOCUS:",
                    passwordField.activeFocus
                )
            }

            // ----------------------------------------------------
            // BACKGROUND
            // ----------------------------------------------------

            Rectangle {

                anchors.fill:
                    parent

                radius: 8

                color:
                    "#242424"

                border.width:
                    1

                border.color:
                    "#444444"

                // ------------------------------------------------
                // CONTENT
                // ------------------------------------------------

                Column {

                    anchors.fill:
                        parent

                    anchors.margins:
                        14

                    spacing:
                        10

                    // =============================================
                    // TITLE
                    // =============================================

                    Text {

                        width:
                            parent.width

                        text:
                            "Connect to\n" +
                            passwordWindow.selectedSsid

                        color:
                            "#ffffff"

                        font.pixelSize:
                            13

                        elide:
                            Text.ElideRight
                    }

                    // =============================================
                    // PASSWORD
                    // =============================================

                    TextField {

                        id: passwordField

                        width:
                            parent.width

                        height:
                            36

                        placeholderText:
                            "Password"

                        echoMode:
                            TextInput.Password

                        selectByMouse:
                            true

                        focus:
                            true

                        onActiveFocusChanged: {

                            console.log(
                                "PASSWORD FOCUS:",
                                activeFocus
                            )
                        }

                        Keys.onReturnPressed: {

                            connectButton.clicked()
                        }

                        Keys.onEnterPressed: {

                            connectButton.clicked()
                        }
                    }

                    // =============================================
                    // ERROR
                    // =============================================

                    Text {

                        width:
                            parent.width

                        height:
                            20

                        text:
                            passwordWindow.passwordError

                        color:
                            "#ff6666"

                        font.pixelSize:
                            10

                        elide:
                            Text.ElideRight
                    }

                    // =============================================
                    // BUTTONS
                    // =============================================

                    Row {

                        width:
                            parent.width

                        spacing:
                            8

                        Button {

                            text:
                                "Cancel"

                            width:
                                90

                            height:
                                30

                            onClicked: {

                                wifiModule.closePasswordPopup()
                            }
                        }

                        Button {

                            id: connectButton

                            text:
                                "Connect"

                            width:
                                parent.width -
                                98

                            height:
                                30

                            onClicked: {

                                if (
                                    passwordField.text.length === 0
                                ) {

                                    passwordWindow.passwordError =
                                        "Password tidak boleh kosong"

                                    passwordField.forceActiveFocus()

                                    return
                                }

                                passwordWindow.passwordError =
                                    ""

                                connectSecureProc.targetSsid =
                                    passwordWindow.selectedSsid

                                connectSecureProc.targetPassword =
                                    passwordField.text

                                console.log(
                                    "Connecting:",
                                    passwordWindow.selectedSsid
                                )

                                connectSecureProc.running =
                                    true
                            }
                        }
                    }
                }
            }

            // ----------------------------------------------------
            // WINDOW VISIBLE
            // ----------------------------------------------------

            onVisibleChanged: {

                if (visible) {

                    Qt.callLater(function() {

                        passwordField.forceActiveFocus()

                        console.log(
                            "PASSWORD WINDOW FOCUS:",
                            passwordField.activeFocus
                        )
                    })
                }
            }
        }
    }

    // ============================================================
    // INITIAL UPDATE
    // ============================================================

    Component.onCompleted: {

        currentWifiProc.running =
            true

        currentSignalProc.running =
            true
    }

    // ============================================================
    // PERIODIC UPDATE
    // ============================================================

    Timer {

        interval:
            5000

        running:
            true

        repeat:
            true

        onTriggered: {

            currentWifiProc.running =
                true

            currentSignalProc.running =
                true

            if (
                wifiModule.currentPopup &&
                wifiModule.currentPopup.visible
            ) {

                wifiModule.scanWifi()
            }
        }
    }
}