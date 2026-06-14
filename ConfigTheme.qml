import QtQuick 2.15
import QtGraphicalEffects 1.15

Item {
    id: configPanel
    property var themeRoot: null
    property bool isGridViewMode: false

    property string cardImageSource: api.memory.has("cardImageSource")
    ? api.memory.get("cardImageSource")
    : "background"
    property bool logoOverlayVisible: api.memory.has("logoOverlayVisible")
    ? api.memory.get("logoOverlayVisible") === true ||
    api.memory.get("logoOverlayVisible") === "true"
    : true

    signal cardImageSourceChanged2(string newSource)
    signal logoOverlayVisibleChanged2(bool visible)
    signal closeRequested()

    function saveAndApplyCardSource(value) {
        cardImageSource = value
        api.memory.set("cardImageSource", value)
        cardImageSourceChanged2(value)
    }

    function saveAndApplyLogoOverlay(value) {
        logoOverlayVisible = value
        api.memory.set("logoOverlayVisible", value)
        logoOverlayVisibleChanged2(value)
    }

    anchors.fill: parent
    z: 200

    MouseArea {
        anchors.fill: parent
        onClicked: configPanel.closeRequested()
    }

    Rectangle {
        id: panel
        width: vpx(420)
        height: contentColumn.implicitHeight + vpx(48)
        radius: vpx(12)
        color: "#F0111111"

        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: vpx(60)
        anchors.rightMargin: vpx(16)

        border.color: "#33FFFFFF"
        border.width: vpx(1)

        layer.enabled: true
        layer.effect: DropShadow {
            horizontalOffset: 0
            verticalOffset: vpx(8)
            radius: vpx(24)
            samples: 33
            color: "#CC000000"
            spread: 0.1
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }

        Column {
            id: contentColumn
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                topMargin: vpx(20)
                leftMargin: vpx(20)
                rightMargin: vpx(20)
            }
            spacing: vpx(4)

            Text {
                text: "Theme settings"
                font.pixelSize: vpx(18)
                font.bold: true
                font.family: global.fonts.sans
                color: "#FFFFFF"
            }

            Rectangle {
                width: parent.width
                height: vpx(1)
                color: "#33FFFFFF"
            }

            Item { width: 1; height: vpx(8) }

            Text {
                text: "Card image source".toUpperCase()
                font.pixelSize: vpx(12)
                font.family: global.fonts.sans
                color: "#99FFFFFF"
                font.letterSpacing: 1
            }

            Item { width: 1; height: vpx(4) }

            Row {
                width: parent.width
                spacing: vpx(8)

                Repeater {
                    model: [
                        { key: "background", label: "Background" },
                        { key: "boxFront", label: "Box front" },
                        { key: "screenshot", label: "Screenshot" }
                    ]

                    delegate: Rectangle {
                        readonly property bool active: configPanel.cardImageSource === modelData.key

                        width: (parent.width - vpx(16)) / 3
                        height: vpx(38)
                        radius: vpx(8)
                        color: active ? "#4A9FD8" : "#22FFFFFF"

                        border.color: active ? "#7AC5F0" : "#33FFFFFF"
                        border.width: vpx(1)

                        Behavior on color { ColorAnimation { duration: 120 } }

                        Text {
                            anchors.centerIn: parent
                            text: modelData.label
                            font.pixelSize: vpx(13)
                            font.family: global.fonts.sans
                            font.bold: parent.active
                            color: parent.active ? "#FFFFFF" : "#AAAAAA"

                            Behavior on color { ColorAnimation { duration: 120 } }
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: configPanel.saveAndApplyCardSource(modelData.key)
                        }
                    }
                }
            }

            Item { width: 1; height: vpx(14) }

            Rectangle {
                width: parent.width
                height: vpx(1)
                color: "#1AFFFFFF"
            }

            Item { width: 1; height: vpx(10) }

            Row {
                width: parent.width
                height: vpx(40)

                Text {
                    text: "Logo overlay"
                    font.pixelSize: vpx(14)
                    font.family: global.fonts.sans
                    color: "#FFFFFF"
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - toggleSwitch.width
                }

                Item {
                    id: toggleSwitch
                    width: vpx(52)
                    height: vpx(28)
                    anchors.verticalCenter: parent.verticalCenter

                    Rectangle {
                        anchors.fill: parent
                        radius: height / 2
                        color: configPanel.logoOverlayVisible ? "#4A9FD8" : "#33FFFFFF"
                        border.color: configPanel.logoOverlayVisible ? "#7AC5F0" : "#44FFFFFF"
                        border.width: vpx(1)

                        Behavior on color { ColorAnimation { duration: 150 } }

                        Rectangle {
                            width: vpx(20)
                            height: vpx(20)
                            radius: height / 2
                            color: "#FFFFFF"
                            anchors.verticalCenter: parent.verticalCenter
                            x: configPanel.logoOverlayVisible
                            ? parent.width - width - vpx(4)
                            : vpx(4)

                            Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

                            layer.enabled: true
                            layer.effect: DropShadow {
                                horizontalOffset: 0
                                verticalOffset: vpx(1)
                                radius: vpx(4)
                                samples: 9
                                color: "#66000000"
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: configPanel.saveAndApplyLogoOverlay(!configPanel.logoOverlayVisible)
                    }
                }
            }

            Item { width: 1; height: vpx(6) }

            Text {
                text: "Applies to both List view and Grid view."
                font.pixelSize: vpx(11)
                font.family: global.fonts.sans
                color: "#66FFFFFF"
            }

            Item { width: 1; height: vpx(16) }

            Rectangle {
                width: parent.width
                height: vpx(38)
                radius: vpx(8)
                color: closeArea.containsMouse ? "#33FFFFFF" : "transparent"
                border.color: "#33FFFFFF"
                border.width: vpx(1)

                Behavior on color { ColorAnimation { duration: 100 } }

                Text {
                    anchors.centerIn: parent
                    text: "Close"
                    font.pixelSize: vpx(13)
                    font.family: global.fonts.sans
                    color: "#CCCCCC"
                }

                MouseArea {
                    id: closeArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: configPanel.closeRequested()
                }
            }

            Item { width: 1; height: vpx(4) }
        }
    }

    opacity: 0
    Component.onCompleted: {
        opacity = 1
        panel.y = -vpx(10)
        panel.y = 0
    }
    Behavior on opacity {
        NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
    }
}
