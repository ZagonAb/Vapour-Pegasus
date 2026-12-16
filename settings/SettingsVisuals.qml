// Vapour Pegasus
// Copyright (C) 2026 Gonzalo Abbate
//
// Inspired by Vapour (Playnite) by davidkgriggs, MIT License.
// https://github.com/davidkgriggs/Vapour
//
// Licensed under Creative Commons
// Attribution-NonCommercial-ShareAlike 4.0 International.
//
// https://creativecommons.org/licenses/by-nc-sa/4.0/
import QtQuick 2.15
import "controls"

Item {
    id: visualsView
    anchors.fill: parent
    focus: true

    property var themeRoot: null
    property int currentIndex: 0
    property bool isEditingControl: false

    readonly property real itemHeight: vpx(45)
    readonly property real itemSpacing: vpx(5)
    readonly property real listTopMargin: vpx(20)
    property real scrollTarget: 0
    property real scrollY: scrollTarget
    Behavior on scrollY { NumberAnimation { duration: 100; easing.type: Easing.OutCubic } }

    function ensureCurrentVisible() {
        var pitch = itemHeight + itemSpacing
        var top = currentIndex * pitch
        var bottom = top + itemHeight
        var viewH = listViewport.height - listTopMargin
        var target = scrollTarget
        if (top < target) target = top
            else if (bottom > target + viewH) target = bottom - viewH
                var maxScroll = Math.max(0, items.length * pitch - itemSpacing - viewH)
                scrollTarget = Math.max(0, Math.min(target, maxScroll))
    }
    onCurrentIndexChanged: ensureCurrentVisible()

    property var items: [
        { type: "themeSelector", label: "Color Scheme",
            desc: "Colors of the whole interface: background, cards, menus and highlights." },
            { type: "checkbox", label: "Show Background Image on Main Screen",
                desc: "Shows the artwork of the selected game behind the interface. When off, a gradient with the scheme color is used." },
                { type: "slider", label: "Blur background", min: 0, max: 100, val: 50,
                    desc: "Blur applied to the lower half of the background so text and cards stay readable." },
                    { type: "slider", label: "Darken background", min: 0, max: 100, val: 50,
                        desc: "How much the background artwork is darkened." },
                        { type: "dropdown", label: "Card Image",
                            options: ["Background", "None", "Screenshot", "Title Screen", "Box Front", "Box Back", "Box Full", "Box Spine", "Cartridge",
                            "Poster", "Banner", "Tile", "Steam", "Logo", "Marquee", "Bezel", "Panel", "Cabinet Left", "Cabinet Right"],
                            desc: "Artwork used as the card image in the list and grid. None shows no image. If the game lacks it, the card uses Background, Screenshot, Title Screen or Box Front. Wide artwork is cropped to fit." },
                            { type: "dropdown", label: "Card Image Fit", options: ["Crop", "Fit", "Stretch"],
                                desc: "Crop fills the card and trims the edges (PreserveAspectCrop). Fit shows the whole image, leaving bands (PreserveAspectFit). Stretch fills the card and distorts the image." },
                                { type: "checkbox", label: "Show Game Logo", def: true,
                                    desc: "Shows the game logo over each card. The title replaces it when Show Game Titles is on or the game has no logo. With both off, the card shows only the image." },
                                    { type: "checkbox", label: "Show Game Titles",
                                        desc: "Shows the game title over each card in the list and the grid, instead of the logo." },
                                        { type: "slider", label: "Font Size *", min: 10, max: 40, val: 22,
                                            desc: "Size of the game title: on the home screen (when the game has no logo) and on the Details screen." },
                                            { type: "slider", label: "Font Size Small *", min: 10, max: 30, val: 18,
                                                desc: "Size of the rest of the text: collection and filter names, button hints, game cards and Details info. The Settings menu keeps a fixed size." },
                                                { type: "dropdown", label: "Font Weight *", options: ["Regular", "Bold", "Black", "Light", "SemiBold"],
                                                    desc: "Weight of the Titillium Web font used across the interface, Settings included." },
                                                    { type: "dropdown", label: "Button Prompts", options: ["Xbox", "PlayStation", "Nintendo", "Keyboard"],
                                                        desc: "Style of the button icons shown in hints: Xbox, PlayStation, Nintendo or Keyboard." },
                                                        { type: "checkbox", label: "Swap A/B button prompts",
                                                            desc: "Swaps A/B and X/Y, both the icons and the real buttons (accept / back, details / filters). Not applied to Keyboard prompts." }
    ]

    Item {
        id: listViewport
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.bottomMargin: vpx(15 + 54 + 8)
        clip: true
        onHeightChanged: visualsView.ensureCurrentVisible()

        Column {
            id: columnLayout
            y: visualsView.listTopMargin - visualsView.scrollY
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: vpx(40)
            anchors.rightMargin: vpx(40)
            spacing: visualsView.itemSpacing

            Repeater {
                model: items

                delegate: Item {
                    width: parent.width
                    height: vpx(45)

                    property bool isCurrent: visualsView.currentIndex === index

                    SettingsThemeSelector {
                        visible: modelData.type === "themeSelector"
                        label: modelData.label
                        themes: visualsView.themeRoot ? visualsView.themeRoot.colorSchemes : []
                        currentIndex: api.memory.has("vis_colorScheme") ? api.memory.get("vis_colorScheme") : 36
                        hasFocus: isCurrent && visualsView.activeFocus
                        isEditing: isCurrent && visualsView.activeFocus && visualsView.isEditingControl
                        onThemeSelected: function(idx, name) {
                            api.memory.set("vis_colorScheme", idx)
                            if (visualsView.themeRoot) visualsView.themeRoot.updateVisualSetting("Color Scheme", idx)
                        }
                    }

                    SettingsCheckbox {
                        visible: modelData.type === "checkbox"
                        label: modelData.label
                        hasFocus: isCurrent && visualsView.activeFocus
                        checked: api.memory.has("vis_" + modelData.label) ? api.memory.get("vis_" + modelData.label) : (modelData.def === true)
                        onToggled: function(state) {
                            api.memory.set("vis_" + modelData.label, state)
                            if (visualsView.themeRoot) visualsView.themeRoot.updateVisualSetting(modelData.label, state)
                        }
                    }

                    SettingsDropdown {
                        visible: modelData.type === "dropdown"
                        label: modelData.label
                        options: modelData.options || []
                        currentIndex: {
                            var saved = api.memory.has("vis_" + modelData.label) ? api.memory.get("vis_" + modelData.label) : ""
                            var idx = (modelData.options || []).indexOf(saved)
                            return idx >= 0 ? idx : 0
                        }
                        hasFocus: isCurrent && visualsView.activeFocus
                        onOptionChanged: function(idx, val) {
                            api.memory.set("vis_" + modelData.label, val)
                            if (visualsView.themeRoot) visualsView.themeRoot.updateVisualSetting(modelData.label, val)
                        }
                    }

                    SettingsSlider {
                        visible: modelData.type === "slider"
                        label: modelData.label
                        minValue: modelData.min
                        maxValue: modelData.max
                        value: api.memory.has("vis_" + modelData.label) ? api.memory.get("vis_" + modelData.label) : modelData.val
                        hasFocus: isCurrent && visualsView.activeFocus
                        isEditing: isCurrent && visualsView.activeFocus && visualsView.isEditingControl
                        onSliderMoved: function(newVal) {
                            api.memory.set("vis_" + modelData.label, newVal)
                            if (visualsView.themeRoot) visualsView.themeRoot.updateVisualSetting(modelData.label, newVal)
                        }
                    }

                    Rectangle {
                        width: vpx(4)
                        height: parent.height
                        anchors.left: parent.left
                        anchors.leftMargin: -vpx(20)
                        color: configPanel.themeRoot.accentColor
                        visible: isCurrent && visualsView.activeFocus
                    }
                }
            }
        }

        Rectangle {
            readonly property real pitch: visualsView.itemHeight + visualsView.itemSpacing
            readonly property real contentH: visualsView.items.length * pitch - visualsView.itemSpacing
            readonly property real viewH: listViewport.height - visualsView.listTopMargin
            visible: contentH > viewH
            anchors.right: parent.right
            anchors.rightMargin: vpx(14)
            width: vpx(3)
            radius: vpx(1.5)
            height: Math.max(vpx(24), viewH * viewH / contentH)
            y: visualsView.listTopMargin + (contentH > viewH ? visualsView.scrollY / (contentH - viewH) * (viewH - height) : 0)
            color: configPanel.themeRoot.mutedColor
            opacity: 0.6
        }
    }

    SettingsDescription {
        text: visualsView.items[visualsView.currentIndex].desc || ""
    }

    Keys.onPressed: {
        var currentItem = items[currentIndex]

        if (event.key === Qt.Key_Up) {
            event.accepted = true
            soundManager.playNavigation()
            if (!isEditingControl && currentIndex > 0) currentIndex--
        }
        else if (event.key === Qt.Key_Down) {
            event.accepted = true
            soundManager.playNavigation()
            if (!isEditingControl && currentIndex < items.length - 1) currentIndex++
        }
        else if ((themeRoot ? themeRoot.isAcceptKey(event) : api.keys.isAccept(event))) {
            event.accepted = true
            soundManager.playNavigation()

            if (currentItem.type === "slider" || currentItem.type === "themeSelector") {
                isEditingControl = !isEditingControl
            } else {
                var delegateItem = columnLayout.children[currentIndex]
                for (var i = 0; i < delegateItem.children.length; i++) {
                    var child = delegateItem.children[i]
                    if (child.visible) {
                        if (child.toggle) child.toggle()
                            else if (child.cycleOption) child.cycleOption()
                                break
                    }
                }
            }
        }
        else if (event.key === Qt.Key_Left) {
            event.accepted = true
            if (isEditingControl && (currentItem.type === "slider" || currentItem.type === "themeSelector")) {
                soundManager.playNavigation()
                var delegateItemL = columnLayout.children[currentIndex]
                for (var j = 0; j < delegateItemL.children.length; j++) {
                    var childL = delegateItemL.children[j]
                    if (childL.visible && childL.adjust) {
                        childL.adjust(-1)
                        break
                    }
                }
            } else {
                soundManager.playNavigation()
                configPanel.contentFocused = false
                configPanel.forceActiveFocus()
            }
        }
        else if (event.key === Qt.Key_Right) {
            event.accepted = true
            if (isEditingControl && (currentItem.type === "slider" || currentItem.type === "themeSelector")) {
                soundManager.playNavigation()
                var delegateItemR = columnLayout.children[currentIndex]
                for (var k = 0; k < delegateItemR.children.length; k++) {
                    var childR = delegateItemR.children[k]
                    if (childR.visible && childR.adjust) {
                        childR.adjust(1)
                        break
                    }
                }
            } else if (currentItem.type !== "slider" && currentItem.type !== "themeSelector") {
                soundManager.playNavigation()
                configPanel.contentFocused = false
                configPanel.forceActiveFocus()
            }
        }
    }
}
