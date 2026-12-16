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
import SortFilterProxyModel 0.2

SortFilterProxyModel {
    sourceModel: api.allGames
    filters: ExpressionFilter {
        expression: {
            var lp = model.lastPlayed
            if (!lp) return false
                if (typeof lp.getTime !== "function") return false
                    return lp.getTime() > 0
        }
    }
    sorters: RoleSorter {
        roleName: "lastPlayed"
        sortOrder: Qt.DescendingOrder
    }
}
