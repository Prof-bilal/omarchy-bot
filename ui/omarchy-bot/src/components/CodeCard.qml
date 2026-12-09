import QtQuick
import QtQuick.Layouts

// Monospace block with a copy button — the only rich-looking thing agent
// output is allowed to produce. Everything else stays plain text.
Rectangle {
    id: card

    property string code: ""
    property var colors

    property bool copied: false

    implicitHeight: header.height + block.height + 14
    radius: 10
    color: colors.surface
    border.color: colors.border
    border.width: 1
    clip: true

    Item {
        id: header
        width: parent.width
        height: 28

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            text: "shell"
            color: card.colors.muted
            font.pixelSize: Math.round(10 * appSettings.fontScale)
            font.letterSpacing: 0.6
        }

        Rectangle {
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            width: copyLabel.implicitWidth + 14
            height: 20
            radius: 6
            color: copyArea.containsMouse ? card.colors.raised : "transparent"

            Text {
                id: copyLabel
                anchors.centerIn: parent
                text: card.copied ? qsTr("Copied") : qsTr("Copy")
                color: card.copied ? card.colors.accent : card.colors.muted
                font.pixelSize: Math.round(10 * appSettings.fontScale)
            }
            MouseArea {
                id: copyArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    block.selectAll()
                    block.copy()
                    block.deselect()
                    card.copied = true
                    resetTimer.restart()
                }
            }
        }

        Timer {
            id: resetTimer
            interval: 1400
            onTriggered: card.copied = false
        }
    }

    TextEdit {
        id: block
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: header.bottom
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        height: Math.min(contentHeight, 220)
        readOnly: true
        selectByMouse: true
        textFormat: TextEdit.PlainText
        text: card.code
        color: card.colors.text
        selectionColor: card.colors.accent
        selectedTextColor: card.colors.accentText
        font.family: "monospace"
        font.pixelSize: Math.round(12 * appSettings.fontScale)
        wrapMode: TextEdit.NoWrap
        clip: true
    }
}
