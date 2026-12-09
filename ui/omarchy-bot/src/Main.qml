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

    property string page: "crew" // crew | plugins | runs | approvals | pulse | brief | memory | models | ledger | bot | run | chat | settings
    property string botId: ""
    property bool typing: false
    property bool setupOpen: false
    property string chatTitle: qsTr("Why does test_user_login fail?")
    property int currentSession: -1

    // The full run view is opened from the Runs detail rail; it needs the run
    // itself, not just its index, so both travel together.
    property var activeRun: null
    property int activeRunIndex: -1

    // Eight labels need roughly 740px at normal size and more as text grows,
    // so below ~1000px (or at a larger text size) the tabs fall back to icons
    // and keep the open one labelled.
    readonly property bool tabLabels: win.width >= 1000 || appSettings.fontScale <= 1.0

    // AGENTS.md: a rate limit is a cooldown, never a blind retry. The core
    // reports the window and the reroute; this strip is where it is visible.
    property string cooledAgent: "Codex"
    property string cooledReroute: "opencode · qwen3-coder"
    property int cooldownLeft: 767
    property bool cooldownDismissed: false
    property bool rerouted: false
    readonly property bool cooldownActive: cooldownLeft > 0 && !cooldownDismissed

    function clockText(seconds) {
        const m = Math.floor(seconds / 60)
        const s = seconds % 60
        return m + ":" + (s < 10 ? "0" + s : s)
    }

    // ------------------------------------------------------- notifications
    property bool notifOpen: false
    property var notifications: [
        { id: 1, tone: "red", title: qsTr("Verifier failed · Mechanic"), body: qsTr("exp-42 stopped at iteration 5/5 · nothing merged"), when: qsTr("4m"), page: "runs", unread: true },
        { id: 2, tone: "yellow", title: qsTr("2 sends need you"), body: qsTr("Sales drafted 4 outreach emails · nothing sent"), when: qsTr("12m"), page: "approvals", unread: true },
        { id: 3, tone: "yellow", title: qsTr("Codex is cooling down"), body: qsTr("Rate limited · tier-1 fixes route to OpenCode"), when: qsTr("26m"), page: "models", unread: true },
        { id: 4, tone: "green", title: qsTr("Brief for week 49 is ready"), body: qsTr("4 ideas · 1 verified, 1 partial, 1 killed, 1 new"), when: qsTr("1h"), page: "brief", unread: false },
        { id: 5, tone: "blue", title: qsTr("Domain sweep merged"), body: qsTr("exp-38 · 7 files · verifier exit 0"), when: qsTr("3h"), page: "runs", unread: false }
    ]
    readonly property int unreadCount: {
        var n = 0
        for (var i = 0; i < notifications.length; i++)
            if (notifications[i].unread)
                n++
        return n
    }

    function openNotification(n) {
        var next = []
        for (var i = 0; i < notifications.length; i++) {
            var item = notifications[i]
            next.push(item.id === n.id ? { id: item.id, tone: item.tone, title: item.title,
                                           body: item.body, when: item.when, page: item.page,
                                           unread: false } : item)
        }
        notifications = next
        notifOpen = false
        page = n.page
    }

    function markAllRead() {
        var next = []
        for (var i = 0; i < notifications.length; i++) {
            var item = notifications[i]
            next.push({ id: item.id, tone: item.tone, title: item.title, body: item.body,
                        when: item.when, page: item.page, unread: false })
        }
        notifications = next
    }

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
        // surface is translucent over background; the tab strip's edge fades
        // must paint the composited color to hide a clipped label.
        readonly property color surfaceFlat: Qt.rgba(surface.a * surface.r + (1 - surface.a) * background.r,
                                                      surface.a * surface.g + (1 - surface.a) * background.g,
                                                      surface.a * surface.b + (1 - surface.a) * background.b, 1)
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

    // Each Recent row opens its own thread instead of the one fixture chat.
    readonly property var sessionSeeds: [
        { q: "Why does test_user_login fail?",
          a: "Fixture ordering: conftest.py builds the app fixture before the database one, so the session table is missing. Making app depend on db_session fixes it — /run fix the fixture order starts that in a worktree.",
          code: "$ pytest -q\n3 passed, 1 failed" },
        { q: "What happens when claude -p hits a rate limit?",
          a: "The run is marked rate_limited, the loop cools that agent down instead of retrying, and the next tier-1 task routes to a free agent. The cooldown window is in the strip at the top; nothing is silently retried.",
          code: "" },
        { q: "Is exp-3 still using disk?",
          a: "exp-3 is a read-only worktree at 41 MB. It is kept because the verifier never ran clean; removing it is safe once you decide the experiment is dead.",
          code: "$ du -sh ~/.local/state/omarchy-bot/worktrees/exp-3\n41M" },
        { q: "Are the pc-Handler thresholds too tight?",
          a: "Disk at 80% is the only one close. RAM 48% and load 3.2 are normal for this machine, so I would move the disk alert to 88% and keep RAM where it is.",
          code: "" },
        { q: "What does the ledger actually record?",
          a: "One JSON line per event: run_started, iteration_verified, rate_limited, pc_health_alert. Each carries the bot, the adapter, the verifier result and an intent — the Ledger page reads that file directly.",
          code: "" }
    ]

    function openSession(idx) {
        const seed = sessionSeeds[idx]
        if (!seed)
            return
        messages.clear()
        typing = false
        var user = blankMessage("user")
        user.body = seed.q
        messages.append(user)
        var assistant = blankMessage("assistant")
        assistant.body = seed.a
        assistant.code = seed.code
        messages.append(assistant)
        chatTitle = sessions.get(idx).title
        currentSession = idx
        page = "chat"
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
        currentSession = -1
        page = "chat"
    }

    // The reply arrives in chunks, the way the CLI streams it.
    Timer {
        id: replyTimer
        interval: 650
        onTriggered: {
            win.typing = false
            messages.append(win.blankMessage("assistant"))
            win.streamMessage = messages.count - 1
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
            messages.setProperty(win.streamMessage, "body", win.pendingReply.substring(0, win.streamIndex))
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
                font.pixelSize: Math.round(13 * appSettings.fontScale)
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

        Flickable {
            id: tabStrip
            anchors.left: parent.left
            anchors.leftMargin: sidebar.width + 12
            anchors.right: parent.right
            anchors.rightMargin: 4
            anchors.verticalCenter: parent.verticalCenter
            height: parent.height
            contentWidth: tabItems.implicitWidth
            contentHeight: height
            flickableDirection: Flickable.HorizontalFlick
            boundsBehavior: Flickable.StopAtBounds
            // Eight labels stop fitting near the 900px minimum, so the
            // strip scrolls instead of running off the window.
            interactive: contentWidth > width
            clip: true

            // Keep the open tab reachable when the strip is scrolled.
            function revealActive() {
                var target = contentX
                for (var i = 0; i < tabItems.children.length; i++) {
                    var tab = tabItems.children[i]
                    if (tab.modelData && tab.modelData.route === win.page) {
                        if (tab.x < contentX)
                            target = tab.x
                        else if (tab.x + tab.width > contentX + width)
                            target = tab.x + tab.width - width
                        break
                    }
                }
                if (target === contentX)
                    return
                // Snap to a tab boundary: a scrolled strip then starts on a
                // tab, so the left edge never shows half a label.
                var snapped = 0
                for (var j = 0; j < tabItems.children.length; j++) {
                    var other = tabItems.children[j]
                    if (other.x <= target + 0.5)
                        snapped = other.x
                }
                contentX = Math.min(snapped, Math.max(0, contentWidth - width))
            }

            onWidthChanged: revealActive()
            Component.onCompleted: revealActive()

            Connections {
                target: win
                function onPageChanged() { tabStrip.revealActive() }
            }

            ScrollBar.horizontal: ScrollBar {
                visible: tabStrip.contentWidth > tabStrip.width
                policy: ScrollBar.AlwaysOn
                height: 2
                contentItem: Rectangle { radius: 1; color: Qt.rgba(pal.text.r, pal.text.g, pal.text.b, 0.28) }
                background: Item {}
            }

            Row {
                id: tabItems
                height: tabStrip.height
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

                            width: win.tabLabels || win.page === topTab.modelData.route
                                   ? tabRow.implicitWidth + (win.width < 1060 ? 8 : 22)
                                   : 34
                            height: parent.height

                            ToolTip.visible: tabArea.containsMouse && !win.tabLabels
                                             && win.page !== topTab.modelData.route
                            ToolTip.text: topTab.modelData.label
                            ToolTip.delay: 400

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
                                    visible: win.tabLabels || win.page === topTab.modelData.route
                                    text: topTab.modelData.label
                                    color: win.page === topTab.modelData.route ? pal.text : pal.muted
                                    font.pixelSize: Math.round(12 * appSettings.fontScale)
                                    textFormat: Text.PlainText
                                }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    visible: topTab.modelData.badge >= 0
                                    text: topTab.modelData.badge
                                    color: pal.muted
                                    font.pixelSize: Math.round(9 * appSettings.fontScale)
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
            }

        // Fades over the strip's edges so a scrolled tab never shows half a
        // glyph against the bar.
        Rectangle {
            x: tabStrip.x
            anchors.verticalCenter: parent.verticalCenter
            width: 22
            height: parent.height
            visible: tabStrip.contentX > 0.5
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: pal.surfaceFlat }
                GradientStop { position: 0.78; color: pal.surfaceFlat }
                GradientStop { position: 1.0; color: Qt.rgba(pal.surfaceFlat.r, pal.surfaceFlat.g, pal.surfaceFlat.b, 0) }
            }
        }

        Rectangle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: 22
            height: parent.height
            visible: tabStrip.contentX + tabStrip.width < tabStrip.contentWidth - 0.5
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: Qt.rgba(pal.surfaceFlat.r, pal.surfaceFlat.g, pal.surfaceFlat.b, 0) }
                GradientStop { position: 0.22; color: pal.surfaceFlat }
                GradientStop { position: 1.0; color: pal.surfaceFlat }
            }
        }

        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 1
            color: pal.border
        }
    }

    // -------------------------------------------------------- quota strip
    // Shown only while an agent is cooling down, with a live countdown. It
    // pushes the pages down rather than floating over them, so nothing is
    // covered while it is up.
    Rectangle {
        id: quotaStrip
        z: 18
        anchors.top: topBar.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        height: win.cooldownActive ? 36 : 0
        visible: height > 0
        clip: true
        color: Qt.rgba(pal.yellow.r, pal.yellow.g, pal.yellow.b, 0.10)

        Behavior on height { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 1
            color: Qt.rgba(pal.yellow.r, pal.yellow.g, pal.yellow.b, 0.30)
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: sidebar.width + 22
            anchors.rightMargin: 16
            spacing: 10

            Rectangle {
                width: 6
                height: 6
                radius: 3
                Layout.alignment: Qt.AlignVCenter
                color: pal.yellow
                SequentialAnimation on opacity {
                    running: win.cooldownActive
                    loops: Animation.Infinite
                    NumberAnimation { to: 0.35; duration: 900; easing.type: Easing.InOutSine }
                    NumberAnimation { to: 1.0; duration: 900; easing.type: Easing.InOutSine }
                }
            }

            Text {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                text: win.cooledAgent + qsTr(" is cooling down · ") + win.clockText(win.cooldownLeft)
                      + qsTr(" left · ") + (win.rerouted
                            ? qsTr("tier-1 now routes to ") + win.cooledReroute
                            : qsTr("tier-1 runs are paused, not retried"))
                color: pal.yellow
                font.pixelSize: Math.round(11 * appSettings.fontScale)
                elide: Text.ElideRight
                textFormat: Text.PlainText
            }

            Rectangle {
                visible: !win.rerouted
                width: rerouteLabel.implicitWidth + 20
                height: 24
                radius: 12
                color: rerouteArea.containsMouse ? Qt.rgba(pal.yellow.r, pal.yellow.g, pal.yellow.b, 0.18) : "transparent"
                border.width: 1
                border.color: Qt.rgba(pal.yellow.r, pal.yellow.g, pal.yellow.b, 0.4)

                Text {
                    id: rerouteLabel
                    anchors.centerIn: parent
                    text: qsTr("Reroute now")
                    color: pal.yellow
                    font.pixelSize: Math.round(10 * appSettings.fontScale)
                }
                MouseArea {
                    id: rerouteArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        win.rerouted = true
                        shellToast.show(qsTr("Fixes now route to ") + win.cooledReroute)
                    }
                }
            }

            Rectangle {
                width: 22
                height: 22
                radius: 11
                color: stripArea.containsMouse ? Qt.rgba(pal.yellow.r, pal.yellow.g, pal.yellow.b, 0.18) : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: "✕"
                    color: pal.yellow
                    font.pixelSize: Math.round(10 * appSettings.fontScale)
                }
                MouseArea {
                    id: stripArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: win.cooldownDismissed = true
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            z: -1
            cursorShape: Qt.PointingHandCursor
            onClicked: win.page = "models"
        }
    }

    // ---------------------------------------------------------------- sidebar
    Rectangle {
        id: sidebar
        width: 252
        anchors.top: quotaStrip.bottom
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
                        font.pixelSize: Math.round(14 * appSettings.fontScale)
                    }
                    Text {
                        text: qsTr("New chat")
                        color: pal.text
                        font.pixelSize: Math.round(13 * appSettings.fontScale)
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
                font.pixelSize: Math.round(10 * appSettings.fontScale)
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
                    required property int index

                    width: sessionList.width
                    height: 44
                    radius: 9
                    color: win.currentSession === index ? pal.raised
                           : sessionArea.containsMouse ? pal.raised : "transparent"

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
                                font.pixelSize: Math.round(13 * appSettings.fontScale)
                                elide: Text.ElideRight
                                textFormat: Text.PlainText
                            }
                            Text {
                                Layout.fillWidth: true
                                text: bot
                                color: pal.muted
                                font.pixelSize: Math.round(10 * appSettings.fontScale)
                                elide: Text.ElideRight
                                textFormat: Text.PlainText
                            }
                        }
                        Text {
                            Layout.alignment: Qt.AlignTop
                            Layout.topMargin: 6
                            text: when
                            color: pal.muted
                            font.pixelSize: Math.round(11 * appSettings.fontScale)
                        }
                    }
                    MouseArea {
                        id: sessionArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: win.openSession(index)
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
                    font.pixelSize: Math.round(11 * appSettings.fontScale)
                    textFormat: Text.PlainText
                }
            }

            Item { Layout.preferredHeight: 8 }

            Rectangle {
                Layout.fillWidth: true
                height: 34
                radius: 9
                color: win.notifOpen ? pal.raised : notifArea.containsMouse ? pal.raised : "transparent"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    spacing: 8
                    NavIcon {
                        Layout.alignment: Qt.AlignVCenter
                        size: 16
                        source: "qrc:/icons/nav/Bell.svg"
                        color: pal.muted
                    }
                    Text {
                        Layout.fillWidth: true
                        text: qsTr("Notifications")
                        color: pal.text
                        font.pixelSize: Math.round(13 * appSettings.fontScale)
                        opacity: 0.85
                    }
                    Rectangle {
                        visible: win.unreadCount > 0
                        width: Math.max(18, unreadLabel.implicitWidth + 10)
                        height: 18
                        radius: 9
                        color: pal.accent

                        Text {
                            id: unreadLabel
                            anchors.centerIn: parent
                            text: win.unreadCount
                            color: pal.accentText
                            font.pixelSize: Math.round(9 * appSettings.fontScale)
                            font.weight: Font.DemiBold
                        }
                    }
                }
                MouseArea {
                    id: notifArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: win.notifOpen = !win.notifOpen
                }
            }

            Item { Layout.preferredHeight: 2 }

            Rectangle {
                Layout.fillWidth: true
                height: 34
                radius: 9
                color: win.page === "ledger" ? pal.raised : ledgerArea.containsMouse ? pal.raised : "transparent"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    spacing: 8
                    NavIcon {
                        Layout.alignment: Qt.AlignVCenter
                        size: 16
                        source: "qrc:/icons/nav/Notebook.svg"
                        color: pal.muted
                    }
                    Text {
                        Layout.fillWidth: true
                        text: qsTr("Ledger")
                        color: pal.text
                        font.pixelSize: Math.round(13 * appSettings.fontScale)
                        opacity: 0.85
                    }
                }
                MouseArea {
                    id: ledgerArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: win.page = "ledger"
                }
            }

            Item { Layout.preferredHeight: 2 }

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
                        font.pixelSize: Math.round(13 * appSettings.fontScale)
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
        anchors.top: quotaStrip.bottom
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
            id: runsPage
            anchors.fill: parent
            visible: win.page === "runs"
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

            colors: pal
            onOpenRun: function (index, run) {
                win.activeRunIndex = index
                win.activeRun = run
                win.page = "run"
            }
        }

        RunDetailPage {
            id: runPage
            anchors.fill: parent
            visible: win.page === "run"
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

            colors: pal
            run: win.activeRun
            onBack: win.page = "runs"
            onAbort: {
                if (win.activeRunIndex >= 0) {
                    runsPage.abortAt(win.activeRunIndex)
                    win.activeRun = runsPage.runs[win.activeRunIndex]
                }
            }
        }

        ApprovalsPage {
            id: approvalsPage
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
            // "Ask why" on an idea opens the chat already asking about it.
            onAskAbout: function (title) {
                win.chatTitle = qsTr("Brief · ") + title
                win.page = "chat"
                win.send(qsTr("From this week's brief: why did the crew settle on ") + title + "?")
            }
        }

        MemoryPage {
            anchors.fill: parent
            visible: win.page === "memory"
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

            colors: pal
        }

        ModelsPage {
            id: modelsPage
            anchors.fill: parent
            visible: win.page === "models"
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

            colors: pal
        }

        LedgerPage {
            anchors.fill: parent
            visible: win.page === "ledger"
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
            id: settingsPage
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

    // --------------------------------------------------- notifications panel
    // A click-away layer, then the panel itself; both only exist while open.
    Item {
        anchors.fill: parent
        z: 55
        visible: win.notifOpen

        MouseArea {
            anchors.fill: parent
            onClicked: win.notifOpen = false
        }

        Rectangle {
            id: notifPanel
            x: sidebar.width + 8
            y: quotaStrip.y + quotaStrip.height + 6
            width: 372
            height: notifColumn.implicitHeight + 20
            radius: 16
            color: pal.background
            border.width: 1
            border.color: pal.border

            MouseArea { anchors.fill: parent }

            Column {
                id: notifColumn
                x: 10
                y: 10
                width: parent.width - 20
                spacing: 2

                Item {
                    width: parent.width
                    height: 34

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("Notifications")
                        color: pal.text
                        font.pixelSize: Math.round(13 * appSettings.fontScale)
                        font.weight: Font.DemiBold
                        textFormat: Text.PlainText
                    }

                    Rectangle {
                        anchors.right: parent.right
                        anchors.rightMargin: 4
                        anchors.verticalCenter: parent.verticalCenter
                        width: markAll.implicitWidth + 16
                        height: 24
                        radius: 12
                        color: markAllArea.containsMouse ? pal.raised : "transparent"

                        Text {
                            id: markAll
                            anchors.centerIn: parent
                            text: qsTr("Mark all read")
                            color: pal.muted
                            font.pixelSize: Math.round(10 * appSettings.fontScale)
                        }
                        MouseArea {
                            id: markAllArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: win.markAllRead()
                        }
                    }
                }

                Repeater {
                    model: win.notifications

                    Item {
                        required property var modelData
                        width: notifColumn.width
                        height: 62

                        Rectangle {
                            anchors.fill: parent
                            anchors.topMargin: 1
                            anchors.bottomMargin: 1
                            radius: 10
                            color: notifRowArea.containsMouse ? pal.surface : "transparent"
                        }
                        Rectangle {
                            width: 6
                            height: 6
                            radius: 3
                            x: 8
                            y: 14
                            color: pal[modelData.tone]
                        }
                        Text {
                            x: 22
                            y: 9
                            width: parent.width - 70
                            text: modelData.title
                            color: pal.text
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                            font.weight: modelData.unread ? Font.DemiBold : Font.Normal
                            elide: Text.ElideRight
                            textFormat: Text.PlainText
                        }
                        Text {
                            x: 22
                            y: 26
                            width: parent.width - 70
                            text: modelData.body
                            color: pal.muted
                            font.pixelSize: Math.round(10 * appSettings.fontScale)
                            elide: Text.ElideRight
                            textFormat: Text.PlainText
                        }
                        Text {
                            x: 22
                            y: 42
                            text: modelData.page === "runs" ? qsTr("Open runs") : qsTr("Open ") + modelData.page
                            color: pal.muted
                            font.pixelSize: Math.round(9 * appSettings.fontScale)
                            opacity: 0.8
                            textFormat: Text.PlainText
                        }
                        Text {
                            anchors.right: parent.right
                            anchors.rightMargin: 10
                            y: 9
                            text: modelData.when
                            color: pal.muted
                            font.pixelSize: Math.round(9 * appSettings.fontScale)
                            textFormat: Text.PlainText
                        }
                        Rectangle {
                            visible: modelData.unread
                            anchors.right: parent.right
                            anchors.rightMargin: 10
                            y: 26
                            width: 5
                            height: 5
                            radius: 2.5
                            color: pal.accent
                        }
                        MouseArea {
                            id: notifRowArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: win.openNotification(modelData)
                        }
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 1
                    color: pal.border
                }

                Item {
                    width: parent.width
                    height: 34

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("Notification settings")
                        color: pal.muted
                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                        textFormat: Text.PlainText
                    }
                    Text {
                        anchors.right: parent.right
                        anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        text: "→"
                        color: pal.muted
                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            win.notifOpen = false
                            win.page = "settings"
                            settingsPage.section = "notifications"
                        }
                    }
                }
            }
        }
    }

    Toast {
        id: shellToast
        colors: pal
    }

    Timer {
        id: cooldownTick
        interval: 1000
        repeat: true
        running: win.cooldownLeft > 0
        onTriggered: {
            win.cooldownLeft = Math.max(0, win.cooldownLeft - 1)
            if (win.cooldownLeft === 0 && !win.cooldownDismissed)
                shellToast.show(qsTr("Codex is back · runs return to the normal order"))
        }
    }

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
