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
    id: infoRow

    readonly property string uiFont: themeRoot ? themeRoot.fontFamily : global.fonts.sans
    readonly property int uiWeight: themeRoot ? themeRoot.fontWeightValue : Font.Normal
    readonly property int uiWeightEmphasis: themeRoot ? themeRoot.fontWeightEmphasis : Font.Bold
    readonly property real uiScaleSmall: themeRoot ? themeRoot.fontScaleSmall : 1.0
    property var themeRoot: null
    property string label: ""
    property string value: ""
    property int valueFontSize: vpx(16)
    property bool showDivider: false
    property bool valueBold: true
    property alias labelColor: labelText.color
    property alias valueColor: valueText.color

    width: parent.width
    height: value === "" || value === "0" || value === "Never" ? 0 : labelText.height + vpx(8) + valueText.height
    visible: height > 0

    Column {
        width: parent.width
        spacing: vpx(5)

        Text {
            id: labelText
            text: label
            font.pixelSize: vpx(14 * infoRow.uiScaleSmall)
            font.family: infoRow.uiFont
            font.weight: infoRow.uiWeight
            color: "#9099a1"
            width: parent.width
            elide: Text.ElideRight
        }

        Text {
            id: valueText
            text: value
            font.pixelSize: valueFontSize * infoRow.uiScaleSmall
            font.family: infoRow.uiFont
            font.weight: valueBold ? infoRow.uiWeightEmphasis : infoRow.uiWeight
            color: "#FFFFFF"
            width: parent.width
            wrapMode: Text.WordWrap
            maximumLineCount: 2
            elide: Text.ElideRight
        }
    }

    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: vpx(1)
        color: "#2a2e33"
        visible: showDivider
    }
}
