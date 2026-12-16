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

Item {
    id: root

    readonly property string uiFont: configPanel.themeRoot ? configPanel.themeRoot.fontFamily : global.fonts.sans
    readonly property int uiWeight: configPanel.themeRoot ? configPanel.themeRoot.fontWeightValue : Font.Normal
    readonly property int uiWeightEmphasis: configPanel.themeRoot ? configPanel.themeRoot.fontWeightEmphasis : Font.Bold
    width: parent.width
    height: vpx(45)

    property string label: ""
    property var themes: []
    property int currentIndex: 0
    property bool hasFocus: false
    property bool isEditing: false
    property var themeRoot: null

    signal themeSelected(int index, string name)

    Text {
        id: labelText
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        text: root.label
        color: (root.hasFocus && root.isEditing) ? configPanel.themeRoot.accentColor : (root.hasFocus ? configPanel.themeRoot.fgColor : configPanel.themeRoot.mutedColor)
        font.pixelSize: vpx(16)
        font.family: root.uiFont
        font.weight: root.uiWeight
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: themeList.left
        anchors.rightMargin: vpx(15)
        text: root.themes.length > 0 && root.themes[root.currentIndex] ? root.themes[root.currentIndex].name : ""
        color: configPanel.themeRoot.mutedColor
        font.pixelSize: vpx(14)
        font.family: root.uiFont
        font.weight: root.uiWeight
    }

    ListView {
        id: themeList
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        width: vpx(400)
        height: vpx(44)
        orientation: ListView.Horizontal
        spacing: vpx(4)
        clip: true
        model: root.themes
        currentIndex: root.currentIndex
        interactive: false

        Component.onCompleted: positionViewAtIndex(root.currentIndex, ListView.Center)

        delegate: Item {
            width: vpx(32)
            height: themeList.height
            readonly property bool isSel: index === root.currentIndex

            Rectangle {
                anchors.centerIn: parent
                width: vpx(32); height: vpx(32)
                radius: width / 2
                color: "transparent"
                border.width: vpx(2)
                border.color: configPanel.themeRoot.fgColor
                visible: isSel
                opacity: (root.hasFocus && root.isEditing) ? 1.0 : 0.6
            }

            Rectangle {
                anchors.centerIn: parent
                width: vpx(22); height: vpx(22)
                radius: width / 2
                color: modelData.accent
                border.width: vpx(1)
                border.color: configPanel.themeRoot.borderColor

                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width * 0.55; height: width
                    radius: width / 2
                    color: modelData.bg
                    border.width: vpx(1)
                    border.color: modelData.border
                }
            }
        }
    }

    function adjust(delta) {
        var newIndex = root.currentIndex + delta
        if (newIndex < 0) newIndex = root.themes.length - 1
            if (newIndex >= root.themes.length) newIndex = 0

                if (newIndex !== root.currentIndex) {
                    root.currentIndex = newIndex
                    root.themeSelected(newIndex, root.themes[newIndex].name)
                    themeList.positionViewAtIndex(root.currentIndex, ListView.Center)
                }
    }
}
