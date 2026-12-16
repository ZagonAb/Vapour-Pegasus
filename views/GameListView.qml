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

ListView {
    id: gameListView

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

    readonly property int visibleColumns: themeRoot ? themeRoot.listColumns : 9
    readonly property real gapPx: vpx(themeRoot ? themeRoot.listSpacing : 20)
    readonly property bool smoothScrolling: themeRoot ? themeRoot.listSmoothScroll : true

    readonly property real cardRatio: 265 / 180
    readonly property real maxCellHeight: themeRoot ? themeRoot.listMaxCellHeight : vpx(272)
    readonly property real cellWByColumns: Math.max(vpx(60), (width - (visibleColumns - 1) * gapPx) / visibleColumns)
    readonly property real cellH: Math.min(cellWByColumns * cardRatio, maxCellHeight)
    readonly property real cellW: cellH / cardRatio
    readonly property int minColumns: Math.max(1, Math.floor((width + gapPx) / (maxCellHeight / cardRatio + gapPx)))

    anchors.left: parent.left
    anchors.leftMargin: vpx(40)
    anchors.right: parent.right
    anchors.rightMargin: vpx(40)
    anchors.verticalCenter: parent.verticalCenter
    height: vpx(300)
    orientation: ListView.Horizontal
    spacing: gapPx
    clip: false

    activeFocusOnTab: true
    keyNavigationEnabled: true

    focus: currentView === "home" && focusManagerRef && focusManagerRef.currentFocus === "gameList"

    preferredHighlightBegin: vpx(0)
    preferredHighlightEnd: width - cellW * 0.66
    highlightRangeMode: ListView.ApplyRange
    highlightMoveDuration: smoothScrolling ? 140 : 0
    highlightMoveVelocity: -1
    highlightFollowsCurrentItem: true
    cacheBuffer: Math.ceil(cellW * 2)
    displayMarginBeginning: Math.ceil(cellW)
    displayMarginEnd: Math.ceil(cellW)

    model: currentCollection

    Timer {
        id: relayoutTimer
        interval: 60
        onTriggered: if (gameListView.count > 0) gameListView.positionViewAtIndex(gameListView.currentIndex, ListView.Contain)
    }
    onSpacingChanged: relayoutTimer.restart()
    onVisibleColumnsChanged: relayoutTimer.restart()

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
        width: gameListView.cellW
        height: gameListView.cellH

        property bool isSelected: ListView.isCurrentItem

        scale: isSelected ? 1.1 : 0.9
        z: isSelected ? 10 : 1

        Behavior on scale {
            NumberAnimation { duration: gameListView.smoothScrolling ? 120 : 0; easing.type: Easing.OutCubic }
        }

        GameCard {
            anchors.fill: parent
            anchors.margins: vpx(-7)
            game: modelData
            themeRoot: gameListView.themeRoot
            cardImageSource: gameListView.cardImageSource
            logoOverlayVisible: gameListView.logoOverlayVisible
            asyncImageLoading: gameListView.asyncImageLoading
            imageScaler: gameListView.imageScaler
            accentColor: gameListView.accentColor
            showTitles: gameListView.showTitles
            active: isSelected && gameListView.focus
            compact: false
            cornerRadius: vpx(12)
        }
    }

    Keys.onPressed: {
        if (!event.isAutoRepeat && (themeRoot ? themeRoot.isAcceptKey(event) : api.keys.isAccept(event))) {
            event.accepted = true
            soundManager.playNavigation()
            if (detailsViewRef) detailsViewRef.show()
                if (focusManagerRef) focusManagerRef.switchView("details")
        }
        else if (event.key === Qt.Key_Left) {
            event.accepted = true
            soundManager.playNavigation()
            if (currentIndex > 0) currentIndex--
        }
        else if (event.key === Qt.Key_Right) {
            event.accepted = true
            soundManager.playNavigation()
            if (currentIndex < count - 1) currentIndex++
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
            if (focusManagerRef) focusManagerRef.handleUp()
        }
        else if (event.key === Qt.Key_Down) {
            event.accepted = true
            soundManager.playNavigation()
            if (focusManagerRef) focusManagerRef.handleDown()
        }
        else if ((themeRoot ? themeRoot.isCancelKey(event) : api.keys.isCancel(event))) {
            if (themeRoot && themeRoot.showingCollections) {
                event.accepted = true
                soundManager.playNavigation()
                if (focusManagerRef) focusManagerRef.setFocus("filterSelector")
            } else {
                soundManager.playNavigation()
                if (focusManagerRef && focusManagerRef.handleBack()) event.accepted = true
            }
        }
    }
}
