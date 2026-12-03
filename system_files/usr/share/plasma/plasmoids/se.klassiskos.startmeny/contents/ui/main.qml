/*
    Klassisk startmeny – grön startknapp och XP-inspirerad startmeny.
    Använder samma datamodeller som KDE:s egna menyer (Kickoff/Kicker),
    så sök, favoriter, program och avstängning fungerar som i Plasma.

    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import QtQuick.Layouts

import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.private.kicker as Kicker

PlasmoidItem {
    id: root

    preferredRepresentation: compactRepresentation
    // Utan detta krymper Plasma knappen till vanlig ikonstorlek i fältet
    Plasmoid.constraintHints: Plasmoid.CanFillArea
    compactRepresentation: StartKnapp {
        plasmoidItem: root
    }
    fullRepresentation: Startmeny {
        plasmoidItem: root
    }

    toolTipMainText: "Starta här"
    toolTipSubText: "Öppna program, sök och stäng av datorn"

    // --- Modeller -----------------------------------------------------------
    readonly property Kicker.RootModel rootModel: Kicker.RootModel {
        autoPopulate: false
        appletInterface: root

        appNameFormat: 0          // bara programnamn
        flat: true
        sorted: true
        showSeparators: false
        showRootSeparator: false
        showTopLevelItems: true

        showAllApps: true
        showAllAppsCategorized: false
        showRecentApps: false
        showRecentDocs: false
        showPowerSession: false
        showFavoritesPlaceholder: true   // rad 0 = favoriter, rad 1 = alla program

        Component.onCompleted: {
            favoritesModel.initForClient("se.klassiskos.startmeny.favoriter.instance-" + Plasmoid.id);
            if (!Plasmoid.configuration.favoriterInlagda) {
                if (favoritesModel.count < 1) {
                    favoritesModel.portOldFavorites(Plasmoid.configuration.favoriter);
                }
                Plasmoid.configuration.favoriterInlagda = true;
            }
        }
    }

    readonly property Kicker.RunnerModel runnerModel: Kicker.RunnerModel {
        appletInterface: root
        mergeResults: true
        favoritesModel: root.rootModel.favoritesModel
    }

    // "Mest använda" under favoriterna, som i XP
    readonly property Kicker.RecentUsageModel mestAnvandaModel: Kicker.RecentUsageModel {
        favoritesModel: root.rootModel.favoritesModel
        ordering: 1
        shownItems: Kicker.RecentUsageModel.OnlyApps
    }

    readonly property Kicker.SystemModel systemModel: Kicker.SystemModel {
        favoritesModel: root.rootModel.systemFavoritesModel
    }

    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: "Redigera program…"
            icon.name: "kmenuedit"
            onTriggered: processRunner.runMenuEditor()
        }
    ]

    Kicker.ProcessRunner {
        id: processRunner
    }

    Component.onCompleted: {
        // Meta-tangenten (Windows-tangenten) öppnar och stänger menyn
        if (Plasmoid.hasOwnProperty("activationTogglesExpanded")) {
            Plasmoid.activationTogglesExpanded = true;
        }
    }
}
