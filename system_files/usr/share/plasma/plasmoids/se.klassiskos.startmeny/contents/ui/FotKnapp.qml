// Knapparna Logga ut / Stäng av längst ned i startmenyn
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

MouseArea {
    id: knapp
    property string text
    property string ikon
    signal klickad()

    Layout.preferredHeight: Kirigami.Units.gridUnit * 1.9
    Layout.preferredWidth: innehall.implicitWidth + Kirigami.Units.largeSpacing
    hoverEnabled: true
    onClicked: klickad()

    Rectangle {
        anchors.fill: parent
        radius: 3
        color: "#FFFFFF"
        opacity: knapp.pressed ? 0.30 : (knapp.containsMouse ? 0.18 : 0)
    }
    RowLayout {
        id: innehall
        anchors.centerIn: parent
        spacing: Kirigami.Units.smallSpacing
        Kirigami.Icon {
            Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
            Layout.preferredHeight: Layout.preferredWidth
            source: knapp.ikon
        }
        Text {
            text: knapp.text
            color: "#FFFFFF"
        }
    }
}
