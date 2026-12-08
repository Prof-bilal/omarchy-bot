import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts
import "components"

// The dashboard: a Grok-style shell with a chat on the left rail and a
// settings page. Nothing here talks to the CLI yet — Step 1 adds
// `omarchy-bot chat`, and `send()` starts spawning it.
ApplicationWindow {
    id: win
    width: 1180
    height: 760
    minimumWidth: 900
    minimumHeight: 560
    visible: true
    title: qsTr("Omarchy Bot")
    color: pal.background

    Material.theme: pal.light ? Material.Light : Material.Dark
    Material.accent: pal.accent
    Material.background: pal.background
    Material.foreground: pal.text

    property string page: "crew" // crew | plugins | runs | approvals | pulse | brief | memory | models | bot | chat | settings
    property string botId: ""
    property bool typing: false
    property bool setupOpen: false
    property string chatTitle: qsTr("Why does test_user_login fail?")

    // Omarchy's palette, with an optional neutral override. A theme is
    // single-mode, so pinning the opposite mode uses these local colors
    // instead of inverting the theme's.
    QtObject {
        id: pal
        readonly property bool useTheme: appSettings.appearance === "follow"
                                         || (appSettings.appearance === "dark") === !theme.light
        readonly property bool light: appSettings.appearance === "follow" ? theme.light
                                                                      : appSettings.appearance === "light"
        readonly property color background: useTheme ? theme.background
                                                      : light ? "#F6F6F7" : "#131316"
        readonly property color surface: useTheme ? Qt.rgba(theme.foreground.r, theme.foreground.g,
                                                            theme.foreground.b, 0.055)
                                                  : light ? "#FFFFFF" : "#1B1B1F"
        readonly property color raised: useTheme ? Qt.rgba(theme.foreground.r, theme.foreground.g,
                                                           theme.foreground.b, 0.095)
                                                 : light ? "#FFFFFF" : "#232328"
        readonly property color text: useTheme ? theme.foreground : light ? "#1A1A1E" : "#EDEDF0"
        readonly property color muted: useTheme ? theme.colors["muted"] : light ? "#70707A" : "#8E8E99"
        readonly property color border: Qt.rgba(text.r, text.g, text.b, 0.12)
        readonly property color accent: theme.accent
        readonly property color accentText: theme.accentForeground
        // Semantic hues for the agent mascots; the theme's own when it has them.
        readonly property color orange: theme.colors["orange"]
        readonly property color green: theme.colors["green"]
        readonly property color blue: theme.colors["blue"]
        readonly property color red: theme.colors["red"]
        readonly property color yellow: theme.colors["yellow"]
        readonly property color magenta: theme.colors["magenta"]
        readonly property color cyan: theme.colors["cyan"]
        readonly property int radius: 14
        readonly property int panelRadius: theme.radius > 0 ? theme.radius + 4 : 16
    }

    // The crew, mocked until the bot runtime lands. States drive the avatars.
    ListModel {
        id: bots
        ListElement { botId: "chief"; name: "Chief"; role: "CTO · plans and reviews"; dept: "Leadership"; state: "thinking"; detail: "Reading 3 diffs before the 10:00 review"; nextRun: "Mon 10:00"; badge: 0; progress: 0.0; tone: "yellow"; kind: "cto"; activity: "09:41 read 2 pull requests\n09:12 flagged a risky migration\n08:55 weekly plan drafted" }
        ListElement { botId: "archivist"; name: "Archivist"; role: "Memory and continuity"; dept: "Ops"; state: "idle"; detail: "Indexed 41 notes and 6 sessions"; nextRun: "in 2h"; badge: 0; progress: 0.0; tone: "cyan"; kind: "archivist"; activity: "09:30 wrote today's theme card\n08:10 pruned events older than 14d\n07:55 resumed the brief draft" }
        ListElement { botId: "mechanic"; name: "Mechanic"; role: "Fixes failing tests"; dept: "Engineering"; state: "working"; detail: "Fixing test_order_total in web-app"; nextRun: "today 14:20"; badge: 0; progress: 0.62; tone: "orange"; kind: "mechanic"; activity: "iter 3/5 · worktree exp-42\nverifier: 3 passed, 1 failed\nescalated to codex" }
        ListElement { botId: "auditor"; name: "Auditor"; role: "Weakness and security"; dept: "Engineering"; state: "thinking"; detail: "Scanning payments/ for unsafe shell calls"; nextRun: "tonight 03:00"; badge: 0; progress: 0.0; tone: "orange"; kind: "auditor"; activity: "2 findings queued\n1 secret-looking string redacted\ncve check pending" }
        ListElement { botId: "curator"; name: "Curator"; role: "Repo hygiene"; dept: "Engineering"; state: "idle"; detail: "6 stale branches in api-neo"; nextRun: "Sun 09:00"; badge: 0; progress: 0.0; tone: "orange"; kind: "curator"; activity: "merged 3 branches last week\n2 tags proposed\nreadme drift flagged" }
        ListElement { botId: "designer"; name: "Designer"; role: "UI and design system"; dept: "Design"; state: "working"; detail: "3 variants for the onboarding step"; nextRun: "in 1h"; badge: 0; progress: 0.35; tone: "magenta"; kind: "designer"; activity: "exported 3 frames at 2x\ncontrast check passed\ntokens: 4 off-grid values" }
        ListElement { botId: "illustrator"; name: "Illustrator"; role: "Mascots and brand art"; dept: "Design"; state: "waiting_approval"; detail: "2 logo drafts ready for review"; nextRun: "now"; badge: 2; progress: 0.0; tone: "magenta"; kind: "illustrator"; activity: "draft A · arch + eyes\ndraft B · slash mark\nboth exported at 512px" }
        ListElement { botId: "researcher"; name: "Researcher"; role: "Prior art and evidence"; dept: "Research"; state: "thinking"; detail: "Prior art for the diff-reviewer idea"; nextRun: "Mon 06:00"; badge: 0; progress: 0.0; tone: "blue"; kind: "researcher"; activity: "7 sources found\n2 projects archived\n1 paper to read" }
        ListElement { botId: "analyst"; name: "Analyst"; role: "Metrics and charts"; dept: "Research"; state: "paused"; detail: "Waiting on export.csv"; nextRun: "on hold"; badge: 0; progress: 0.0; tone: "blue"; kind: "analyst"; activity: "last chart: weekly commits\nneeds a data export" }
        ListElement { botId: "pm"; name: "PM"; role: "Specs and scope"; dept: "Product"; state: "working"; detail: "Splitting Q1 scope into stories"; nextRun: "today 16:00"; badge: 0; progress: 0.48; tone: "cyan"; kind: "pm"; activity: "9 stories drafted\n3 need acceptance criteria\n2 moved to backlog" }
        ListElement { botId: "sales"; name: "Sales"; role: "Leads and outreach drafts"; dept: "Growth"; state: "waiting_approval"; detail: "4 outreach drafts to approve"; nextRun: "now"; badge: 4; progress: 0.0; tone: "green"; kind: "sales"; activity: "12 leads qualified\n4 drafts ready\nnothing sent yet" }
        ListElement { botId: "video"; name: "Video Editor"; role: "Cuts, captions, thumbnails"; dept: "Media"; state: "working"; detail: "Rendering the demo at 1080p"; nextRun: "in 12m"; badge: 0; progress: 0.71; tone: "red"; kind: "video"; activity: "cut 14 clips\ncaptions: 96% aligned\nrender 71% (gpu)" }
        ListElement { botId: "pc-handler"; name: "pc-Handler"; role: "System ops"; dept: "Ops"; state: "idle"; detail: "RAM 48% · Disk 80% · Load 3.2"; nextRun: "every 10s"; badge: 0; progress: 0.0; tone: "muted"; kind: "ops"; activity: "no runaway processes\ndisk 80% · watch\nlast cleanup: 3d ago" }
        ListElement { botId: "support"; name: "Support"; role: "Triage and replies"; dept: "Growth"; state: "blocked"; detail: "Mail connector rate limited"; nextRun: "retry 18m"; badge: 0; progress: 0.0; tone: "green"; kind: "support"; activity: "6 threads triaged\nreplies drafted\nwaiting on connector" }
        ListElement { botId: "storyteller"; name: "Storyteller"; role: "Posts, demos, changelog"; dept: "Media"; state: "idle"; detail: "Drafting the release story"; nextRun: "Fri 17:00"; badge: 0; progress: 0.0; tone: "red"; kind: "storyteller"; activity: "pulled 8 commits\n1 demo script drafted" }
    }

    ListModel {
        id: sessions
        ListElement { title: "Fixture ordering in conftest"; when: "2h"; bot: "Mechanic"; toneName: "orange"; kind: "mechanic" }
        ListElement { title: "Rate limits on claude -p"; when: "5h"; bot: "Chief"; toneName: "yellow"; kind: "cto" }
        ListElement { title: "Worktree for exp-3"; when: "1d"; bot: "Auditor"; toneName: "orange"; kind: "auditor" }
        ListElement { title: "pc-Handler thresholds"; when: "2d"; bot: "pc-Handler"; toneName: "muted"; kind: "ops" }
        ListElement { title: "Ledger schema"; when: "4d"; bot: "Archivist"; toneName: "cyan"; kind: "archivist" }
    }

            ListModel {
            id: messages
            ListElement {
                sender: "user"
                body: "Why does test_user_login fail?"
                code: ""
                agent: ""
                kind: "text"
                attachments: ""
                runTask: ""
                runState: ""
                runChecks: ""
                runWorktree: ""
            }
            ListElement {
                sender: "assistant"
                body: "It is a fixture-ordering bug. conftest.py builds the app fixture before the database fixture, so the session-scoped table is missing. Make app depend on db_session, or move the table creation into the app fixture."
                code: "$ pytest -q\n3 passed, 1 failed"
                agent: "claude"
                kind: "text"
                attachments: ""
                runTask: ""
                runState: ""
                runChecks: ""
                runWorktree: ""
            }
        }

    property string pendingReply: ""
    property int streamIndex: 0
    property int streamMessage: -1

    function blankMessage(sender) {
        return { sender: sender, body: "", code: "", agent: sender === "assistant" ? appSettings.agent : "",
                 kind: "text", attachments: "", runTask: "", runState: "", runChecks: "", runWorktree: "" }
    }

    function answer(text) {
        const lower = text.toLowerCase()
        if (lower.indexOf("rate limit") >= 0 || lower.indexOf("claude -p") >= 0)
            return "claude -p is rate limited until 14:20. Codex has room, so the honest move is to route the run to tier 2 instead of waiting: say /run and I will start it there."
        if (lower.indexOf("fixture") >= 0 || lower.indexOf("test_user_login") >= 0)
            return "Still the fixture-ordering bug: conftest builds the app fixture before the database one, so the session table is missing. I can start the fix — /run fix the fixture order — or walk through conftest first."
        if (lower.indexOf("brief") >= 0)
            return "This week's brief has four ideas: one verified, one partial, one killed and one new. The verified one is the diff reviewer; the export is on the Brief tab."
        return "Two paths: a bounded run in its own worktree (say /run and the task), or reading the evidence first. Every run ends with a verifier result, and anything that sends, publishes or merges waits in Approvals."
    }

    function finishRun() {
        for (var i = win.messages.count - 1; i >= 0; i--) {
            if (win.messages.get(i).kind === "run") {
                win.messages.setProperty(i, "runState", "verified")
                win.messages.setProperty(i, "runChecks", "4/4 checks · verifier exit 0")
                return
            }
        }
    }

    function send(text, attachments) {
        const trimmed = text.trim()
        if (trimmed.length === 0 || typing)
            return

        if (trimmed === "/clear") {
            newChat()
            return
        }
        if (trimmed === "/brief") {
            page = "brief"
            return
        }
        if (trimmed === "/approvals") {
            page = "approvals"
            return
        }
        if (trimmed === "/memory") {
            page = "memory"
            return
        }

        if (messages.count > 18)
            messages.remove(0)

        var user = blankMessage("user")
        user.body = trimmed
        user.attachments = attachments || ""
        messages.append(user)

        if (trimmed.indexOf("/run") === 0 || trimmed.indexOf("/fix") === 0) {
            const task = trimmed.replace(/^\/(run|fix)\s*/, "") || "Investigate the failing test"
            var run = blankMessage("assistant")
            run.body = "Started a bounded run: 5 iterations at most, its own worktree, and the verifier decides whether it counts."
            run.kind = "run"
            run.runTask = task
            run.runState = "running"
            run.runChecks = "verifier queued · nothing merged"
            run.runWorktree = "exp-46"
            messages.append(run)
            typing = false
            runTimer.restart()
            return
        }

        typing = true
        pendingReply = answer(trimmed)
        replyTimer.restart()
    }

    function newChat() {
        messages.clear()
        typing = false
        chatTitle = qsTr("New chat")
        page = "chat"
    }

    // The reply arrives in chunks, the way the CLI streams it.
    Timer {
        id: replyTimer
        interval: 650
        onTriggered: {
            win.typing = false
            win.messages.append(win.blankMessage("assistant"))
            win.streamMessage = win.messages.count - 1
            win.streamIndex = 0
            streamTimer.restart()
        }
    }

    Timer {
        id: streamTimer
        interval: 16
        repeat: true
        onTriggered: {
            win.streamIndex = Math.min(win.pendingReply.length, win.streamIndex + 3)
            win.messages.setProperty(win.streamMessage, "body", win.pendingReply.substring(0, win.streamIndex))
            if (win.streamIndex >= win.pendingReply.length)
                streamTimer.stop()
        }
    }

    Timer {
        id: runTimer
        interval: 2600
        onTriggered: win.finishRun()
    }

    // ------------------------------------------------------------------ top bar
    Rectangle {
        id: topBar
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 46
        color: pal.surface
        z: 20

        RowLayout {
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            width: 224
            spacing: 9

            BrandMark {
                size: 18
                tone: pal.accent
                cut: pal.background
                Layout.alignment: Qt.AlignVCenter
            }
            Text {
                text: qsTr("Omarchy Bot")
                color: pal.text
                font.pixelSize: 13
                font.weight: Font.DemiBold
            }
            Item { Layout.fillWidth: true }
        }

        Rectangle {
            width: 1
            height: parent.height
            x: sidebar.width
            color: pal.border
        }

        Row {
            anchors.left: parent.left
            anchors.leftMargin: sidebar.width + 12
            anchors.verticalCenter: parent.verticalCenter
            height: parent.height
            spacing: 2

            Repeater {
                model: [
                    { route: "crew", icon: "UsersGroupTwoRounded", label: qsTr("Crew"), badge: bots.count },
                    { route: "plugins", icon: "Modules", label: qsTr("Plugins"), badge: -1 },
                    { route: "runs", icon: "PlayCircle", label: qsTr("Runs"), badge: 3 },
                    { route: "approvals", icon: "ClipboardCheck", label: qsTr("Approvals"), badge: 6 },
                    { route: "pulse", icon: "Pulse", label: qsTr("Pulse"), badge: -1 },
                    { route: "brief", icon: "FileText", label: qsTr("Brief"), badge: -1 },
                    { route: "memory", icon: "AiBrain", label: qsTr("Memory"), badge: -1 },
                    { route: "models", icon: "Cpu", label: qsTr("Models"), badge: -1 }
                ]

                Item {
                    id: topTab
                    required property var modelData

                    // Tabs keep their labels at the 900px minimum width.
                    width: tabRow.implicitWidth + (win.width < 1060 ? 12 : 22)
                    height: parent.height

                    Rectangle {
                        anchors.fill: parent
                        anchors.topMargin: 7
                        anchors.bottomMargin: 7
                        radius: 8
                        color: win.page === topTab.modelData.route ? pal.raised
                             : tabArea.containsMouse ? pal.raised : "transparent"
                        opacity: win.page === topTab.modelData.route ? 1 : 0.6
                    }

                    Row {
                        id: tabRow
                        anchors.centerIn: parent
                        spacing: 6

                        NavIcon {
                            anchors.verticalCenter: parent.verticalCenter
                            size: 16
                            source: "qrc:/icons/nav/" + topTab.modelData.icon + ".svg"
                            color: win.page === topTab.modelData.route ? pal.text : pal.muted
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: topTab.modelData.label
                            color: win.page === topTab.modelData.route ? pal.text : pal.muted
                            font.pixelSize: 12
                            textFormat: Text.PlainText
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: topTab.modelData.badge >= 0
                            text: topTab.modelData.badge
                            color: pal.muted
                            font.pixelSize: 9
                            textFormat: Text.PlainText
                        }
                    }

                    MouseArea {
                        id: tabArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: win.page = topTab.modelData.route
                    }
                }
            }
        }

        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 1
            color: pal.border
        }
    }

    // ---------------------------------------------------------------- sidebar
    Rectangle {
        id: sidebar
        width: 252
        anchors.top: topBar.bottom
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        color: pal.surface

        Rectangle {
            width: 1
            height: parent.height
            anchors.right: parent.right
            color: pal.border
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.leftMargin: 14
            anchors.rightMargin: 14
            anchors.topMargin: 12
            anchors.bottomMargin: 14
            spacing: 0

            Item { Layout.preferredHeight: 2 }

            Rectangle {
                Layout.fillWidth: true
                height: 36
                radius: 10
                color: newChatArea.containsMouse || newChatArea.pressed ? pal.raised : "transparent"
                border.color: pal.border
                border.width: 1

                RowLayout {
                    anchors.centerIn: parent
                    spacing: 7
                    Text {
                        text: "＋"
                        color: pal.text
                        font.pixelSize: 14
                    }
                    Text {
                        text: qsTr("New chat")
                        color: pal.text
                        font.pixelSize: 13
                    }
                }
                MouseArea {
                    id: newChatArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: win.newChat()
                }
            }

            Item { Layout.preferredHeight: 20 }

            Text {
                text: qsTr("RECENT")
                color: pal.muted
                font.pixelSize: 10
                font.letterSpacing: 1.2
                Layout.leftMargin: 4
            }

            Item { Layout.preferredHeight: 8 }

            ListView {
                id: sessionList
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: 2
                model: sessions

                delegate: Rectangle {
                    required property string title
                    required property string when
                    required property string bot
                    required property string toneName
                    required property string kind

                    width: sessionList.width
                    height: 44
                    radius: 9
                    color: sessionArea.containsMouse ? pal.raised : "transparent"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        spacing: 8

                        BotAvatar {
                            Layout.alignment: Qt.AlignVCenter
                            size: 24
                            kind: kind
                            tone: pal[toneName]
                            colors: pal
                            phase: index
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1

                            Text {
                                Layout.fillWidth: true
                                text: title
                                color: pal.text
                                opacity: 0.9
                                font.pixelSize: 13
                                elide: Text.ElideRight
                                textFormat: Text.PlainText
                            }
                            Text {
                                Layout.fillWidth: true
                                text: bot
                                color: pal.muted
                                font.pixelSize: 10
                                elide: Text.ElideRight
                                textFormat: Text.PlainText
                            }
                        }
                        Text {
                            Layout.alignment: Qt.AlignTop
                            Layout.topMargin: 6
                            text: when
                            color: pal.muted
                            font.pixelSize: 11
                        }
                    }
                    MouseArea {
                        id: sessionArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            win.chatTitle = title
                            win.page = "chat"
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: pal.border
            }

            Item { Layout.preferredHeight: 12 }

            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 4
                spacing: 8

                Rectangle {
                    width: 6
                    height: 6
                    radius: 3
                    color: theme.colors["green"]
                }
                Text {
                    Layout.fillWidth: true
                    text: qsTr("pc-Handler · idle")
                    color: pal.muted
                    font.pixelSize: 11
                    textFormat: Text.PlainText
                }
            }

            Item { Layout.preferredHeight: 8 }

            Rectangle {
                Layout.fillWidth: true
                height: 34
                radius: 9
                color: win.page === "settings" ? pal.raised : settingsArea.containsMouse ? pal.raised : "transparent"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    spacing: 8
                    NavIcon {
                        Layout.alignment: Qt.AlignVCenter
                        size: 16
                        source: "qrc:/icons/nav/Settings.svg"
                        color: pal.muted
                    }
                    Text {
                        Layout.fillWidth: true
                        text: qsTr("Settings")
                        color: pal.text
                        font.pixelSize: 13
                        opacity: 0.85
                    }
                }
                MouseArea {
                    id: settingsArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: win.page = "settings"
                }
            }
        }
    }

    // ------------------------------------------------------------- main panes
    Item {
        anchors.top: topBar.bottom
        anchors.bottom: parent.bottom
        anchors.left: sidebar.right
        anchors.right: parent.right

        CrewPage {
            id: crewPage
            anchors.fill: parent
            visible: win.page === "crew"
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

            colors: pal
            bots: bots
            onOpenChat: function (botId) {
                win.chatTitle = botId === "" ? qsTr("New chat") : qsTr("Chat · ") + botId
                win.page = "chat"
            }
            onOpenBot: function (botId) {
                win.botId = botId
                win.page = "bot"
            }
        }

        PluginsPage {
            id: pluginsPage
            anchors.fill: parent
            visible: win.page === "plugins"
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

            colors: pal
        }

        BotPage {
            anchors.fill: parent
            visible: win.page === "bot"
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

            colors: pal
            bots: bots
            botId: win.botId
            onBack: win.page = "crew"
            onOpenChat: function (id) {
                win.chatTitle = id === "" ? qsTr("New chat") : qsTr("Chat · ") + id
                win.page = "chat"
            }
        }

        RunsPage {
            anchors.fill: parent
            visible: win.page === "runs"
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

            colors: pal
        }

        ApprovalsPage {
            anchors.fill: parent
            visible: win.page === "approvals"
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

            colors: pal
        }

        PulsePage {
            anchors.fill: parent
            visible: win.page === "pulse"
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

            colors: pal
            settings: appSettings
            setupDone: appSettings.onboarded
            onRequestSetup: win.setupOpen = true
        }

        BriefPage {
            anchors.fill: parent
            visible: win.page === "brief"
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

            colors: pal
        }

        MemoryPage {
            anchors.fill: parent
            visible: win.page === "memory"
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

            colors: pal
        }

        ModelsPage {
            anchors.fill: parent
            visible: win.page === "models"
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

            colors: pal
        }

        ChatPage {
            id: chatPage
            anchors.fill: parent
            visible: win.page === "chat"
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

            colors: pal
            settings: appSettings
            messages: messages
            typing: win.typing
            title: win.chatTitle

            onSend: function (text, attachments) { win.send(text, attachments) }
            onOpenSettings: win.page = "settings"
        }

        SettingsPage {
            anchors.fill: parent
            visible: win.page === "settings"
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

            colors: pal
            settings: appSettings
            onBack: win.page = "crew"
            onRunSetup: win.setupOpen = true
            onOpenPlugins: win.page = "plugins"
        }
    }


    // Keyboard: the same list Settings → Shortcuts documents.
    Shortcut { sequence: "Ctrl+N"; onActivated: win.newChat() }
    Shortcut { sequence: "Ctrl+,"; onActivated: win.page = "settings" }
    Shortcut { sequence: "Ctrl+1"; onActivated: win.page = "crew" }
    Shortcut { sequence: "Ctrl+2"; onActivated: win.page = "plugins" }
    Shortcut { sequence: "Ctrl+3"; onActivated: win.page = "runs" }
    Shortcut { sequence: "Ctrl+4"; onActivated: win.page = "approvals" }
    Shortcut { sequence: "Ctrl+5"; onActivated: win.page = "pulse" }
    Shortcut { sequence: "Ctrl+6"; onActivated: win.page = "brief" }
    Shortcut { sequence: "Ctrl+7"; onActivated: win.page = "memory" }
    Shortcut { sequence: "Ctrl+8"; onActivated: win.page = "models" }

    SetupWizard {
        anchors.fill: parent
        colors: pal
        shown: win.setupOpen
        onFinished: win.setupOpen = false
        onClosed: win.setupOpen = false
    }

    // First launch: the dashboard is useless until the agents and sources are
    // chosen, so the wizard opens itself once.
    Component.onCompleted: {
        if (!appSettings.onboarded)
            win.setupOpen = true
    }
}
