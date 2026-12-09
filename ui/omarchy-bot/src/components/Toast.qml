import QtQuick

// A one-line confirmation that fades in at the bottom of a page, so an action
// that changes local mock state does not end in silence. Not interactive: the
// item takes no mouse events, only the pill is drawn.
Item {
    id: root

    property var colors
    property string message: ""
    property int duration: 2600

    anchors.bottom: parent ? parent.bottom : undefined
    anchors.bottomMargin: 18
    anchors.horizontalCenter: parent ? parent.horizontalCenter : undefined
    width: pill.width
    height: pill.height
    z: 40
    opacity: 0
    visible: opacity > 0

    function show(text) {
        root.message = text
        root.opacity = 1
        hideTimer.restart()
    }

    Rectangle {
        id: pill
        width: label.implicitWidth + 30
        height: 32
        radius: 16
        // Opaque: cards below must not read through the message.
        color: root.colors.background
        border.width: 1
        border.color: root.colors.border

        Text {
            id: label
            anchors.centerIn: parent
            text: root.message
            color: root.colors.text
            font.pixelSize: Math.round(11 * appSettings.fontScale)
            textFormat: Text.PlainText
        }
    }

    Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

    Timer {
        id: hideTimer
        interval: root.duration
        onTriggered: root.opacity = 0
    }
}
