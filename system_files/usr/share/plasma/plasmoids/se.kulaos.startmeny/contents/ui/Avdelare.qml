// Tunn linje mellan grupper i startmenyn
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Item {
    property color farg: "#D5D2C5"
    Layout.fillWidth: true
    Layout.preferredHeight: Kirigami.Units.smallSpacing * 3
    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: Kirigami.Units.smallSpacing
        anchors.rightMargin: Kirigami.Units.smallSpacing
        height: 1
        color: parent.farg
    }
}
