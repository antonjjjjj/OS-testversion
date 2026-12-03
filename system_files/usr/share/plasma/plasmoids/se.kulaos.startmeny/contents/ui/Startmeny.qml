/*
    Startmenyn i XP-stil:
      överst   – blå list med användarens bild och namn
      vänster  – fästa program, mest använda, "Alla program" (och sökresultat)
      höger    – Mina dokument, Mina bilder, Den här datorn, Kontrollpanelen …
      nederst  – sökfält, Logga ut och Stäng av
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtCore
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2

import org.kde.kirigami as Kirigami
import org.kde.coreaddons as KCoreAddons
import org.kde.kitemmodels as KItemModels
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5Support

Item {
    id: meny

    required property PlasmoidItem plasmoidItem

    readonly property var rootModel: plasmoidItem.rootModel
    readonly property var runnerModel: plasmoidItem.runnerModel
    readonly property bool soker: sokFalt.text.length > 0
    property bool visaAllaProgram: false

    // Rad 1 i rotmodellen är "Alla program" (rad 0 är platshållare för favoriter)
    property int alla: 0
    readonly property var allaProgramModel: rootModel.modelForRow(alla)

    Layout.minimumWidth: Kirigami.Units.gridUnit * 25
    Layout.preferredWidth: Kirigami.Units.gridUnit * 27
    Layout.minimumHeight: Kirigami.Units.gridUnit * 30
    Layout.preferredHeight: Kirigami.Units.gridUnit * 32

    // --- Färger ------------------------------------------------------------
    readonly property color bla: "#245EDB"
    readonly property color blaLjus: "#3C8CF3"
    readonly property color blaMork: "#1941A5"
    readonly property color hogerBakgrund: "#D3E5FA"
    readonly property color markering: "#316AC5"

    function stang() {
        sokFalt.text = "";
        visaAllaProgram = false;
        plasmoidItem.expanded = false;
    }

    // Kör ett kommando i bakgrunden (öppna mappar, inställningar m.m.)
    P5Support.DataSource {
        id: korare
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => disconnectSource(source)
        function kor(kommando) {
            connectSource(kommando);
        }
    }

    function oppnaMapp(url) {
        korare.kor("dolphin '" + String(url).replace(/'/g, "'\\''") + "'");
        stang();
    }

    function korProgram(kommando) {
        korare.kor(kommando);
        stang();
    }

    // Logga ut / Stäng av via Plasmas egna systemåtgärder (visar bekräftelse)
    function systemAtgard(id) {
        const modell = plasmoidItem.systemModel;
        const roll = modell.KItemModels.KRoleNames.role("favoriteId");
        for (let i = 0; i < modell.rowCount(); i++) {
            if (modell.data(modell.index(i, 0), roll) === id) {
                modell.trigger(i, "", null);
                break;
            }
        }
        stang();
    }

    Connections {
        target: meny.plasmoidItem
        function onExpandedChanged() {
            if (meny.plasmoidItem.expanded) {
                sokFalt.forceActiveFocus();
            } else {
                sokFalt.text = "";
                meny.visaAllaProgram = false;
            }
        }
    }

    Connections {
        target: meny.rootModel
        function onRefreshed() {
            meny.alla = 0;
            meny.alla = 1;   // modelForRow skapar inget beroende, så vi tvingar fram en ny beräkning
        }
    }

    Component.onCompleted: {
        rootModel.refresh();
        alla = 1;
    }

    KCoreAddons.KUser {
        id: anvandare
    }

    // Skriv var som helst i menyn → det hamnar i sökfältet
    Keys.onPressed: event => {
        if (!sokFalt.activeFocus && event.text.length > 0 && event.text.trim().length > 0) {
            sokFalt.forceActiveFocus();
            sokFalt.text += event.text;
            event.accepted = true;
        }
    }

    // =======================================================================
    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // --- Överst: användare ------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: Kirigami.Units.gridUnit * 3.6
            radius: 6
            gradient: Gradient {
                GradientStop { position: 0.0; color: meny.blaLjus }
                GradientStop { position: 0.1; color: meny.bla }
                GradientStop { position: 1.0; color: meny.blaMork }
            }
            // rak underkant
            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: parent.radius
                color: meny.blaMork
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Kirigami.Units.largeSpacing
                spacing: Kirigami.Units.largeSpacing

                Rectangle {
                    Layout.preferredWidth: Kirigami.Units.gridUnit * 2.6
                    Layout.preferredHeight: Layout.preferredWidth
                    radius: 4
                    color: "#FFFFFF"
                    border.color: "#C9D8F2"
                    border.width: 2
                    Kirigami.Icon {
                        anchors.fill: parent
                        anchors.margins: 3
                        source: anvandare.faceIconUrl.toString() !== "" ? anvandare.faceIconUrl : "user-identity"
                        fallback: "user-identity"
                    }
                }
                Text {
                    Layout.fillWidth: true
                    text: anvandare.fullName || anvandare.loginName
                    color: "#FFFFFF"
                    font.bold: true
                    font.pixelSize: Kirigami.Units.gridUnit * 1.05
                    style: Text.Raised
                    styleColor: "#0B2F80"
                    elide: Text.ElideRight
                }
            }
        }

        // Orange linje under rubriken
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 2
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "#1941A5" }
                GradientStop { position: 0.5; color: "#F0A050" }
                GradientStop { position: 1.0; color: "#1941A5" }
            }
        }

        // --- Mitten: två kolumner --------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            // Vänster kolumn (vit)
            Rectangle {
                Layout.fillHeight: true
                Layout.fillWidth: true
                Layout.preferredWidth: 55
                color: "#FFFFFF"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.smallSpacing
                    spacing: 0

                    // Sökresultat
                    ListView {
                        id: sokLista
                        visible: meny.soker
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        model: meny.runnerModel.count ? meny.runnerModel.modelForRow(0) : null
                        delegate: programRad
                        QQC2.ScrollBar.vertical: QQC2.ScrollBar {}
                    }

                    // Alla program
                    ListView {
                        id: allaLista
                        visible: !meny.soker && meny.visaAllaProgram
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        model: meny.allaProgramModel
                        delegate: programRad
                        QQC2.ScrollBar.vertical: QQC2.ScrollBar {}
                    }

                    // Startläge: fästa program + mest använda
                    ColumnLayout {
                        visible: !meny.soker && !meny.visaAllaProgram
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 0

                        ListView {
                            id: favoritLista
                            Layout.fillWidth: true
                            Layout.preferredHeight: contentHeight
                            interactive: false
                            model: meny.rootModel.favoritesModel
                            delegate: favoritRad
                        }

                        Avdelare { visible: mestAnvandaLista.count > 0 }

                        ListView {
                            id: mestAnvandaLista
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            clip: true
                            interactive: contentHeight > height
                            model: meny.plasmoidItem.mestAnvandaModel
                            delegate: programRad
                        }
                    }

                    Avdelare {}

                    // "Alla program ▶" / "◀ Tillbaka"
                    MouseArea {
                        id: allaKnapp
                        visible: !meny.soker
                        Layout.fillWidth: true
                        Layout.preferredHeight: Kirigami.Units.gridUnit * 1.8
                        hoverEnabled: true
                        onClicked: meny.visaAllaProgram = !meny.visaAllaProgram

                        Rectangle {
                            anchors.fill: parent
                            radius: 3
                            color: allaKnapp.containsMouse ? meny.markering : "transparent"
                        }
                        RowLayout {
                            anchors.centerIn: parent
                            spacing: Kirigami.Units.smallSpacing
                            Text {
                                visible: meny.visaAllaProgram
                                text: "◀"
                                color: allaKnapp.containsMouse ? "#FFFFFF" : "#2E9A2C"
                            }
                            Text {
                                text: meny.visaAllaProgram ? "Tillbaka" : "Alla program"
                                font.bold: true
                                color: allaKnapp.containsMouse ? "#FFFFFF" : "#000000"
                            }
                            Text {
                                visible: !meny.visaAllaProgram
                                text: "▶"
                                color: allaKnapp.containsMouse ? "#FFFFFF" : "#2E9A2C"
                            }
                        }
                    }
                }
            }

            // Skiljelinje
            Rectangle {
                Layout.fillHeight: true
                Layout.preferredWidth: 1
                color: "#95BDEE"
            }

            // Höger kolumn (ljusblå)
            Rectangle {
                Layout.fillHeight: true
                Layout.fillWidth: true
                Layout.preferredWidth: 45
                color: meny.hogerBakgrund

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.smallSpacing
                    spacing: 0

                    PlatsRad {
                        text: "Mina dokument"; ikon: "folder-documents"; fet: true
                        onKlickad: meny.oppnaMapp(StandardPaths.writableLocation(StandardPaths.DocumentsLocation))
                    }
                    PlatsRad {
                        text: "Mina bilder"; ikon: "folder-pictures"; fet: true
                        onKlickad: meny.oppnaMapp(StandardPaths.writableLocation(StandardPaths.PicturesLocation))
                    }
                    PlatsRad {
                        text: "Min musik"; ikon: "folder-music"; fet: true
                        onKlickad: meny.oppnaMapp(StandardPaths.writableLocation(StandardPaths.MusicLocation))
                    }
                    PlatsRad {
                        text: "Hämtade filer"; ikon: "folder-download"; fet: true
                        onKlickad: meny.oppnaMapp(StandardPaths.writableLocation(StandardPaths.DownloadLocation))
                    }
                    PlatsRad {
                        text: "Den här datorn"; ikon: "computer"; fet: true
                        onKlickad: meny.oppnaMapp("file:///")
                    }

                    Avdelare { farg: "#A9C7EE" }

                    PlatsRad {
                        text: "Kontrollpanelen"; ikon: "preferences-system"
                        onKlickad: meny.korProgram("systemsettings")
                    }
                    PlatsRad {
                        text: "Appbutik"; ikon: "system-software-install"
                        // APPBUTIK byts mot rätt programfil när OS:et byggs (Bazaar i Bazzite)
                        onKlickad: meny.korProgram("gtk-launch APPBUTIK || kioclient exec /usr/share/applications/APPBUTIK")
                    }
                    PlatsRad {
                        text: "Nätverk"; ikon: "network-workgroup"
                        onKlickad: meny.oppnaMapp("remote:/")
                    }

                    Avdelare { farg: "#A9C7EE" }

                    PlatsRad {
                        text: "Hjälp och support"; ikon: "help-browser"
                        onKlickad: { Qt.openUrlExternally("https://docs.bazzite.gg"); meny.stang(); }
                    }
                    PlatsRad {
                        text: "Kör…"; ikon: "system-run"
                        onKlickad: meny.korProgram("krunner")
                    }

                    Item { Layout.fillHeight: true }
                }
            }
        }

        // --- Nederst: sök + Logga ut / Stäng av -------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: Kirigami.Units.gridUnit * 2.6
            radius: 6
            gradient: Gradient {
                GradientStop { position: 0.0; color: meny.blaLjus }
                GradientStop { position: 0.1; color: meny.bla }
                GradientStop { position: 1.0; color: meny.blaMork }
            }
            // rak överkant
            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                height: parent.radius
                color: meny.bla
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Kirigami.Units.smallSpacing
                anchors.rightMargin: Kirigami.Units.smallSpacing
                spacing: Kirigami.Units.smallSpacing

                QQC2.TextField {
                    id: sokFalt
                    Layout.fillWidth: true
                    placeholderText: "Sök program och filer…"
                    onTextChanged: meny.runnerModel.query = text
                    onAccepted: {
                        if (sokLista.count > 0 && sokLista.model) {
                            sokLista.model.trigger(0, "", null);
                            meny.stang();
                        }
                    }
                    Keys.onDownPressed: sokLista.forceActiveFocus()
                }

                FotKnapp {
                    text: "Logga ut"; ikon: "system-log-out"
                    onKlickad: meny.systemAtgard("logout")
                }
                FotKnapp {
                    text: "Stäng av"; ikon: "system-shutdown"
                    onKlickad: meny.systemAtgard("shutdown")
                }
            }
        }
    }

    // =======================================================================
    // Rader i listorna (programRad används för sök, alla program och mest använda)
    Component {
        id: programRad
        MouseArea {
            id: rad
            width: ListView.view ? ListView.view.width - Kirigami.Units.smallSpacing : 0
            height: model.isSeparator ? 0 : Kirigami.Units.gridUnit * 1.9
            visible: !model.isSeparator
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: mouse => {
                // Högerklick: fäst programmet överst i startmenyn
                if (mouse && mouse.button === Qt.RightButton) {
                    const fav = meny.rootModel.favoritesModel;
                    if (model.favoriteId && !fav.isFavorite(model.favoriteId)) {
                        fav.addFavorite(model.favoriteId, fav.count);
                        meny.visaAllaProgram = false;
                        sokFalt.text = "";
                    }
                    return;
                }
                ListView.view.model.trigger(index, "", null);
                meny.stang();
            }

            QQC2.ToolTip.visible: containsMouse && !!model.favoriteId
            QQC2.ToolTip.delay: 1500
            QQC2.ToolTip.text: "Högerklicka för att fästa i startmenyn"

            Rectangle {
                anchors.fill: parent
                radius: 3
                color: rad.containsMouse || rad.ListView.isCurrentItem && rad.ListView.view.activeFocus ? meny.markering : "transparent"
            }
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Kirigami.Units.smallSpacing
                spacing: Kirigami.Units.smallSpacing
                Kirigami.Icon {
                    Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                    Layout.preferredHeight: Layout.preferredWidth
                    source: model.decoration
                }
                Text {
                    Layout.fillWidth: true
                    text: model.display
                    elide: Text.ElideRight
                    color: rad.containsMouse || rad.ListView.isCurrentItem && rad.ListView.view.activeFocus ? "#FFFFFF" : "#000000"
                }
            }
            Keys.onReturnPressed: clicked(null)
        }
    }

    // Fästa program: större ikon, fet text och beskrivning under
    Component {
        id: favoritRad
        MouseArea {
            id: frad
            width: ListView.view ? ListView.view.width - Kirigami.Units.smallSpacing : 0
            height: Kirigami.Units.gridUnit * 2.5
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: mouse => {
                if (mouse.button === Qt.RightButton) {
                    meny.rootModel.favoritesModel.removeFavorite(model.favoriteId);
                    return;
                }
                ListView.view.model.trigger(index, "", null);
                meny.stang();
            }

            QQC2.ToolTip.visible: containsMouse
            QQC2.ToolTip.delay: 1200
            QQC2.ToolTip.text: "Högerklicka för att ta bort från startmenyn"

            Rectangle {
                anchors.fill: parent
                radius: 3
                color: frad.containsMouse ? meny.markering : "transparent"
            }
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Kirigami.Units.smallSpacing
                spacing: Kirigami.Units.smallSpacing
                Kirigami.Icon {
                    Layout.preferredWidth: Kirigami.Units.iconSizes.medium
                    Layout.preferredHeight: Layout.preferredWidth
                    source: model.decoration
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0
                    Text {
                        Layout.fillWidth: true
                        text: model.display
                        font.bold: true
                        elide: Text.ElideRight
                        color: frad.containsMouse ? "#FFFFFF" : "#000000"
                    }
                    Text {
                        Layout.fillWidth: true
                        visible: text.length > 0
                        text: model.description || ""
                        font.pixelSize: Kirigami.Theme.smallFont.pixelSize
                        elide: Text.ElideRight
                        color: frad.containsMouse ? "#DDE8FA" : "#6D6D6D"
                    }
                }
            }
        }
    }

}
