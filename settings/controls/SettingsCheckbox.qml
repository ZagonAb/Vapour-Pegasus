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
    property bool checked: false
    property bool hasFocus: false

    signal toggled(bool newState)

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
        id: box
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        width: vpx(22)
        height: vpx(22)
        color: "transparent"
        border.color: root.checked || root.hasFocus ? configPanel.themeRoot.accentColor : configPanel.themeRoot.borderColor
        border.width: vpx(2)
        radius: vpx(4)

        Rectangle {
            anchors.centerIn: parent
            width: vpx(12)
            height: vpx(12)
            color: configPanel.themeRoot.accentColor
            radius: vpx(2)
            visible: root.checked
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: {
            root.checked = !root.checked
            root.toggled(root.checked)
        }
    }

    function toggle() {
        root.checked = !root.checked
        root.toggled(root.checked)
    }
}
