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

QtObject {
    id: focusManager

    property string currentFocus: "gameList"
    property string currentView: "home"
    property var homeView: null
    property var detailsView: null
    property var gameListView: null
    property var gameGridView: null
    property var filterListView: null
    property var themeRoot: null
    property var topBarItem: null
    property string topBarReturn: "gameList"

    function setFocus(elementName) {
        if (elementName === "topBar" && currentFocus !== "topBar")
            topBarReturn = (currentFocus === "filterSelector") ? "filterSelector" : "gameList"
            currentFocus = elementName

            switch (elementName) {
                case "gameList":
                    var isGridMode = themeRoot ? themeRoot.isGridViewMode : false

                    if (isGridMode && gameGridView) {
                        gameGridView.forceActiveFocus()
                        if (gameListView) gameListView.focus = false
                    } else if (gameListView) {
                        gameListView.forceActiveFocus()
                        if (gameGridView) gameGridView.focus = false
                    }
                    if (filterListView) filterListView.focus = false
                        break

                case "filterSelector":
                    if (filterListView) {
                        filterListView.forceActiveFocus()
                        if (gameListView) gameListView.focus = false
                            if (gameGridView) gameGridView.focus = false
                    }
                    break

                case "topBar":
                    if (topBarItem) {
                        topBarItem.forceActiveFocus()
                        if (gameListView) gameListView.focus = false
                            if (gameGridView) gameGridView.focus = false
                                if (filterListView) filterListView.focus = false
                    }
                    break

                case "details":
                    if (detailsView) {
                        detailsView.forceActiveFocus()
                        if (gameListView) gameListView.focus = false
                            if (gameGridView) gameGridView.focus = false
                                if (filterListView) filterListView.focus = false
                    }
                    break
            }
    }

    function switchView(viewName) {
        currentView = viewName

        if (homeView) homeView.visible = (viewName === "home")
            if (detailsView) detailsView.visible = (viewName === "details")

                if (viewName === "home") {
                    setFocus("gameList")
                } else if (viewName === "details") {
                    setFocus("details")
                }
    }

    function handleBack() {
        if (currentView === "details") {
            switchView("home")
                return true
        }

        if (currentFocus === "filterSelector") {
            setFocus("gameList")
            return true
        }

        return false
    }

    function handleDown() {
        if (currentView === "home") {
            if (currentFocus === "gameList") {
                if (homeView.isGridViewMode) {
                    return false
                }
                setFocus("filterSelector")
                return true
            }
        }
        return false
    }

    function handleUp() {
        if (currentView === "home") {
            if (currentFocus === "filterSelector") {
                var gridMode = themeRoot ? themeRoot.isGridViewMode : false
                setFocus(gridMode ? "topBar" : "gameList")
                return true
            }
            if (currentFocus === "gameList") {
                setFocus("topBar")
                return true
            }
        }
        return false
    }

    onGameListViewChanged: {
        if (gameListView && currentFocus === "gameList") {
            gameListView.focus = true
        }
    }

    onGameGridViewChanged: {
        if (gameGridView && currentFocus === "gameList") {
            gameGridView.focus = true
        }
    }
}
