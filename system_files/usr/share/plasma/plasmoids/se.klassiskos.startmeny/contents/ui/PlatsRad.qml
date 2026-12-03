// En rad i högra kolumnen (Mina dokument, Kontrollpanelen …)
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

MouseArea {
    id: rad
    property string text
    property string ikon
    property bool fet: false
    signal klickad()

    Layout.fillWidth: true
    Layout.preferredHeight: Kirigami.Units.gridUnit * (fet ? 2.0 : 1.7)
    hoverEnabled: true
    onClicked: klickad()

    Rectangle {
        anchors.fill: parent
        radius: 3
        color: rad.containsMouse ? "#316AC5" : "transparent"
    }
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Kirigami.Units.smallSpacing
        spacing: Kirigami.Units.smallSpacing
        Kirigami.Icon {
            Layout.preferredWidth: rad.fet ? Kirigami.Units.iconSizes.smallMedium + 4 : Kirigami.Units.iconSizes.smallMedium
            Layout.preferredHeight: Layout.preferredWidth
            source: rad.ikon
        }
        Text {
            Layout.fillWidth: true
            text: rad.text
            font.bold: rad.fet
            elide: Text.ElideRight
            color: rad.containsMouse ? "#FFFFFF" : "#0A246A"
        }
    }
}
