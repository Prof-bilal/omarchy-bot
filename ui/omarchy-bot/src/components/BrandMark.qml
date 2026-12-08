import QtQuick

// The Omarchy-bot mark: Omarchy's arch silhouette that reads as a bot head,
// with two eyes cut out of it. Used at 18px in the top bar and, in the same
// geometry, as the app icon (share/omarchy-bot-ui.svg).
//
// It is alive: the head rounds itself from a soft squircle into a full arch
// and back, blinks (sometimes twice), glances left and right, and hops off the
// baseline now and then. `animated: false` freezes it for stills.
//
// The motion is driven by timers that set a value and let a Behavior ease it,
// rather than by property-source animations: it keeps the phases independent
// and behaves the same in every renderer.
Item {
    id: root

    property real size: 22
    property color tone: "#FFD60A"
    property color cut: "#1C1C1E"
    property bool animated: true

    width: size
    height: size

    readonly property real headWidth: Math.round(size * 0.80)
    readonly property real headHeight: Math.round(size * 0.92)
    readonly property real headX: (size - headWidth) / 2
    readonly property real headTop: size - headHeight

    // 0 = soft corners, 1 = fully round. Flipped by the breathing timer.
    property real breath: 0
    // 1 = eyes open, 0.08 = mid-blink.
    property real eyeOpen: 1
    // -1 = looking left, 0 = forward, 1 = looking right.
    property real glance: 0
    // 0 = standing, 1 = at the top of a small hop.
    property real hop: 0

    property int blinks: 0

    Behavior on breath { NumberAnimation { duration: 2800; easing.type: Easing.InOutQuad } }
    Behavior on eyeOpen { NumberAnimation { duration: 90; easing.type: Easing.OutQuad } }
    Behavior on glance { NumberAnimation { duration: 240; easing.type: Easing.InOutQuad } }
    Behavior on hop { NumberAnimation { duration: 210; easing.type: Easing.OutQuad } }

    Item {
        id: face
        x: 0
        y: 0
        width: root.size
        height: root.size

        transform: Translate {
            y: -root.hop * root.size * 0.075
        }

        Rectangle {
            id: head
            x: root.headX
            y: root.headTop
            width: root.headWidth
            height: root.headHeight
            radius: width * (0.32 + 0.22 * root.breath)
            color: root.tone

            // Breathing widens it, a hop stretches it upward and thins it.
            transform: [
                Scale {
                    origin.x: head.width / 2
                    origin.y: head.height / 2
                    xScale: 1 + 0.05 * root.breath - 0.045 * root.hop
                    yScale: 1 - 0.035 * root.breath + 0.07 * root.hop
                }
            ]
        }

        component Eye: Rectangle {
            width: Math.max(2, root.size * 0.15)
            height: Math.max(2.5, root.size * 0.17)
            radius: width / 2
            color: root.cut

            transform: Scale {
                origin.x: width / 2
                origin.y: height / 2
                yScale: root.eyeOpen
            }
        }

        Eye {
            id: leftEye
            x: head.x + head.width * 0.26 + root.glance * root.size * 0.04
            y: head.y + head.height * 0.40
        }
        Eye {
            id: rightEye
            x: head.x + head.width * 0.56 + root.glance * root.size * 0.04
            y: head.y + head.height * 0.40
        }
    }

    // ------------------------------------------------------------- breathing
    Timer {
        interval: 2800
        running: root.animated
        repeat: true
        onTriggered: root.breath = root.breath > 0.5 ? 0 : 1
    }

    // -------------------------------------------------------------- blinking
    Timer {
        interval: 2400
        running: root.animated
        repeat: true
        onTriggered: {
            root.blinks++
            root.eyeOpen = 0.08
            reopen.start()
            if (root.blinks % 3 === 0)
                secondBlink.start()
        }
    }
    Timer {
        id: reopen
        interval: 110
        onTriggered: root.eyeOpen = 1
    }
    Timer {
        id: secondBlink
        interval: 340
        onTriggered: {
            root.eyeOpen = 0.08
            reopen.start()
        }
    }

    // -------------------------------------------------------------- glancing
    Timer {
        interval: 5400
        running: root.animated
        repeat: true
        onTriggered: {
            root.glance = 1
            glanceBack.start()
        }
    }
    Timer {
        id: glanceBack
        interval: 900
        onTriggered: {
            root.glance = -1
            glanceHome.start()
        }
    }
    Timer {
        id: glanceHome
        interval: 800
        onTriggered: root.glance = 0
    }

    // --------------------------------------------------------------- hopping
    Timer {
        interval: 6800
        running: root.animated
        repeat: true
        onTriggered: {
            root.hop = 1
            land.start()
        }
    }
    Timer {
        id: land
        interval: 220
        onTriggered: root.hop = 0
    }
}
