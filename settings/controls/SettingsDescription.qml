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
    property string text: ""

    anchors.left: parent.left
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    anchors.leftMargin: vpx(40)
    anchors.rightMargin: vpx(40)
    anchors.bottomMargin: vpx(15)
    height: vpx(54)

    Rectangle {
        anchors.top: parent.top
        width: parent.width
        height: vpx(1)
        color: configPanel.themeRoot.borderColor
    }

    Text {
        anchors.fill: parent
        anchors.topMargin: vpx(10)
        text: root.text
        wrapMode: Text.WordWrap
        maximumLineCount: 3
        elide: Text.ElideRight
        verticalAlignment: Text.AlignTop
        color: configPanel.themeRoot.mutedColor
        font.pixelSize: vpx(14)
        font.family: configPanel.themeRoot.fontFamily
        font.weight: configPanel.themeRoot.fontWeightValue
    }
}
