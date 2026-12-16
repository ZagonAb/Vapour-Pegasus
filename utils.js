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
function hasFilterGames(filterIndex, api, root) {
    switch (filterIndex) {
        case 0:
            return api.allGames.count > 0;
        case 1:
            return root && root.favoritesFilter ? root.favoritesFilter.count > 0 : false;
        case 2:
            return root && root.mostPlayedFilter ? root.mostPlayedFilter.count > 0 : false;
        case 3:
            return root && root.recentlyPlayedFilter ? root.recentlyPlayedFilter.count > 0 : false;
        case 4:
            return api.collections.count > 0;
        default:
            return false;
    }
}

function getNextValidFilterIndex(currentIndex, direction, api, root) {
    var filterCount = 5;
    var attempts = 0;
    var newIndex = currentIndex;

    while (attempts < filterCount) {
        if (direction === "next") {
            newIndex = (newIndex + 1) % filterCount;
        } else {
            newIndex = (newIndex - 1 + filterCount) % filterCount;
        }

        if (hasFilterGames(newIndex, api, root)) {
            return newIndex;
        }

        attempts++;
    }

    return currentIndex;
}

function cardImageKey(label) {
    switch (label) {
        case "None": return "none";
        case "Screenshot": return "screenshot";
        case "Title Screen": return "titlescreen";
        case "Box Front": return "boxFront";
        case "Box Back": return "boxBack";
        case "Box Full": return "boxFull";
        case "Box Spine": return "boxSpine";
        case "Cartridge": return "cartridge";
        case "Poster": return "poster";
        case "Banner": return "banner";
        case "Tile": return "tile";
        case "Steam": return "steam";
        case "Logo": return "logo";
        case "Marquee": return "marquee";
        case "Bezel": return "bezel";
        case "Panel": return "panel";
        case "Cabinet Left": return "cabinetLeft";
        case "Cabinet Right": return "cabinetRight";
        default: return "background";
    }
}

function cardImageLabelFromKey(key) {
    switch (key) {
        case "none": return "None";
        case "screenshot": return "Screenshot";
        case "titlescreen": return "Title Screen";
        case "boxFront": return "Box Front";
        case "boxBack": return "Box Back";
        case "boxFull": return "Box Full";
        case "boxSpine": return "Box Spine";
        case "cartridge": return "Cartridge";
        case "poster": return "Poster";
        case "banner": return "Banner";
        case "tile": return "Tile";
        case "steam": return "Steam";
        case "logo": return "Logo";
        case "marquee": return "Marquee";
        case "bezel": return "Bezel";
        case "panel": return "Panel";
        case "cabinetLeft": return "Cabinet Left";
        case "cabinetRight": return "Cabinet Right";
        default: return "Background";
    }
}

function cardImageFitMode(label) {
    switch (label) {
        case "Fit": return 1;
        case "Stretch": return 2;
        default: return 0;
    }
}

function cardAssetUrl(assets, key) {
    var v;
    switch (key) {
        case "screenshot": v = assets.screenshot; break;
        case "titlescreen": v = assets.titlescreen; break;
        case "boxFront": v = assets.boxFront; break;
        case "boxBack": v = assets.boxBack; break;
        case "boxFull": v = assets.boxFull; break;
        case "boxSpine": v = assets.boxSpine; break;
        case "cartridge": v = assets.cartridge; break;
        case "poster": v = assets.poster; break;
        case "banner": v = assets.banner; break;
        case "tile": v = assets.tile; break;
        case "steam": v = assets.steam; break;
        case "logo": v = assets.logo; break;
        case "marquee": v = assets.marquee; break;
        case "bezel": v = assets.bezel; break;
        case "panel": v = assets.panel; break;
        case "cabinetLeft": v = assets.cabinetLeft; break;
        case "cabinetRight": v = assets.cabinetRight; break;
        default: v = assets.background; break;
    }
    return v ? v : "";
}

function resolveCardImage(game, source) {
    if (!game || !game.assets) return "";
    if (source === "none") return "";
    var a = game.assets;
    var v = cardAssetUrl(a, source);
    if (v !== "") return v;
    if (source !== "background") {
        v = a.background;
        if (v) return v;
    }
    if (source !== "screenshot") {
        v = a.screenshot;
        if (v) return v;
    }
    if (source !== "titlescreen") {
        v = a.titlescreen;
        if (v) return v;
    }
    if (source !== "boxFront") {
        v = a.boxFront;
        if (v) return v;
    }
    return "";
}

function formatPlayTime(seconds) {
    if (!seconds || seconds === 0) return "Not Played";

    var hours = Math.floor(seconds / 3600);
    var minutes = Math.floor((seconds % 3600) / 60);

    if (hours > 0) {
        return hours + "h " + minutes + "m";
    }
    return minutes + "m";
}

function getCollectionName(game) {
    if (!game || !game.collections || game.collections.count === 0) {
        return "Unknown";
    }
    var collection = game.collections.get(0);
    if (collection && collection.name) {
        return collection.name;
    }
    return "Unknown";
}

function launchGame(game, api) {
    if (!game) {
        return;
    }
    var originalGame = findOriginalGame(game, api);

    if (!originalGame) {
        return;
    }

    originalGame.launch();
}

function updateFilter(index, root) {
    switch (index) {
        case 0:
            root.currentCollection = api.allGames;
            root.collectionFilter = "all";
            root.showingCollections = false;
            break;

        case 1:
            root.currentCollection = root.favoritesFilter;
            root.collectionFilter = "favorites";
            root.showingCollections = false;
            break;

        case 2:
            root.currentCollection = root.mostPlayedFilter;
            root.collectionFilter = "mostplayed";
            root.showingCollections = false;
            break;

        case 3:
            root.currentCollection = root.recentlyPlayedFilter;
            root.collectionFilter = "recent";
            root.showingCollections = false;
            break;

        case 4:
            root.collectionFilter = "collections";
            break;
    }

    if (root.currentCollection && root.currentCollection.count > 0) {
        root.currentGame = root.currentCollection.get(0);
    }
}

function createAsyncImage(parent, source) {
    return Qt.createQmlObject(
        'import QtQuick 2.15; Image { asynchronous: true; cache: true; }',
        parent
    );
}

function formatDate(date) {
    if (!date || date.getTime() === 0) {
        return "Never";
    }
    return Qt.formatDate(date, "dd/MM/yyyy");
}

function cleanGameTitle(title) {
    if (!title || typeof title !== 'string') {
        return title || '';
    }

    const patterns = [
        /\s*\([^)]*(?:USA|NGM|Euro|Europe|Japan|World|Japan, USA|Korea|Asia|Brazil|Germany|France|Italy|Spain|UK|Australia|Canada|rev|sitdown|set|Hispanic|China|Ver|ver|US|68k|bootleg|Nintendo|Taiwan|Hong Kong|Latin America|Mexico|Russia|Sweden|Netherlands|Belgium|Portugal|Greece|Finland|Norway|Denmark|Poland|Czech|Slovak|Hungary|Romania|Bulgaria|Croatia|Serbia|Turkey|Israel|UAE|Saudi Arabia|South Africa|Egypt|Philippines|Indonesia|Malaysia|Singapore|Thailand|Vietnam)[^)]*\)/gi,
        /\s*\([^)]*(?:Rev \d+|Version \d+|v\d+\.\d+|Update \d+|Beta|Alpha|Demo|Prototype|Unl|Sample|Preview|Trial)[^)]*\)/gi,
        /\s*\([^)]*(?:NES|SNES|N64|GC|Wii|Switch|GB|GBC|GBA|DS|3DS|PS1|PS2|PS3|PS4|PS5|PSP|Vita|Xbox|Xbox 360|Xbox One|Genesis|Mega Drive|Saturn|Dreamcast|Arcade|MAME|FBA|Neo Geo)[^)]*\)/gi,
        /\s*-\s*(?:USA|EUR|JPN|KOR|ASI|BRA|GER|FRA|ITA|SPA|UK|AUS|CAN|CHN|TWN|HKG|LAT|MEX|RUS)[\s\-]*/gi,
        /\s*\[[^\]]*(?:Rev \d+|v\d+\.\d+)[^\]]*\]/gi,
        /\s*\[[^\]]*(?:Good|Bad|Overdump|Underdump|Verified|Trurip|No-Intro|Redump)[^\]]*\]/gi,
        /\s*\[[^\]]*(?:Crack|Trainer|Cheat|Hack|Patch|Fixed|Translated)[^\]]*\]/gi,
        /\s*\[[^\]]*(?:!\?|!\s*|\(\?\))[^\]]*\]/gi,
        /\s*\(Disk \d+ of \d+\)/gi,
        /\s*\(Side [A-B]\)/gi,
        /\s*\(Track \d+\)/gi,
        /\s*\([\d\s]+in[\d\s]+\)/gi,
        /\s*\(\d{4}[-\.]\d{2}[-\.]\d{2}\)/,
        /\s*\(\s*\d{4}\s*\)/gi
        ];

        let cleanedTitle = title;

        patterns.forEach(pattern => {
            cleanedTitle = cleanedTitle.replace(pattern, '');
        });

        cleanedTitle = cleanedTitle
        .replace(/ZZZ\(notgame\):\s*/gi, '')
        .replace(/ZZZ\(notgame\):#\s*/gi, '');

        cleanedTitle = cleanedTitle
        .replace(/^\s+|\s+$/g, '')
        .replace(/\s{2,}/g, ' ')
        .replace(/^[-\s]+|[-\s]+$/g, '')
        .replace(/,\s*$/, '')
        .replace(/\.\s*$/, '');

        if (!cleanedTitle || cleanedTitle.trim() === '') {
            return title.trim();
        }

        return cleanedTitle.trim();
}

function findOriginalGame(game, api) {
    if (!game || !api || !api.allGames) {
        return null;
    }

    var all = api.allGames;
    var platform = getCollectionName(game);
    var firstMatch = null;

    for (var i = 0; i < all.count; i++) {
        var candidate = all.get(i);

        if (candidate.title === game.title && candidate.sortBy === game.sortBy) {
            if (getCollectionName(candidate) === platform) {
                return candidate;
            }
            if (!firstMatch) {
                firstMatch = candidate;
            }
        }
    }

    return firstMatch;
}

function toggleFavorite(game, api, root) {
    if (!game || !api) {
        return false;
    }

    var originalGame = findOriginalGame(game, api);

    if (!originalGame) {
        return false;
    }

    var wasInFavorites = root && root.collectionFilter === "favorites";
    var wasLastFavorite = false;

    if (wasInFavorites && originalGame.favorite && root.favoritesFilter) {
        wasLastFavorite = (root.favoritesFilter.count === 1);
    }

    originalGame.favorite = !originalGame.favorite;

    if (wasLastFavorite && !originalGame.favorite && root) {
        Qt.callLater(function() {
            root.resetFilterToAll();
        });
    }

    return originalGame.favorite;
}

function isFavorite(game, api) {
    if (!game || !api) {
        return false;
    }

    var originalGame = findOriginalGame(game, api);

    if (!originalGame) {
        return false;
    }

    return originalGame.favorite;
}
