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
    property int value: 50
    property int minValue: 0
    property int maxValue: 100
    property int stepSize: 1
    property bool hasFocus: false
    property bool isEditing: false

    signal sliderMoved(int newValue)

    Text {
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        text: root.label
        color: (root.hasFocus && root.isEditing) ? configPanel.themeRoot.accentColor : (root.hasFocus ? configPanel.themeRoot.fgColor : configPanel.themeRoot.mutedColor)
        font.pixelSize: vpx(16)
        font.family: root.uiFont
        font.weight: root.uiWeight
    }

    Row {
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        spacing: vpx(15)

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.value
            color: root.hasFocus ? configPanel.themeRoot.fgColor : configPanel.themeRoot.mutedColor
            font.pixelSize: vpx(16)
            font.family: root.uiFont
            font.weight: root.uiWeight
            width: vpx(30)
            horizontalAlignment: Text.AlignRight
        }

        Item {
            width: vpx(200)
            height: vpx(20)
            anchors.verticalCenter: parent.verticalCenter

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: vpx(4)
                color: configPanel.themeRoot.borderColor
                radius: vpx(2)
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width * ((root.value - root.minValue) / (root.maxValue - root.minValue))
                height: vpx(4)
                color: root.isEditing ? configPanel.themeRoot.accentColor : Qt.darker(configPanel.themeRoot.accentColor, 1.2)
                radius: vpx(2)
            }

            Rectangle {
                width: vpx(14)
                height: vpx(14)
                radius: vpx(7)
                color: configPanel.themeRoot.fgColor
                anchors.verticalCenter: parent.verticalCenter
                x: (parent.width - width) * ((root.value - root.minValue) / (root.maxValue - root.minValue))
                border.color: root.isEditing ? configPanel.themeRoot.accentColor : "transparent"
                border.width: vpx(2)
            }
        }
    }

    function adjust(delta) {
        var newValue = root.value + (delta * root.stepSize)
        if (newValue < root.minValue) newValue = root.minValue
            if (newValue > root.maxValue) newValue = root.maxValue
                if (newValue !== root.value) {
                    root.value = newValue
                    root.sliderMoved(newValue)
                }
    }
}
