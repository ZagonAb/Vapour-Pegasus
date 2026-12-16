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
import QtMultimedia 5.15
import SortFilterProxyModel 0.2
import "core"
import "views"
import "components"
import "settings"
import "utils.js" as Utils

FocusScope {
    id: root

    property string currentView: "home"
    property var currentGame: null
    property var currentCollection: api.allGames
    property string collectionFilter: "all"
    property bool showingCollections: false
    property int selectedCollectionIndex: 0
    property var detailsView: detailsViewComponent
    property var videoOverlay: videoOverlayComponent
    property string currentLetter: ""
    property var letterIndex: []
    property bool letterIndexDirty: true
    property var focusManager: focusManager
    property var gameListView: gameViewLoader.item
    property var gameGridView: gameViewLoader.item
    property var favoritesFilter: favoritesFilterModel
    property var mostPlayedFilter: mostPlayedFilterModel
    property var recentlyPlayedFilter: recentlyPlayedFilterModel
    readonly property bool isGridViewMode: viewToggleButton.isGridView
    property bool videoHasBeenStarted: false
    property int topBarIndex: 0
    readonly property bool topBarFocused: focusManager.currentFocus === "topBar"
    property int savedIndex: -1

    property string cardImageLabel: api.memory.has("vis_Card Image") ? api.memory.get("vis_Card Image")
    : (api.memory.has("cardImageSource") ? Utils.cardImageLabelFromKey(api.memory.get("cardImageSource")) : "Background")
    readonly property string cardImageSource: Utils.cardImageKey(cardImageLabel)
    property string cardImageFit: api.memory.has("vis_Card Image Fit") ? api.memory.get("vis_Card Image Fit") : "Crop"
    readonly property int cardImageFitMode: Utils.cardImageFitMode(cardImageFit)
    property bool logoOverlayVisible: api.memory.has("vis_Show Game Logo") ? api.memory.get("vis_Show Game Logo")
    : (api.memory.has("logoOverlayVisible") ? (api.memory.get("logoOverlayVisible") === true || api.memory.get("logoOverlayVisible") === "true") : true)

    property bool showClock: api.memory.has("setting_Show Clock") ? api.memory.get("setting_Show Clock") : false
    property bool showBatteryIcon: api.memory.has("setting_Show Battery Status") ? api.memory.get("setting_Show Battery Status") : false
    property bool showBatteryPercentage: api.memory.has("setting_Show Battery Percentage") ? api.memory.get("setting_Show Battery Percentage") : false
    property bool asyncImageLoading: api.memory.has("setting_Asynchronous image loading *") ? api.memory.get("setting_Asynchronous image loading *") : true
    property string imageScaler: api.memory.has("setting_Image rendering scaler") ? api.memory.get("setting_Image rendering scaler") : "Balanced"

    readonly property real cardResolutionMultiplier: {
        if (imageScaler === "Fast") return 1.0
            if (imageScaler === "High Quality") return 2.0
                return 1.5
    }

    readonly property real backgroundResolutionMultiplier: {
        if (imageScaler === "Fast") return 0.5
            if (imageScaler === "High Quality") return 1.0
                return 0.75
    }

    readonly property var colorSchemes: [
        { name: "Dark", bg: "#0d0d0d", fg: "#ffffff", accent: "#7fffd4", card: "#1a1a1a", muted: "#888888", border: "#444444" },
        { name: "Light", bg: "#f5f5f5", fg: "#222222", accent: "#007acc", card: "#e8e8e8", muted: "#777777", border: "#cccccc" },
        { name: "Blue", bg: "#0a1628", fg: "#ffffff", accent: "#4fc3f7", card: "#1a2a3a", muted: "#7f95ab", border: "#2f4a63" },
        { name: "Red", bg: "#1a0a0a", fg: "#ffffff", accent: "#ff6b6b", card: "#2a1a1a", muted: "#a98080", border: "#4a2a2a" },
        { name: "Glacier", bg: "#e8edf1", fg: "#12181c", accent: "#2f7de1", card: "#d7dee4", muted: "#5c6b78", border: "#b9c5cf" },
        { name: "Grape", bg: "#120c1a", fg: "#f2eaff", accent: "#a06cff", card: "#1e1430", muted: "#9a86b8", border: "#3a2a50" },
        { name: "Forest", bg: "#0c140f", fg: "#eafbf0", accent: "#4cc484", card: "#16221a", muted: "#7fa591", border: "#2a3d31" },
        { name: "Sunset", bg: "#1a1008", fg: "#fff2e6", accent: "#ff8a4c", card: "#2a1c10", muted: "#b89478", border: "#4a3320" },
        { name: "Dracula", bg: "#282a36", fg: "#f8f8f2", accent: "#bd93f9", card: "#343746", muted: "#6272a4", border: "#44475a" },
        { name: "Nord", bg: "#2e3440", fg: "#eceff4", accent: "#88c0d0", card: "#3b4252", muted: "#7b88a1", border: "#4c566a" },
        { name: "Solarized", bg: "#002b36", fg: "#93a1a1", accent: "#2aa198", card: "#073642", muted: "#587075", border: "#0a4652" },
        { name: "Monokai", bg: "#272822", fg: "#f8f8f2", accent: "#a6e22e", card: "#3e3d32", muted: "#928374", border: "#49483e" },
        { name: "Gruvbox", bg: "#282828", fg: "#ebdbb2", accent: "#fe8019", card: "#3c3836", muted: "#a89984", border: "#504945" },
        { name: "OneDark", bg: "#282c34", fg: "#abb2bf", accent: "#61afef", card: "#2c313c", muted: "#6b7280", border: "#3e4451" },
        { name: "Catppuccin", bg: "#1e1e2e", fg: "#cdd6f4", accent: "#cba6f7", card: "#313244", muted: "#7f849c", border: "#45475a" },
        { name: "OLED", bg: "#000000", fg: "#ffffff", accent: "#00e5ff", card: "#0a0a0a", muted: "#707070", border: "#1a1a1a" },
        { name: "Black", bg: "#000000", fg: "#ffffff", accent: "#ffffff", card: "#0a0a0a", muted: "#aaaaaa", border: "#333333" },
        { name: "White", bg: "#ffffff", fg: "#000000", accent: "#000000", card: "#f5f5f5", muted: "#555555", border: "#cccccc" },
        { name: "Night Blue", bg: "#0d1b2a", fg: "#e0e6ed", accent: "#3a86ff", card: "#13273c", muted: "#93a4b8", border: "#2a3f5a" },
        { name: "Crimson", bg: "#1a0000", fg: "#f1e3e4", accent: "#e63946", card: "#2b0a0d", muted: "#c98f92", border: "#4a1f24" },
        { name: "Emerald", bg: "#04120b", fg: "#e7f6ee", accent: "#2ecc71", card: "#0a2318", muted: "#8fc9a8", border: "#1a3d2a" },
        { name: "Neon Purple", bg: "#120318", fg: "#efe3f5", accent: "#c77dff", card: "#220a2e", muted: "#b39ac0", border: "#3d1a4a" },
        { name: "Retro Amber", bg: "#1a1206", fg: "#f3e9d2", accent: "#ffb703", card: "#2b1e08", muted: "#c9ac74", border: "#4a3518" },
        { name: "Ocean Teal", bg: "#031b1e", fg: "#dffbfa", accent: "#14ffec", card: "#062e33", muted: "#7fc9c5", border: "#0f4348" },
        { name: "Sunset Orange", bg: "#1a0f05", fg: "#fbe8d8", accent: "#ff7b25", card: "#2b1a08", muted: "#d1a377", border: "#4a2f14" },
        { name: "Rose Gold", bg: "#1a0e12", fg: "#f7e6e9", accent: "#e8b4bc", card: "#2b171d", muted: "#c99aa1", border: "#4a2a30" },
        { name: "Forest Green", bg: "#07130a", fg: "#e3f3e5", accent: "#4caf50", card: "#0f2415", muted: "#94b899", border: "#1a3a22" },
        { name: "Slate Gray", bg: "#14161a", fg: "#e8ebef", accent: "#8ca0b3", card: "#20232a", muted: "#9aa5b1", border: "#333842" },
        { name: "Cyberpunk Pink", bg: "#0f0018", fg: "#f7e2fb", accent: "#ff2bd6", card: "#1e0330", muted: "#c98ad4", border: "#3a0e52" },
        { name: "Ice White", bg: "#f4f7fa", fg: "#111827", accent: "#2563eb", card: "#ffffff", muted: "#5b6472", border: "#c8d1dc" },
        { name: "Solar Yellow", bg: "#1a1600", fg: "#fff6d6", accent: "#ffd60a", card: "#2b2500", muted: "#cbb35a", border: "#4a3f00" },
        { name: "Deep Indigo", bg: "#080318", fg: "#e6e0fb", accent: "#7c5cff", card: "#12082e", muted: "#a79ad1", border: "#25164a" },
        { name: "Copper", bg: "#180d05", fg: "#f2e1cf", accent: "#c97b3d", card: "#2b1a0d", muted: "#c9a179", border: "#4a2f1a" },
        { name: "Matrix Green", bg: "#010a02", fg: "#d9ffdc", accent: "#39ff14", card: "#051506", muted: "#7fcf85", border: "#0f2a14" },
        { name: "Royal Purple", bg: "#0d0518", fg: "#ece0f8", accent: "#9d4edd", card: "#180a2b", muted: "#b49bc9", border: "#2e1a4a" },
        { name: "Coral Reef", bg: "#170a08", fg: "#fbe4e0", accent: "#ff6f61", card: "#2b1310", muted: "#d19c94", border: "#4a241e" },
        { name: "Steel Blue", bg: "#0b1116", fg: "#dde7ee", accent: "#4a7a96", card: "#141d26", muted: "#8ea3b3", border: "#263a4a" },
        { name: "Golden Hour", bg: "#1a1004", fg: "#fbe9c9", accent: "#f4a300", card: "#2e1c07", muted: "#d1ab6a", border: "#4a3010" },
        { name: "Cherry Blossom", bg: "#fdf2f6", fg: "#3b1f27", accent: "#d6336c", card: "#ffffff", muted: "#8a5468", border: "#d9c4cc" },
        { name: "Graphite", bg: "#0e0e0e", fg: "#e6e6e6", accent: "#b0b0b0", card: "#1a1a1a", muted: "#999999", border: "#333333" },
        { name: "Vampire Red", bg: "#0a0000", fg: "#f0d6d6", accent: "#8b0000", card: "#180404", muted: "#a56b6b", border: "#3a0a0a" },
        { name: "Arctic Ice", bg: "#eaf6fb", fg: "#06283d", accent: "#00b4d8", card: "#ffffff", muted: "#47728c", border: "#b8d4e0" },
        { name: "Lava Flow", bg: "#1a0500", fg: "#ffe1d1", accent: "#ff4500", card: "#2e0a02", muted: "#d1846a", border: "#4a1508" },
        { name: "Mist", bg: "#d6e4e8", fg: "#0f1f28", accent: "#4a7588", card: "#e0ecf0", muted: "#6a8894", border: "#a8bcc6" },
        { name: "Verdant", bg: "#8faa10", fg: "#0f380f", accent: "#2e5a2e", card: "#9cb818", muted: "#4a6820", border: "#6b8c0a" },
        { name: "Willow", bg: "#a4b8a4", fg: "#1e3028", accent: "#496856", card: "#b2c4b2", muted: "#587464", border: "#8aa090" },
        { name: "Lagoon", bg: "#5cb89a", fg: "#0d3326", accent: "#1f7a5c", card: "#6ec4a8", muted: "#2c6250", border: "#309278" },
        { name: "Ember", bg: "#c94420", fg: "#1a0500", accent: "#7a1a00", card: "#d45230", muted: "#5a1400", border: "#9a2c10" }
    ]

    property int colorSchemeIndex: api.memory.has("vis_colorScheme") ? api.memory.get("vis_colorScheme") : 36
    readonly property var currentScheme: colorSchemes[colorSchemeIndex] || colorSchemes[0]

    readonly property color accentColor: currentScheme.accent
    readonly property color bgColor: currentScheme.bg
    readonly property color fgColor: currentScheme.fg
    readonly property color cardColor: currentScheme.card
    readonly property color mutedColor: currentScheme.muted
    readonly property color borderColor: currentScheme.border

    readonly property bool isLightScheme: (0.299 * bgColor.r + 0.587 * bgColor.g + 0.114 * bgColor.b) > 0.8

    readonly property color textUnselectedColor: isLightScheme ? fgColor : "#FFFFFF"

    readonly property bool textShadowEnabled: showBackgroundImage || !isLightScheme

    property bool showBackgroundImage: api.memory.has("vis_Show Background Image on Main Screen") ? api.memory.get("vis_Show Background Image on Main Screen") : false
    property int darkenBackgroundValue: api.memory.has("vis_Darken background") ? api.memory.get("vis_Darken background") : 50
    property int blurBackgroundValue: api.memory.has("vis_Blur background") ? api.memory.get("vis_Blur background") : 50
    readonly property real blurRegionFraction: 0.65
    readonly property real blurFadeEnd: 0.60
    readonly property real blurRadiusScale: 0.32
    property bool showGameTitles: api.memory.has("vis_Show Game Titles") ? api.memory.get("vis_Show Game Titles") : false

    property int fontSizeLarge: api.memory.has("vis_Font Size *") ? api.memory.get("vis_Font Size *") : 22
    property int fontSizeSmall: api.memory.has("vis_Font Size Small *") ? api.memory.get("vis_Font Size Small *") : 18
    property string fontWeightStr: api.memory.has("vis_Font Weight *") ? api.memory.get("vis_Font Weight *") : "Regular"

    FontLoader { id: fontRegular; source: "assets/fonts/Titillium_Web/TitilliumWeb-Regular.ttf" }
    FontLoader { id: fontBold; source: "assets/fonts/Titillium_Web/TitilliumWeb-Bold.ttf" }
    FontLoader { id: fontBlack; source: "assets/fonts/Titillium_Web/TitilliumWeb-Black.ttf" }
    FontLoader { id: fontLight; source: "assets/fonts/Titillium_Web/TitilliumWeb-Light.ttf" }
    FontLoader { id: fontSemiBold; source: "assets/fonts/Titillium_Web/TitilliumWeb-SemiBold.ttf" }

    readonly property string fontFamily: {
        var loader
        switch (fontWeightStr) {
            case "Bold": loader = fontBold; break
            case "Black": loader = fontBlack; break
            case "Light": loader = fontLight; break
            case "SemiBold": loader = fontSemiBold; break
            default: loader = fontRegular
        }
        if (loader && loader.status === FontLoader.Ready && loader.name !== "") return loader.name
            return global.fonts.sans
    }

    readonly property int fontWeightValue: {
        switch (fontWeightStr) {
            case "Bold": return Font.Bold
            case "Black": return Font.Black
            case "Light": return Font.Light
            case "SemiBold": return Font.DemiBold
            default: return Font.Normal
        }
    }

    readonly property int fontWeightEmphasis: {
        switch (fontWeightStr) {
            case "Black": return Font.Black
            case "Light": return Font.Normal
            default: return Font.Bold
        }
    }

    readonly property real fontScaleLarge: fontSizeLarge / 22.0
    readonly property real fontScaleSmall: fontSizeSmall / 18.0

    property bool audioEnabled: api.memory.has("aud_Enable sounds") ? (api.memory.get("aud_Enable sounds") === true || api.memory.get("aud_Enable sounds") === "true") : false
    property int interfaceVolume: api.memory.has("aud_Interface volume") ? api.memory.get("aud_Interface volume") : 70
    property int backgroundVolume: api.memory.has("aud_Background volume") ? api.memory.get("aud_Background volume") : 50
    property int videoVolume: api.memory.has("aud_Video volume") ? api.memory.get("aud_Video volume") : 50

    function updateAudioSetting(key, value) {
        if (key === "Enable sounds") audioEnabled = value;
        else if (key === "Interface volume") interfaceVolume = value;
        else if (key === "Background volume") backgroundVolume = value;
        else if (key === "Video volume") videoVolume = value;
    }

    function layoutClamp(v, lo, hi, def) {
        var n = Number(v)
        if (isNaN(n)) return def
            return Math.max(lo, Math.min(hi, Math.round(n)))
    }

    function layoutStored(view, label) {
        var k = "lay_" + view + "_" + label
        if (api.memory.has(k)) return api.memory.get(k)
            if (view === "grid" && api.memory.has("lay_" + label)) return api.memory.get("lay_" + label)
                return undefined
    }

    function layoutBool(view, label, def) {
        var v = layoutStored(view, label)
        if (v === undefined) return def
            return v === true || v === "true"
    }

    function layoutInt(view, label, lo, hi, def) {
        var v = layoutStored(view, label)
        if (v === undefined) return def
            return layoutClamp(v, lo, hi, def)
    }

    property bool gridHorizontalScroll: layoutBool("grid", "Horizontal Scrolling", false)
    property bool gridSmoothScroll: layoutBool("grid", "Smooth scrolling", true)
    property int gridColumns: layoutInt("grid", "Columns", 1, 10, 6)
    property int gridRows: layoutInt("grid", "Rows", 1, 10, 2)
    property int gridSpacing: layoutInt("grid", "Item spacing", 0, 50, 20)

    property bool listSmoothScroll: layoutBool("list", "Smooth scrolling", true)
    property int listColumns: layoutInt("list", "Columns", 1, 10, 6)
    property int listSpacing: layoutInt("list", "Item spacing", 0, 50, 20)

    function updateLayoutSetting(view, key, value) {
        if (view === "list") {
            if (key === "Smooth scrolling") listSmoothScroll = value;
            else if (key === "Columns") listColumns = value;
            else if (key === "Item spacing") listSpacing = value;
        } else {
            if (key === "Horizontal Scrolling") gridHorizontalScroll = value;
            else if (key === "Smooth scrolling") gridSmoothScroll = value;
            else if (key === "Columns") gridColumns = value;
            else if (key === "Rows") gridRows = value;
            else if (key === "Item spacing") gridSpacing = value;
        }
    }

    readonly property real listDefaultCellH: vpx(245)
    readonly property real listInfoGap: Math.max(vpx(20), root.height / 2 - vpx(25) - vpx(100) - homeColumn.height)
    readonly property real listMinTop: vpx(60)
    readonly property real listBottomLimit: filterContainer.y - vpx(40)
    readonly property real listMaxCellHeight: Math.max(listDefaultCellH, listBottomLimit - listMinTop - homeColumn.height - listInfoGap)
    readonly property real listCellHeight: (!isGridViewMode && gameViewLoader.item && gameViewLoader.item.cellH !== undefined) ? gameViewLoader.item.cellH : listDefaultCellH
    readonly property int listMinColumns: (!isGridViewMode && gameViewLoader.item && gameViewLoader.item.minColumns !== undefined) ? gameViewLoader.item.minColumns : 1
    readonly property real listGroupTop: Math.max(listMinTop, vpx(100) - (listCellHeight - listDefaultCellH) / 2)

    property string buttonPromptsStr: api.memory.has("vis_Button Prompts") ? api.memory.get("vis_Button Prompts") : "Xbox"
    property bool buttonSwapAB: api.memory.has("vis_Swap A/B button prompts") ? (api.memory.get("vis_Swap A/B button prompts") === true || api.memory.get("vis_Swap A/B button prompts") === "true") : false
    readonly property string buttonStyle: buttonPromptsStr.toLowerCase()
    readonly property bool swapActive: buttonSwapAB && buttonStyle !== "keyboard"

    FontLoader { id: promptFont; source: "assets/fonts/promptfont/promptfont.ttf" }
    ButtonGlyphs { id: glyphs; style: root.buttonStyle; swapAB: root.buttonSwapAB }

    function glyphText(token) { return glyphs.glyph(token).t }
    function glyphFont(token) { return glyphs.glyph(token).icon ? promptFont.name : fontFamily }

    function isAcceptKey(event) { return swapActive ? api.keys.isCancel(event) : api.keys.isAccept(event) }
    function isCancelKey(event) { return swapActive ? api.keys.isAccept(event) : api.keys.isCancel(event) }
    function isDetailsKey(event) { return swapActive ? api.keys.isFilters(event) : api.keys.isDetails(event) }
    function isFiltersKey(event) { return swapActive ? api.keys.isDetails(event) : api.keys.isFilters(event) }

    function restoreFocus() {
        root.forceActiveFocus()
        if (currentView === "details") focusManager.setFocus("details")
            else if (focusManager.currentFocus === "topBar") focusManager.setFocus("topBar")
                else focusManager.setFocus(focusManager.currentFocus === "filterSelector" ? "filterSelector" : "gameList")
    }

    function updateGeneralSetting(key, value) {
        if (key === "Show Clock") showClock = value;
        else if (key === "Show Battery Status") showBatteryIcon = value;
        else if (key === "Show Battery Percentage") showBatteryPercentage = value;
        else if (key === "Asynchronous image loading *") asyncImageLoading = value;
        else if (key === "Image rendering scaler") imageScaler = value;
    }

    function updateVisualSetting(key, value) {
        if (key === "Color Scheme") colorSchemeIndex = value;
        else if (key === "Show Background Image on Main Screen") showBackgroundImage = value;
        else if (key === "Darken background") darkenBackgroundValue = value;
        else if (key === "Blur background") blurBackgroundValue = value;
        else if (key === "Show Game Titles") showGameTitles = value;
        else if (key === "Card Image") cardImageLabel = value;
        else if (key === "Card Image Fit") cardImageFit = value;
        else if (key === "Show Game Logo") logoOverlayVisible = value;
        else if (key === "Font Size *") fontSizeLarge = value;
        else if (key === "Font Size Small *") fontSizeSmall = value;
        else if (key === "Font Weight *") fontWeightStr = value;
        else if (key === "Button Prompts") buttonPromptsStr = value;
        else if (key === "Swap A/B button prompts") buttonSwapAB = value;
    }

    function migrateCardSettings() {
        var canUnset = typeof api.memory.unset === "function"
        if (api.memory.has("cardImageSource")) {
            if (!api.memory.has("vis_Card Image"))
                api.memory.set("vis_Card Image", Utils.cardImageLabelFromKey(api.memory.get("cardImageSource")))
                if (canUnset) api.memory.unset("cardImageSource")
        }
        if (api.memory.has("logoOverlayVisible")) {
            if (!api.memory.has("vis_Show Game Logo"))
                api.memory.set("vis_Show Game Logo", api.memory.get("logoOverlayVisible") === true || api.memory.get("logoOverlayVisible") === "true")
                if (canUnset) api.memory.unset("logoOverlayVisible")
        }
    }

    property int batteryLevel: 0
    property bool isCharging: false
    property bool hasBattery: false

    function pollBattery() {
        var pct = api.device.batteryPercent;
        if (!isNaN(pct)) {
            hasBattery = true;
            batteryLevel = Math.round(pct * 100);
            isCharging = api.device.batteryCharging;
        } else {
            hasBattery = false;
        }
    }

    Connections {
        target: api.device
        function onBatteryChargingChanged() { root.pollBattery() }
        function onBatteryPercentChanged() { root.pollBattery() }
    }

    Timer {
        interval: 1000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.pollBattery()
    }

    SoundEffects {
        id: soundManager
        soundsEnabled: root.audioEnabled
        interfaceVolume: root.interfaceVolume / 100.0
        backgroundVolume: root.backgroundVolume / 100.0
        musicDucked: videoOverlayComponent.isPlaying && !videoOverlayComponent.isMuted && root.videoVolume > 0
    }
    FavoritesFilter { id: favoritesFilterModel }
    MostPlayedFilter { id: mostPlayedFilterModel }
    RecentlyPlayedFilter { id: recentlyPlayedFilterModel }

    FocusManager {
        id: focusManager
        homeView: homeView
        detailsView: detailsViewComponent
        gameListView: gameViewLoader.item
        filterListView: unifiedFilterListView
        gameGridView: gameViewLoader.item
        themeRoot: root
        topBarItem: topBarNav
    }

    Component.onCompleted: {
        migrateCardSettings()
        if (api.allGames.count > 0) {
            currentGame = api.allGames.get(0)
        }
        pollBattery()
    }

    function ensureLetterIndex() {
        if (letterIndexDirty) {
            buildLetterIndex()
            letterIndexDirty = false
        }
    }

    onCurrentCollectionChanged: letterIndexDirty = true

    Connections {
        target: root.currentCollection
        ignoreUnknownSignals: true
        function onCountChanged() { root.letterIndexDirty = true }
    }

    function buildLetterIndex() {
        letterIndex = []
        if (!currentCollection) return
            var letters = {}
            for (var i = 0; i < currentCollection.count; i++) {
                var game = currentCollection.get(i)
                var title = game.sortBy || game.title || ""
                var firstChar = title.charAt(0).toUpperCase()
                if (!letters[firstChar]) letters[firstChar] = i
            }
            var sortedLetters = Object.keys(letters).sort()
            for (var j = 0; j < sortedLetters.length; j++) {
                letterIndex.push({ letter: sortedLetters[j], index: letters[sortedLetters[j]] })
            }
    }

    function jumpToNextLetter() {
        ensureLetterIndex()
        if (letterIndex.length === 0 || !gameListView) return
            var currentIndex = gameListView.currentIndex
            for (var i = 0; i < letterIndex.length; i++) {
                if (letterIndex[i].index > currentIndex) {
                    gameListView.currentIndex = letterIndex[i].index
                    currentLetter = letterIndex[i].letter
                    letterTimer.restart()
                    return
                }
            }
            gameListView.currentIndex = letterIndex[0].index
            currentLetter = letterIndex[0].letter
            letterTimer.restart()
    }

    function jumpToPrevLetter() {
        ensureLetterIndex()
        if (letterIndex.length === 0 || !gameListView) return
            var currentIndex = gameListView.currentIndex
            for (var i = letterIndex.length - 1; i >= 0; i--) {
                if (letterIndex[i].index < currentIndex) {
                    gameListView.currentIndex = letterIndex[i].index
                    currentLetter = letterIndex[i].letter
                    letterTimer.restart()
                    return
                }
            }
            gameListView.currentIndex = letterIndex[letterIndex.length - 1].index
            currentLetter = letterIndex[letterIndex.length - 1].letter
            letterTimer.restart()
    }

    function resetFilterToAll() {
        showingCollections = false
        unifiedFilterListView.currentIndex = 0
        Utils.updateFilter(0, root)
        if (gameViewLoader.item) gameViewLoader.item.currentIndex = 0
    }

    function enterCollections() {
        showingCollections = true
        unifiedFilterListView.currentIndex = 0
        if (api.collections.count > 0) {
            currentCollection = api.collections.get(0).games
            if (currentCollection.count > 0) currentGame = currentCollection.get(0)
        }
        if (gameViewLoader.item) gameViewLoader.item.currentIndex = 0
    }

    function exitCollections() { resetFilterToAll() }
    function toggleCollections() { showingCollections ? exitCollections() : enterCollections() }

    function toggleViewMode() {
        var newMode = viewToggleButton.isGridView ? 'list' : 'grid'
        savedIndex = gameViewLoader.item ? gameViewLoader.item.currentIndex : -1
        api.memory.set('viewMode', newMode)
        viewToggleButton.isGridView = (newMode === 'grid')
        if (focusManager.currentFocus !== "topBar") focusManager.setFocus("gameList")
    }

    function validateCurrentFilter() {
        if (!showingCollections && !Utils.hasFilterGames(unifiedFilterListView.currentIndex, api, root)) {
            resetFilterToAll()
        }
    }

    function checkVideoState() {
        if (!videoOverlayComponent.isPlaying && videoOverlayComponent.opacity === 0) {
            videoHasBeenStarted = false
        }
    }

    function updateBackgroundOpacity() {
        var vis = backgroundContainer.visibleImage
        var hide = (currentView === "details" && videoOverlayComponent.isFullscreen)
        backgroundImage1.opacity = (!hide && vis === backgroundImage1) ? 1 : 0
        backgroundImage2.opacity = (!hide && vis === backgroundImage2) ? 1 : 0
        backgroundContainer.startTransition()
    }

    Rectangle {
        id: allOverlay
        anchors.fill: parent
        color: "transparent"

        Item {
            id: backgroundContainer
            anchors.fill: parent

            ScreenBackground {
                anchors.fill: parent
                visible: !root.showBackgroundImage
                bgColor: root.bgColor
                accentColor: root.accentColor
            }

            Image {
                id: backgroundImage1
                anchors.fill: parent
                fillMode: Image.PreserveAspectCrop
                asynchronous: root.asyncImageLoading
                sourceSize.width: Math.ceil(width * root.backgroundResolutionMultiplier)
                opacity: 0
                visible: root.showBackgroundImage && opacity > 0

                Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.InOutQuad } }
            }

            Image {
                id: backgroundImage2
                anchors.fill: parent
                fillMode: Image.PreserveAspectCrop
                asynchronous: root.asyncImageLoading
                sourceSize.width: Math.ceil(width * root.backgroundResolutionMultiplier)
                opacity: 0
                visible: root.showBackgroundImage && opacity > 0

                Behavior on opacity { NumberAnimation { duration: 300; easing.type: Easing.InOutQuad } }
            }

            property var visibleImage: null
            property var loadingImage: null
            property string requestedSource: ""
            property string shownSource: ""
            property bool transitioning: false

            property string targetSource: {
                if (currentGame && currentGame.assets) {
                    if (currentGame.assets.background && currentGame.assets.background !== "") return currentGame.assets.background
                        if (currentGame.assets.screenshot && currentGame.assets.screenshot !== "") return currentGame.assets.screenshot
                }
                return ""
            }

            onTargetSourceChanged: backgroundDebounce.restart()

            Timer {
                id: backgroundDebounce
                interval: 130
                onTriggered: backgroundContainer.applyTarget()
            }

            Timer {
                id: transitionTimer
                interval: 450
                onTriggered: {
                    backgroundContainer.transitioning = false
                    backgroundSource.scheduleUpdate()
                }
            }

            function startTransition() {
                transitioning = true
                transitionTimer.restart()
            }

            function clearBackground() {
                loadingImage = null
                shownSource = requestedSource
                if (visibleImage) visibleImage.opacity = 0
                    visibleImage = null
                    startTransition()
            }

            function applyTarget() {
                var src = targetSource
                if (src === shownSource) {
                    loadingImage = null
                    return
                }
                requestedSource = src
                if (src === "") {
                    clearBackground()
                    return
                }
                var img = (visibleImage === backgroundImage1) ? backgroundImage2 : backgroundImage1
                loadingImage = img
                img.source = src
                if (img.status === Image.Ready) finishLoad(img)
            }

            function finishLoad(img) {
                if (img !== loadingImage) return
                    if (img.status === Image.Error) { clearBackground(); return }
                    if (img.status !== Image.Ready) return

                        loadingImage = null
                        var old = visibleImage
                        visibleImage = img
                        shownSource = requestedSource
                        img.opacity = (currentView === "details" && videoOverlayComponent.isFullscreen) ? 0 : 1
                        if (old && old !== img) old.opacity = 0
                            startTransition()
            }

            Connections {
                target: backgroundImage1
                function onStatusChanged() { backgroundContainer.finishLoad(backgroundImage1) }
            }

            Connections {
                target: backgroundImage2
                function onStatusChanged() { backgroundContainer.finishLoad(backgroundImage2) }
            }

            Connections {
                target: root
                function onCurrentViewChanged() {
                    if (currentView !== "details") videoHasBeenStarted = false
                        updateBackgroundOpacity()
                }
            }

            Connections {
                target: videoOverlayComponent
                function onIsFullscreenChanged() { updateBackgroundOpacity() }
            }

            Connections {
                target: videoOverlayComponent
                function onVideoFinished() { videoHasBeenStarted = false }
            }
        }

        VideoOverlay {
            id: videoOverlayComponent
            baseVolume: root.videoVolume / 100.0
            currentGame: root.currentView === "details" ? root.currentGame : null
            z: 3
        }

        Connections {
            target: videoOverlayComponent
            function onIsPlayingChanged() {
                if (videoOverlayComponent.isPlaying) videoHasBeenStarted = true
                    else Qt.callLater(checkVideoState)
            }
        }

        Connections {
            target: videoOverlayComponent
            function onOpacityChanged() {
                if (videoOverlayComponent.opacity === 0) videoHasBeenStarted = false
            }
        }

        Item {
            id: blurOverlayContainer
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: parent.height * root.blurRegionFraction
            z: 2
            opacity: videoOverlayComponent.isFullscreen ? 0 : 1
            visible: opacity > 0 && root.showBackgroundImage

            Behavior on opacity { NumberAnimation { duration: 300; easing.type: Easing.InOutQuad } }

            onVisibleChanged: if (visible) backgroundSource.scheduleUpdate()

            Connections {
                target: root
                function onBlurBackgroundValueChanged() { backgroundSource.scheduleUpdate() }
            }

            ShaderEffectSource {
                id: backgroundSource
                anchors.fill: parent
                sourceItem: backgroundContainer
                sourceRect: Qt.rect(0, parent.parent.height * (1 - root.blurRegionFraction), parent.parent.width, parent.parent.height * root.blurRegionFraction)
                textureSize: Qt.size(Math.max(1, Math.round(parent.parent.width * 0.25)), Math.max(1, Math.round(parent.parent.height * root.blurRegionFraction * 0.25)))
                hideSource: false
                live: blurOverlayContainer.visible && backgroundContainer.transitioning
                visible: false
            }

            FastBlur {
                id: backgroundBlur
                anchors.fill: parent
                source: backgroundSource
                radius: blurOverlayContainer.visible ? Math.min(64, root.blurBackgroundValue * root.blurRadiusScale) : 0
                cached: true
                opacity: 1
                visible: root.blurBackgroundValue > 0

                layer.enabled: true
                layer.effect: ShaderEffect {
                    property real fadeEnd: (root.blurFadeEnd - (1.0 - root.blurRegionFraction)) / root.blurRegionFraction
                    fragmentShader: "
                    varying highp vec2 qt_TexCoord0;
                    uniform lowp sampler2D source;
                    uniform lowp float qt_Opacity;
                    uniform highp float fadeEnd;
                    void main() {
                    highp float a = smoothstep(0.0, fadeEnd, qt_TexCoord0.y);
                    gl_FragColor = texture2D(source, qt_TexCoord0) * (a * qt_Opacity);
                }"
                }
            }

            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#00000000" }
                    GradientStop { position: (0.5 - (1.0 - root.blurRegionFraction)) / root.blurRegionFraction; color: "#00000000" }
                    GradientStop { position: (0.9 - (1.0 - root.blurRegionFraction)) / root.blurRegionFraction; color: "#FF000000" }
                    GradientStop { position: 1.0; color: "black" }
                }
            }
        }

        Rectangle {
            anchors.fill: parent
            z: 2.5
            color: "black"
            opacity: root.darkenBackgroundValue / 100.0
        }

        Loader {
            id: gradientOverlayLoader
            anchors.fill: parent
            z: 3
            active: currentView === "details" && !videoOverlayComponent.isFullscreen

            sourceComponent: Rectangle {
                anchors.fill: parent
                opacity: 0
                Component.onCompleted: opacity = 1
                Behavior on opacity { NumberAnimation { duration: 300; easing.type: Easing.InOutQuad } }
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#00000000" }
                    GradientStop { position: 0.8; color: "#FF000000" }
                    GradientStop { position: 1.0; color: "black" }
                }
            }
        }
    }

    DetailsView {
        id: detailsViewComponent
        currentGame: root.currentView === "details" ? root.currentGame : null
        themeRoot: root
        focusManager: focusManager
    }

    Rectangle {
        id: topBar
        width: parent.width
        height: vpx(50)
        color: "transparent"
        anchors.top: parent.top
        z: 10

        Item {
            id: topBarNav
            Keys.onPressed: {
                if (event.key === Qt.Key_Left) {
                    event.accepted = true
                    if (root.topBarIndex > 0) { soundManager.playNavigation(); root.topBarIndex-- }
                }
                else if (event.key === Qt.Key_Right) {
                    event.accepted = true
                    if (root.topBarIndex < 1) { soundManager.playNavigation(); root.topBarIndex++ }
                }
                else if (event.key === Qt.Key_Up) {
                    event.accepted = true
                }
                else if (event.key === Qt.Key_Down || root.isCancelKey(event)) {
                    event.accepted = true
                    soundManager.playNavigation()
                    focusManager.setFocus(focusManager.topBarReturn)
                }
                else if (!event.isAutoRepeat && root.isAcceptKey(event)) {
                    event.accepted = true
                    soundManager.playNavigation()
                    if (root.topBarIndex === 0) root.toggleViewMode()
                        else configLoader.active = !configLoader.active
                }
            }
        }

        Row {
            id: contentRow
            anchors.right: parent.right
            anchors.rightMargin: vpx(30)
            anchors.verticalCenter: parent.verticalCenter
            spacing: vpx(15)

            Rectangle {
                id: viewToggleButton
                width: vpx(40)
                height: vpx(40)
                radius: vpx(4)
                color: "transparent"

                property bool isGridView: {
                    if (api.memory.has('viewMode')) return api.memory.get('viewMode') === 'grid'
                        return false
                }

                property bool hovered: false
                Behavior on color { ColorAnimation { duration: 150 } }

                Rectangle {
                    anchors.fill: parent
                    radius: parent.radius
                    color: "#26FFFFFF"
                    border.width: vpx(2)
                    border.color: root.accentColor
                    visible: root.topBarFocused && root.topBarIndex === 0
                }

                Image {
                    id: viewIcon
                    anchors.centerIn: parent
                    width: vpx(24)
                    height: vpx(24)
                    source: viewToggleButton.isGridView ? "assets/icons/listview.svg" : "assets/icons/gridview.svg"
                    fillMode: Image.PreserveAspectFit
                    asynchronous: root.asyncImageLoading
                    mipmap: true
                    layer.enabled: true
                    layer.effect: DropShadow {
                        horizontalOffset: 0
                        verticalOffset: 0
                        radius: vpx(8)
                        samples: 17
                        color: "#80000000"
                        spread: 0.2
                    }
                }

                Text {
                    anchors.centerIn: parent
                    text: viewToggleButton.isGridView ? "L" : "G"
                    font.pixelSize: vpx(18)
                    font.family: root.fontFamily
                    font.weight: root.fontWeightEmphasis
                    color: "#FFFFFF"
                    visible: viewIcon.status !== Image.Ready
                    layer.enabled: true
                    layer.effect: DropShadow {
                        horizontalOffset: 0
                        verticalOffset: 0
                        radius: vpx(8)
                        samples: 17
                        color: "#80000000"
                        spread: 0.2
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: {
                        viewToggleButton.hovered = true
                        viewToggleButton.color = "#20333333"
                    }
                    onExited: {
                        viewToggleButton.hovered = false
                        viewToggleButton.color = "transparent"
                    }
                    onClicked: root.toggleViewMode()
                }
            }

            Item {
                id: pegasusLogoButton
                width: vpx(36)
                height: vpx(36)
                anchors.verticalCenter: parent.verticalCenter

                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width + vpx(8); height: parent.height + vpx(8)
                    radius: vpx(6)
                    color: "#26FFFFFF"
                    border.width: vpx(2)
                    border.color: root.accentColor
                    visible: root.topBarFocused && root.topBarIndex === 1
                }

                Image {
                    id: pegasusLogo
                    anchors.fill: parent
                    source: "assets/icons/pegasus.png"
                    fillMode: Image.PreserveAspectFit
                    asynchronous: root.asyncImageLoading
                    mipmap: true
                    opacity: configLoader.active ? 0.6 : 1.0
                    Behavior on opacity { NumberAnimation { duration: 150 } }
                    layer.enabled: true
                    layer.effect: DropShadow {
                        horizontalOffset: 0; verticalOffset: 0
                        radius: vpx(12); samples: 25
                        color: "#80000000"; spread: 0.3
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: configLoader.active = !configLoader.active
                }
            }

            Text {
                id: timeText
                visible: root.showClock
                anchors.verticalCenter: parent.verticalCenter
                font.pixelSize: vpx(18)
                font.family: root.fontFamily
                font.weight: root.fontWeightValue
                color: "#FFFFFF"
                text: Qt.formatTime(new Date(), "hh:mm")
                layer.enabled: true
                layer.effect: DropShadow {
                    horizontalOffset: 0
                    verticalOffset: 0
                    radius: vpx(12)
                    samples: 25
                    color: "#80000000"
                    spread: 0.3
                }

                Timer {
                    interval: 1000
                    running: true
                    repeat: true
                    onTriggered: timeText.text = Qt.formatTime(new Date(), "hh:mm")
                }
            }

            Text {
                id: batteryPercentText
                visible: root.showBatteryPercentage && root.hasBattery
                anchors.verticalCenter: parent.verticalCenter
                font.pixelSize: vpx(18)
                font.family: root.fontFamily
                font.weight: root.fontWeightValue
                color: "#FFFFFF"
                text: root.batteryLevel + "%"
                layer.enabled: true
                layer.effect: DropShadow {
                    horizontalOffset: 0
                    verticalOffset: 0
                    radius: vpx(12)
                    samples: 25
                    color: "#80000000"
                    spread: 0.3
                }
            }

            Image {
                id: batteryIcon
                visible: root.showBatteryIcon
                anchors.verticalCenter: parent.verticalCenter
                width: vpx(24)
                height: vpx(24)
                fillMode: Image.PreserveAspectFit
                smooth: true
                sourceSize.width: vpx(24)
                sourceSize.height: vpx(24)

                readonly property int iconIndex: {
                    if (root.isCharging) return Math.min(10, Math.round(root.batteryLevel / 10));
                    return Math.min(9, Math.floor(root.batteryLevel / 10));
                }

                property bool loadFailed: false
                source: {
                    if (loadFailed || !root.hasBattery) return "assets/icons/no_battery.svg";
                    if (root.isCharging) return "assets/icons/battery/charging/fluent--battery-charge-" + iconIndex + "-20-regular.svg";
                    return "assets/icons/battery/not-charging/fluent--battery-" + iconIndex + "-20-regular.svg";
                }

                onIconIndexChanged: loadFailed = false
                onStatusChanged: if (status === Image.Error) loadFailed = true

                layer.enabled: true
                layer.effect: ColorOverlay { color: "#FFFFFF" }
            }
        }
    }

    Item {
        id: homeView
        anchors.fill: parent
        visible: currentView === "home"

        Column {
            id: homeColumn
            anchors.left: parent.left
            anchors.leftMargin: vpx(60)
            anchors.top: parent.top
            anchors.topMargin: root.listGroupTop
            spacing: vpx(20)
            width: parent.width - vpx(120)
            opacity: isGridViewMode ? 0 : 1
            visible: opacity > 0
            z: 5
            Behavior on opacity { NumberAnimation { duration: 100 } }

            Item {
                width: vpx(400)
                height: vpx(150)

                readonly property var game: {
                    if (!currentGame) return null
                        if (showingCollections && currentCollection && gameListView && gameListView.currentIndex >= 0 && gameListView.currentIndex < currentCollection.count) {
                            return currentCollection.get(gameListView.currentIndex)
                        }
                        return currentGame
                }

                Image {
                    id: gameLogo
                    anchors.centerIn: parent
                    source: parent.game ? parent.game.assets.logo : ""
                    fillMode: Image.PreserveAspectFit
                    width: Math.min(implicitWidth, parent.width)
                    height: Math.min(implicitHeight, parent.height)
                    asynchronous: root.asyncImageLoading
                    visible: status === Image.Ready && source !== ""
                }

                Text {
                    id: gameTitle
                    anchors.centerIn: parent
                    text: parent.game ? (parent.game.title || "") : ""
                    font.pixelSize: vpx(root.fontSizeLarge * 1.6)
                    font.family: root.fontFamily
                    font.weight: root.fontWeightEmphasis
                    color: "#FFFFFF"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    wrapMode: Text.Wrap
                    width: parent.width
                    maximumLineCount: 2
                    elide: Text.ElideRight
                    visible: gameLogo.status !== Image.Ready || gameLogo.source === ""
                }
            }

            Row {
                spacing: vpx(30)
                height: vpx(24)

                readonly property string displayTitle: {
                    if (showingCollections) {
                        if (currentCollection && currentCollection.count > 0 && gameListView && gameListView.currentIndex >= 0 && gameListView.currentIndex < currentCollection.count) {
                            var game = currentCollection.get(gameListView.currentIndex)
                            return game ? (Utils.cleanGameTitle(game.title) || "Unknown") : "No games"
                        }
                        return "No games"
                    }
                    if (currentGame && collectionFilter !== "all") return Utils.getCollectionName(currentGame)
                        return "All Games"
                }

                Text {
                    text: parent.displayTitle
                    font.pixelSize: vpx(root.fontSizeSmall)
                    font.family: root.fontFamily
                    font.weight: root.fontWeightValue
                    color: "white"
                    verticalAlignment: Text.AlignVCenter
                    height: parent.height
                    layer.enabled: true
                    layer.effect: DropShadow {
                        horizontalOffset: 0; verticalOffset: vpx(1)
                        radius: vpx(6); samples: 13
                        color: "#CC000000"; spread: 0.1
                    }
                }

                Text {
                    text: currentGame && currentGame.releaseYear > 0 ? currentGame.releaseYear : ""
                    font.pixelSize: vpx(root.fontSizeSmall)
                    font.family: root.fontFamily
                    font.weight: root.fontWeightValue
                    color: "white"
                    visible: currentGame && currentGame.releaseYear > 0
                    verticalAlignment: Text.AlignVCenter
                    height: parent.height
                    layer.enabled: true
                    layer.effect: DropShadow {
                        horizontalOffset: 0; verticalOffset: vpx(1)
                        radius: vpx(6); samples: 13
                        color: "#CC000000"; spread: 0.1
                    }
                }

                Row {
                    id: ratingRow
                    spacing: vpx(2)
                    visible: currentGame && currentGame.rating > 0
                    height: parent.height

                    readonly property real ratingValue: currentGame ? currentGame.rating : 0
                    readonly property int fullStars: Math.floor(ratingValue * 5)
                    readonly property bool hasHalfStar: (ratingValue * 5 - fullStars) >= 0.5
                    readonly property int emptyStars: 5 - fullStars - (hasHalfStar ? 1 : 0)

                    layer.enabled: visible
                    layer.effect: DropShadow {
                        horizontalOffset: 0; verticalOffset: vpx(1)
                        radius: vpx(6); samples: 13
                        color: "#CC000000"; spread: 0.1
                    }

                    Repeater {
                        model: 5
                        delegate: Image {
                            width: vpx(20); height: vpx(20)
                            y: (ratingRow.height - height) / 2
                            fillMode: Image.PreserveAspectFit
                            asynchronous: root.asyncImageLoading
                            mipmap: true
                            source: index < ratingRow.fullStars ? "assets/icons/star1.png" : (index === ratingRow.fullStars && ratingRow.hasHalfStar ? "assets/icons/star05.png" : "assets/icons/star0.png")
                        }
                    }
                }

                Row {
                    id: playersRow
                    spacing: vpx(5)
                    visible: currentGame && currentGame.players > 1
                    height: parent.height

                    readonly property int count: currentGame ? currentGame.players : 1
                    readonly property var iconMap: {
                        var map = {}
                        map[1] = ["2.svg"]; map[2] = ["2.svg"]; map[3] = ["3.svg"]
                        map[4] = ["1.svg", "3.svg"]; map[5] = ["2.svg", "3.svg"]; map[6] = ["3.svg", "3.svg"]
                        map[7] = ["3.svg", "3.svg", "2.svg"]; map[8] = ["3.svg", "3.svg", "3.svg"]
                        return map
                    }

                    layer.enabled: visible
                    layer.effect: DropShadow {
                        horizontalOffset: 0; verticalOffset: vpx(1)
                        radius: vpx(6); samples: 13
                        color: "#CC000000"; spread: 0.1
                    }

                    Repeater {
                        model: playersRow.count <= 8 && playersRow.iconMap[playersRow.count] ? playersRow.iconMap[playersRow.count] : []
                        delegate: Image {
                            width: vpx(25); height: vpx(25)
                            y: (playersRow.height - height) / 2
                            fillMode: Image.PreserveAspectFit
                            asynchronous: root.asyncImageLoading
                            mipmap: true
                            source: "assets/icons/" + modelData
                        }
                    }

                    Row {
                        spacing: vpx(2)
                        visible: playersRow.count > 8
                        Image {
                            width: vpx(25); height: vpx(25)
                            y: (parent.height - height) / 2
                            fillMode: Image.PreserveAspectFit
                            asynchronous: root.asyncImageLoading
                            mipmap: true
                            source: "assets/icons/3.svg"
                        }
                        Text {
                            text: playersRow.count
                            font.pixelSize: vpx(root.fontSizeSmall)
                            font.family: root.fontFamily
                            font.weight: root.fontWeightValue
                            color: "white"
                            verticalAlignment: Text.AlignVCenter
                            height: parent.height
                        }
                    }
                }
            }
        }

        Loader {
            id: gameViewLoader
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: isGridViewMode ? filterContainer.bottom : parent.top
            anchors.topMargin: isGridViewMode ? vpx(20) : (root.listGroupTop + homeColumn.height + root.listInfoGap)
            anchors.bottom: isGridViewMode ? keyHints.top : undefined
            anchors.bottomMargin: isGridViewMode ? vpx(10) : undefined
            height: isGridViewMode ? undefined : (root.listCellHeight + vpx(14))
            active: true
            z: 4
            sourceComponent: viewToggleButton.isGridView ? gridViewComponent : listViewComponent

            onLoaded: {
                if (item) {
                    item.anchors.fill = item.parent
                    if (viewToggleButton.isGridView) {
                        focusManager.gameGridView = item
                        focusManager.gameListView = null
                    } else {
                        focusManager.gameListView = item
                        focusManager.gameGridView = null
                    }
                    if (root.savedIndex >= 0) {
                        item.currentIndex = Math.min(root.savedIndex, Math.max(item.count - 1, 0))
                        root.savedIndex = -1
                    }
                    if (currentView === "home" && focusManager.currentFocus === "gameList") {
                        item.forceActiveFocus()
                    }
                }
            }
        }

        Component {
            id: listViewComponent
            GameListView {
                currentCollection: root.currentCollection
                currentGameRef: root.currentGame
                showingCollections: root.showingCollections
                focusManagerRef: focusManager
                detailsViewRef: detailsViewComponent
                currentView: root.currentView
                themeRoot: root
                cardImageSource: root.cardImageSource
                logoOverlayVisible: root.logoOverlayVisible
                asyncImageLoading: root.asyncImageLoading
                imageScaler: root.imageScaler
                accentColor: root.accentColor
                showTitles: root.showGameTitles

                onGameChanged: root.currentGame = game
                onFilterValidationRequested: root.validateCurrentFilter()
                Component.onCompleted: {
                    focusManager.gameListView = this
                    focusManager.gameGridView = null
                }
            }
        }

        Component {
            id: gridViewComponent
            GameGridView {
                currentCollection: root.currentCollection
                currentGameRef: root.currentGame
                showingCollections: root.showingCollections
                focusManagerRef: focusManager
                detailsViewRef: detailsViewComponent
                currentView: root.currentView
                themeRoot: root
                cardImageSource: root.cardImageSource
                logoOverlayVisible: root.logoOverlayVisible
                asyncImageLoading: root.asyncImageLoading
                imageScaler: root.imageScaler
                accentColor: root.accentColor
                showTitles: root.showGameTitles

                onGameChanged: root.currentGame = game
                onFilterValidationRequested: root.validateCurrentFilter()
                Component.onCompleted: {
                    focusManager.gameGridView = this
                    focusManager.gameListView = null
                }
            }
        }

        Item {
            id: filterContainer
            width: showingCollections ? root.width * 0.8 : Math.min(parent.width - vpx(120), vpx(800))
            height: vpx(50)
            z: 6
            x: showingCollections ? (parent.width - width) / 2 : (parent.width - width) / 2 + vpx(60)
            y: isGridViewMode ? (topBar.height - vpx(20)) : (parent.height - keyHints.height - vpx(82))

            ListView {
                id: unifiedFilterListView
                objectName: "unifiedFilterListView"
                anchors.centerIn: parent
                width: showingCollections ? parent.width : vpx(800)
                height: vpx(50)
                orientation: ListView.Horizontal
                spacing: vpx(30)
                focus: currentView === "home" && focusManager.currentFocus === "filterSelector"
                visible: currentView === "home"
                clip: showingCollections
                interactive: false
                highlightMoveDuration: 250
                highlightFollowsCurrentItem: true
                highlightRangeMode: showingCollections ? ListView.ApplyRange : ListView.NoHighlightRange
                preferredHighlightBegin: showingCollections ? width * 0.2 : 0
                preferredHighlightEnd: showingCollections ? width * 0.8 : width

                property var currentModel: showingCollections ? api.collections : filterModel
                property var filterModel: ["All", "Favorites", "Most Played", "Recently Played", "Collections"]
                property var focusManagerRef: focusManager

                model: currentModel

                Rectangle {
                    id: slidingIndicator
                    height: vpx(40)
                    radius: vpx(8)
                    color: root.accentColor
                    visible: !showingCollections && unifiedFilterListView.focus
                    z: -1
                    Behavior on x { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
                    Behavior on width { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
                    Behavior on opacity { NumberAnimation { duration: 200 } }

                    function updatePosition() {
                        if (unifiedFilterListView.currentItem) {
                            var item = unifiedFilterListView.currentItem
                            var mappedPos = item.mapToItem(unifiedFilterListView, 0, 0)
                            slidingIndicator.x = mappedPos.x
                            slidingIndicator.width = item.width
                            slidingIndicator.y = (unifiedFilterListView.height - slidingIndicator.height) / 2
                        }
                    }
                    Component.onCompleted: updatePosition()
                }

                Rectangle {
                    id: bottomLineIndicator
                    height: vpx(2)
                    radius: vpx(1)
                    color: root.accentColor
                    visible: !showingCollections && !unifiedFilterListView.focus
                    opacity: 0.7
                    z: -1
                    Behavior on x { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
                    Behavior on width { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }

                    function updatePosition() {
                        if (unifiedFilterListView.currentItem) {
                            var item = unifiedFilterListView.currentItem
                            var mappedPos = item.mapToItem(unifiedFilterListView, 0, 0)
                            bottomLineIndicator.x = mappedPos.x
                            bottomLineIndicator.width = item.width
                            bottomLineIndicator.y = unifiedFilterListView.height - vpx(10)
                        }
                    }
                    Component.onCompleted: updatePosition()
                }

                onCurrentItemChanged: {
                    if (!showingCollections) {
                        slidingIndicator.updatePosition()
                        bottomLineIndicator.updatePosition()
                    }
                }
                onCurrentModelChanged: {
                    if (!showingCollections) {
                        Qt.callLater(function() {
                            slidingIndicator.updatePosition()
                            bottomLineIndicator.updatePosition()
                        })
                    }
                }

                delegate: Item {
                    id: unifiedDelegate
                    width: delegateContainer.width
                    height: vpx(50)

                    property bool isCurrent: unifiedFilterListView.currentIndex === index
                    property string itemName: {
                        if (showingCollections) return (typeof modelData === 'object' && modelData && modelData.name) ? modelData.name : ""
                            else return (typeof modelData === 'string') ? modelData : ""
                    }
                    property bool hasFocus: unifiedFilterListView.focus
                    property bool isEnabled: {
                        if (showingCollections) return true
                            if (typeof index === 'number' && index >= 0) return Utils.hasFilterGames(index, api, root)
                                return false
                    }

                    opacity: isEnabled ? 1.0 : 0.4
                    Behavior on opacity { NumberAnimation { duration: 200 } }

                    Item {
                        id: delegateContainer
                        width: delegateText.implicitWidth + vpx(30)
                        height: vpx(40)
                        anchors.verticalCenter: parent.verticalCenter

                        Rectangle {
                            anchors.fill: parent
                            color: root.accentColor
                            radius: vpx(8)
                            visible: showingCollections && isCurrent && hasFocus
                            z: -1
                            Behavior on opacity { NumberAnimation { duration: 150 } }
                        }

                        Rectangle {
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: vpx(2)
                            width: parent.width
                            height: vpx(2)
                            color: root.accentColor
                            radius: vpx(1)
                            visible: showingCollections && isCurrent && !hasFocus
                            opacity: 0.7
                            z: -1
                            Behavior on opacity { NumberAnimation { duration: 150 } }
                        }

                        Text {
                            id: delegateText
                            text: itemName
                            font.pixelSize: vpx(root.fontSizeSmall)
                            font.family: root.fontFamily
                            color: {
                                if (!unifiedDelegate.isEnabled) return "#666666"
                                    if (isCurrent && hasFocus) return root.fgColor
                                        else if (isCurrent && !hasFocus) return root.accentColor
                                            else return root.textUnselectedColor
                            }
                            font.weight: (isCurrent && hasFocus) ? root.fontWeightEmphasis : root.fontWeightValue
                            anchors.centerIn: parent

                            layer.enabled: root.textShadowEnabled && !(isCurrent && hasFocus)
                            layer.effect: DropShadow {
                                horizontalOffset: 0; verticalOffset: 0
                                radius: vpx(8); samples: 17
                                color: "#99000000"; spread: 0.35
                            }
                            Behavior on color { ColorAnimation { duration: 150 } }
                        }
                    }
                }

                onCurrentIndexChanged: filterApplyTimer.restart()

                Timer {
                    id: filterApplyTimer
                    interval: 80
                    onTriggered: {
                        if (showingCollections && unifiedFilterListView.currentItem) {
                            selectedCollectionIndex = unifiedFilterListView.currentIndex
                            var collection = api.collections.get(unifiedFilterListView.currentIndex)
                            currentCollection = collection.games
                            if (gameListView) gameListView.currentIndex = 0
                                if (currentCollection.count > 0) currentGame = currentCollection.get(0)
                        } else if (!showingCollections) {
                            if (unifiedFilterListView.currentIndex === 4) root.enterCollections()
                                else Utils.updateFilter(unifiedFilterListView.currentIndex, root)
                        }
                    }
                }

                Keys.onPressed: {
                    if (event.key === Qt.Key_Left) {
                        event.accepted = true
                        soundManager.playNavigation()
                        if (!showingCollections) {
                            var newIndex = Utils.getNextValidFilterIndex(unifiedFilterListView.currentIndex, "prev", api, root)
                            unifiedFilterListView.currentIndex = newIndex
                        } else {
                            if (unifiedFilterListView.currentIndex > 0) unifiedFilterListView.currentIndex--
                                else unifiedFilterListView.currentIndex = unifiedFilterListView.count - 1
                        }
                    }
                    else if (event.key === Qt.Key_Right) {
                        soundManager.playNavigation()
                        event.accepted = true
                        if (!showingCollections) {
                            var newIndex = Utils.getNextValidFilterIndex(unifiedFilterListView.currentIndex, "next", api, root)
                            unifiedFilterListView.currentIndex = newIndex
                        } else {
                            if (unifiedFilterListView.currentIndex < unifiedFilterListView.count - 1) unifiedFilterListView.currentIndex++
                                else unifiedFilterListView.currentIndex = 0
                        }
                    }
                    else if (api.keys.isNextPage(event)) {
                        soundManager.playNavigation()
                        event.accepted = true
                        if (showingCollections) {
                            if (unifiedFilterListView.currentIndex < unifiedFilterListView.count - 1) unifiedFilterListView.currentIndex++
                                else unifiedFilterListView.currentIndex = 0
                        }
                    }
                    else if (api.keys.isPrevPage(event)) {
                        event.accepted = true
                        soundManager.playNavigation()
                        if (showingCollections) {
                            if (unifiedFilterListView.currentIndex > 0) unifiedFilterListView.currentIndex--
                                else unifiedFilterListView.currentIndex = unifiedFilterListView.count - 1
                        }
                    }
                    else if (event.key === Qt.Key_Up) {
                        event.accepted = true
                        soundManager.playNavigation()
                        focusManager.handleUp()
                    }
                    else if (event.key === Qt.Key_Down) {
                        event.accepted = true
                        soundManager.playNavigation()
                        if (root.isGridViewMode) {
                            if (focusManager) focusManager.setFocus("gameList")
                        } else {
                            if (focusManager) focusManager.handleDown()
                        }
                    }
                    else if (root.isFiltersKey(event)) {
                        event.accepted = true
                        soundManager.playNavigation()
                        root.toggleCollections()
                    }
                    else if (root.isCancelKey(event)) {
                        soundManager.playNavigation()
                        if (showingCollections) {
                            event.accepted = true
                            root.exitCollections()
                        } else {
                            event.accepted = false
                        }
                    }
                }
                Component.onCompleted: unifiedFilterListView.currentIndex = 0
            }
        }

        Row {
            id: keyHints
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: vpx(20)
            spacing: vpx(50)
            z: 7

            readonly property real glyphPx: vpx(root.fontSizeSmall * 1.6)
            readonly property real textPx: vpx(root.fontSizeSmall)

            layer.enabled: root.textShadowEnabled
            layer.effect: DropShadow {
                horizontalOffset: 0; verticalOffset: 0
                radius: vpx(8); samples: 17
                color: "#99000000"; spread: 0.35
            }

            Row {
                spacing: vpx(10)
                Text { text: root.glyphText("accept"); font.family: root.glyphFont("accept"); font.pixelSize: keyHints.glyphPx; color: root.textUnselectedColor; anchors.verticalCenter: parent.verticalCenter }
                Text { text: "View game"; font.pixelSize: keyHints.textPx; font.family: root.fontFamily; font.weight: root.fontWeightValue; color: root.textUnselectedColor; anchors.verticalCenter: parent.verticalCenter }
            }

            Row {
                spacing: vpx(10)
                Text { text: root.glyphText("details"); font.family: root.glyphFont("details"); font.pixelSize: keyHints.glyphPx; color: root.textUnselectedColor; anchors.verticalCenter: parent.verticalCenter }
                Text { text: "Switch view"; font.pixelSize: keyHints.textPx; font.family: root.fontFamily; font.weight: root.fontWeightValue; color: root.textUnselectedColor; anchors.verticalCenter: parent.verticalCenter }
            }

            Row {
                spacing: vpx(10)
                Text { text: root.glyphText("prev"); font.family: root.glyphFont("prev"); font.pixelSize: keyHints.glyphPx; color: root.textUnselectedColor; anchors.verticalCenter: parent.verticalCenter }
                Text { text: "Filter by letter"; font.pixelSize: keyHints.textPx; font.family: root.fontFamily; font.weight: root.fontWeightValue; color: root.textUnselectedColor; anchors.verticalCenter: parent.verticalCenter }
                Text { text: root.glyphText("next"); font.family: root.glyphFont("next"); font.pixelSize: keyHints.glyphPx; color: root.textUnselectedColor; anchors.verticalCenter: parent.verticalCenter }
            }

            Row {
                spacing: vpx(10)
                Text { text: root.glyphText("filters"); font.family: root.glyphFont("filters"); font.pixelSize: keyHints.glyphPx; color: root.textUnselectedColor; anchors.verticalCenter: parent.verticalCenter }
                Text { text: showingCollections ? "Back to Filters" : "View Collections"; font.pixelSize: keyHints.textPx; font.family: root.fontFamily; font.weight: root.fontWeightValue; color: root.textUnselectedColor; anchors.verticalCenter: parent.verticalCenter }
            }

            Row {
                spacing: vpx(10)
                Text { text: root.glyphText("cancel"); font.family: root.glyphFont("cancel"); font.pixelSize: keyHints.glyphPx; color: root.textUnselectedColor; anchors.verticalCenter: parent.verticalCenter }
                Text { text: "Back"; font.pixelSize: keyHints.textPx; font.family: root.fontFamily; font.weight: root.fontWeightValue; color: root.textUnselectedColor; anchors.verticalCenter: parent.verticalCenter }
            }
        }
    }

    Loader {
        id: configLoader
        anchors.fill: parent
        z: 500
        active: false
        onActiveChanged: if (!active) Qt.callLater(root.restoreFocus)
        sourceComponent: ConfigTheme {
            themeRoot: root
            isGridViewMode: root.isGridViewMode
            onCloseRequested: function() { configLoader.active = false }
        }
    }

    Item {
        id: letterOverlay
        anchors.fill: parent
        visible: opacity > 0
        opacity: currentLetter !== "" ? 1 : 0
        z: 1000
        Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

        ShaderEffectSource {
            id: blurSource
            anchors.fill: parent
            sourceItem: root
            hideSource: false
            live: true
            recursive: false
        }

        FastBlur {
            id: blurEffect
            anchors.fill: parent
            source: blurSource
            radius: letterOverlay.opacity > 0 ? 64 : 0
            cached: false
            Behavior on radius { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
        }

        Rectangle { anchors.fill: parent; color: "#CC000000"; opacity: parent.opacity }

        Item {
            anchors.centerIn: parent
            width: vpx(200); height: vpx(200)
            scale: letterOverlay.opacity * 0.9 + 0.1
            Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutBack; easing.overshoot: 1.1 } }

            Rectangle {
                id: letterBox
                anchors.centerIn: parent
                width: vpx(150); height: vpx(150); radius: vpx(20)
                color: "#1A1A1A"; border.color: root.accentColor; border.width: vpx(3)

                Rectangle {
                    anchors.fill: parent; anchors.margins: vpx(3)
                    radius: parent.radius - vpx(3); color: "transparent"
                    border.color: Qt.darker(root.accentColor, 1.2); border.width: vpx(1); opacity: 0.5
                }

                layer.enabled: true
                layer.effect: Glow { samples: 17; color: root.accentColor; spread: 0.2; radius: vpx(8) }
            }

            Text {
                id: mainLetter
                anchors.centerIn: parent
                text: currentLetter
                font.pixelSize: vpx(80); font.family: root.fontFamily; font.weight: root.fontWeightEmphasis; color: "#FFFFFF"
                layer.enabled: true
                layer.effect: DropShadow { horizontalOffset: 0; verticalOffset: vpx(2); radius: vpx(8); samples: 17; color: "#CC000000" }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: letterBox.bottom
                anchors.topMargin: vpx(15)
                text: "L1 / R1"
                font.pixelSize: vpx(14); font.family: root.fontFamily; font.weight: root.fontWeightValue; color: "#AAAAAA"; opacity: parent.opacity
            }
        }

        Timer {
            id: letterTimer
            interval: 1000
            running: currentLetter !== ""
            onTriggered: currentLetter = ""
        }

        MouseArea { anchors.fill: parent; enabled: parent.visible; onClicked: {} }
    }
}
