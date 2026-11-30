
import QtQuick
import QtQuick.Controls

Column {
    id: root

    required property var dockConfig

    width: parent ? parent.width : 400
    spacing: 14

    function settingValue(key, fallback) {
        if (!dockConfig || !dockConfig.appearance)
            return fallback

        var value = dockConfig.appearance[key]

        if (value === undefined || value === null)
            return fallback

        return Number(value)
    }

    function updateSetting(key, value) {
    if (!dockConfig)
        return

    var validKeys = [
        "panelHeight",
        "iconSize",
        "itemWidth",
        "spacing",
        "horizontalPadding",
        "radius",
        "iconHoverScale",
        "hoverAnimationDuration"
    ]

    if (!key || validKeys.indexOf(key) === -1) {
        console.warn(
            "[DockAppearance] Invalid setting key:",
            key
        )
        return
    }

    var numericValue = Number(value)

    if (!isFinite(numericValue)) {
        console.warn(
            "[DockAppearance] Invalid setting value:",
            value
        )
        return
    }

    var updated = Object.assign(
        {},
        dockConfig.appearance
    )

    updated[key] = numericValue

    dockConfig.setAppearance(updated)

    console.info(
        "[DockAppearance] Updated:",
        key,
        "=",
        numericValue
    )
}

    component SettingSlider: Column {
        id: sliderControl

        required property string label
        required property string settingKey
        required property real minimum
        required property real maximum
        required property real step
        required property real currentValue

        width: root.width
        spacing: 6

        Row {
            width: sliderControl.width

            Text {
                width: parent.width - 65
                text: sliderControl.label
                color: "#dddddd"
                font.pixelSize: 13
            }

            Text {
                width: 55

                text: sliderControl.currentValue.toFixed(
                    sliderControl.step < 1 ? 2 : 0
                )

                color: "#aaaaaa"
                font.pixelSize: 12
                horizontalAlignment: Text.AlignRight
            }
        }

        Slider {
            width: sliderControl.width

            from: sliderControl.minimum
            to: sliderControl.maximum
            stepSize: sliderControl.step
            value: sliderControl.currentValue

            onMoved: {
                root.updateSetting(
                    sliderControl.settingKey,
                    value
                )
            }
        }
    }

    Text {
        text: "Ukuran Dock"
        color: "#ffffff"
        font.pixelSize: 15
        font.bold: true
    }

    SettingSlider {
        label: "Panel Height"
        settingKey: "panelHeight"
        minimum: 25
        maximum: 80
        step: 1
        currentValue: root.settingValue("panelHeight", 35)
    }

    SettingSlider {
        label: "Icon Size"
        settingKey: "iconSize"
        minimum: 16
        maximum: 64
        step: 1
        currentValue: root.settingValue("iconSize", 24)
    }

    SettingSlider {
        label: "Item Width"
        settingKey: "itemWidth"
        minimum: 25
        maximum: 90
        step: 1
        currentValue: root.settingValue("itemWidth", 35)
    }

    SettingSlider {
        label: "Spacing"
        settingKey: "spacing"
        minimum: 0
        maximum: 20
        step: 1
        currentValue: root.settingValue("spacing", 3)
    }

    SettingSlider {
        label: "Horizontal Padding"
        settingKey: "horizontalPadding"
        minimum: 0
        maximum: 30
        step: 1
        currentValue: root.settingValue("horizontalPadding", 8)
    }

    SettingSlider {
        label: "Corner Radius"
        settingKey: "radius"
        minimum: 0
        maximum: 30
        step: 1
        currentValue: root.settingValue("radius", 8)
    }

    Text {
        text: "Animasi"
        color: "#ffffff"
        font.pixelSize: 15
        font.bold: true
    }

    SettingSlider {
        label: "Icon Hover Scale"
        settingKey: "iconHoverScale"
        minimum: 1
        maximum: 2
        step: 0.05
        currentValue: root.settingValue("iconHoverScale", 1.35)
    }

    SettingSlider {
        label: "Hover Animation (ms)"
        settingKey: "hoverAnimationDuration"
        minimum: 50
        maximum: 500
        step: 10
        currentValue: root.settingValue(
            "hoverAnimationDuration",
            180
        )
    }
}
