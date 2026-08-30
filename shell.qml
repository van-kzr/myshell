import Quickshell
import Quickshell.Io
import QtQuick

import "module"

Scope {
    id: root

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
        }
    }

    Variants {
        model: Quickshell.screens

        DigitalClockWindow {
            modelData: modelData
        }
    }


    // ==================================================
    // BATTERY OVERLAY
    // ==================================================

    // Variants {
    //    model: Quickshell.screens

    //    BatteryOverlay {
    //        modelData: modelData

    //        batteryStr: root.batteryStr
    //    }
    //}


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

    Process {
        id: stateProc

        running: true

        command: [
            "cat",
            "/home/vankzr/.cache/quickshell_bar_state"
        ]

        stdout: StdioCollector {

            onStreamFinished: {

                var val = text.trim()


                // ----------------------
                // AUTO HIDE
                // ----------------------

                if (val === "state1") {

                    root.barState = "autoHide"

                }


                // ----------------------
                // ALWAYS ON
                // ----------------------

                else if (val === "state2") {

                    root.barState = "alwaysOn"

                }
            }
        }
    }


    // ==================================================
    // STATE TIMER
    // ==================================================

    Timer {
        interval: 500

        running: true
        repeat: true

        onTriggered: {
            stateProc.running = true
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