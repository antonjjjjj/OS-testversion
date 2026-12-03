/*
    Den gröna startknappen i aktivitetsfältet.
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid

MouseArea {
    id: knapp

    required property PlasmoidItem plasmoidItem

    readonly property real hojd: Math.max(height, 24)
    readonly property bool oppen: plasmoidItem.expanded

    Layout.minimumWidth: Math.round(hojd * 3.1)
    Layout.preferredWidth: Layout.minimumWidth
    Layout.maximumWidth: Layout.minimumWidth
    Layout.fillHeight: true

    hoverEnabled: true
    acceptedButtons: Qt.LeftButton

    property bool varOppenVidTryck: false
    onPressed: varOppenVidTryck = plasmoidItem.expanded
    onClicked: plasmoidItem.expanded = !varOppenVidTryck

    // Själva knappen: rak vänsterkant, rundad högerkant
    Item {
        anchors.fill: parent
        clip: true

        Rectangle {
            id: form
            anchors.fill: parent
            anchors.leftMargin: -radius     // gömmer rundningen till vänster
            radius: height / 2
            border.width: 1
            border.color: "#1E5E1D"
            gradient: Gradient {
                GradientStop { position: 0.0;  color: knapp.pressed || knapp.oppen ? "#2B7A2A" : (knapp.containsMouse ? "#8FDB8A" : "#6FC86B") }
                GradientStop { position: 0.15; color: knapp.pressed || knapp.oppen ? "#2E8A2D" : (knapp.containsMouse ? "#4FB24C" : "#3C9A3A") }
                GradientStop { position: 0.85; color: knapp.pressed || knapp.oppen ? "#256E24" : (knapp.containsMouse ? "#3E9A3B" : "#348C32") }
                GradientStop { position: 1.0;  color: "#1F611E" }
            }
        }

        // Ljus glans i överkant
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.rightMargin: form.radius * 0.6
            anchors.top: parent.top
            anchors.topMargin: 2
            height: Math.max(2, parent.height * 0.12)
            radius: height / 2
            color: "#FFFFFF"
            opacity: knapp.pressed || knapp.oppen ? 0.05 : 0.25
        }
    }

    Row {
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.leftMargin: Math.round(knapp.hojd * 0.25)
        spacing: Math.round(knapp.hojd * 0.15)

        Kirigami.Icon {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.round(knapp.hojd * 0.7)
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
            font.pixelSize: Math.round(knapp.hojd * 0.52)
            style: Text.Raised
            styleColor: "#1E5E1D"
        }
    }
}
