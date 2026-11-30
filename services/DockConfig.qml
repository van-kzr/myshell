
import Quickshell
import Quickshell.Io
import QtQuick

Item {
    id: root

    visible: false

    // ==========================================
    // APPLICATION CONFIGURATION
    // ==========================================

    property var applicationIds: []

    // ==========================================
    // APPEARANCE CONFIGURATION
    // ==========================================

    property var appearance: ({
        panelHeight: 35,
        iconSize: 24,
        itemWidth: 35,
        spacing: 3,
        horizontalPadding: 8,
        radius: 8,
        iconHoverScale: 1.35,
        hoverAnimationDuration: 180
    })

    // ==========================================
    // CONFIGURATION FILE
    // ==========================================

    FileView {
        id: configFile

        path: Quickshell.shellDir + "/data/dock.json"

        printErrors: true

        // Automatically save adapter changes
        onAdapterUpdated: {
            writeAdapter()
        }

        JsonAdapter {
            id: jsonAdapter

            property var applicationIds: []

            property var appearance: ({
                panelHeight: 35,
                iconSize: 24,
                itemWidth: 35,
                spacing: 3,
                horizontalPadding: 8,
                radius: 8,
                iconHoverScale: 1.35,
                hoverAnimationDuration: 180
            })
        }

        // ======================================
        // LOAD CONFIGURATION
        // ======================================

        onLoaded: {
            root.applicationIds =
                jsonAdapter.applicationIds

            root.appearance =
                jsonAdapter.appearance

            console.info(
                "[DockConfig] Configuration loaded"
            )
        }

        onLoadFailed: error => {
            console.error(
                "[DockConfig] Failed to load:",
                error
            )
        }

        onSaveFailed: error => {
            console.error(
                "[DockConfig] Failed to save:",
                error
            )
        }
    }

    // ==========================================
    // UPDATE APPLICATION LIST
    // ==========================================

    function setApplications(applications) {
        applicationIds = applications

        jsonAdapter.applicationIds =
            applications
    }

    // ==========================================
    // UPDATE APPEARANCE
    // ==========================================

    function setAppearance(settings) {
        appearance = settings

        jsonAdapter.appearance =
            settings
    }
}
