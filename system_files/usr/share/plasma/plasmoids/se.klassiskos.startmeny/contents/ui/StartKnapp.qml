/*
    Den gröna startknappen. Rundad som ett piller så att den passar i den
    flytande dockan, och lagom stor även när fältet är högt.
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid

MouseArea {
    id: knapp

    required property PlasmoidItem plasmoidItem

    // Knappens höjd: följer fältet men stannar på en rimlig storlek
    readonly property real hojd: Math.max(22, Math.min(height - 6, Kirigami.Units.gridUnit * 2.1))
    readonly property bool oppen: plasmoidItem.expanded

    Layout.minimumWidth: Math.round(hojd * 3.2) + 4
    Layout.preferredWidth: Layout.minimumWidth
    Layout.maximumWidth: Layout.minimumWidth
    Layout.fillHeight: true

    hoverEnabled: true
    acceptedButtons: Qt.LeftButton

    property bool varOppenVidTryck: false
    onPressed: varOppenVidTryck = plasmoidItem.expanded
    onClicked: plasmoidItem.expanded = !varOppenVidTryck

    Rectangle {
        id: form
        anchors.centerIn: parent
        width: Math.round(knapp.hojd * 3.2)
        height: Math.round(knapp.hojd)
        radius: height / 2
        border.width: 1
        border.color: "#1E5E1D"
        gradient: Gradient {
            GradientStop { position: 0.0;  color: knapp.pressed || knapp.oppen ? "#2B7A2A" : (knapp.containsMouse ? "#8FDB8A" : "#6FC86B") }
            GradientStop { position: 0.15; color: knapp.pressed || knapp.oppen ? "#2E8A2D" : (knapp.containsMouse ? "#4FB24C" : "#3C9A3A") }
            GradientStop { position: 0.85; color: knapp.pressed || knapp.oppen ? "#256E24" : (knapp.containsMouse ? "#3E9A3B" : "#348C32") }
            GradientStop { position: 1.0;  color: "#1F611E" }
        }

        // Ljus glans i överkant
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 2
            width: parent.width - parent.radius * 1.2
            height: Math.max(2, parent.height * 0.18)
            radius: height / 2
            color: "#FFFFFF"
            opacity: knapp.pressed || knapp.oppen ? 0.06 : 0.28
        }

        Row {
            anchors.centerIn: parent
            anchors.horizontalCenterOffset: -Math.round(knapp.hojd * 0.08)
            spacing: Math.round(knapp.hojd * 0.18)

            Kirigami.Icon {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.round(knapp.hojd * 0.75)
                height: width
                source: "file:///usr/share/klassisk-os/start.svg"
                fallback: "start-here-kde"
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "start"
                color: "#FFFFFF"
                font.bold: true
                font.italic: true
                font.pixelSize: Math.round(knapp.hojd * 0.56)
                style: Text.Raised
                styleColor: "#1E5E1D"
            }
        }
    }
}
