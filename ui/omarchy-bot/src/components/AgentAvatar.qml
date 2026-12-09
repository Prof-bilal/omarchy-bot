import QtQuick

// A cute little mascot per agent, drawn in QML so it takes the Omarchy
// palette instead of shipping three fixed bitmaps. The silhouette and the eyes
// are what tell them apart at 22px.
Item {
    id: root

    property string agent: "claude"
    property real size: 22
    property var colors

    width: size
    height: size

    readonly property color tone: agent === "claude" ? colors.orange
                                : agent === "codex" ? colors.green
                                : agent === "opencode" ? colors.blue
                                : agent === "gemini" ? colors.magenta
                                : colors.muted
    readonly property real corner: agent === "codex" ? size * 0.26
                                  : agent === "opencode" ? size * 0.34
                                  : agent === "gemini" ? size * 0.30
                                  : size * 0.46
    readonly property real eyeWidth: agent === "opencode" ? size * 0.15 : size * 0.11
    readonly property real eyeHeight: agent === "opencode" ? size * 0.07 : size * 0.15

    Rectangle {
        anchors.fill: parent
        radius: root.corner
        color: Qt.rgba(root.tone.r, root.tone.g, root.tone.b, 0.18)
        border.width: 1
        border.color: Qt.rgba(root.tone.r, root.tone.g, root.tone.b, 0.5)
    }

    Rectangle {
        x: root.size * 0.29
        y: root.size * 0.38
        width: root.eyeWidth
        height: root.eyeHeight
        radius: root.eyeWidth / 2
        color: root.tone
    }
    Rectangle {
        x: root.size * 0.58
        y: root.size * 0.38
        width: root.eyeWidth
        height: root.eyeHeight
        radius: root.eyeWidth / 2
        color: root.tone
    }

    // Blush, because they are supposed to be cute.
    Rectangle {
        x: root.size * 0.17
        y: root.size * 0.60
        width: root.size * 0.13
        height: root.size * 0.075
        radius: height / 2
        color: Qt.rgba(root.colors.red.r, root.colors.red.g, root.colors.red.b, 0.45)
    }
    Rectangle {
        x: root.size * 0.70
        y: root.size * 0.60
        width: root.size * 0.13
        height: root.size * 0.075
        radius: height / 2
        color: Qt.rgba(root.colors.red.r, root.colors.red.g, root.colors.red.b, 0.45)
    }

    Rectangle {
        x: (root.size - width) / 2
        y: root.size * 0.68
        width: root.size * 0.16
        height: Math.max(1.5, root.size * 0.07)
        radius: height / 2
        color: Qt.rgba(root.tone.r, root.tone.g, root.tone.b, 0.85)
    }

    // A little sparkle over claude, ears on codex, a cursor bar on opencode.
    Rectangle {
        visible: root.agent === "claude"
        x: root.size * 0.80
        y: root.size * 0.06
        width: root.size * 0.14
        height: width
        rotation: 45
        color: root.tone
        opacity: 0.9
    }
    Rectangle {
        visible: root.agent === "codex"
        x: root.size * 0.14
        y: -root.size * 0.04
        width: root.size * 0.13
        height: root.size * 0.12
        radius: 1.5
        color: root.tone
        opacity: 0.75
    }
    Rectangle {
        visible: root.agent === "codex"
        x: root.size * 0.73
        y: -root.size * 0.04
        width: root.size * 0.13
        height: root.size * 0.12
        radius: 1.5
        color: root.tone
        opacity: 0.75
    }
    Rectangle {
        visible: root.agent === "opencode"
        x: root.size * 0.30
        y: root.size * 0.68
        width: root.size * 0.20
        height: Math.max(1.5, root.size * 0.07)
        radius: height / 2
        color: Qt.rgba(root.tone.r, root.tone.g, root.tone.b, 0.85)
    }
}
