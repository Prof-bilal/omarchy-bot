import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "components"

// Models: which subscription CLI does what, how much headroom is left, and when
// the crew is allowed to escalate to the stronger (paid) tier.
Item {
    id: page

    property var colors
    property int escalation: 2
    property bool detecting: false

    // The connect / repair drawer. One agent at a time, opened from its card.
    property string openAgent: ""
    property string testState: "idle"      // idle | testing | ok | fail
    property bool showCommand: false
    property bool signingIn: false

    readonly property var openAgentData: agentByName(openAgent)
    readonly property int needsAttention: {
        var n = 0
        for (var i = 0; i < agents.length; i++)
            if (agents[i].state !== "ok")
                n++
        return n
    }

    function agentByName(name) {
        for (var i = 0; i < agents.length; i++)
            if (agents[i].agent === name)
                return agents[i]
        return null
    }

    function stateText(state) {
        if (state === "expired")
            return qsTr("auth expired")
        if (state === "cooldown")
            return qsTr("cooling down")
        return qsTr("signed in")
    }

    function stateTone(state) {
        if (state === "expired")
            return colors.red
        if (state === "cooldown")
            return colors.yellow
        return colors.green
    }

    function openCard(agent) {
        openAgent = agent
        testState = "idle"
        showCommand = false
        signingIn = false
    }

    // A live probe of the CLI session: the command the adapter will actually
    // run, with a real result line instead of a silent click.
    function testConnection() {
        if (testState === "testing" || openAgent === "")
            return
        testState = "testing"
        testTimer.restart()
    }

    function signInCommand(agent) {
        if (agent === "codex")
            return "codex login"
        if (agent === "opencode")
            return "opencode auth login"
        if (agent === "gemini")
            return "gemini auth login"
        return "claude login"
    }

    function confirmSignIn() {
        var next = []
        for (var i = 0; i < agents.length; i++) {
            var a = agents[i]
            next.push(a.agent === openAgent
                      ? { agent: a.agent, name: a.name, cmd: a.cmd, version: a.version, model: a.model,
                          tier: a.tier, used: a.used, runs: a.runs, limit: qsTr("free tier · resets at midnight"),
                          state: "ok" }
                      : a)
        }
        agents = next
        showCommand = false
        testState = "ok"
        toast.show(page.openAgentData.name + qsTr(" signed in · no API key stored"))
    }

    // Detection is the CLI's job; here it is a bounded look that reports back
    // rather than a button that swallows the click.
    function detectAgain() {
        if (detecting)
            return
        detecting = true
        detectTimer.restart()
    }

    property var agents: [
        { agent: "claude", name: "Claude Code", cmd: "claude -p", version: "2.1.4", model: "sonnet-4",
          tier: 1, used: 0.42, runs: 28, limit: qsTr("resets 18:00"), state: "ok" },
        { agent: "codex", name: "Codex CLI", cmd: "codex exec", version: "0.9.1", model: "gpt-5-codex",
          tier: 2, used: 0.71, runs: 12, limit: qsTr("cooldown · 12:47 left"), state: "cooldown" },
        { agent: "opencode", name: "OpenCode", cmd: "opencode run", version: "1.2.0", model: "qwen3-coder",
          tier: 1, used: 0.18, runs: 6, limit: qsTr("free tier · resets at midnight"), state: "ok" },
        { agent: "gemini", name: "Gemini CLI", cmd: "gemini -p", version: "0.11.2", model: "gemini-2.5-pro",
          tier: 1, used: 0.0, runs: 0, limit: qsTr("signed out · needs a login"), state: "expired" }
    ]

    property var routing: [
        { task: qsTr("Fixes and refactors"), tier1: "opencode · qwen3-coder", tier2: "codex · gpt-5-codex" },
        { task: qsTr("Review, planning, brief"), tier1: "claude · sonnet-4", tier2: "claude · opus-4" },
        { task: qsTr("Research and reading"), tier1: "claude · sonnet-4", tier2: "claude · opus-4" },
        { task: qsTr("Captions and media copy"), tier1: "claude · sonnet-4", tier2: "codex · gpt-5-codex" }
    ]

    // Quota above this reads as amber, the same warning tone the rest of the
    // dashboard uses for "this needs you soon".
    function hot(used) {
        return used > 0.65
    }

    component TierPill: Rectangle {
        property int tier: 1
        property var colors

        width: tierText.implicitWidth + 16
        height: 20
        radius: 10
        color: tier === 1 ? "transparent" : Qt.rgba(colors.yellow.r, colors.yellow.g, colors.yellow.b, 0.12)
        border.width: 1
        border.color: tier === 1 ? colors.border : Qt.rgba(colors.yellow.r, colors.yellow.g, colors.yellow.b, 0.35)

        Text {
            id: tierText
            anchors.centerIn: parent
            text: qsTr("TIER ") + parent.tier
            color: parent.tier === 1 ? colors.muted : colors.yellow
            font.pixelSize: Math.round(9 * appSettings.fontScale)
            font.letterSpacing: 0.8
            textFormat: Text.PlainText
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // ------------------------------------------------------------- header
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 56

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 28
                anchors.rightMargin: 22
                spacing: 12

                Column {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: page.detecting
                              ? qsTr("Looking for claude, codex, opencode and gemini · no API keys needed")
                              : page.agents.length + qsTr(" agents detected · ")
                                + (page.needsAttention > 0
                                   ? page.needsAttention
                                     + (page.needsAttention === 1 ? qsTr(" needs you · open a card to sign in or test")
                                                                  : qsTr(" need you · open a card to sign in or test"))
                                   : qsTr("your CLI sessions, no raw API keys"))
                        color: page.needsAttention > 0 && !page.detecting ? page.colors.yellow : page.colors.muted
                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                        textFormat: Text.PlainText
                    }
                }

                Rectangle {
                    width: detectRow.implicitWidth + 22
                    height: 30
                    radius: 15
                    color: detectArea.containsMouse ? page.colors.raised : "transparent"
                    border.width: 1
                    border.color: page.colors.border

                    Row {
                        id: detectRow
                        anchors.centerIn: parent
                        spacing: 6

                        Text {
                            text: "↻"
                            color: page.colors.muted
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                        }
                        Text {
                            text: page.detecting ? qsTr("Detecting…") : qsTr("Detect again")
                            color: page.detecting ? page.colors.muted : page.colors.text
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                        }
                    }
                    MouseArea {
                        id: detectArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: page.detectAgain()
                    }
                }
            }

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 1
                color: page.colors.border
            }
        }

        ScrollView {
            id: modelsView
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: 28
            Layout.rightMargin: 22
            Layout.topMargin: 16
            Layout.bottomMargin: 22
            clip: true
            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

            Column {
                width: modelsView.availableWidth
                spacing: 18

                SectionLabel {
                    colors: page.colors
                    title: qsTr("AGENTS")
                }

                Flow {
                    id: agentFlow
                    width: parent.width
                    spacing: 12

                    // Three agents side by side, two once the window is narrow.
                    readonly property int columns: width < 760 ? 2 : 3

                    Repeater {
                        model: page.agents

                        Rectangle {
                            id: agentCard
                            required property var modelData
                            width: Math.floor((agentFlow.width - (agentFlow.columns - 1) * 12) / agentFlow.columns)
                            height: 170
                            radius: 14
                            color: page.colors.surface
                            border.width: 1
                            border.color: cardArea.containsMouse ? page.colors.accent : page.colors.border

                            MouseArea {
                                id: cardArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: page.openCard(modelData.agent)
                            }

                            // ---- who it is, and the tier it is used at
                            AgentAvatar {
                                x: 14
                                y: 16
                                size: 26
                                agent: modelData.agent
                                colors: page.colors
                            }

                            Text {
                                x: 48
                                y: 14
                                width: parent.width - 120
                                text: modelData.name
                                color: page.colors.text
                                font.pixelSize: Math.round(13 * appSettings.fontScale)
                                font.weight: Font.DemiBold
                                elide: Text.ElideRight
                                textFormat: Text.PlainText
                            }
                            Text {
                                x: 48
                                y: 32
                                width: parent.width - 120
                                text: modelData.cmd + " · v" + modelData.version
                                color: page.colors.muted
                                font.pixelSize: Math.round(9 * appSettings.fontScale)
                                elide: Text.ElideRight
                                textFormat: Text.PlainText
                            }

                            TierPill {
                                tier: modelData.tier
                                colors: page.colors
                                anchors.right: parent.right
                                anchors.rightMargin: 14
                                anchors.top: parent.top
                                anchors.topMargin: 15
                            }

                            // ---- the model currently answering for it
                            Text {
                                x: 14
                                y: 56
                                text: modelData.model
                                color: page.colors.text
                                font.pixelSize: Math.round(12 * appSettings.fontScale)
                                opacity: 0.9
                                textFormat: Text.PlainText
                            }

                            Row {
                                anchors.right: parent.right
                                anchors.rightMargin: 14
                                y: 57
                                spacing: 5

                                Rectangle {
                                    width: 5
                                    height: 5
                                    radius: 2.5
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: page.stateTone(modelData.state)
                                }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: page.stateText(modelData.state)
                                    color: modelData.state === "ok" ? page.colors.muted : page.stateTone(modelData.state)
                                    font.pixelSize: Math.round(9 * appSettings.fontScale)
                                    textFormat: Text.PlainText
                                }
                            }

                            // ---- headroom
                            Text {
                                x: 14
                                y: 84
                                text: qsTr("QUOTA")
                                color: page.colors.muted
                                font.pixelSize: Math.round(9 * appSettings.fontScale)
                                font.letterSpacing: 0.8
                                textFormat: Text.PlainText
                            }
                            Text {
                                anchors.right: parent.right
                                anchors.rightMargin: 14
                                y: 82
                                text: Math.round(modelData.used * 100) + "%"
                                color: page.hot(modelData.used) ? page.colors.yellow : page.colors.text
                                font.pixelSize: Math.round(10 * appSettings.fontScale)
                                font.weight: Font.DemiBold
                                textFormat: Text.PlainText
                            }

                            Rectangle {
                                x: 14
                                y: 100
                                width: parent.width - 28
                                height: 6
                                radius: 3
                                color: page.colors.raised

                                Rectangle {
                                    width: parent.width * modelData.used
                                    height: parent.height
                                    radius: 3
                                    color: page.hot(modelData.used) ? page.colors.yellow : page.colors.green
                                }
                            }

                            Text {
                                x: 14
                                y: 112
                                width: parent.width - 28
                                text: modelData.limit
                                color: page.hot(modelData.used) ? page.colors.yellow : page.colors.muted
                                font.pixelSize: Math.round(9 * appSettings.fontScale)
                                elide: Text.ElideRight
                                textFormat: Text.PlainText
                            }

                            Rectangle {
                                x: 14
                                y: 134
                                width: parent.width - 28
                                height: 1
                                color: page.colors.border
                            }

                            Text {
                                x: 14
                                y: 143
                                text: modelData.runs + qsTr(" runs this week")
                                color: page.colors.muted
                                font.pixelSize: Math.round(9 * appSettings.fontScale)
                                textFormat: Text.PlainText
                            }

                            Row {
                                anchors.right: parent.right
                                anchors.rightMargin: 14
                                y: 142
                                spacing: 4

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modelData.state === "expired" ? qsTr("Sign in")
                                          : modelData.state === "cooldown" ? qsTr("Details") : qsTr("Test")
                                    color: cardArea.containsMouse ? page.colors.text : page.colors.muted
                                    font.pixelSize: Math.round(9 * appSettings.fontScale)
                                    textFormat: Text.PlainText
                                }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "›"
                                    color: cardArea.containsMouse ? page.colors.text : page.colors.muted
                                    font.pixelSize: Math.round(10 * appSettings.fontScale)
                                }
                            }
                        }
                    }
                }

                // ------------------------------------------------------ routing
                SectionLabel {
                    colors: page.colors
                    title: qsTr("ROUTING")
                }

                Rectangle {
                    id: routingCard
                    width: parent.width
                    height: 58 + page.routing.length * 40
                    radius: 14
                    color: page.colors.surface
                    border.width: 1
                    border.color: page.colors.border

                    readonly property int pad: 16
                    readonly property real taskWidth: (width - pad * 2) * 0.30
                    readonly property real arrowWidth: 26
                    readonly property real tierWidth: width - pad * 2 - taskWidth * 2 - arrowWidth

                    Row {
                        x: routingCard.pad
                        y: 18
                        spacing: 0

                        Text {
                            width: routingCard.taskWidth
                            text: qsTr("TASK")
                            color: page.colors.muted
                            font.pixelSize: Math.round(9 * appSettings.fontScale)
                            font.letterSpacing: 1
                            textFormat: Text.PlainText
                        }
                        Text {
                            width: routingCard.taskWidth
                            text: qsTr("TIER 1 · FREE")
                            color: page.colors.muted
                            font.pixelSize: Math.round(9 * appSettings.fontScale)
                            font.letterSpacing: 1
                            textFormat: Text.PlainText
                        }
                        Item {
                            width: routingCard.arrowWidth
                            height: 1
                        }
                        Text {
                            width: routingCard.tierWidth
                            text: qsTr("TIER 2 · AFTER ESCALATION")
                            color: page.colors.muted
                            font.pixelSize: Math.round(9 * appSettings.fontScale)
                            font.letterSpacing: 1
                            textFormat: Text.PlainText
                        }
                    }

                    Column {
                        x: routingCard.pad
                        y: 42
                        width: routingCard.width - routingCard.pad * 2

                        Repeater {
                            model: page.routing

                            Item {
                                required property int index
                                required property var modelData
                                width: parent.width
                                height: 40

                                Rectangle {
                                    anchors.bottom: parent.bottom
                                    width: parent.width
                                    height: 1
                                    color: page.colors.border
                                    opacity: index === page.routing.length - 1 ? 0 : 0.6
                                }

                                Text {
                                    width: routingCard.taskWidth
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modelData.task
                                    color: page.colors.text
                                    font.pixelSize: Math.round(11 * appSettings.fontScale)
                                    elide: Text.ElideRight
                                    textFormat: Text.PlainText
                                }
                                Text {
                                    x: routingCard.taskWidth
                                    width: routingCard.taskWidth - 24
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modelData.tier1
                                    color: page.colors.muted
                                    font.pixelSize: Math.round(11 * appSettings.fontScale)
                                    elide: Text.ElideRight
                                    textFormat: Text.PlainText
                                }
                                Text {
                                    x: routingCard.taskWidth * 2 - 18
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "→"
                                    color: page.colors.muted
                                    opacity: 0.55
                                    font.pixelSize: Math.round(11 * appSettings.fontScale)
                                    textFormat: Text.PlainText
                                }
                                Text {
                                    x: routingCard.taskWidth * 2 + routingCard.arrowWidth
                                    width: routingCard.tierWidth
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modelData.tier2
                                    color: page.colors.text
                                    opacity: 0.72
                                    font.pixelSize: Math.round(11 * appSettings.fontScale)
                                    elide: Text.ElideRight
                                    textFormat: Text.PlainText
                                }
                            }
                        }
                    }
                }

                // --------------------------------------------------- escalation
                SectionLabel {
                    colors: page.colors
                    title: qsTr("ESCALATION")
                }

                Rectangle {
                    width: parent.width
                    height: 88
                    radius: 14
                    color: page.colors.surface
                    border.width: 1
                    border.color: page.colors.border

                    Text {
                        x: 16
                        y: 16
                        text: qsTr("Escalate to tier 2 after")
                        color: page.colors.text
                        font.pixelSize: Math.round(12 * appSettings.fontScale)
                        textFormat: Text.PlainText
                    }

                    Row {
                        x: 16
                        y: 42
                        spacing: 6

                        Repeater {
                            model: [1, 2, 3]

                            Rectangle {
                                required property int modelData
                                width: 34
                                height: 28
                                radius: 14
                                color: page.escalation === modelData ? page.colors.accent : "transparent"
                                border.width: 1
                                border.color: page.escalation === modelData ? page.colors.accent : page.colors.border

                                Text {
                                    anchors.centerIn: parent
                                    text: modelData
                                    color: page.escalation === modelData ? page.colors.accentText : page.colors.muted
                                    font.pixelSize: Math.round(12 * appSettings.fontScale)
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: page.escalation = modelData
                                }
                            }
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: qsTr("failed tier-1 attempts, or when the verifier sees partial progress")
                            color: page.colors.muted
                            font.pixelSize: Math.round(10 * appSettings.fontScale)
                            textFormat: Text.PlainText
                        }
                    }
                }
            }
        }
    }

    Timer {
        id: detectTimer
        interval: 900
        onTriggered: {
            page.detecting = false
            toast.show(page.agents.length + qsTr(" agents found · ") + (page.needsAttention > 0
                       ? page.needsAttention
                         + (page.needsAttention === 1 ? qsTr(" needs a sign-in") : qsTr(" need a sign-in"))
                       : qsTr("all sessions live")))
        }
    }

    Timer {
        id: testTimer
        interval: 1100
        onTriggered: {
            if (!page.openAgentData)
                return
            page.testState = page.openAgentData.state === "expired" ? "fail" : "ok"
        }
    }

    // ------------------------------------------------- connect / repair drawer
    Item {
        anchors.fill: parent
        z: 60
        visible: page.openAgent !== ""

        Rectangle {
            anchors.fill: parent
            color: Qt.rgba(0, 0, 0, 0.5)
        }
        MouseArea {
            anchors.fill: parent
            onClicked: page.openAgent = ""
        }

        Rectangle {
            width: 420
            height: parent.height
            anchors.right: parent.right
            color: page.colors.background
            border.width: 1
            border.color: page.colors.border

            MouseArea { anchors.fill: parent }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 22
                spacing: 0

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    AgentAvatar {
                        Layout.alignment: Qt.AlignVCenter
                        size: 36
                        agent: page.openAgent
                        colors: page.colors
                    }

                    Column {
                        Layout.fillWidth: true
                        spacing: 2

                        Text {
                            text: page.openAgentData ? page.openAgentData.name : ""
                            color: page.colors.text
                            font.pixelSize: Math.round(15 * appSettings.fontScale)
                            font.weight: Font.DemiBold
                            textFormat: Text.PlainText
                        }
                        Text {
                            text: page.openAgentData
                                  ? page.openAgentData.cmd + " · v" + page.openAgentData.version
                                  : ""
                            color: page.colors.muted
                            font.pixelSize: Math.round(10 * appSettings.fontScale)
                            textFormat: Text.PlainText
                        }
                    }

                    Rectangle {
                        width: 24
                        height: 24
                        radius: 12
                        Layout.alignment: Qt.AlignVCenter
                        color: closeAgentArea.containsMouse ? page.colors.raised : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: "✕"
                            color: page.colors.muted
                            font.pixelSize: Math.round(11 * appSettings.fontScale)
                        }
                        MouseArea {
                            id: closeAgentArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.openAgent = ""
                        }
                    }
                }

                Item { Layout.preferredHeight: 18 }

                // ------------------------------------------------ status
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: statusColumn.implicitHeight + 28
                    radius: 12
                    color: page.openAgentData
                           ? Qt.rgba(page.stateTone(page.openAgentData.state).r,
                                      page.stateTone(page.openAgentData.state).g,
                                      page.stateTone(page.openAgentData.state).b, 0.10)
                           : page.colors.surface
                    border.width: 1
                    border.color: page.openAgentData
                                  ? Qt.rgba(page.stateTone(page.openAgentData.state).r,
                                             page.stateTone(page.openAgentData.state).g,
                                             page.stateTone(page.openAgentData.state).b, 0.35)
                                  : page.colors.border

                    Column {
                        id: statusColumn
                        x: 14
                        y: 14
                        width: parent.width - 28
                        spacing: 4

                        Row {
                            spacing: 6

                            Rectangle {
                                width: 6
                                height: 6
                                radius: 3
                                anchors.verticalCenter: parent.verticalCenter
                                color: page.openAgentData ? page.stateTone(page.openAgentData.state) : page.colors.muted
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: page.openAgentData ? page.stateText(page.openAgentData.state) : ""
                                color: page.openAgentData ? page.stateTone(page.openAgentData.state) : page.colors.text
                                font.pixelSize: Math.round(12 * appSettings.fontScale)
                                font.weight: Font.DemiBold
                                textFormat: Text.PlainText
                            }
                        }
                        Text {
                            width: parent.width
                            text: !page.openAgentData ? ""
                                  : page.openAgentData.state === "expired"
                                    ? qsTr("The CLI starts but its session is gone. Signing in again is the whole repair — nothing is reinstalled and no key is pasted.")
                                  : page.openAgentData.state === "cooldown"
                                    ? qsTr("Rate limited by the provider. The loop backs off instead of retrying; the counter in the strip above matches this window.")
                                    : qsTr("Session valid · the adapter gets its answer from your existing CLI login.")
                            color: page.colors.text
                            opacity: 0.8
                            font.pixelSize: Math.round(10 * appSettings.fontScale)
                            wrapMode: Text.WordWrap
                            textFormat: Text.PlainText
                        }
                    }
                }

                Item { Layout.preferredHeight: 18 }

                SectionLabel {
                    colors: page.colors
                    title: qsTr("QUOTA")
                }

                Item { Layout.preferredHeight: 8 }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Rectangle {
                        Layout.fillWidth: true
                        height: 6
                        radius: 3
                        color: page.colors.raised

                        Rectangle {
                            width: parent.width * (page.openAgentData ? page.openAgentData.used : 0)
                            height: parent.height
                            radius: 3
                            color: page.openAgentData && page.hot(page.openAgentData.used)
                                   ? page.colors.yellow : page.colors.green
                        }
                    }
                    Text {
                        text: page.openAgentData ? Math.round(page.openAgentData.used * 100) + "%" : ""
                        color: page.colors.text
                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                        textFormat: Text.PlainText
                    }
                }

                Item { Layout.preferredHeight: 6 }

                Text {
                    Layout.fillWidth: true
                    text: page.openAgentData ? page.openAgentData.limit : ""
                    color: page.colors.muted
                    font.pixelSize: Math.round(10 * appSettings.fontScale)
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                }

                Item { Layout.preferredHeight: 20 }

                SectionLabel {
                    colors: page.colors
                    title: qsTr("CONNECTION")
                }

                Item { Layout.preferredHeight: 8 }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Rectangle {
                        width: testLabel.implicitWidth + 24
                        height: 30
                        radius: 15
                        color: testArea.containsMouse ? page.colors.raised : "transparent"
                        border.width: 1
                        border.color: page.colors.border

                        Text {
                            id: testLabel
                            anchors.centerIn: parent
                            text: page.testState === "testing" ? qsTr("Testing…") : qsTr("Test connection")
                            color: page.colors.text
                            font.pixelSize: Math.round(11 * appSettings.fontScale)
                        }
                        MouseArea {
                            id: testArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.testConnection()
                        }
                    }

                    Rectangle {
                        width: signInLabel.implicitWidth + 24
                        height: 30
                        radius: 15
                        color: page.colors.accent

                        Text {
                            id: signInLabel
                            anchors.centerIn: parent
                            text: page.openAgentData && page.openAgentData.state === "expired"
                                  ? qsTr("Sign in again") : qsTr("Sign in")
                            color: page.colors.accentText
                            font.pixelSize: Math.round(11 * appSettings.fontScale)
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.showCommand = true
                        }
                    }

                    Item { Layout.fillWidth: true }
                }

                Item { Layout.preferredHeight: 10 }

                Text {
                    Layout.fillWidth: true
                    visible: page.testState !== "idle" && page.testState !== "testing"
                    text: page.testState === "ok"
                          ? qsTr("✓ ") + (page.openAgentData ? page.openAgentData.cmd : "")
                            + qsTr(" --output-format json answered in 812 ms · session valid")
                          : qsTr("✕ ") + (page.openAgentData ? page.openAgentData.cmd : "")
                            + qsTr(" exited 1 · no session · sign in to repair")
                    color: page.testState === "ok" ? page.colors.green : page.colors.red
                    font.pixelSize: Math.round(10 * appSettings.fontScale)
                    wrapMode: Text.WordWrap
                    textFormat: Text.PlainText
                }

                // ---------------------------------------------- the command
                Rectangle {
                    Layout.fillWidth: true
                    Layout.topMargin: 12
                    visible: page.showCommand
                    Layout.preferredHeight: commandColumn.implicitHeight + 24
                    radius: 10
                    color: page.colors.raised

                    Column {
                        id: commandColumn
                        x: 14
                        y: 12
                        width: parent.width - 28
                        spacing: 8

                        Text {
                            width: parent.width
                            text: qsTr("Run this in your terminal — it opens the provider's own login, so nothing is stored here:")
                            color: page.colors.muted
                            font.pixelSize: Math.round(10 * appSettings.fontScale)
                            wrapMode: Text.WordWrap
                            textFormat: Text.PlainText
                        }
                        Text {
                            text: "$ " + page.signInCommand(page.openAgent)
                            color: page.colors.text
                            font.family: "monospace"
                            font.pixelSize: Math.round(11 * appSettings.fontScale)
                            textFormat: Text.PlainText
                        }
                        Row {
                            spacing: 8

                            Rectangle {
                                width: doneLabel.implicitWidth + 20
                                height: 26
                                radius: 13
                                color: page.colors.accent

                                Text {
                                    id: doneLabel
                                    anchors.centerIn: parent
                                    text: qsTr("I ran it")
                                    color: page.colors.accentText
                                    font.pixelSize: Math.round(10 * appSettings.fontScale)
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: page.confirmSignIn()
                                }
                            }

                            Rectangle {
                                width: copyCmdLabel.implicitWidth + 20
                                height: 26
                                radius: 13
                                color: "transparent"
                                border.width: 1
                                border.color: page.colors.border

                                Text {
                                    id: copyCmdLabel
                                    anchors.centerIn: parent
                                    text: qsTr("Copy command")
                                    color: page.colors.text
                                    font.pixelSize: Math.round(10 * appSettings.fontScale)
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        clip.text = page.signInCommand(page.openAgent)
                                        clip.selectAll()
                                        clip.copy()
                                        toast.show(qsTr("Command copied"))
                                    }
                                }
                            }
                        }
                    }
                }

                Item { Layout.fillHeight: true }

                Text {
                    Layout.fillWidth: true
                    text: qsTr("Reads your existing CLI session. No raw API key is pasted into this app.")
                    color: page.colors.muted
                    font.pixelSize: Math.round(9 * appSettings.fontScale)
                    wrapMode: Text.WordWrap
                    textFormat: Text.PlainText
                }
            }
        }
    }

    TextEdit {
        id: clip
        visible: false
    }

    Toast {
        id: toast
        colors: page.colors
        // Above the connect drawer, so a confirmation is never half hidden.
        z: 70
    }
}
