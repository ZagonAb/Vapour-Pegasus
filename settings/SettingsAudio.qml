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
    id: audioView
    anchors.fill: parent
    focus: true

    property var themeRoot: null
    property int currentIndex: 0
    property bool isEditingControl: false

    property var items: [
        { type: "checkbox", label: "Enable sounds", def: false,
            desc: "Master switch for all sound: navigation effects and background music. Your volume levels are kept." },
            { type: "slider", label: "Interface volume", min: 0, max: 100, val: 70,
                desc: "Volume of the navigation sound effects. Set it to 0 to turn them off." },
                { type: "slider", label: "Video volume", min: 0, max: 100, val: 50,
                    desc: "Volume of the game video previews in the Details screen. Set it to 0 to play them silently. The mute button in Details still works on top of this." },
                    { type: "slider", label: "Background volume", min: 0, max: 100, val: 50,
                        desc: "Volume of the background music. Set it to 0 to turn it off. The music pauses while a video plays with sound and when the app is not in the foreground." }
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

                property bool isCurrent: audioView.currentIndex === index

                SettingsCheckbox {
                    visible: modelData.type === "checkbox"
                    label: modelData.label
                    hasFocus: isCurrent && audioView.activeFocus
                    checked: api.memory.has("aud_" + modelData.label) ? api.memory.get("aud_" + modelData.label) : (modelData.def === true)
                    onToggled: function(state) {
                        api.memory.set("aud_" + modelData.label, state)
                        if (audioView.themeRoot) audioView.themeRoot.updateAudioSetting(modelData.label, state)
                    }
                }

                SettingsSlider {
                    visible: modelData.type === "slider"
                    label: modelData.label
                    minValue: modelData.min
                    maxValue: modelData.max
                    value: api.memory.has("aud_" + modelData.label) ? api.memory.get("aud_" + modelData.label) : modelData.val
                    hasFocus: isCurrent && audioView.activeFocus
                    isEditing: isCurrent && audioView.activeFocus && audioView.isEditingControl
                    onSliderMoved: function(newVal) {
                        api.memory.set("aud_" + modelData.label, newVal)
                        if (audioView.themeRoot) audioView.themeRoot.updateAudioSetting(modelData.label, newVal)
                    }
                }

                Rectangle {
                    width: vpx(4)
                    height: parent.height
                    anchors.left: parent.left
                    anchors.leftMargin: -vpx(20)
                    color: configPanel.themeRoot.accentColor
                    visible: isCurrent && audioView.activeFocus
                }
            }
        }
    }

    SettingsDescription {
        text: audioView.items[audioView.currentIndex].desc || ""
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

            if (currentItem.type === "slider") {
                isEditingControl = !isEditingControl
            } else {
                var delegateItem = columnLayout.children[currentIndex]
                for (var i = 0; i < delegateItem.children.length; i++) {
                    var child = delegateItem.children[i]
                    if (child.visible && child.toggle) {
                        child.toggle()
                        break
                    }
                }
            }
        }
        else if (event.key === Qt.Key_Left) {
            event.accepted = true
            if (isEditingControl && currentItem.type === "slider") {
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
            if (isEditingControl && currentItem.type === "slider") {
                soundManager.playNavigation()
                var delegateItemR = columnLayout.children[currentIndex]
                for (var k = 0; k < delegateItemR.children.length; k++) {
                    var childR = delegateItemR.children[k]
                    if (childR.visible && childR.adjust) {
                        childR.adjust(1)
                        break
                    }
                }
            } else if (currentItem.type !== "slider") {
                soundManager.playNavigation()
                configPanel.contentFocused = false
                configPanel.forceActiveFocus()
            }
        }
    }
}
