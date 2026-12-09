import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "components"

// Settings: everything the dashboard persists, grouped so it stays readable.
// Writes go straight to the SettingsStore, which saves to
// ~/.config/omarchy-bot/settings.json.
Item {
    id: page

    property var colors
    property var settings
    property string section: "general"
    property bool resetOpen: false

    signal back()
    signal runSetup()
    signal openPlugins()

    readonly property var sections: [
        { key: "general", label: qsTr("General") },
        { key: "agents", label: qsTr("Agents & model") },
        { key: "permissions", label: qsTr("Permissions") },
        { key: "notifications", label: qsTr("Notifications") },
        { key: "budget", label: qsTr("Budget & limits") },
        { key: "shortcuts", label: qsTr("Shortcuts") },
        { key: "data", label: qsTr("Data") },
        { key: "about", label: qsTr("About") }
    ]

    property var agents: [
        { name: "claude", label: "Claude Code", cmd: "claude -p", ver: "2.1.4", tier: qsTr("tier 1 · 2"), models: ["sonnet-4", "opus-4"] },
        { name: "codex", label: "Codex CLI", cmd: "codex exec", ver: "0.9.1", tier: qsTr("tier 2"), models: ["gpt-5-codex"] },
        { name: "opencode", label: "OpenCode", cmd: "opencode run", ver: "1.2.0", tier: qsTr("tier 1 · free"), models: ["qwen3-coder"] }
    ]

    property var connectedPlugins: [
        { name: "Gmail", detail: qsTr("read + draft · you@omarchy.dev"), tone: "green" },
        { name: "GitHub", detail: qsTr("read · @abullah"), tone: "green" },
        { name: "Local files", detail: qsTr("read-only · ~/Projects"), tone: "green" },
        { name: "RSS & newsletters", detail: qsTr("12 feeds"), tone: "green" }
    ]

    property var shortcuts: [
        { keys: "Ctrl N", what: qsTr("New chat") },
        { keys: "Ctrl ,", what: qsTr("Settings") },
        { keys: "Ctrl 1 … 8", what: qsTr("Jump to a tab") },
        { keys: "↩", what: qsTr("Send the message") },
        { keys: "⇧ ↩", what: qsTr("New line in the composer") },
        { keys: "esc", what: qsTr("Close a dialog or panel") }
    ]

    readonly property var appearanceOptions: [
        { key: "follow", label: qsTr("Follow theme") },
        { key: "dark", label: qsTr("Dark") },
        { key: "light", label: qsTr("Light") }
    ]

    function modelsFor(agentName) {
        for (var i = 0; i < agents.length; i++)
            if (agents[i].name === agentName)
                return agents[i].models
        return []
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // ------------------------------------------------------------ header
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 56

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 28
                anchors.rightMargin: 22
                spacing: 12

                Rectangle {
                    width: 28
                    height: 28
                    radius: 14
                    color: backArea.containsMouse ? page.colors.raised : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "←"
                        color: page.colors.muted
                        font.pixelSize: Math.round(14 * appSettings.fontScale)
                    }
                    MouseArea {
                        id: backArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: page.back()
                    }
                }

                Column {
                    Layout.fillWidth: true
                    spacing: 2
                    Text {
                        text: qsTr("Settings")
                        color: page.colors.text
                        font.pixelSize: Math.round(15 * appSettings.fontScale)
                        font.weight: Font.DemiBold
                    }
                    Text {
                        text: qsTr("Saved to ~/.config/omarchy-bot/settings.json")
                        color: page.colors.muted
                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                        textFormat: Text.PlainText
                    }
                }

                Rectangle {
                    width: setupText.implicitWidth + 26
                    height: 30
                    radius: 15
                    color: setupArea.containsMouse ? page.colors.raised : "transparent"
                    border.width: 1
                    border.color: page.colors.border

                    Text {
                        id: setupText
                        anchors.centerIn: parent
                        text: qsTr("Run setup again")
                        color: page.colors.text
                        font.pixelSize: Math.round(12 * appSettings.fontScale)
                    }
                    MouseArea {
                        id: setupArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: page.runSetup()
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

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: 24
            Layout.rightMargin: 24
            Layout.topMargin: 18
            Layout.bottomMargin: 22
            spacing: 24

            // -------------------------------------------------------- nav
            Column {
                width: 168
                spacing: 2

                Repeater {
                    model: page.sections

                    Rectangle {
                        required property var modelData
                        width: parent.width
                        height: 30
                        radius: 8
                        color: page.section === modelData.key ? page.colors.raised
                             : navArea.containsMouse ? page.colors.raised : "transparent"

                        Rectangle {
                            visible: page.section === modelData.key
                            width: 3
                            height: 14
                            radius: 1.5
                            anchors.left: parent.left
                            anchors.leftMargin: 2
                            anchors.verticalCenter: parent.verticalCenter
                            color: page.colors.accent
                        }
                        Text {
                            x: 12
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.label
                            color: page.section === modelData.key ? page.colors.text : page.colors.muted
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                            textFormat: Text.PlainText
                        }
                        MouseArea {
                            id: navArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.section = modelData.key
                        }
                    }
                }
            }

            // ---------------------------------------------------- content
            ScrollView {
                id: settingsScroll
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                contentWidth: availableWidth
                ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

                Column {
                    width: settingsScroll.availableWidth
                    spacing: 0

                    // ------------------------------------------------- general
                    Column {
                        width: parent.width
                        visible: page.section === "general"
                        spacing: 0

                        SectionTitle { text: qsTr("APPEARANCE") }

                        Row {
                            width: parent.width
                            spacing: 6

                            Repeater {
                                model: page.appearanceOptions

                                Segment {
                                    required property var modelData
                                    label: modelData.label
                                    selected: page.settings.appearance === modelData.key
                                    onTapped: page.settings.appearance = modelData.key
                                }
                            }
                        }

                        Item { width: parent.width; height: 16 }

                        Item {
                            width: parent.width
                            height: 46

                            Text {
                                anchors.left: parent.left
                                y: 4
                                text: qsTr("Text size")
                                color: page.colors.text
                                font.pixelSize: Math.round(13 * appSettings.fontScale)
                            }
                            Text {
                                anchors.left: parent.left
                                y: 22
                                width: Math.max(0, parent.width - 210)
                                text: qsTr("Scales text across the dashboard · keeps row heights")
                                color: page.colors.muted
                                font.pixelSize: Math.round(10 * appSettings.fontScale)
                                elide: Text.ElideRight
                                textFormat: Text.PlainText
                            }

                            Row {
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.topMargin: 9
                                spacing: 6

                                Repeater {
                                    model: [0.9, 1.0, 1.1, 1.2]

                                    Rectangle {
                                        required property real modelData
                                        width: 44
                                        height: 28
                                        radius: 14
                                        color: Math.abs(page.settings.fontScale - modelData) < 0.01 ? page.colors.accent : "transparent"
                                        border.width: 1
                                        border.color: Math.abs(page.settings.fontScale - modelData) < 0.01 ? page.colors.accent : page.colors.border

                                        Text {
                                            anchors.centerIn: parent
                                            text: Math.round(modelData * 100) + "%"
                                            color: Math.abs(page.settings.fontScale - modelData) < 0.01 ? page.colors.accentText : page.colors.muted
                                            font.pixelSize: Math.round(11 * appSettings.fontScale)
                                        }
                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: page.settings.fontScale = modelData
                                        }
                                    }
                                }
                            }
                        }

                        SectionTitle { text: qsTr("COMPOSER") }

                        ToggleRow {
                            label: qsTr("Enter sends the message")
                            hint: qsTr("Otherwise Enter makes a new line and ⇧ Enter sends")
                            on: page.settings.enterToSend
                            onToggled: page.settings.enterToSend = !page.settings.enterToSend
                        }
                        ToggleRow {
                            label: qsTr("Show typing dots")
                            hint: qsTr("While the CLI is working on a reply")
                            on: page.settings.showTyping
                            onToggled: page.settings.showTyping = !page.settings.showTyping
                        }
                        ToggleRow {
                            label: qsTr("Follow new messages")
                            hint: qsTr("Jump to the reply unless you scrolled up")
                            on: page.settings.autoScroll
                            onToggled: page.settings.autoScroll = !page.settings.autoScroll
                        }
                    }

                    // -------------------------------------------------- agents
                    Column {
                        width: parent.width
                        visible: page.section === "agents"
                        spacing: 0

                        SectionTitle { text: qsTr("AGENT") }

                        Column {
                            width: parent.width
                            spacing: 8

                            Repeater {
                                model: page.agents

                                Rectangle {
                                    id: agentRow
                                    required property var modelData

                                    width: parent.width
                                    height: 58
                                    radius: 12
                                    color: page.colors.surface
                                    border.width: 1
                                    border.color: page.settings.agent === modelData.name ? page.colors.accent : page.colors.border

                                    Column {
                                        x: 14
                                        anchors.verticalCenter: parent.verticalCenter
                                        spacing: 2
                                        Text {
                                            text: modelData.label
                                            color: page.colors.text
                                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                                            font.weight: Font.DemiBold
                                        }
                                        Text {
                                            text: modelData.cmd + " · v" + modelData.ver
                                            color: page.colors.muted
                                            font.pixelSize: Math.round(10 * appSettings.fontScale)
                                        }
                                    }

                                    Row {
                                        anchors.right: parent.right
                                        anchors.rightMargin: 14
                                        anchors.verticalCenter: parent.verticalCenter
                                        spacing: 8

                                        Text {
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: modelData.tier
                                            color: page.colors.muted
                                            font.pixelSize: Math.round(10 * appSettings.fontScale)
                                        }
                                        Rectangle {
                                            width: 16
                                            height: 16
                                            radius: 8
                                            anchors.verticalCenter: parent.verticalCenter
                                            color: page.settings.agent === agentRow.modelData.name ? page.colors.accent : "transparent"
                                            border.width: 1
                                            border.color: page.settings.agent === agentRow.modelData.name ? page.colors.accent : page.colors.border

                                            Text {
                                                visible: page.settings.agent === agentRow.modelData.name
                                                anchors.centerIn: parent
                                                text: "✓"
                                                color: page.colors.accentText
                                                font.pixelSize: Math.round(9 * appSettings.fontScale)
                                            }
                                        }
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            page.settings.agent = modelData.name
                                            page.settings.model = modelData.models[0]
                                        }
                                    }
                                }
                            }
                        }

                        SectionTitle { text: qsTr("MODEL") }

                        Flow {
                            width: parent.width
                            spacing: 6

                            Repeater {
                                model: page.modelsFor(page.settings.agent)

                                Chip {
                                    required property string modelData
                                    colors: page.colors
                                    label: modelData
                                    current: page.settings.model === modelData
                                    onTapped: page.settings.model = modelData
                                }
                            }
                        }

                        Item { width: parent.width; height: 14 }

                        Text {
                            width: parent.width
                            text: qsTr("Escalation and quota routing live in Models — this only picks the default the composer starts with.")
                            color: page.colors.muted
                            font.pixelSize: Math.round(11 * appSettings.fontScale)
                            wrapMode: Text.WordWrap
                        }
                    }

                    // --------------------------------------------- permissions
                    Column {
                        width: parent.width
                        visible: page.section === "permissions"
                        spacing: 0

                        SectionTitle { text: qsTr("WHAT THE CREW MAY DO") }

                        ToggleRow {
                            label: qsTr("Read project files and git history")
                            hint: qsTr("Without this every bot is read-only and cannot propose a fix")
                            on: page.settings.allowWrites
                            onToggled: page.settings.allowWrites = !page.settings.allowWrites
                        }
                        ToggleRow {
                            label: qsTr("Reach the network")
                            hint: qsTr("Web research, package lookups and URL fetches")
                            on: page.settings.allowNetwork
                            onToggled: page.settings.allowNetwork = !page.settings.allowNetwork
                        }
                        ToggleRow {
                            label: qsTr("Send, publish and pay")
                            hint: qsTr("Off means those actions always wait in Approvals")
                            on: page.settings.allowSend
                            onToggled: page.settings.allowSend = !page.settings.allowSend
                        }

                        SectionTitle { text: qsTr("HOW IT APPLIES") }

                        Rectangle {
                            width: parent.width
                            height: 96
                            radius: 12
                            color: page.colors.surface
                            border.width: 1
                            border.color: page.colors.border

                            Column {
                                anchors.fill: parent
                                anchors.margins: 14
                                spacing: 7

                                Repeater {
                                    model: [
                                        qsTr("Every run happens in its own git worktree — the live tree is never touched."),
                                        qsTr("A bot's own access list can only narrow these switches, never widen them."),
                                        qsTr("Sending, publishing, merging and paying always pass through Approvals.")
                                    ]

                                    Row {
                                        required property string modelData
                                        width: parent.width
                                        spacing: 8

                                        Text {
                                            text: "·"
                                            color: page.colors.muted
                                            font.pixelSize: Math.round(11 * appSettings.fontScale)
                                        }
                                        Text {
                                            width: parent.width - 16
                                            text: modelData
                                            color: page.colors.muted
                                            font.pixelSize: Math.round(11 * appSettings.fontScale)
                                            wrapMode: Text.WordWrap
                                            textFormat: Text.PlainText
                                        }
                                    }
                                }
                            }
                        }

                        SectionTitle { text: qsTr("CONNECTED PLUGINS") }

                        Column {
                            width: parent.width
                            spacing: 6

                            Repeater {
                                model: page.connectedPlugins

                                Rectangle {
                                    required property var modelData
                                    width: parent.width
                                    height: 44
                                    radius: 10
                                    color: page.colors.surface
                                    border.width: 1
                                    border.color: page.colors.border

                                    Column {
                                        x: 12
                                        anchors.verticalCenter: parent.verticalCenter
                                        spacing: 1
                                        Text {
                                            text: modelData.name
                                            color: page.colors.text
                                            font.pixelSize: Math.round(11 * appSettings.fontScale)
                                        }
                                        Text {
                                            text: modelData.detail
                                            color: page.colors.muted
                                            font.pixelSize: Math.round(9 * appSettings.fontScale)
                                        }
                                    }
                                    Text {
                                        anchors.right: parent.right
                                        anchors.rightMargin: 12
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: qsTr("connected")
                                        color: page.colors.green
                                        font.pixelSize: Math.round(10 * appSettings.fontScale)
                                    }
                                }
                            }

                            Item { width: 1; height: 4 }

                            Rectangle {
                                width: 150
                                height: 28
                                radius: 14
                                color: openPluginsArea.containsMouse ? page.colors.raised : "transparent"
                                border.width: 1
                                border.color: page.colors.border

                                Text {
                                    anchors.centerIn: parent
                                    text: qsTr("Manage plugins")
                                    color: page.colors.text
                                    font.pixelSize: Math.round(11 * appSettings.fontScale)
                                }
                                MouseArea {
                                    id: openPluginsArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: page.openPlugins()
                                }
                            }
                        }
                    }

                    // -------------------------------------------- notifications
                    Column {
                        width: parent.width
                        visible: page.section === "notifications"
                        spacing: 0

                        SectionTitle { text: qsTr("DESKTOP NOTIFICATIONS") }

                        ToggleRow {
                            label: qsTr("An action is waiting for approval")
                            hint: qsTr("Batched to one notification per five minutes")
                            on: page.settings.notifyApprovals
                            onToggled: page.settings.notifyApprovals = !page.settings.notifyApprovals
                        }
                        ToggleRow {
                            label: qsTr("A run finishes")
                            hint: qsTr("Verified, failed or aborted, with the verifier result")
                            on: page.settings.notifyRuns
                            onToggled: page.settings.notifyRuns = !page.settings.notifyRuns
                        }
                        ToggleRow {
                            label: qsTr("An agent hits a rate limit")
                            hint: qsTr("Tells you the cooldown instead of retrying blind")
                            on: page.settings.notifyQuota
                            onToggled: page.settings.notifyQuota = !page.settings.notifyQuota
                        }

                        SectionTitle { text: qsTr("IN-APP") }

                        Rectangle {
                            width: parent.width
                            height: 66
                            radius: 12
                            color: page.colors.surface
                            border.width: 1
                            border.color: page.colors.border

                            Column {
                                anchors.fill: parent
                                anchors.margins: 14
                                spacing: 4
                                Text {
                                    text: qsTr("Badges on approvals")
                                    color: page.colors.text
                                    font.pixelSize: Math.round(12 * appSettings.fontScale)
                                }
                                Text {
                                    width: parent.width
                                    text: qsTr("The Approvals tab always shows the count, whatever the notifications say.")
                                    color: page.colors.muted
                                    font.pixelSize: Math.round(10 * appSettings.fontScale)
                                    wrapMode: Text.WordWrap
                                }
                            }
                        }
                    }

                    // ------------------------------------------------- budget
                    Column {
                        width: parent.width
                        visible: page.section === "budget"
                        spacing: 0

                        SectionTitle { text: qsTr("MONTHLY CAP") }

                        Rectangle {
                            width: parent.width
                            height: 96
                            radius: 12
                            color: page.colors.surface
                            border.width: 1
                            border.color: page.colors.border

                            Column {
                                anchors.fill: parent
                                anchors.margins: 14
                                spacing: 8

                                Item {
                                    width: parent.width
                                    height: 16

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: qsTr("$6.40 spent of $") + page.settings.monthlyBudget
                                        color: page.colors.text
                                        font.pixelSize: Math.round(12 * appSettings.fontScale)
                                    }
                                    Text {
                                        anchors.right: parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: qsTr("resets 1 Jan")
                                        color: page.colors.muted
                                        font.pixelSize: Math.round(10 * appSettings.fontScale)
                                    }
                                }

                                Rectangle {
                                    width: parent.width
                                    height: 4
                                    radius: 2
                                    color: page.colors.raised

                                    Rectangle {
                                        width: parent.width * Math.min(1, 6.4 / Math.max(1, page.settings.monthlyBudget))
                                        height: parent.height
                                        radius: 2
                                        color: page.colors.accent
                                    }
                                }

                                Row {
                                    spacing: 6
                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: qsTr("Cap")
                                        color: page.colors.muted
                                        font.pixelSize: Math.round(10 * appSettings.fontScale)
                                    }
                                    Repeater {
                                        model: [10, 20, 50, 100]

                                        Rectangle {
                                            required property int modelData
                                            width: 44
                                            height: 24
                                            radius: 12
                                            color: page.settings.monthlyBudget === modelData ? page.colors.accent : "transparent"
                                            border.width: 1
                                            border.color: page.settings.monthlyBudget === modelData ? page.colors.accent : page.colors.border

                                            Text {
                                                anchors.centerIn: parent
                                                text: "$" + modelData
                                                color: page.settings.monthlyBudget === modelData ? page.colors.accentText : page.colors.muted
                                                font.pixelSize: Math.round(10 * appSettings.fontScale)
                                            }
                                            MouseArea {
                                                anchors.fill: parent
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: page.settings.monthlyBudget = modelData
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        SectionTitle { text: qsTr("BOUNDS") }

                        StepperRow {
                            label: qsTr("Max iterations per run")
                            hint: qsTr("The loop stops and reports even without a green verifier")
                            value: page.settings.maxIterations
                            min: 1
                            max: 12
                            onChanged: function (v) { page.settings.maxIterations = v }
                        }
                        StepperRow {
                            label: qsTr("Rate-limit cooldown")
                            hint: qsTr("Minutes to wait before a rate-limited agent is retried")
                            value: page.settings.cooldownMinutes
                            min: 5
                            max: 60
                            step: 5
                            onChanged: function (v) { page.settings.cooldownMinutes = v }
                        }

                        SectionTitle { text: qsTr("TODAY") }

                        Text {
                            width: parent.width
                            text: qsTr("Tier 1: 34 runs · 0 spent\nTier 2: 12 runs · $6.40 spent\nCooldowns: codex until 14:20")
                            color: page.colors.muted
                            font.pixelSize: Math.round(11 * appSettings.fontScale)
                            lineHeight: 1.5
                            textFormat: Text.PlainText
                        }
                    }

                    // ---------------------------------------------- shortcuts
                    Column {
                        width: parent.width
                        visible: page.section === "shortcuts"
                        spacing: 0

                        SectionTitle { text: qsTr("KEYBOARD") }

                        Column {
                            width: parent.width
                            spacing: 2

                            Repeater {
                                model: page.shortcuts

                                Item {
                                    required property var modelData
                                    width: parent.width
                                    height: 34

                                    Rectangle {
                                        anchors.bottom: parent.bottom
                                        width: parent.width
                                        height: 1
                                        color: page.colors.border
                                        opacity: 0.5
                                    }
                                    Text {
                                        anchors.left: parent.left
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: modelData.what
                                        color: page.colors.text
                                        font.pixelSize: Math.round(12 * appSettings.fontScale)
                                        textFormat: Text.PlainText
                                    }
                                    Rectangle {
                                        anchors.right: parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: keyText.implicitWidth + 14
                                        height: 22
                                        radius: 6
                                        color: page.colors.raised
                                        border.width: 1
                                        border.color: page.colors.border

                                        Text {
                                            id: keyText
                                            anchors.centerIn: parent
                                            text: modelData.keys
                                            color: page.colors.muted
                                            font.pixelSize: Math.round(10 * appSettings.fontScale)
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // --------------------------------------------------- data
                    Column {
                        width: parent.width
                        visible: page.section === "data"
                        spacing: 0

                        SectionTitle { text: qsTr("ON THIS MACHINE") }

                        PathRow { label: qsTr("Settings"); path: "~/.config/omarchy-bot/settings.json" }
                        PathRow { label: qsTr("Sessions"); path: "~/.local/state/omarchy-bot/sessions" }
                        PathRow { label: qsTr("Memory"); path: "~/.local/state/omarchy-bot/memory" }
                        PathRow { label: qsTr("Worktrees"); path: "~/.local/state/omarchy-bot/worktrees" }
                        PathRow { label: qsTr("Ledger"); path: "~/.local/state/omarchy-bot/ledger.jsonl" }

                        Item { width: parent.width; height: 12 }

                        Text {
                            width: parent.width
                            text: qsTr("Memory and the ledger are local files. Nothing is uploaded; plugins only read what you connected.")
                            color: page.colors.muted
                            font.pixelSize: Math.round(11 * appSettings.fontScale)
                            wrapMode: Text.WordWrap
                        }

                        Item { width: parent.width; height: 16 }

                        // Destructive at rest, not only on hover, and it asks.
                        Rectangle {
                            width: 150
                            height: 30
                            radius: 15
                            color: resetArea.containsMouse
                                   ? Qt.rgba(page.colors.red.r, page.colors.red.g, page.colors.red.b, 0.10)
                                   : "transparent"
                            border.width: 1
                            border.color: Qt.rgba(page.colors.red.r, page.colors.red.g, page.colors.red.b, 0.55)

                            Text {
                                anchors.centerIn: parent
                                text: qsTr("Reset to defaults")
                                color: page.colors.red
                                font.pixelSize: Math.round(11 * appSettings.fontScale)
                            }
                            MouseArea {
                                id: resetArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: page.resetOpen = true
                            }
                        }
                    }

                    // -------------------------------------------------- about
                    Column {
                        width: parent.width
                        visible: page.section === "about"
                        spacing: 0

                        SectionTitle { text: qsTr("OMARCHY BOT") }

                        Row {
                            width: parent.width
                            spacing: 16

                            BrandMark {
                                anchors.verticalCenter: parent.verticalCenter
                                size: 64
                                tone: page.colors.accent
                                cut: page.colors.background
                            }

                            Column {
                                width: parent.width - 80
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 4

                                Text {
                                    width: parent.width
                                    text: qsTr("This is the mark, live.")
                                    color: page.colors.text
                                    font.pixelSize: Math.round(12 * appSettings.fontScale)
                                    textFormat: Text.PlainText
                                }
                                Text {
                                    width: parent.width
                                    text: qsTr("It breathes from a squircle into an arch, blinks, glances around and hops. Dock and launcher icons are still images, so this is where it moves.")
                                    color: page.colors.muted
                                    font.pixelSize: Math.round(11 * appSettings.fontScale)
                                    wrapMode: Text.WordWrap
                                    textFormat: Text.PlainText
                                }
                            }
                        }

                        Item { width: parent.width; height: 18 }

                        Text {
                            width: parent.width
                            text: qsTr("Version 0.1.0 · dashboard only, the CLI lands in Step 1")
                            color: page.colors.text
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                            textFormat: Text.PlainText
                        }
                        Item { width: parent.width; height: 6 }
                        Text {
                            width: parent.width
                            text: qsTr("Theme: ") + (theme.light ? qsTr("light") : qsTr("dark"))
                            color: page.colors.muted
                            font.pixelSize: Math.round(11 * appSettings.fontScale)
                            textFormat: Text.PlainText
                        }
                        Item { width: parent.width; height: 16 }
                        Text {
                            width: parent.width
                            text: qsTr("Subscription-first: the crew runs on your signed-in CLIs, never on raw API keys.")
                            color: page.colors.muted
                            font.pixelSize: Math.round(11 * appSettings.fontScale)
                            wrapMode: Text.WordWrap
                        }

                        Item { width: parent.width; height: 18 }

                        Rectangle {
                            width: 170
                            height: 30
                            radius: 15
                            color: "transparent"
                            border.width: 1
                            border.color: page.colors.border

                            Text {
                                anchors.centerIn: parent
                                text: qsTr("Run setup again")
                                color: page.colors.text
                                font.pixelSize: Math.round(11 * appSettings.fontScale)
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: page.runSetup()
                            }
                        }
                    }
                }
            }
        }
    }

    // ------------------------------------------------------------ reset confirm
    Rectangle {
        anchors.fill: parent
        z: 60
        visible: page.resetOpen
        color: Qt.rgba(0, 0, 0, 0.55)

        MouseArea {
            anchors.fill: parent
            onClicked: page.resetOpen = false
        }

        Rectangle {
            width: 430
            height: resetBody.implicitHeight + 44
            anchors.centerIn: parent
            radius: 18
            color: page.colors.background
            border.width: 1
            border.color: page.colors.border

            MouseArea { anchors.fill: parent }

            Column {
                id: resetBody
                anchors.fill: parent
                anchors.margins: 22
                spacing: 12

                Text {
                    width: parent.width
                    text: qsTr("Reset every setting?")
                    color: page.colors.text
                    font.pixelSize: Math.round(16 * appSettings.fontScale)
                    font.weight: Font.DemiBold
                    textFormat: Text.PlainText
                }
                Text {
                    width: parent.width
                    text: qsTr("Appearance, notifications, budget, permissions and the selected agent go back to their defaults. Memory, the ledger and your worktrees are local files and are not touched.")
                    color: page.colors.muted
                    font.pixelSize: Math.round(11 * appSettings.fontScale)
                    wrapMode: Text.WordWrap
                    textFormat: Text.PlainText
                }

                Item {
                    width: parent.width
                    height: 34

                    Row {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 8

                        Rectangle {
                            width: resetCancel.implicitWidth + 26
                            height: 32
                            radius: 16
                            color: "transparent"
                            border.width: 1
                            border.color: page.colors.border

                            Text {
                                id: resetCancel
                                anchors.centerIn: parent
                                text: qsTr("Cancel")
                                color: page.colors.text
                                font.pixelSize: Math.round(12 * appSettings.fontScale)
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: page.resetOpen = false
                            }
                        }

                        Rectangle {
                            width: resetConfirm.implicitWidth + 30
                            height: 32
                            radius: 16
                            color: resetConfirmArea.containsMouse
                                   ? Qt.rgba(page.colors.red.r, page.colors.red.g, page.colors.red.b, 0.14)
                                   : "transparent"
                            border.width: 1
                            border.color: Qt.rgba(page.colors.red.r, page.colors.red.g, page.colors.red.b, 0.7)

                            Text {
                                id: resetConfirm
                                anchors.centerIn: parent
                                text: qsTr("Reset to defaults")
                                color: page.colors.red
                                font.pixelSize: Math.round(12 * appSettings.fontScale)
                            }
                            MouseArea {
                                id: resetConfirmArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    page.settings.resetToDefaults()
                                    page.resetOpen = false
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // -------------------------------------------------------------- pieces
    component SectionTitle: Text {
        width: parent ? parent.width : 0
        topPadding: 22
        bottomPadding: 10
        text: ""
        color: page.colors.muted
        font.pixelSize: Math.round(10 * appSettings.fontScale)
        font.letterSpacing: 1.1
        textFormat: Text.PlainText
    }

    component Segment: Rectangle {
        property string label: ""
        property bool selected: false
        signal tapped()

        width: 124
        height: 32
        radius: 8
        color: selected ? page.colors.raised : "transparent"
        border.width: 1
        border.color: selected ? page.colors.accent : page.colors.border

        Text {
            anchors.centerIn: parent
            text: parent.label
            color: parent.selected ? page.colors.text : page.colors.muted
            font.pixelSize: Math.round(11 * appSettings.fontScale)
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.tapped()
        }
    }

    component ToggleRow: Item {
        property string label: ""
        property string hint: ""
        property bool on: false
        signal toggled()

        width: parent ? parent.width : 0
        height: 58

        Text {
            id: labelText
            x: 0
            y: 8
            width: parent.width - 60
            text: parent.label
            color: page.colors.text
            font.pixelSize: Math.round(12 * appSettings.fontScale)
            elide: Text.ElideRight
            textFormat: Text.PlainText
        }
        Text {
            x: 0
            y: 28
            width: parent.width - 60
            text: parent.hint
            color: page.colors.muted
            font.pixelSize: Math.round(10 * appSettings.fontScale)
            elide: Text.ElideRight
            textFormat: Text.PlainText
        }

        Rectangle {
            id: toggleTrack
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: 36
            height: 20
            radius: 10
            color: parent.on ? page.colors.accent : page.colors.raised
            border.width: 1
            border.color: parent.on ? page.colors.accent : page.colors.border

            Rectangle {
                width: 14
                height: 14
                radius: 7
                y: 2
                x: toggleTrack.parent.on ? toggleTrack.width - 16 : 3
                color: toggleTrack.parent.on ? page.colors.accentText : page.colors.muted
            }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    component StepperRow: Item {
        property string label: ""
        property string hint: ""
        property int value: 0
        property int min: 0
        property int max: 10
        property int step: 1
        signal changed(int value)

        width: parent ? parent.width : 0
        height: 58

        Text {
            x: 0
            y: 8
            width: parent.width - 160
            text: parent.label
            color: page.colors.text
            font.pixelSize: Math.round(12 * appSettings.fontScale)
            elide: Text.ElideRight
            textFormat: Text.PlainText
        }
        Text {
            x: 0
            y: 28
            width: parent.width - 160
            text: parent.hint
            color: page.colors.muted
            font.pixelSize: Math.round(10 * appSettings.fontScale)
            elide: Text.ElideRight
            textFormat: Text.PlainText
        }

        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            Rectangle {
                width: 26
                height: 26
                radius: 13
                color: "transparent"
                border.width: 1
                border.color: page.colors.border
                Text {
                    anchors.centerIn: parent
                    text: "−"
                    color: page.colors.muted
                    font.pixelSize: Math.round(12 * appSettings.fontScale)
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: parent.parent.parent.changed(Math.max(parent.parent.parent.min, parent.parent.parent.value - parent.parent.parent.step))
                }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: 30
                horizontalAlignment: Text.AlignHCenter
                text: parent.parent.value
                color: page.colors.text
                font.pixelSize: Math.round(12 * appSettings.fontScale)
            }

            Rectangle {
                width: 26
                height: 26
                radius: 13
                color: "transparent"
                border.width: 1
                border.color: page.colors.border
                Text {
                    anchors.centerIn: parent
                    text: "＋"
                    color: page.colors.muted
                    font.pixelSize: Math.round(12 * appSettings.fontScale)
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: parent.parent.parent.changed(Math.min(parent.parent.parent.max, parent.parent.parent.value + parent.parent.parent.step))
                }
            }
        }
    }

    component PathRow: Item {
        property string label: ""
        property string path: ""

        width: parent ? parent.width : 0
        height: 38

        Text {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: parent.label
            color: page.colors.muted
            font.pixelSize: Math.round(11 * appSettings.fontScale)
            width: 90
        }
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 100
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: parent.path
            color: page.colors.text
            opacity: 0.85
            font.family: "monospace"
            font.pixelSize: Math.round(10 * appSettings.fontScale)
            elide: Text.ElideRight
            textFormat: Text.PlainText
        }
    }
}
