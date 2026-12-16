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
    id: layoutView
    anchors.fill: parent
    focus: true

    property var themeRoot: null
    property int currentIndex: 0
    property bool isEditingControl: false

    readonly property string view: (themeRoot && !themeRoot.isGridViewMode) ? "list" : "grid"

    property var items: [
        { type: "checkbox", label: "Horizontal Scrolling",
            grid: { def: false, desc: "Scrolls the game grid sideways instead of up and down. Games fill each column from top to bottom, then continue in the next column." },
            list: null },
            { type: "checkbox", label: "Smooth scrolling",
                grid: { def: true, desc: "Animates the movement when you move through the games. Turn it off for instant jumps." },
                list: { def: true, desc: "Animates the movement when you move through the list. Turn it off for instant jumps." } },
                { type: "slider", label: "Columns", min: 1, max: 10,
                    grid: { def: 6, desc: "Number of game columns visible at once. Fewer columns mean bigger covers." },
                    list: { def: 6, desc: "Number of covers visible at once in the list. Fewer columns mean bigger covers, up to the maximum height the screen allows; below that they stop growing and more covers fit." } },
                    { type: "slider", label: "Rows", min: 1, max: 10,
                        grid: { def: 2, desc: "Number of game rows visible at once. More rows show more games at a time, but smaller covers." },
                        list: null },
                        { type: "slider", label: "Item spacing", min: 0, max: 50,
                            grid: { def: 20, desc: "Space between game covers in the grid." },
                            list: { def: 20, desc: "Space between game covers in the list." } }
    ]

    function viewCfg(item) { return item[view] }
    function isAvailable(item) { return viewCfg(item) !== null }

    function sourceView(item) { return isAvailable(item) ? view : (item.grid ? "grid" : "list") }

    function savedBool(item, v) {
        if (!themeRoot) return item[v].def === true
            return themeRoot.layoutBool(v, item.label, item[v].def === true)
    }

    function sliderMin(item) {
        if (view === "list" && item.label === "Columns" && themeRoot)
            return Math.min(item.max - 1, Math.max(item.min, themeRoot.listMinColumns))
            return item.min
    }

    function savedInt(item, v) {
        if (!themeRoot) return item[v].def
            return themeRoot.layoutInt(v, item.label, item.min, item.max, item[v].def)
    }

    function descFor(item) {
        var c = viewCfg(item)
        if (c) return c.desc
            var other = item.grid ? item.grid : item.list
            return other.desc + (view === "list" ? " Not available in the list view." : " Not available in the grid view.")
    }

    function stepAvailable(from, dir) {
        var i = from + dir
        while (i >= 0 && i < items.length) {
            if (isAvailable(items[i])) return i
                i += dir
        }
        return from
    }

    Component.onCompleted: {
        if (!isAvailable(items[currentIndex])) currentIndex = stepAvailable(-1, 1)
    }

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
                id: row
                width: parent.width
                height: vpx(50)

                readonly property bool available: layoutView.isAvailable(modelData)
                readonly property string srcView: layoutView.sourceView(modelData)
                property bool isCurrent: layoutView.currentIndex === index

                opacity: available ? 1.0 : 0.35

                SettingsCheckbox {
                    visible: modelData.type === "checkbox"
                    label: modelData.label
                    hasFocus: isCurrent && layoutView.activeFocus && row.available
                    checked: layoutView.savedBool(modelData, row.srcView)
                    onToggled: function(state) {
                        api.memory.set("lay_" + layoutView.view + "_" + modelData.label, state)
                        if (layoutView.themeRoot) layoutView.themeRoot.updateLayoutSetting(layoutView.view, modelData.label, state)
                    }
                }

                SettingsSlider {
                    visible: modelData.type === "slider"
                    label: modelData.label
                    minValue: layoutView.sliderMin(modelData)
                    maxValue: modelData.max
                    value: Math.max(layoutView.savedInt(modelData, row.srcView), layoutView.sliderMin(modelData))
                    hasFocus: isCurrent && layoutView.activeFocus && row.available
                    isEditing: isCurrent && layoutView.activeFocus && layoutView.isEditingControl && row.available
                    onSliderMoved: function(newVal) {
                        api.memory.set("lay_" + layoutView.view + "_" + modelData.label, newVal)
                        if (layoutView.themeRoot) layoutView.themeRoot.updateLayoutSetting(layoutView.view, modelData.label, newVal)
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    enabled: !row.available
                    onClicked: {}
                }

                Rectangle {
                    width: vpx(4)
                    height: parent.height
                    anchors.left: parent.left
                    anchors.leftMargin: -vpx(20)
                    color: configPanel.themeRoot.accentColor
                    visible: isCurrent && layoutView.activeFocus && row.available
                }
            }
        }
    }

    SettingsDescription {
        text: layoutView.descFor(layoutView.items[layoutView.currentIndex])
    }

    Keys.onPressed: {
        var currentItem = items[currentIndex]

        if (event.key === Qt.Key_Up) {
            event.accepted = true
            soundManager.playNavigation()
            if (!isEditingControl) currentIndex = stepAvailable(currentIndex, -1)
        }
        else if (event.key === Qt.Key_Down) {
            event.accepted = true
            soundManager.playNavigation()
            if (!isEditingControl) currentIndex = stepAvailable(currentIndex, 1)
        }
        else if ((themeRoot ? themeRoot.isAcceptKey(event) : api.keys.isAccept(event))) {
            event.accepted = true
            soundManager.playNavigation()
            if (!isAvailable(currentItem)) return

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
