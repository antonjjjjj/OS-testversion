/*
    Klassisk OS – laddningsskärm efter inloggning (KSplash).
    Samma blå välkomststil som inloggningen, med Trio och en rörlig förloppsrad.
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick

Rectangle {
    id: root
    color: "#3F68CC"

    // KSplash räknar upp stage (1–6) medan skrivbordet startar
    property int stage

    readonly property real band: height * 0.11

    gradient: Gradient {
        GradientStop { position: 0.0; color: "#5A86E0" }
        GradientStop { position: 1.0; color: "#3F68CC" }
    }

    // Mörka band upptill och nedtill med tunna linjer
    Rectangle {
        anchors { left: parent.left; right: parent.right; top: parent.top }
        height: root.band
        color: "#0B2F96"
        Rectangle {
            anchors { left: parent.left; right: parent.right; top: parent.bottom }
            height: 3
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "#00FFFFFF" }
                GradientStop { position: 0.5; color: "#FFFFFFFF" }
                GradientStop { position: 1.0; color: "#00FFFFFF" }
            }
        }
    }
    Rectangle {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: root.band
        color: "#0B2F96"
        Rectangle {
            anchors { left: parent.left; right: parent.right; bottom: parent.top }
            height: 3
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "#00F59A1B" }
                GradientStop { position: 0.5; color: "#FFF59A1B" }
                GradientStop { position: 1.0; color: "#00F59A1B" }
            }
        }
    }

    Column {
        id: mitten
        anchors.centerIn: parent
        spacing: root.height * 0.03
        opacity: 0

        Image {
            anchors.horizontalCenter: parent.horizontalCenter
            source: "file:///usr/share/klassisk-os/start.svg"
            sourceSize.width: Math.round(root.height * 0.2)
            sourceSize.height: Math.round(root.height * 0.2)
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Välkommen"
            color: "#FFFFFF"
            font.pixelSize: Math.round(root.height * 0.045)
            font.italic: true
            style: Text.Raised
            styleColor: "#1E3F9E"
        }

        // Förloppsrad: tre blå block som glider genom en rundad ram
        Rectangle {
            id: ram
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.round(root.height * 0.2)
            height: Math.round(width * 0.12)
            radius: height / 3
            color: "#0B2F96"
            border.color: "#B9D2FF"
            border.width: 2
            clip: true

            Row {
                id: block
                y: 4
                spacing: 3
                Repeater {
                    model: 3
                    Rectangle {
                        width: ram.height * 0.6
                        height: ram.height - 8
                        radius: 2
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#B9DCFF" }
                            GradientStop { position: 0.45; color: "#3C8CF3" }
                            GradientStop { position: 1.0; color: "#1747B8" }
                        }
                    }
                }
                NumberAnimation on x {
                    from: -block.width
                    to: ram.width
                    duration: 1600
                    loops: Animation.Infinite
                    running: true
                }
            }
        }
    }

    // Tona in direkt, tona ut när skrivbordet är klart
    OpacityAnimator {
        target: mitten
        from: 0; to: 1
        duration: 500
        running: true
    }

    onStageChanged: {
        if (stage === 6) {
            utTonare.start();
        }
    }
    OpacityAnimator {
        id: utTonare
        target: root
        from: 1; to: 0
        duration: 600
    }
}
