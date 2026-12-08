import QtQuick

// Three dots that breathe while the CLI works — the ChatGPT-style indicator.
Row {
    id: root

    property var colors
    spacing: 5

    Repeater {
        model: 3

        Rectangle {
            required property int index
            width: 6
            height: 6
            radius: 3
            color: root.colors.muted
            opacity: 0.25

            SequentialAnimation on opacity {
                running: true
                loops: Animation.Infinite
                PauseAnimation { duration: index * 140 }
                NumberAnimation { to: 1; duration: 220; easing.type: Easing.OutCubic }
                NumberAnimation { to: 0.25; duration: 220 }
                PauseAnimation { duration: 280 }
            }
        }
    }
}
