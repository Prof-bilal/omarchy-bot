import QtQuick

// A bot mascot. Two things give each bot its own read at small sizes:
//   1. silhouette — head proportions plus one piece of gear worn on the head;
//   2. a face mark (glasses, visor, monocle, headset) for a few roles.
// Everything attaches to the head, so nothing floats beside it.
// Drawn in QML so all colours come from the Omarchy palette.
Item {
    id: root

    property real size: 44
    property var colors
    property color tone: colors.orange
    property string kind: "mechanic"
    property string state: "idle"
    property int phase: 0

    width: size
    height: size

    readonly property bool working: state === "working"
    readonly property bool thinking: state === "thinking"
    readonly property bool awaiting: state === "waiting_approval"
    readonly property bool sleeping: state === "blocked" || state === "paused"
    readonly property bool done: state === "done"

    property real bob: 0
    property real blink: 1
    property real orbit: 0
    property real zz: 0

    // ------------------------------------------------------------- silhouette
    // Each bot family gets a different head so the crew does not read as one
    // shape recoloured fifteen times.
    readonly property string head: {
        switch (kind) {
        case "cto":        return "tall"
        case "archivist":  return "slim"
        case "storyteller": return "slim"
        case "mechanic":   return "wide"
        case "analyst":    return "wide"
        case "pm":         return "wide"
        case "ops":        return "wide"
        case "auditor":    return "angular"
        case "video":      return "angular"
        case "curator":    return "round"
        case "designer":   return "round"
        case "illustrator": return "round"
        case "sales":      return "round"
        case "support":    return "round"
        default:           return "soft"
        }
    }

    readonly property real bodyW: size * (head === "slim" ? 0.70
                                        : head === "tall" ? 0.78
                                        : head === "wide" ? 0.94
                                        : head === "angular" ? 0.84 : 0.86)
    readonly property real bodyH: size * (head === "slim" ? 0.84
                                        : head === "tall" ? 0.74
                                        : head === "wide" ? 0.66
                                        : head === "angular" ? 0.74 : 0.78)
    readonly property real bodyX: (size - bodyW) / 2
    readonly property real bodyY: size - bodyH - size * 0.06
    readonly property real bodyR: bodyW * (head === "round" ? 0.50
                                         : head === "angular" ? 0.20
                                         : head === "wide" ? 0.28 : 0.34)

    readonly property real eyeW: size * 0.095
    readonly property real eyeH: size * 0.150
    readonly property real eyeY: bodyY + bodyH * 0.32 + bob
    readonly property real eye1X: bodyX + bodyW * 0.26
    readonly property real eye2X: bodyX + bodyW * 0.74 - eyeW
    readonly property real mouthY: bodyY + bodyH * 0.70 + bob

    readonly property color tint: Qt.rgba(tone.r, tone.g, tone.b, 0.16)
    readonly property color edge: Qt.rgba(tone.r, tone.g, tone.b, 0.55)

    // Breathing, always on, deliberately slower than the shell's motion.
    NumberAnimation on bob {
        from: 0
        to: -size * 0.03
        duration: 2200
        loops: Animation.Infinite
        easing.type: Easing.InOutSine
        running: true
    }

    SequentialAnimation on blink {
        loops: Animation.Infinite
        running: true
        PauseAnimation { duration: 2400 + root.phase * 370 }
        NumberAnimation { to: 0.12; duration: 70 }
        PauseAnimation { duration: 90 }
        NumberAnimation { to: 1; duration: 120 }
        PauseAnimation { duration: 2800 }
    }

    RotationAnimation on orbit {
        from: 0
        to: 360
        duration: 4200
        loops: Animation.Infinite
        running: root.working
    }

    NumberAnimation on zz {
        from: 0
        to: 1
        duration: 2600
        loops: Animation.Infinite
        running: root.sleeping
    }

    // ------------------------------------------------- features behind head
    // analyst: three bars growing out of the crown, a live chart-head
    Row {
        visible: root.kind === "analyst"
        spacing: root.size * 0.030
        x: root.bodyX + root.bodyW * 0.5 - (root.size * 0.228) / 2
        y: root.bodyY - root.size * 0.135 + root.bob
        width: root.size * 0.228
        height: root.size * 0.15

        Repeater {
            model: [0.40, 0.66, 1.0]

            Rectangle {
                required property real modelData
                width: root.size * 0.060
                height: root.size * 0.15 * modelData
                anchors.bottom: parent.bottom
                radius: width * 0.25
                color: root.tone
            }
        }
    }

    // storyteller: a quill leaning out from behind the head
    Rectangle {
        visible: root.kind === "storyteller"
        x: root.bodyX + root.bodyW * 0.64
        y: root.bodyY - root.size * 0.185 + root.bob
        width: Math.max(1.4, root.size * 0.038)
        height: root.size * 0.330
        radius: 1
        color: root.tone
        rotation: -20
    }
    Rectangle {
        visible: root.kind === "storyteller"
        x: root.bodyX + root.bodyW * 0.50
        y: root.bodyY - root.size * 0.270 + root.bob
        width: root.size * 0.175
        height: root.size * 0.115
        radius: height / 2
        color: root.tone
        rotation: -20
    }

    // support: headband arc behind the head, earcups drawn later
    Rectangle {
        visible: root.kind === "support"
        x: root.bodyX - root.size * 0.035
        y: root.bodyY + root.bob
        width: root.bodyW + root.size * 0.070
        height: root.size * 0.24
        radius: height / 2
        color: "transparent"
        border.width: Math.max(1.4, root.size * 0.035)
        border.color: root.tone
    }

    // cto: antennae
    Rectangle {
        visible: root.kind === "cto"
        x: root.bodyX + root.bodyW * 0.30
        y: root.bodyY - root.size * 0.10 + root.bob
        width: Math.max(1.2, root.size * 0.025)
        height: root.size * 0.13
        color: root.tone
    }
    Rectangle {
        visible: root.kind === "cto"
        x: root.bodyX + root.bodyW * 0.30 - root.size * 0.028
        y: root.bodyY - root.size * 0.150 + root.bob
        width: root.size * 0.070
        height: width
        radius: width / 2
        color: root.tone
    }
    Rectangle {
        visible: root.kind === "cto"
        x: root.bodyX + root.bodyW * 0.66
        y: root.bodyY - root.size * 0.07 + root.bob
        width: Math.max(1.2, root.size * 0.025)
        height: root.size * 0.10
        color: root.tone
    }
    Rectangle {
        visible: root.kind === "cto"
        x: root.bodyX + root.bodyW * 0.66 - root.size * 0.024
        y: root.bodyY - root.size * 0.115 + root.bob
        width: root.size * 0.060
        height: width
        radius: width / 2
        color: root.tone
    }

    // ------------------------------------------------------------------ body
    Rectangle {
        id: shell
        x: root.bodyX
        y: root.bodyY + root.bob
        width: root.bodyW
        height: root.bodyH
        radius: root.bodyR
        color: root.tint
        border.width: 1
        border.color: root.edge
    }

    // ops: bezel + base, so the mascot reads as a screen with a face
    Rectangle {
        visible: root.kind === "ops"
        x: root.bodyX + root.bodyW * 0.10
        y: root.bodyY + root.bodyH * 0.09 + root.bob
        width: root.bodyW * 0.80
        height: root.bodyH * 0.62
        radius: root.bodyR * 0.55
        color: "transparent"
        border.width: Math.max(1, root.size * 0.020)
        border.color: Qt.rgba(root.tone.r, root.tone.g, root.tone.b, 0.45)
    }
    Rectangle {
        visible: root.kind === "ops"
        x: root.bodyX + root.bodyW * 0.22
        y: root.bodyY + root.bodyH * 0.80 + root.bob
        width: root.bodyW * 0.56
        height: Math.max(1.6, root.size * 0.045)
        radius: Math.max(1, root.size * 0.02)
        color: root.tone
        opacity: 0.85
    }

    // support: earcups
    Rectangle {
        visible: root.kind === "support"
        x: root.bodyX - root.size * 0.060
        y: root.bodyY + root.bodyH * 0.34 + root.bob
        width: root.size * 0.105
        height: root.size * 0.200
        radius: root.size * 0.035
        color: root.tone
    }
    Rectangle {
        visible: root.kind === "support"
        x: root.bodyX + root.bodyW - root.size * 0.045
        y: root.bodyY + root.bodyH * 0.34 + root.bob
        width: root.size * 0.105
        height: root.size * 0.200
        radius: root.size * 0.035
        color: root.tone
    }

    // ------------------------------------------------------------- headgear
    // designer: beret
    Rectangle {
        visible: root.kind === "designer"
        x: root.bodyX + root.bodyW * 0.16
        y: root.bodyY - root.size * 0.055 + root.bob
        width: root.bodyW * 0.70
        height: root.size * 0.150
        radius: height / 2
        color: root.tone
        rotation: -10
    }
    Rectangle {
        visible: root.kind === "designer"
        x: root.bodyX + root.bodyW * 0.40
        y: root.bodyY - root.size * 0.068 + root.bob
        width: root.size * 0.055
        height: width
        radius: width / 2
        color: root.tone
        border.width: 1
        border.color: root.colors.background
    }

    // archivist: a book balanced on the head
    Rectangle {
        visible: root.kind === "archivist"
        x: root.bodyX + root.bodyW * 0.16
        y: root.bodyY - root.size * 0.135 + root.bob
        width: root.bodyW * 0.68
        height: root.size * 0.150
        radius: 2
        color: root.tone
        rotation: -4
    }
    Rectangle {
        visible: root.kind === "archivist"
        x: root.bodyX + root.bodyW * 0.27
        y: root.bodyY - root.size * 0.115 + root.bob
        width: Math.max(1, root.size * 0.030)
        height: root.size * 0.105
        radius: 1
        color: root.colors.background
        rotation: -4
        opacity: 0.8
    }

    // mechanic: hard hat
    Rectangle {
        visible: root.kind === "mechanic"
        x: root.bodyX + root.bodyW * 0.16
        y: root.bodyY - root.size * 0.160 + root.bob
        width: root.bodyW * 0.68
        height: root.size * 0.185
        radius: width * 0.30
        color: root.tone
    }
    Rectangle {
        visible: root.kind === "mechanic"
        x: root.bodyX - root.size * 0.010
        y: root.bodyY - root.size * 0.030 + root.bob
        width: root.bodyW + root.size * 0.020
        height: root.size * 0.055
        radius: height / 2
        color: root.tone
    }

    // curator: headscarf, tied at the side
    Rectangle {
        visible: root.kind === "curator"
        x: root.bodyX + root.bodyW * 0.10
        y: root.bodyY - root.size * 0.150 + root.bob
        width: root.bodyW * 0.40
        height: root.bodyW * 0.40
        radius: root.size * 0.035
        color: root.tone
        rotation: 45
    }
    Rectangle {
        visible: root.kind === "curator"
        x: root.bodyX + root.bodyW * 0.50
        y: root.bodyY - root.size * 0.055 + root.bob
        width: root.size * 0.095
        height: width
        radius: width / 2
        color: root.tone
    }

    // illustrator: headband with a brush tucked in it
    Rectangle {
        visible: root.kind === "illustrator"
        x: root.bodyX + root.bodyW * 0.04
        y: root.bodyY + root.size * 0.015 + root.bob
        width: root.bodyW * 0.92
        height: root.size * 0.080
        radius: height / 2
        color: root.tone
        opacity: 0.9
    }
    Rectangle {
        visible: root.kind === "illustrator"
        x: root.bodyX + root.bodyW * 0.26
        y: root.bodyY - root.size * 0.150 + root.bob
        width: Math.max(1.2, root.size * 0.055)
        height: root.size * 0.260
        radius: 1
        color: root.tone
        rotation: -16
    }
    Rectangle {
        visible: root.kind === "illustrator"
        x: root.bodyX + root.bodyW * 0.18
        y: root.bodyY - root.size * 0.215 + root.bob
        width: root.size * 0.130
        height: root.size * 0.100
        radius: height / 2
        color: root.tone
        rotation: -16
    }

    // sales: a sprout — growth
    Rectangle {
        visible: root.kind === "sales"
        x: root.bodyX + root.bodyW * 0.49
        y: root.bodyY - root.size * 0.105 + root.bob
        width: Math.max(1.2, root.size * 0.035)
        height: root.size * 0.160
        color: root.tone
    }
    Rectangle {
        visible: root.kind === "sales"
        x: root.bodyX + root.bodyW * 0.33
        y: root.bodyY - root.size * 0.170 + root.bob
        width: root.size * 0.130
        height: root.size * 0.070
        radius: height / 2
        color: root.tone
        rotation: -28
    }
    Rectangle {
        visible: root.kind === "sales"
        x: root.bodyX + root.bodyW * 0.54
        y: root.bodyY - root.size * 0.205 + root.bob
        width: root.size * 0.130
        height: root.size * 0.070
        radius: height / 2
        color: root.tone
        rotation: 28
    }

    // video: a clapper plate tilted on the head
    Rectangle {
        visible: root.kind === "video"
        x: root.bodyX + root.bodyW * 0.10
        y: root.bodyY - root.size * 0.130 + root.bob
        width: root.bodyW * 0.80
        height: root.size * 0.150
        radius: 2
        color: root.tone
        rotation: -7
    }
    Rectangle {
        visible: root.kind === "video"
        x: root.bodyX + root.bodyW * 0.26
        y: root.bodyY - root.size * 0.145 + root.bob
        width: Math.max(1, root.size * 0.035)
        height: root.size * 0.150
        color: root.colors.background
        rotation: 23
        opacity: 0.8
    }
    Rectangle {
        visible: root.kind === "video"
        x: root.bodyX + root.bodyW * 0.52
        y: root.bodyY - root.size * 0.145 + root.bob
        width: Math.max(1, root.size * 0.035)
        height: root.size * 0.150
        color: root.colors.background
        rotation: 23
        opacity: 0.8
    }

    // pm: a pennant on a pole — a milestone planted
    Rectangle {
        visible: root.kind === "pm"
        x: root.bodyX + root.bodyW * 0.84
        y: root.bodyY - root.size * 0.200 + root.bob
        width: Math.max(1.4, root.size * 0.035)
        height: root.size * 0.260
        color: root.tone
    }
    Rectangle {
        visible: root.kind === "pm"
        x: root.bodyX + root.bodyW * 0.84
        y: root.bodyY - root.size * 0.200 + root.bob
        width: root.size * 0.165
        height: root.size * 0.105
        radius: 1
        color: root.tone
    }

    // ------------------------------------------------------------------ face
    // auditor: a dark visor slot the eyes glow out of
    Rectangle {
        visible: root.kind === "auditor"
        x: root.bodyX + root.bodyW * 0.08
        y: root.eyeY - root.size * 0.040
        width: root.bodyW * 0.84
        height: root.eyeH + root.size * 0.080
        radius: height / 2
        color: root.colors.background
        opacity: 0.85
    }

    Rectangle {
        x: root.eye1X
        y: root.eyeY
        width: root.eyeW
        height: Math.max(1.5, root.eyeH * (root.sleeping ? 0.14 : root.blink))
        radius: width / 2
        color: root.tone
    }
    Rectangle {
        x: root.eye2X
        y: root.eyeY
        width: root.eyeW
        height: Math.max(1.5, root.eyeH * (root.sleeping ? 0.14 : root.blink))
        radius: width / 2
        color: root.tone
        opacity: root.thinking ? 0.55 : 1
    }

    Rectangle {
        visible: !root.sleeping
        x: (root.size - width) / 2
        y: root.mouthY
        width: root.size * 0.150
        height: Math.max(1.5, root.size * 0.055)
        radius: height / 2
        color: Qt.rgba(root.tone.r, root.tone.g, root.tone.b, 0.85)
    }

    Rectangle {
        x: root.bodyX + root.bodyW * 0.06
        y: root.bodyY + root.bodyH * 0.56 + root.bob
        width: root.size * 0.110
        height: root.size * 0.060
        radius: height / 2
        color: Qt.rgba(root.colors.red.r, root.colors.red.g, root.colors.red.b, 0.35)
    }
    Rectangle {
        x: root.bodyX + root.bodyW * 0.94 - root.size * 0.110
        y: root.bodyY + root.bodyH * 0.56 + root.bob
        width: root.size * 0.110
        height: root.size * 0.060
        radius: height / 2
        color: Qt.rgba(root.colors.red.r, root.colors.red.g, root.colors.red.b, 0.35)
    }

    // --------------------------------------------------------- worn on face
    // cto: glasses sized to the eyes, so they frame the face instead of sitting over it
    Rectangle {
        visible: root.kind === "cto"
        x: root.eye1X - root.size * 0.050
        y: root.eyeY - root.size * 0.045
        width: root.eyeW + root.size * 0.100
        height: root.eyeH + root.size * 0.090
        radius: root.size * 0.035
        color: "transparent"
        border.width: Math.max(1, root.size * 0.030)
        border.color: Qt.rgba(root.tone.r, root.tone.g, root.tone.b, 0.8)
    }
    Rectangle {
        visible: root.kind === "cto"
        x: root.eye2X - root.size * 0.050
        y: root.eyeY - root.size * 0.045
        width: root.eyeW + root.size * 0.100
        height: root.eyeH + root.size * 0.090
        radius: root.size * 0.035
        color: "transparent"
        border.width: Math.max(1, root.size * 0.030)
        border.color: Qt.rgba(root.tone.r, root.tone.g, root.tone.b, 0.8)
    }
    Rectangle {
        visible: root.kind === "cto"
        x: root.eye1X - root.size * 0.050 + root.eyeW + root.size * 0.100
        y: root.eyeY + root.eyeH * 0.35
        width: (root.eye2X - root.size * 0.050) - (root.eye1X + root.eyeW + root.size * 0.050)
        height: Math.max(1, root.size * 0.026)
        color: Qt.rgba(root.tone.r, root.tone.g, root.tone.b, 0.8)
    }

    // researcher: a monocle on the right eye, with a chain
    Rectangle {
        visible: root.kind === "researcher"
        x: root.eye2X + root.eyeW / 2 - (root.eyeW + root.size * 0.060) / 2
        y: root.eyeY + root.eyeH / 2 - (root.eyeH + root.size * 0.070) / 2
        width: root.eyeW + root.size * 0.060
        height: root.eyeH + root.size * 0.070
        radius: width / 2
        color: "transparent"
        border.width: Math.max(1, root.size * 0.028)
        border.color: root.tone
    }
    Rectangle {
        visible: root.kind === "researcher"
        x: root.eye2X + root.eyeW + root.size * 0.010
        y: root.eyeY + root.eyeH * 0.90
        width: Math.max(1, root.size * 0.022)
        height: root.size * 0.120
        radius: 1
        color: root.tone
        opacity: 0.6
        rotation: 32
    }
    Rectangle {
        visible: root.kind === "researcher"
        x: root.eye2X + root.eyeW + root.size * 0.075
        y: root.eyeY + root.eyeH * 1.70
        width: Math.max(1, root.size * 0.022)
        height: root.size * 0.100
        radius: 1
        color: root.tone
        opacity: 0.5
        rotation: 32
    }

    // support: mic boom from the left earcup
    Rectangle {
        visible: root.kind === "support"
        x: root.bodyX - root.size * 0.045
        y: root.bodyY + root.bodyH * 0.56 + root.bob
        width: Math.max(1.2, root.size * 0.030)
        height: root.size * 0.200
        radius: 2
        color: root.tone
        rotation: 34
    }

    // -------------------------------------------------------- state flourishes
    // working: a dot orbiting outside the silhouette, like a progress indicator
    Item {
        visible: root.working
        anchors.centerIn: parent
        width: root.size * 1.40
        height: width
        rotation: root.orbit

        Rectangle {
            width: root.size * 0.10
            height: width
            radius: width / 2
            x: parent.width / 2 - width / 2
            y: 0
            color: root.tone
            opacity: 0.9
        }
    }

    // thinking: three dots over the head
    Row {
        visible: root.thinking
        anchors.horizontalCenter: parent.horizontalCenter
        y: -root.size * 0.02
        spacing: root.size * 0.07

        Repeater {
            model: 3
            Rectangle {
                required property int index
                width: Math.max(2, root.size * 0.08)
                height: width
                radius: width / 2
                color: root.tone
                opacity: 0.35
                SequentialAnimation on opacity {
                    loops: Animation.Infinite
                    running: root.thinking
                    PauseAnimation { duration: index * 180 }
                    NumberAnimation { to: 1; duration: 220 }
                    NumberAnimation { to: 0.35; duration: 260 }
                    PauseAnimation { duration: 300 }
                }
            }
        }
    }

    // waiting_approval: a pulsing badge
    Rectangle {
        visible: root.awaiting
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.rightMargin: -root.size * 0.02
        width: root.size * 0.22
        height: width
        radius: width / 2
        color: root.colors.yellow
        border.width: 1
        border.color: root.colors.background

        SequentialAnimation on scale {
            loops: Animation.Infinite
            running: root.awaiting
            NumberAnimation { to: 1.25; duration: 700; easing.type: Easing.InOutSine }
            NumberAnimation { to: 1; duration: 700; easing.type: Easing.InOutSine }
        }
    }

    // sleeping: a drifting z
    Text {
        visible: root.sleeping
        text: "z"
        color: root.colors.muted
        font.pixelSize: Math.round(root.size * 0.26)
        x: root.size * 0.74
        y: root.size * 0.10 - root.zz * root.size * 0.30
        opacity: (1 - root.zz) * 0.85
    }

    // done: a sparkle
    Rectangle {
        visible: root.done
        x: root.size * 0.80
        y: root.size * 0.04
        width: root.size * 0.14
        height: width
        rotation: 45
        color: root.tone

        SequentialAnimation on opacity {
            loops: Animation.Infinite
            running: root.done
            NumberAnimation { to: 0.35; duration: 500 }
            NumberAnimation { to: 1; duration: 500 }
        }
    }
}
