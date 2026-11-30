import Quickshell
import Quickshell.Io
import QtQuick

import "module"
import "module/dock"
import "services"

Scope {
    id: root

    DockConfig {
        id: dockConfigService
    }

    DockManager {
        id: dockManagerWindow
        dockConfig: dockConfigService
    }

    // ======================
    // GLOBAL DATA
    // ======================

    property string timeStr: ""
    property string batteryStr: ""

    property string barState: "autoHide"


    // ==================================================
    // ROOT PANEL
    // ==================================================

    Variants {
        model: Quickshell.screens

        RootPanel {
            modelData: modelData

            timeStr: root.timeStr
            batteryStr: root.batteryStr
            barState: root.barState

             dockManager: dockManagerWindow
        }
    }

    Variants {
        model: Quickshell.screens

        DigitalClockWindow {
            modelData: modelData
        }
    }

    // ================================================== 
    // APPLICATION DOCK 
    // ================================================== 

Variants {
    model: Quickshell.screens

    DockWindow {
        modelData: modelData
        dockConfig: dockConfigService
    }
}


    // ==================================================
    // UPDATE TIME
    // ==================================================

    Process {
        id: dateProc

        command: [
            "date",
            "+%a, %d %b %Y %H:%M:%S"
        ]

        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                root.timeStr = text.trim()
            }
        }
    }


    // ==================================================
    // UPDATE BATTERY
    // ==================================================

    Process {
        id: batteryProc

        command: [
            "bash",
            "-c",
            "cat /sys/class/power_supply/BAT0/capacity"
        ]

        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                root.batteryStr = text.trim() + "%"
            }
        }
    }


    // ==================================================
    // BAR STATE
    // ==================================================

    // ==========================================
// AUTO HIDE - NIRI WORKSPACE MONITOR
// ==========================================

Process {
    id: autoHideProc

    command: [
        "/bin/bash",
        Quickshell.shellDir + "/autohide.sh"
    ]

    running: true

    stdout: SplitParser {
        onRead: data => {
            var val = data.trim()

            if (val === "state1") {
                root.barState = "autoHide"
                console.info("[AutoHide] Workspace kosong - auto-hide")
            }
            else if (val === "state2") {
                root.barState = "alwaysOn"
                console.info("[AutoHide] Ada window - panel selalu tampil")
            }
        }
    }
}

    // ==================================================
    // TIME + BATTERY TIMER
    // ==================================================

    Timer {
        interval: 1000

        running: true
        repeat: true

        onTriggered: {

            dateProc.running = true

            batteryProc.running = true
        }
    }
}