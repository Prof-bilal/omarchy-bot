import QtQuick

// Pill-shaped filter chip, shared by the dashboard pages.
Rectangle {
    id: chip

    property var colors
    property string label: ""
    property bool current: false
    signal tapped()

    width: labelText.implicitWidth + 22
    height: 26
    radius: 13
    color: current ? colors.raised : "transparent"
    border.width: 1
    border.color: current ? colors.accent : colors.border

    Text {
        id: labelText
        anchors.centerIn: parent
        text: chip.label
        color: chip.current ? chip.colors.text : chip.colors.muted
        font.pixelSize: Math.round(11 * appSettings.fontScale)
        textFormat: Text.PlainText
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: chip.tapped()
    }
}
