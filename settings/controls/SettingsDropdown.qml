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
    property var options: []
    property int currentIndex: 0
    property bool hasFocus: false

    signal optionChanged(int index, string value)

    Text {
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        text: root.label
        color: root.hasFocus ? configPanel.themeRoot.fgColor : configPanel.themeRoot.mutedColor
        font.pixelSize: vpx(16)
        font.family: root.uiFont
        font.weight: root.uiWeight
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        width: vpx(160)
        height: vpx(34)
        color: "transparent"
        border.color: root.hasFocus ? configPanel.themeRoot.accentColor : configPanel.themeRoot.borderColor
        border.width: vpx(1)
        radius: vpx(4)

        Text {
            anchors.centerIn: parent
            text: root.options.length > 0 ? root.options[root.currentIndex] : ""
            color: configPanel.themeRoot.fgColor
            font.pixelSize: vpx(14)
            font.family: root.uiFont
            font.weight: root.uiWeight
        }

        Text {
            anchors.right: parent.right
            anchors.rightMargin: vpx(10)
            anchors.verticalCenter: parent.verticalCenter
            text: "▼"
            color: configPanel.themeRoot.mutedColor
            font.pixelSize: vpx(10)
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.cycleOption()
        }
    }

    function cycleOption() {
        if (root.options.length === 0) return
            root.currentIndex = (root.currentIndex + 1) % root.options.length
            root.optionChanged(root.currentIndex, root.options[root.currentIndex])
    }
}
