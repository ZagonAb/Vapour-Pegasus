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
    id: configPanel

    readonly property string uiFont: themeRoot ? themeRoot.fontFamily : global.fonts.sans
    readonly property int uiWeight: themeRoot ? themeRoot.fontWeightValue : Font.Normal
    readonly property int uiWeightEmphasis: themeRoot ? themeRoot.fontWeightEmphasis : Font.Bold
    anchors.fill: parent
    z: 200
    focus: true

    property var themeRoot: null
    property bool isGridViewMode: false
    property bool contentFocused: false

    signal closeRequested()

    property int currentCategoryIndex: 0
    property var categories: [
        { name: "General", icon: "" },
        { name: "Visuals", icon: "" },
        { name: "Audio", icon: "" },
        { name: "Layout", icon: "" }
    ]

    Rectangle {
        anchors.fill: parent
        color: "#99000000"
        MouseArea { anchors.fill: parent; onClicked: configPanel.closeRequested() }
    }

    Rectangle {
        id: mainContainer
        anchors.centerIn: parent
        width: parent.width * 0.85
        height: parent.height * 0.85
        color: themeRoot ? themeRoot.cardColor : "#1e2129"
        radius: vpx(8)
        MouseArea { anchors.fill: parent; onClicked: {} }

        Rectangle {
            id: contentArea
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.right: sidebar.left
            color: "transparent"

            Loader {
                id: contentLoader
                anchors.fill: parent
                sourceComponent: {
                    switch (configPanel.currentCategoryIndex) {
                        case 0: return generalComponent
                        case 1: return visualsComponent
                        case 2: return audioComponent
                        case 3: return layoutComponent
                        default: return null
                    }
                }
                onLoaded: {
                    if (configPanel.contentFocused && item) item.forceActiveFocus()
                }
            }

            Component {
                id: generalComponent
                SettingsGeneral { themeRoot: configPanel.themeRoot }
            }

            Component {
                id: visualsComponent
                SettingsVisuals { themeRoot: configPanel.themeRoot }
            }

            Component {
                id: audioComponent
                SettingsAudio { themeRoot: configPanel.themeRoot }
            }

            Component {
                id: layoutComponent
                SettingsLayout { themeRoot: configPanel.themeRoot }
            }
        }

        Rectangle {
            id: sidebar
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: vpx(350)
            color: themeRoot ? Qt.darker(themeRoot.cardColor, 1.2) : "#272a35"
            radius: vpx(8)

            Text {
                id: settingsTitle
                text: "Settings"
                color: themeRoot ? themeRoot.fgColor : "#FFFFFF"
                font.pixelSize: vpx(32)
                font.family: configPanel.uiFont
                font.weight: configPanel.uiWeight
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.topMargin: vpx(40)
                anchors.leftMargin: vpx(40)
            }

            ListView {
                id: categoryList
                anchors.top: settingsTitle.bottom
                anchors.topMargin: vpx(30)
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                model: configPanel.categories
                currentIndex: configPanel.currentCategoryIndex
                interactive: false

                delegate: Item {
                    width: parent.width
                    height: vpx(60)
                    property bool isCurrent: ListView.isCurrentItem

                    Rectangle {
                        anchors.fill: parent
                        color: isCurrent ? (configPanel.contentFocused ? Qt.darker(configPanel.themeRoot.accentColor, 1.2) : configPanel.themeRoot.accentColor) : "transparent"

                        Rectangle {
                            width: vpx(4)
                            height: parent.height
                            color: configPanel.themeRoot.bgColor
                            visible: isCurrent
                        }
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: vpx(40)
                        text: modelData.name
                        color: isCurrent ? configPanel.themeRoot.bgColor : configPanel.themeRoot.mutedColor
                        font.pixelSize: vpx(20)
                        font.family: configPanel.uiFont
                        font.weight: isCurrent ? configPanel.uiWeightEmphasis : configPanel.uiWeight
                    }
                }
            }
        }
    }

    Keys.onPressed: {
        if (event.key === Qt.Key_Escape || (themeRoot ? themeRoot.isCancelKey(event) : api.keys.isCancel(event))) {
            event.accepted = true
            soundManager.playNavigation()
            if (configPanel.contentFocused) {
                configPanel.contentFocused = false
                configPanel.forceActiveFocus()
            } else {
                configPanel.closeRequested()
            }
        }
        else if (!configPanel.contentFocused) {
            if (event.key === Qt.Key_Up) {
                event.accepted = true
                soundManager.playNavigation()
                if (configPanel.currentCategoryIndex > 0) configPanel.currentCategoryIndex--
            }
            else if (event.key === Qt.Key_Down) {
                event.accepted = true
                soundManager.playNavigation()
                if (configPanel.currentCategoryIndex < configPanel.categories.length - 1) configPanel.currentCategoryIndex++
            }
            else if (event.key === Qt.Key_Left || (themeRoot ? themeRoot.isAcceptKey(event) : api.keys.isAccept(event))) {
                event.accepted = true
                soundManager.playNavigation()
                configPanel.contentFocused = true
                if (contentLoader.item) contentLoader.item.forceActiveFocus()
            }
        }
    }

    opacity: 0
    Component.onCompleted: {
        opacity = 1
        forceActiveFocus()
    }
    Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
}
