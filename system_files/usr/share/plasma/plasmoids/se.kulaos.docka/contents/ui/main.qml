/*
    Kula docka – fästa program och öppna fönster i en rad.
    Ikonerna förstoras mjukt mot muspekaren (som i macOS) och studsar
    när ett program startas. Bygger på KDE:s egen fönstermodell
    (org.kde.taskmanager), samma som Plasmas aktivitetsfält.

    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.extras as PlasmaExtras
import org.kde.taskmanager as TaskManager

PlasmoidItem {
    id: docka

    preferredRepresentation: fullRepresentation
    Plasmoid.constraintHints: Plasmoid.CanFillArea

    // --- Mått ---------------------------------------------------------------
    readonly property bool liggande: Plasmoid.formFactor !== PlasmaCore.Types.Vertical
    readonly property real tjocklek: liggande ? height : width
    readonly property real bas: Math.max(16, Math.round(tjocklek * 0.62))
    // Förstoringen får växa ut ovanför dockan – den del som inte ryms ritas i ett genomskinligt fönster ovanpå
    readonly property real maxStorlek: Math.round(bas * Plasmoid.configuration.forstoring)
    readonly property real ikonMarginal: Math.round(tjocklek * 0.14)
    readonly property real overhojd: Math.max(0, Math.ceil(maxStorlek + ikonMarginal + bas * 0.4 - tjocklek))
    readonly property real avstand: Math.round(bas * 0.18)
    readonly property real rackvidd: bas * 2.6        // hur långt förstoringen sprider sig

    // Fast bredd (rymmer förstoringen) så att fältet inte hoppar när man för musen över
    readonly property real totalLangd: rad.count * (bas + avstand) + (maxStorlek - bas) * 2.2 + avstand

    Layout.minimumWidth: liggande ? totalLangd : -1
    Layout.preferredWidth: liggande ? totalLangd : -1
    Layout.maximumWidth: liggande ? totalLangd : -1
    Layout.minimumHeight: liggande ? -1 : totalLangd
    Layout.preferredHeight: liggande ? -1 : totalLangd
    Layout.maximumHeight: liggande ? -1 : totalLangd
    Layout.fillHeight: liggande
    Layout.fillWidth: !liggande

    // Musens läge längs dockan (-1 = utanför), mätt från där ikonerna börjar i viloläge
    property real mus: -1
    readonly property real viloStart: ((liggande ? width : height) - rad.count * (bas + avstand)) / 2
    function satMus(x, y) {
        mus = (liggande ? x : y) - viloStart;
    }

    // --- Fönster och fästa program -------------------------------------------
    TaskManager.ActivityInfo {
        id: aktivitetInfo
    }

    TaskManager.TasksModel {
        id: uppgifter

        screenGeometry: Plasmoid.containment.screenGeometry
        activity: aktivitetInfo.currentActivity

        filterByCurrentVirtualDesktop: false
        filterByScreen: false
        filterByActivity: true

        sortMode: TaskManager.TasksModel.SortManual
        launchInPlace: true
        separateLaunchers: false
        hideActivatedLaunchers: true
        groupMode: TaskManager.TasksModel.GroupApplications
        groupInline: false

        onLauncherListChanged: Plasmoid.configuration.launchers = launcherList

        Component.onCompleted: {
            launcherList = Plasmoid.configuration.launchers;
            rad.model = uppgifter;
        }
    }

    function aktivera(i, modell) {
        const index = uppgifter.makeModelIndex(i);
        if (modell.IsLauncher) {
            uppgifter.requestActivate(index);        // startar programmet
            return true;                              // → studsa
        }
        if (modell.IsGroupParent) {
            // Flera fönster: växla till nästa i gruppen
            const antal = uppgifter.rowCount(index);
            let aktiv = -1;
            for (let j = 0; j < antal; ++j) {
                if (uppgifter.data(uppgifter.makeModelIndex(i, j), TaskManager.AbstractTasksModel.IsActive)) {
                    aktiv = j;
                }
            }
            uppgifter.requestActivate(uppgifter.makeModelIndex(i, (aktiv + 1) % Math.max(1, antal)));
            return false;
        }
        if (modell.IsMinimized) {
            uppgifter.requestToggleMinimized(index);
            uppgifter.requestActivate(index);
        } else if (modell.IsActive) {
            uppgifter.requestToggleMinimized(index);  // klick på aktivt fönster minimerar
        } else {
            uppgifter.requestActivate(index);
        }
        return false;
    }

    // --- Högerklicksmeny -------------------------------------------------------
    property int menyRad: -1
    property string menyUrl: ""
    property bool menyArFast: false
    property bool menyHarFonster: false

    PlasmaExtras.Menu {
        id: meny
        placement: PlasmaExtras.Menu.TopPosedLeftAlignedPopup

        PlasmaExtras.MenuItem {
            text: "Nytt fönster"
            icon: "window-new"
            visible: docka.menyHarFonster
            onClicked: uppgifter.requestNewInstance(uppgifter.makeModelIndex(docka.menyRad))
        }
        PlasmaExtras.MenuItem {
            text: docka.menyArFast ? "Ta bort från dockan" : "Fäst i dockan"
            icon: docka.menyArFast ? "window-unpin" : "window-pin"
            visible: docka.menyUrl !== ""
            onClicked: {
                if (docka.menyArFast) {
                    uppgifter.requestRemoveLauncher(docka.menyUrl);
                } else {
                    uppgifter.requestAddLauncher(docka.menyUrl);
                }
            }
        }
        PlasmaExtras.MenuItem {
            separator: true
            visible: docka.menyHarFonster
        }
        PlasmaExtras.MenuItem {
            text: "Stäng"
            icon: "window-close"
            visible: docka.menyHarFonster
            onClicked: uppgifter.requestClose(uppgifter.makeModelIndex(docka.menyRad))
        }
    }

    // --- Förstoring ovanför dockan --------------------------------------------------
    // Fältet kan bara rita inom sin egen höjd. Därför ritas den del av en förstorad
    // ikon som sticker upp i ett genomskinligt fönster precis ovanför dockan.
    // Fönstret tar aldrig emot klick (outputOnly), så det stör inget under.
    readonly property bool visaOverlag: liggande && overhojd > 0 && (mus >= 0 || drojOverlag.running || studsar > 0)
    property int studsar: 0

    Timer {
        id: drojOverlag
        interval: 250
    }
    onMusChanged: if (mus < 0) drojOverlag.restart()

    PlasmaCore.Dialog {
        id: overlag
        visualParent: docka
        location: Plasmoid.location
        type: PlasmaCore.Dialog.Tooltip
        flags: Qt.WindowDoesNotAcceptFocus | Qt.WindowStaysOnTopHint
        outputOnly: true
        backgroundHints: PlasmaCore.Dialog.NoBackground
        hideOnWindowDeactivate: false
        visible: docka.visaOverlag

        mainItem: Item {
            id: overlagYta
            width: Math.max(1, docka.width)
            height: Math.max(1, docka.overhojd)

            // Räknas upp varje bildruta medan fönstret syns, så ikonerna följer med exakt
            property int ruta: 0
            FrameAnimation {
                running: overlag.visible
                onTriggered: overlagYta.ruta++
            }

            Repeater {
                model: rad.count
                delegate: Kirigami.Icon {
                    required property int index
                    readonly property Item kalla: {
                        overlagYta.ruta;
                        const p = rad.itemAt(index);
                        return p ? p.ikonItem : null;
                    }
                    readonly property point lage: {
                        overlagYta.ruta;
                        if (!kalla || !overlag.visible) {
                            return Qt.point(0, 0);
                        }
                        const g = kalla.mapToGlobal(0, 0);
                        const o = overlagYta.mapToGlobal(0, 0);
                        return Qt.point(g.x - o.x, g.y - o.y);
                    }
                    x: lage.x
                    y: lage.y
                    width: kalla ? kalla.width : 0
                    height: kalla ? kalla.height : 0
                    source: kalla ? kalla.source : ""
                    active: kalla ? kalla.active : false
                    opacity: kalla ? kalla.opacity : 1
                    // Bara de ikoner som faktiskt sticker upp behöver ritas här
                    visible: kalla !== null && lage.y < overlagYta.height
                }
            }
        }
    }

    // --- Själva dockan ------------------------------------------------------------
    MouseArea {
        id: musYta
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.NoButton
        onPositionChanged: mouse => docka.satMus(mouse.x, mouse.y)
        onExited: docka.mus = -1
    }

    Item {
        id: innehall
        // Centrerat i den reserverade ytan
        width: docka.liggande ? radLayout.implicitWidth : parent.width
        height: docka.liggande ? parent.height : radLayout.implicitHeight
        anchors.centerIn: parent

        Row {
            id: radLayout
            spacing: 0
            anchors.bottom: docka.liggande ? parent.bottom : undefined
            anchors.right: docka.liggande ? undefined : parent.right

            Repeater {
                id: rad
                // modellen sätts när fästa program har lästs in (se TasksModel)

                delegate: Item {
                    id: plats

                    required property int index
                    required property var model
                    property alias ikonItem: ikon

                    // Avstånd från musen till ikonens "vilo-mitt" (stabilt, hoppar inte)
                    readonly property real mitt: index * (docka.bas + docka.avstand) + (docka.bas + docka.avstand) / 2
                    readonly property real faktor: {
                        if (docka.mus < 0) {
                            return 0;
                        }
                        const t = Math.max(0, 1 - Math.abs(docka.mus - mitt) / docka.rackvidd);
                        return t * t * (3 - 2 * t);     // mjuk kurva
                    }
                    property real storlek: docka.bas + (docka.maxStorlek - docka.bas) * faktor
                    Behavior on storlek {
                        NumberAnimation { duration: 90; easing.type: Easing.OutQuad }
                    }

                    width: docka.liggande ? storlek + docka.avstand : docka.width
                    height: docka.liggande ? docka.height : storlek + docka.avstand

                    property real studs: 0

                    SequentialAnimation {
                        id: studsAnimation
                        loops: 2
                        onStarted: docka.studsar++
                        onStopped: docka.studsar = Math.max(0, docka.studsar - 1)
                        NumberAnimation { target: plats; property: "studs"; to: docka.bas * 0.35; duration: 220; easing.type: Easing.OutQuad }
                        NumberAnimation { target: plats; property: "studs"; to: 0; duration: 260; easing.type: Easing.OutBounce }
                    }

                    Kirigami.Icon {
                        id: ikon
                        width: plats.storlek
                        height: plats.storlek
                        anchors.horizontalCenter: docka.liggande ? parent.horizontalCenter : undefined
                        anchors.bottom: docka.liggande ? parent.bottom : undefined
                        anchors.bottomMargin: docka.liggande ? docka.ikonMarginal + plats.studs : 0
                        anchors.verticalCenter: docka.liggande ? undefined : parent.verticalCenter
                        anchors.right: docka.liggande ? undefined : parent.right
                        anchors.rightMargin: docka.liggande ? 0 : Math.round(docka.tjocklek * 0.14) + plats.studs
                        source: plats.model.decoration
                        active: tryck.containsMouse
                        opacity: plats.model.IsStartup ? 0.6 : 1
                    }

                    // Prick under program som är igång
                    Rectangle {
                        visible: !plats.model.IsLauncher
                        width: Math.max(4, Math.round(docka.bas * 0.12))
                        height: width
                        radius: width / 2
                        color: plats.model.IsDemandingAttention ? "#FFB020"
                             : (plats.model.IsActive ? "#FFFFFF" : "#BFD6FF")
                        opacity: plats.model.IsMinimized ? 0.5 : 1
                        anchors.horizontalCenter: docka.liggande ? parent.horizontalCenter : undefined
                        anchors.bottom: docka.liggande ? parent.bottom : undefined
                        anchors.bottomMargin: Math.round(docka.tjocklek * 0.04)
                        anchors.verticalCenter: docka.liggande ? undefined : parent.verticalCenter
                        anchors.right: docka.liggande ? undefined : parent.right
                        anchors.rightMargin: Math.round(docka.tjocklek * 0.04)

                        // Flera fönster: en andra prick bredvid
                        Rectangle {
                            visible: plats.model.IsGroupParent
                            width: parent.width
                            height: width
                            radius: width / 2
                            color: parent.color
                            x: docka.liggande ? parent.width * 1.6 : 0
                            y: docka.liggande ? 0 : parent.height * 1.6
                        }
                    }

                    PlasmaCore.ToolTipArea {
                        anchors.fill: parent
                        mainText: plats.model.AppName || plats.model.display || ""
                        location: Plasmoid.location

                    MouseArea {
                        id: tryck
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                        // låt musYta fortsätta få musens position
                        onPositionChanged: mouse => {
                            const p = mapToItem(docka, mouse.x, mouse.y);
                            docka.satMus(p.x, p.y);
                        }
                        onExited: if (!musYta.containsMouse) docka.mus = -1

                        onClicked: mouse => {
                            if (mouse.button === Qt.MiddleButton) {
                                uppgifter.requestNewInstance(uppgifter.makeModelIndex(plats.index));
                                studsAnimation.restart();
                            } else if (mouse.button === Qt.RightButton) {
                                docka.menyRad = plats.index;
                                docka.menyUrl = String(plats.model.LauncherUrlWithoutIcon || "");
                                docka.menyArFast = plats.model.IsLauncher || plats.model.HasLauncher === true;
                                docka.menyHarFonster = !plats.model.IsLauncher;
                                meny.visualParent = plats;
                                meny.openRelative();
                            } else if (docka.aktivera(plats.index, plats.model)) {
                                studsAnimation.restart();
                            }
                        }
                    }
                    }
                }
            }
        }
    }
}
