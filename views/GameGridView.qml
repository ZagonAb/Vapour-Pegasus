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
import QtGraphicalEffects 1.15
import "../utils.js" as Utils
import "../components"

GridView {
    id: gameGridView

    property var currentCollection: null
    property var currentGameRef: null
    property bool showingCollections: false
    property var focusManagerRef: null
    property var detailsViewRef: null
    property string currentView: "home"
    property var themeRoot: null

    property string cardImageSource: "background"
    property bool logoOverlayVisible: true
    property bool asyncImageLoading: true
    property string imageScaler: "Balanced"
    property color accentColor: "#4A9FD8"
    property bool showTitles: false

    signal gameChanged(var game)
    signal filterValidationRequested()

    readonly property int visibleColumns: themeRoot ? themeRoot.gridColumns : 4
    readonly property int visibleRows: themeRoot ? themeRoot.gridRows : 2
    readonly property real gapPx: vpx(themeRoot ? themeRoot.gridSpacing : 20)
    readonly property bool horizontalScrolling: themeRoot ? themeRoot.gridHorizontalScroll : true
    readonly property bool smoothScrolling: themeRoot ? themeRoot.gridSmoothScroll : true

    readonly property bool horizontalFlow: flow === GridView.FlowTopToBottom

    readonly property int columnsActual: cellWidth > 0 ? Math.max(1, Math.floor(width / cellWidth)) : 1
    readonly property int rowsActual: cellHeight > 0 ? Math.max(1, Math.floor(height / cellHeight)) : 1

    readonly property real edgeSafe: vpx(2)

    readonly property real cardMarginX: Math.max(edgeSafe, Math.min(gapPx / 2, cellWidth * 0.2))
    readonly property real cardWidthPx: Math.max(1, cellWidth - 2 * cardMarginX)
    readonly property real selectedScale: 1.0 + Math.min(0.08, 2 * (cardMarginX - edgeSafe) / cardWidthPx)
    readonly property real cardMarginY: Math.max(edgeSafe, Math.min(Math.max(gapPx / 2, (cellHeight * (selectedScale - 1) / 2 + edgeSafe) / selectedScale), cellHeight * 0.2))
    readonly property real cardHeightPx: Math.max(1, cellHeight - 2 * cardMarginY)

    anchors.fill: parent
    anchors.topMargin: vpx(10)
    anchors.bottomMargin: vpx(20)
    anchors.leftMargin: vpx(30)
    anchors.rightMargin: vpx(30)

    clip: true
    activeFocusOnTab: true
    keyNavigationWraps: true

    model: currentCollection

    flow: horizontalScrolling ? GridView.FlowTopToBottom : GridView.FlowLeftToRight
    cellWidth: Math.floor(width / visibleColumns)
    cellHeight: Math.floor(height / visibleRows)

    highlightMoveDuration: smoothScrolling ? 120 : 0
    highlightFollowsCurrentItem: true
    cacheBuffer: horizontalFlow ? cellWidth : cellHeight

    Timer {
        id: relayoutTimer
        interval: 60
        onTriggered: if (gameGridView.count > 0) gameGridView.positionViewAtIndex(gameGridView.currentIndex, GridView.Contain)
    }
    onFlowChanged: relayoutTimer.restart()
    onCellWidthChanged: relayoutTimer.restart()
    onCellHeightChanged: relayoutTimer.restart()

    onCurrentIndexChanged: {
        if (!showingCollections && currentItem && model) {
            var game = model.get(currentIndex)
            gameChanged(game)
        } else if (showingCollections && currentItem && model) {
            if (model.count > 0 && currentIndex >= 0 && currentIndex < model.count) {
                var game = model.get(currentIndex)
                gameChanged(game)
            }
        }
        filterValidationTimer.restart()
    }

    Timer {
        id: filterValidationTimer
        interval: 100
        onTriggered: filterValidationRequested()
    }

    delegate: Item {
        width: gameGridView.cellWidth
        height: gameGridView.cellHeight

        property bool isSelected: GridView.isCurrentItem

        scale: isSelected ? gameGridView.selectedScale : 1.0
        z: isSelected ? 10 : 1

        Behavior on scale {
            NumberAnimation { duration: gameGridView.smoothScrolling ? 120 : 0; easing.type: Easing.OutCubic }
        }

        GameCard {
            anchors.centerIn: parent
            width: gameGridView.cardWidthPx
            height: gameGridView.cardHeightPx
            game: modelData
            themeRoot: gameGridView.themeRoot
            cardImageSource: gameGridView.cardImageSource
            logoOverlayVisible: gameGridView.logoOverlayVisible
            asyncImageLoading: gameGridView.asyncImageLoading
            imageScaler: gameGridView.imageScaler
            accentColor: gameGridView.accentColor
            showTitles: gameGridView.showTitles
            active: isSelected && gameGridView.activeFocus && gameGridView.focus
            compact: true
            cornerRadius: vpx(8)
        }
    }

    Keys.onPressed: {
        if (!event.isAutoRepeat && (themeRoot ? themeRoot.isAcceptKey(event) : api.keys.isAccept(event))) {
            event.accepted = true
            soundManager.playNavigation()
            if (detailsViewRef) detailsViewRef.show()
                if (focusManagerRef) focusManagerRef.switchView("details")
        }
        else if ((themeRoot ? themeRoot.isDetailsKey(event) : api.keys.isDetails(event))) {
            event.accepted = true
            soundManager.playNavigation()
            if (themeRoot) Qt.callLater(themeRoot.toggleViewMode)
        }
        else if (api.keys.isNextPage(event)) {
            event.accepted = true
            soundManager.playNavigation()
            if (themeRoot && themeRoot.jumpToNextLetter) themeRoot.jumpToNextLetter()
        }
        else if (api.keys.isPrevPage(event)) {
            event.accepted = true
            soundManager.playNavigation()
            if (themeRoot && themeRoot.jumpToPrevLetter) themeRoot.jumpToPrevLetter()
        }
        else if ((themeRoot ? themeRoot.isFiltersKey(event) : api.keys.isFilters(event))) {
            event.accepted = true
            soundManager.playNavigation()
            if (themeRoot) themeRoot.toggleCollections()
        }
        else if (event.key === Qt.Key_Up) {
            event.accepted = true
            soundManager.playNavigation()
            if (!moveCurrentIndexUp() && focusManagerRef) focusManagerRef.setFocus("filterSelector")
        }
        else if (event.key === Qt.Key_Down) {
            event.accepted = true
            soundManager.playNavigation()
            moveCurrentIndexDown()
        }
        else if ((themeRoot ? themeRoot.isCancelKey(event) : api.keys.isCancel(event))) {
            if (themeRoot && !themeRoot.showingCollections) {
                event.accepted = true
                soundManager.playNavigation()
                if (focusManagerRef) focusManagerRef.setFocus("filterSelector")
                    return
            }
            if (themeRoot && themeRoot.showingCollections) {
                event.accepted = true
                soundManager.playNavigation()
                if (focusManagerRef) focusManagerRef.setFocus("filterSelector")
            } else {
                if (focusManagerRef && focusManagerRef.handleBack()) event.accepted = true
            }
        }
        else if (event.key === Qt.Key_Left) {
            event.accepted = true
            soundManager.playNavigation()
            moveCurrentIndexLeft()
        }
        else if (event.key === Qt.Key_Right) {
            event.accepted = true
            soundManager.playNavigation()
            moveCurrentIndexRight()
        }
        else if (event.key === Qt.Key_PageUp) {
            event.accepted = true
            var stepUp = horizontalFlow ? rowsActual : columnsActual
            if (currentIndex >= stepUp) currentIndex -= stepUp
        }
        else if (event.key === Qt.Key_PageDown) {
            event.accepted = true
            var stepDown = horizontalFlow ? rowsActual : columnsActual
            if (currentIndex + stepDown < count) currentIndex += stepDown
        }
    }

    function moveCurrentIndexUp() {
        if (count <= 0) return false
            if (horizontalFlow) {
                if (currentIndex % rowsActual === 0) return false
                    currentIndex -= 1
            } else {
                if (currentIndex < columnsActual) return false
                    currentIndex -= columnsActual
            }
            return true
    }

    function moveCurrentIndexDown() {
        if (count <= 0) return
            if (horizontalFlow) {
                if ((currentIndex % rowsActual) < rowsActual - 1 && currentIndex + 1 < count) currentIndex++
            } else {
                if (currentIndex + columnsActual < count) {
                    currentIndex += columnsActual
                } else {
                    var lastRow = Math.floor((count - 1) / columnsActual)
                    if (Math.floor(currentIndex / columnsActual) < lastRow) currentIndex = count - 1
                }
            }
    }

    function moveCurrentIndexLeft() {
        if (count <= 0) return
            if (horizontalFlow) {
                var rowsL = rowsActual
                if (currentIndex >= rowsL) {
                    currentIndex -= rowsL
                } else if (keyNavigationWraps) {
                    var target = (currentIndex % rowsL) + rowsL * Math.floor((count - 1) / rowsL)
                    if (target > count - 1) target -= rowsL
                        currentIndex = Math.max(0, target)
                }
            } else {
                if (currentIndex > 0) currentIndex--
                    else if (keyNavigationWraps) currentIndex = count - 1
            }
    }

    function moveCurrentIndexRight() {
        if (count <= 0) return
            if (horizontalFlow) {
                var rowsR = rowsActual
                var lastCol = Math.floor((count - 1) / rowsR)
                if (Math.floor(currentIndex / rowsR) < lastCol) {
                    currentIndex = Math.min(currentIndex + rowsR, count - 1)
                } else if (keyNavigationWraps) {
                    currentIndex = Math.min(currentIndex % rowsR, count - 1)
                }
            } else {
                if (currentIndex < count - 1) currentIndex++
                    else if (keyNavigationWraps) currentIndex = 0
            }
    }

    Component.onCompleted: {
        if (focusManagerRef) focusManagerRef.gameGridView = this
            this.forceActiveFocus()
    }
}
