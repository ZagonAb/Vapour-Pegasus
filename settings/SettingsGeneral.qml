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
    id: generalView
    anchors.fill: parent
    focus: true

    property var themeRoot: null
    property int currentIndex: 0

    property var items: [
        { type: "checkbox", label: "Show Battery Status",
            desc: "Shows the battery icon on the main screen." },
            { type: "checkbox", label: "Show Battery Percentage",
                desc: "Shows the battery percentage next to the icon. Only available on devices that report a battery." },
                { type: "checkbox", label: "Show Clock",
                    desc: "Shows the current time (hh:mm) on the main screen." },
                    { type: "checkbox", label: "Asynchronous image loading *", def: true,
                        desc: "Loads the images in the background so navigation stays smooth. Images may appear a moment after the card does." },
                        { type: "dropdown", label: "Image rendering scaler", options: ["Balanced", "High Quality", "Fast"],
                            desc: "Resolution used to load card and background images. Fast uses less memory, High Quality looks sharper but is heavier. Balanced is in between." }
    ]

    Column {
        id: columnLayout
        anchors.top: parent.top
        anchors.topMargin: vpx(40)
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: vpx(40)
        anchors.rightMargin: vpx(40)
        spacing: vpx(10)

        Repeater {
            model: items

            delegate: Item {
                width: parent.width
                height: vpx(50)

                property bool isCurrent: generalView.currentIndex === index

                SettingsCheckbox {
                    visible: modelData.type === "checkbox"
                    label: modelData.label
                    hasFocus: isCurrent && generalView.activeFocus
                    checked: api.memory.has("setting_" + modelData.label) ? api.memory.get("setting_" + modelData.label) : (modelData.def === true)
                    onToggled: function(state) {
                        api.memory.set("setting_" + modelData.label, state)
                        if (generalView.themeRoot) {
                            generalView.themeRoot.updateGeneralSetting(modelData.label, state)
                        }
                    }
                }

                SettingsDropdown {
                    visible: modelData.type === "dropdown"
                    label: modelData.label
                    options: modelData.options || []
                    currentIndex: {
                        var saved = api.memory.has("setting_" + modelData.label) ? api.memory.get("setting_" + modelData.label) : ""
                        var idx = (modelData.options || []).indexOf(saved)
                        return idx >= 0 ? idx : 0
                    }
                    hasFocus: isCurrent && generalView.activeFocus
                    onOptionChanged: function(idx, val) {
                        api.memory.set("setting_" + modelData.label, val)
                        if (generalView.themeRoot) {
                            generalView.themeRoot.updateGeneralSetting(modelData.label, val)
                        }
                    }
                }

                Rectangle {
                    width: vpx(4)
                    height: parent.height
                    anchors.left: parent.left
                    anchors.leftMargin: -vpx(20)
                    color: "#00A8C6"
                    visible: isCurrent && generalView.activeFocus
                }
            }
        }
    }

    SettingsDescription {
        text: generalView.items[generalView.currentIndex].desc || ""
    }

    Keys.onPressed: {
        if (event.key === Qt.Key_Up) {
            event.accepted = true
            soundManager.playNavigation()
            if (currentIndex > 0) currentIndex--
        }
        else if (event.key === Qt.Key_Down) {
            event.accepted = true
            soundManager.playNavigation()
            if (currentIndex < items.length - 1) currentIndex++
        }
        else if ((themeRoot ? themeRoot.isAcceptKey(event) : api.keys.isAccept(event))) {
            event.accepted = true
            soundManager.playNavigation()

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
        else if (event.key === Qt.Key_Right) {
            event.accepted = true
            soundManager.playNavigation()
            configPanel.contentFocused = false
            configPanel.forceActiveFocus()
        }
    }
}
