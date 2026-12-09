import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// The plugin marketplace: every external tool a bot can act through — email,
// API tools, chats, files, payments. Browsing, connecting and revoking are all
// mocked here; the real screen will read the same shapes from the daemon.
Item {
    id: page

    property var colors
    property string category: "All"
    property string query: ""
    property string openId: ""
    property string step: "detail"        // detail | auth | connecting | connected | confirm
    property string authMethod: "oauth"   // oauth | token
    property string token: ""
    property var plugins: [
        { id: "gmail", name: "Gmail", mark: "GM", tone: "red", category: "Email", status: "connected",
          account: "you@omarchy.dev", auth: "oauth",
          blurb: "Read, label and draft email. Never sends on its own.",
          does: ["Summarise today's inbox and flag anything urgent",
                 "Draft replies in your voice for approval",
                 "Watch for receipts and invoices and file them"],
          access: ["read email", "draft email", "labels"] },
        { id: "imap", name: "Email (IMAP/SMTP)", mark: "EM", tone: "orange", category: "Email", status: "available",
          account: "", auth: "token",
          blurb: "Any mailbox you own, over plain IMAP and SMTP.",
          does: ["Triage a shared support inbox",
                 "File newsletters into folders",
                 "Draft replies for approval"],
          access: ["read email", "draft email", "folders"] },
        { id: "github", name: "GitHub", mark: "GH", tone: "muted", category: "Developer", status: "connected",
          account: "@abullah", auth: "login",
          blurb: "Issues, pull requests, checks and code search.",
          does: ["Open draft PRs from a bot's worktree",
                 "Read failing checks and link them to a run",
                 "Comment on issues only after you approve"],
          access: ["read repos", "open PRs", "read checks"] },
        { id: "postman", name: "Postman", mark: "PM", tone: "orange", category: "Developer", status: "available",
          account: "", auth: "token",
          blurb: "Run and read your API collections without leaving the crew.",
          does: ["Run a collection against a local or staging URL",
                 "Turn a failed request into a regression test",
                 "Summarise responses for the weekly brief"],
          access: ["read collections", "run requests"] },
        { id: "linear", name: "Linear", mark: "LN", tone: "magenta", category: "Developer", status: "available",
          account: "", auth: "token",
          blurb: "Issues and scopes, so bots can close the loop on tickets.",
          does: ["Pull the current cycle into the brief",
                 "Link a verified fix to its issue",
                 "Propose new issues from research"],
          access: ["read issues", "comment", "create issues"] },
        { id: "vercel", name: "Vercel", mark: "VC", tone: "muted", category: "Developer", status: "needs_login",
          account: "", auth: "token",
          blurb: "Deployments and preview logs for your web projects.",
          does: ["Read preview URLs and build logs",
                 "Compare a failed deploy with the last good one",
                 "Never promote a deploy without approval"],
          access: ["read deploys", "read logs"] },
        { id: "slack", name: "Slack", mark: "SL", tone: "green", category: "Chat", status: "available",
          account: "", auth: "oauth",
          blurb: "Read channels, draft replies, never post on its own.",
          does: ["Summarise what happened in a channel overnight",
                 "Draft a reply in your voice for approval",
                 "Flag questions that need you personally"],
          access: ["read channels", "draft messages"] },
        { id: "discord", name: "Discord", mark: "DC", tone: "blue", category: "Chat", status: "available",
          account: "", auth: "oauth",
          blurb: "Server messages and threads for community work.",
          does: ["Watch for repeated support questions",
                 "Draft answers for approval",
                 "Summarise a busy thread"],
          access: ["read messages", "draft messages"] },
        { id: "notion", name: "Notion", mark: "NO", tone: "muted", category: "Files", status: "available",
          account: "", auth: "token",
          blurb: "Pages and databases, the wiki your bots read from.",
          does: ["Keep a project page in sync with the repo",
                 "Turn a weekly brief into a page",
                 "Read specs before starting a run"],
          access: ["read pages", "create pages", "update pages"] },
        { id: "drive", name: "Google Drive", mark: "GD", tone: "blue", category: "Files", status: "available",
          account: "", auth: "oauth",
          blurb: "Docs and sheets for anything that is not in git.",
          does: ["Read a spec or sheet the crew should follow",
                 "Export charts for the brief",
                 "Never share or delete files"],
          access: ["read files", "read sheets"] },
        { id: "files", name: "Local files", mark: "LF", tone: "cyan", category: "Files", status: "connected",
          account: "~/Projects", auth: "none",
          blurb: "Projects and notes on this machine, read-only by default.",
          does: ["Read a project tree before proposing a fix",
                 "Index notes for memory and the brief",
                 "Write only inside an isolated worktree"],
          access: ["read workspace", "read notes"] },
        { id: "gcal", name: "Google Calendar", mark: "CA", tone: "blue", category: "Calendar", status: "available",
          account: "", auth: "oauth",
          blurb: "Events and availability, so bots stop interrupting you.",
          does: ["Know when you are in a meeting",
                 "Suggest a slot for a review",
                 "Hold anything non-urgent until you are free"],
          access: ["read events", "propose events"] },
        { id: "stripe", name: "Stripe", mark: "ST", tone: "magenta", category: "Payments", status: "available",
          account: "", auth: "token",
          blurb: "Invoices and payment status. Read-only on purpose.",
          does: ["Check whether an invoice was paid",
                 "Flag failed payments in the brief",
                 "Draft a chase email for approval"],
          access: ["read invoices", "read payments"] },
        { id: "youtube", name: "YouTube", mark: "YT", tone: "red", category: "Media", status: "available",
          account: "", auth: "oauth",
          blurb: "Channel stats and comments for the media bots.",
          does: ["Track what is working on the channel",
                 "Draft comment replies for approval",
                 "Bring watch-time into the weekly review"],
          access: ["read stats", "read comments", "draft replies"] },
        { id: "rss", name: "RSS & newsletters", mark: "RS", tone: "orange", category: "Media", status: "connected",
          account: "12 feeds", auth: "none",
          blurb: "Feeds and newsletters, the raw material for research.",
          does: ["Read every feed you follow",
                 "Cluster stories into one theme",
                 "Propose reading only when it matters"],
          access: ["read feeds"] },
        { id: "plausible", name: "Plausible", mark: "PL", tone: "cyan", category: "Analytics", status: "available",
          account: "", auth: "token",
          blurb: "Privacy-first traffic and conversion numbers.",
          does: ["Read traffic for a launch page",
                 "Compare this week with the last",
                 "Explain a spike in plain language"],
          access: ["read stats"] }
    ]

    readonly property var categories: ["All", "Email", "Developer", "Chat", "Files", "Calendar",
                                       "Payments", "Media", "Analytics"]

    function filtered() {
        var out = []
        for (var i = 0; i < plugins.length; i++) {
            var p = plugins[i]
            if (category !== "All" && p.category !== category)
                continue
            if (query.length > 0) {
                var hay = (p.name + " " + p.blurb + " " + p.category).toLowerCase()
                if (hay.indexOf(query.toLowerCase()) < 0)
                    continue
            }
            out.push(p)
        }
        return out
    }

    function connectedCount() {
        var n = 0
        for (var i = 0; i < plugins.length; i++)
            if (plugins[i].status === "connected")
                n++
        return n
    }

    function openPlugin(id) {
        openId = id
        step = "detail"
        authMethod = "oauth"
        token = ""
    }

    function openPluginAuth(id) {
        openPlugin(id)
        var p = pluginById(id)
        if (p && p.auth === "none") {
            setStatus(id, "connected")
            step = "connected"
        } else {
            step = "auth"
        }
    }

    function pluginById(id) {
        for (var i = 0; i < plugins.length; i++)
            if (plugins[i].id === id)
                return plugins[i]
        return null
    }

    // Plugin options are optional: connected ones fall back to a sane default.
    function option(id, key, fallback) {
        var plugin = pluginById(id)
        return plugin && plugin[key] !== undefined ? plugin[key] : fallback
    }

    function setOption(id, key, value) {
        var next = []
        for (var i = 0; i < plugins.length; i++) {
            var item = plugins[i]
            if (item.id === id) {
                var copy = {}
                for (var k in item)
                    copy[k] = item[k]
                copy[key] = value
                item = copy
            }
            next.push(item)
        }
        plugins = next
    }

    function setStatus(id, status) {
        for (var i = 0; i < plugins.length; i++) {
            if (plugins[i].id === id) {
                plugins[i].status = status
                if (status === "connected" && plugins[i].account === "")
                    plugins[i].account = "you@omarchy.dev"
                if (status === "available")
                    plugins[i].account = ""
            }
        }
        plugins = plugins.slice()
    }

    function statusLabel(status) {
        if (status === "connected")
            return qsTr("Connected")
        if (status === "needs_login")
            return qsTr("Needs login")
        return qsTr("Not connected")
    }

    function statusColor(status) {
        if (status === "connected")
            return colors.green
        if (status === "needs_login")
            return colors.yellow
        return colors.muted
    }

    function accessFor(id) {
        var p = pluginById(id)
        return p ? p.access : []
    }

    // Reads are harmless, so they are green; anything that can change or send
    // something is amber. A write permission is visible at a glance instead of
    // hiding in a row of identical grey pills.
    function accessColor(label) {
        return label.indexOf("read ") === 0 ? colors.green : colors.yellow
    }

    component CategoryChip: Rectangle {
        id: chip
        property string label: ""
        property bool current: false
        signal tapped()

        width: chipText.implicitWidth + 22
        height: 26
        radius: 13
        color: chip.current ? page.colors.raised : "transparent"
        border.width: 1
        border.color: chip.current ? page.colors.accent : page.colors.border

        Text {
            id: chipText
            anchors.centerIn: parent
            text: chip.label
            color: chip.current ? page.colors.text : page.colors.muted
            font.pixelSize: Math.round(11 * appSettings.fontScale)
            textFormat: Text.PlainText
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: chip.tapped()
        }
    }

    // --------------------------------------------------------------- content
    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 56

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 28
                anchors.rightMargin: 22
                spacing: 14

                Column {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: page.connectedCount() + qsTr(" of ") + page.plugins.length
                              + qsTr(" connected · bots act through these")
                        color: page.colors.muted
                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                        textFormat: Text.PlainText
                    }
                }

                Rectangle {
                    Layout.preferredWidth: 210
                    height: 30
                    radius: 15
                    color: "transparent"
                    border.width: 1
                    border.color: searchInput.activeFocus ? page.colors.accent : page.colors.border

                    Item {
                        anchors.fill: parent

                        Text {
                            x: 12
                            anchors.verticalCenter: parent.verticalCenter
                            text: "⌕"
                            color: page.colors.muted
                            font.pixelSize: Math.round(13 * appSettings.fontScale)
                        }
                        TextInput {
                            id: searchInput
                            x: 32
                            width: parent.width - 44
                            anchors.verticalCenter: parent.verticalCenter
                            color: page.colors.text
                            selectionColor: page.colors.accent
                            selectedTextColor: page.colors.accentText
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                            clip: true
                            selectByMouse: true
                            onTextChanged: page.query = text
                        }
                        Text {
                            x: 32
                            anchors.verticalCenter: parent.verticalCenter
                            visible: searchInput.text.length === 0
                            text: qsTr("Search plugins")
                            color: page.colors.muted
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                        }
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

        Flow {
            Layout.fillWidth: true
            Layout.leftMargin: 28
            Layout.rightMargin: 22
            Layout.topMargin: 12
            Layout.preferredHeight: implicitHeight
            spacing: 6

            Repeater {
                model: page.categories

                CategoryChip {
                    required property string modelData
                    label: modelData
                    current: page.category === modelData
                    onTapped: page.category = modelData
                }
            }
        }

        ScrollView {
            id: pluginsScroll
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: 28
            Layout.rightMargin: 22
            Layout.topMargin: 14
            Layout.bottomMargin: 22
            clip: true
            contentWidth: availableWidth
            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

            Flow {
                id: pluginGrid
                width: pluginsScroll.availableWidth
                spacing: 12

                readonly property int columns: Math.max(2, Math.min(6, Math.round(width / 230)))

                Repeater {
                    model: page.filtered()

                    Rectangle {
                        id: card
                        required property var modelData

                        width: Math.floor((pluginGrid.width - (pluginGrid.columns - 1) * 12) / pluginGrid.columns)
                        height: 134
                        radius: 14
                        color: page.colors.surface
                        border.width: 1
                        border.color: cardArea.containsMouse ? page.colors.accent : page.colors.border

                        Rectangle {
                            x: 14
                            y: 14
                            width: 34
                            height: 34
                            radius: 10
                            color: Qt.rgba(page.colors[modelData.tone].r,
                                           page.colors[modelData.tone].g,
                                           page.colors[modelData.tone].b, 0.16)
                            border.width: 1
                            border.color: Qt.rgba(page.colors[modelData.tone].r,
                                                  page.colors[modelData.tone].g,
                                                  page.colors[modelData.tone].b, 0.45)

                            Image {
                                anchors.centerIn: parent
                                width: 20
                                height: 20
                                source: "qrc:/icons/" + modelData.id + ".svg"
                                sourceSize.width: 40
                                sourceSize.height: 40
                                fillMode: Image.PreserveAspectFit
                                smooth: true
                            }
                        }

                        Text {
                            x: 56
                            y: 15
                            width: parent.width - 70
                            text: modelData.name
                            color: page.colors.text
                            font.pixelSize: Math.round(13 * appSettings.fontScale)
                            font.weight: Font.DemiBold
                            elide: Text.ElideRight
                            textFormat: Text.PlainText
                        }
                        Text {
                            x: 56
                            y: 34
                            width: parent.width - 70
                            text: modelData.category
                            color: page.colors.muted
                            font.pixelSize: Math.round(10 * appSettings.fontScale)
                            elide: Text.ElideRight
                            textFormat: Text.PlainText
                        }

                        Text {
                            x: 14
                            y: 60
                            width: parent.width - 28
                            height: 40
                            text: modelData.blurb
                            color: page.colors.text
                            opacity: 0.78
                            font.pixelSize: Math.round(11 * appSettings.fontScale)
                            wrapMode: Text.WordWrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                            textFormat: Text.PlainText
                        }

                        Row {
                            x: 14
                            y: 110
                            spacing: 6

                            Rectangle {
                                width: 6
                                height: 6
                                radius: 3
                                anchors.verticalCenter: parent.verticalCenter
                                color: page.statusColor(modelData.status)
                            }
                            Text {
                                text: page.statusLabel(modelData.status)
                                color: modelData.status === "connected" ? page.colors.green
                                     : modelData.status === "needs_login" ? page.colors.yellow
                                     : page.colors.muted
                                font.pixelSize: Math.round(10 * appSettings.fontScale)
                                textFormat: Text.PlainText
                            }
                        }

                        Text {
                            anchors.right: parent.right
                            anchors.rightMargin: 14
                            y: 108
                            text: modelData.status === "connected" ? modelData.account
                                 : modelData.status === "needs_login" ? qsTr("Reconnect")
                                 : qsTr("Connect")
                            color: modelData.status === "connected" ? page.colors.muted
                                 : page.colors.accent
                            font.pixelSize: Math.round(10 * appSettings.fontScale)
                            elide: Text.ElideLeft
                            width: Math.min(implicitWidth, parent.width * 0.45)
                            textFormat: Text.PlainText
                        }

                        MouseArea {
                            id: cardArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.openPlugin(modelData.id)
                        }
                    }
                }
            }
        }
    }

    // ----------------------------------------------------------- detail modal
    Rectangle {
        id: pluginScrim
        anchors.fill: parent
        z: 50
        visible: page.openId !== ""
        color: Qt.rgba(0, 0, 0, 0.55)

        MouseArea {
            anchors.fill: parent
            onClicked: page.openId = ""
        }

        Rectangle {
            id: pluginCard
            width: 512
            // Height follows whichever step is showing, so a longer plugin or a
            // token field can never push the footer out of the card.
            height: shell.implicitHeight + 44
            anchors.centerIn: parent
            radius: 18
            color: page.colors.background
            border.width: 1
            border.color: page.colors.border

            MouseArea { anchors.fill: parent }

            ParallelAnimation {
                id: intro
                NumberAnimation { target: pluginCard; property: "opacity"; from: 0; to: 1; duration: 140; easing.type: Easing.OutCubic }
                NumberAnimation { target: pluginCard; property: "scale"; from: 0.97; to: 1; duration: 160; easing.type: Easing.OutCubic }
            }
            onVisibleChanged: if (visible)
                intro.restart()

            Column {
                id: shell
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: 22
                spacing: 14

                // header
                Item {
                    width: parent.width
                    height: 46

                    Rectangle {
                        width: 46
                        height: 46
                        radius: 13
                        color: Qt.rgba(page.colors[page.pluginById(page.openId) ? page.pluginById(page.openId).tone : "muted"].r,
                                       page.colors[page.pluginById(page.openId) ? page.pluginById(page.openId).tone : "muted"].g,
                                       page.colors[page.pluginById(page.openId) ? page.pluginById(page.openId).tone : "muted"].b, 0.16)
                        border.width: 1
                        border.color: Qt.rgba(page.colors[page.pluginById(page.openId) ? page.pluginById(page.openId).tone : "muted"].r,
                                              page.colors[page.pluginById(page.openId) ? page.pluginById(page.openId).tone : "muted"].g,
                                              page.colors[page.pluginById(page.openId) ? page.pluginById(page.openId).tone : "muted"].b, 0.45)

                        Image {
                            anchors.centerIn: parent
                            width: 26
                            height: 26
                            source: "qrc:/icons/" + (page.openId.length > 0 ? page.openId : "files") + ".svg"
                            sourceSize.width: 52
                            sourceSize.height: 52
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                        }
                    }

                    Column {
                        x: 60
                        y: 2
                        spacing: 3

                        Text {
                            text: page.pluginById(page.openId) ? page.pluginById(page.openId).name : ""
                            color: page.colors.text
                            font.pixelSize: Math.round(16 * appSettings.fontScale)
                            font.weight: Font.DemiBold
                            textFormat: Text.PlainText
                        }
                        Text {
                            text: (page.pluginById(page.openId) ? page.pluginById(page.openId).category : "")
                                  + qsTr(" · by omarchy-bot")
                            color: page.colors.muted
                            font.pixelSize: Math.round(11 * appSettings.fontScale)
                            textFormat: Text.PlainText
                        }
                    }

                    Rectangle {
                        width: 26
                        height: 26
                        radius: 13
                        anchors.right: parent.right
                        anchors.top: parent.top
                        color: closePluginArea.containsMouse ? page.colors.raised : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: "✕"
                            color: page.colors.muted
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                        }
                        MouseArea {
                            id: closePluginArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.openId = ""
                        }
                    }
                }

                Rectangle { width: parent.width; height: 1; color: page.colors.border }

                // One slot for the active step. The steps are siblings instead of
                // Column children so a hidden one costs no vertical space and the
                // card shrinks to whatever is actually on screen.
                Item {
                    id: stepArea
                    width: parent.width
                    height: page.step === "auth" ? authStep.implicitHeight
                          : page.step === "connecting" ? connectingStep.implicitHeight
                          : page.step === "confirm" ? confirmStep.implicitHeight
                          : detailStep.implicitHeight
                            + (settingsStep.visible ? settingsStep.implicitHeight + 14 : 0)

                // ---------------------------------------------------- detail
                Column {
                    id: detailStep
                    width: parent.width
                    spacing: 14
                    visible: page.step === "detail" || page.step === "connected"

                    Text {
                        width: parent.width
                        text: page.pluginById(page.openId) ? page.pluginById(page.openId).blurb : ""
                        color: page.colors.text
                        opacity: 0.82
                        font.pixelSize: Math.round(12 * appSettings.fontScale)
                        lineHeight: 1.35
                        wrapMode: Text.WordWrap
                        textFormat: Text.PlainText
                    }

                    Column {
                        width: parent.width
                        spacing: 9

                        Text {
                            text: qsTr("WHAT BOTS CAN DO")
                            color: page.colors.muted
                            font.pixelSize: Math.round(10 * appSettings.fontScale)
                            font.letterSpacing: 1.1
                            textFormat: Text.PlainText
                        }
                        Column {
                            width: parent.width
                            spacing: 7

                            Repeater {
                                model: page.pluginById(page.openId) ? page.pluginById(page.openId).does : []

                                Item {
                                    required property string modelData
                                    width: parent.width
                                    height: Math.max(17, doesText.implicitHeight)

                                    Rectangle {
                                        x: 3
                                        y: 7
                                        width: 4
                                        height: 4
                                        radius: 2
                                        color: page.colors.muted
                                        opacity: 0.75
                                    }
                                    Text {
                                        id: doesText
                                        x: 16
                                        width: parent.width - 16
                                        text: modelData
                                        color: page.colors.text
                                        opacity: 0.85
                                        font.pixelSize: Math.round(12 * appSettings.fontScale)
                                        lineHeight: 1.25
                                        wrapMode: Text.WordWrap
                                        textFormat: Text.PlainText
                                    }
                                }
                            }
                        }
                    }

                    Column {
                        width: parent.width
                        spacing: 9

                        Text {
                            text: qsTr("ACCESS")
                            color: page.colors.muted
                            font.pixelSize: Math.round(10 * appSettings.fontScale)
                            font.letterSpacing: 1.1
                            textFormat: Text.PlainText
                        }
                        Flow {
                            width: parent.width
                            spacing: 6

                            Repeater {
                                model: page.accessFor(page.openId)

                                Rectangle {
                                    required property string modelData
                                    width: accessRow.implicitWidth + 20
                                    height: 22
                                    radius: 11
                                    color: Qt.rgba(page.accessColor(modelData).r, page.accessColor(modelData).g,
                                                   page.accessColor(modelData).b, 0.10)
                                    border.width: 1
                                    border.color: Qt.rgba(page.accessColor(modelData).r, page.accessColor(modelData).g,
                                                          page.accessColor(modelData).b, 0.30)

                                    Row {
                                        id: accessRow
                                        anchors.centerIn: parent
                                        spacing: 6

                                        Rectangle {
                                            width: 5
                                            height: 5
                                            radius: 2.5
                                            anchors.verticalCenter: parent.verticalCenter
                                            color: page.accessColor(modelData)
                                        }
                                        Text {
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: modelData
                                            color: page.colors.text
                                            opacity: 0.78
                                            font.pixelSize: Math.round(10 * appSettings.fontScale)
                                            textFormat: Text.PlainText
                                        }
                                    }
                                }
                            }
                        }
                        Text {
                            width: parent.width
                            text: qsTr("Green can only read. Amber can change or send something.")
                            color: page.colors.muted
                            font.pixelSize: Math.round(10 * appSettings.fontScale)
                            opacity: 0.8
                            wrapMode: Text.WordWrap
                            textFormat: Text.PlainText
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: 44
                        radius: 10
                        color: Qt.rgba(page.colors.yellow.r, page.colors.yellow.g, page.colors.yellow.b, 0.08)
                        border.width: 1
                        border.color: Qt.rgba(page.colors.yellow.r, page.colors.yellow.g, page.colors.yellow.b, 0.26)

                        Rectangle {
                            x: 13
                            anchors.verticalCenter: parent.verticalCenter
                            width: 14
                            height: 14
                            radius: 7
                            color: Qt.rgba(page.colors.yellow.r, page.colors.yellow.g, page.colors.yellow.b, 0.9)

                            Text {
                                anchors.centerIn: parent
                                text: "!"
                                color: page.colors.background
                                font.pixelSize: Math.round(9 * appSettings.fontScale)
                                font.weight: Font.Bold
                            }
                        }
                        Text {
                            x: 36
                            width: parent.width - 48
                            anchors.verticalCenter: parent.verticalCenter
                            text: qsTr("Sending, publishing and spending always wait for your approval.")
                            color: page.colors.text
                            opacity: 0.75
                            font.pixelSize: Math.round(11 * appSettings.fontScale)
                            wrapMode: Text.WordWrap
                            textFormat: Text.PlainText
                        }
                    }
                }

                // ------------------------------------------------------ auth
                Column {
                    id: authStep
                    width: parent.width
                    spacing: 12
                    visible: page.step === "auth"

                    Text {
                        width: parent.width
                        text: qsTr("Connect ") + (page.pluginById(page.openId) ? page.pluginById(page.openId).name : "")
                              + qsTr(" so your bots can use it. Credentials stay in your system keyring.")
                        color: page.colors.text
                        opacity: 0.85
                        font.pixelSize: Math.round(12 * appSettings.fontScale)
                        wrapMode: Text.WordWrap
                        textFormat: Text.PlainText
                    }

                    Rectangle {
                        width: parent.width
                        height: 44
                        radius: 10
                        color: "transparent"
                        border.width: 1
                        border.color: page.authMethod === "oauth" ? page.colors.accent : page.colors.border

                        Column {
                            anchors.left: parent.left
                            anchors.leftMargin: 12
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 1
                            Text {
                                text: qsTr("Sign in with your browser")
                                color: page.colors.text
                                font.pixelSize: Math.round(12 * appSettings.fontScale)
                            }
                            Text {
                                text: qsTr("Opens the provider's page · tokens go to the keyring")
                                color: page.colors.muted
                                font.pixelSize: Math.round(10 * appSettings.fontScale)
                                textFormat: Text.PlainText
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.authMethod = "oauth"
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: 44
                        radius: 10
                        color: "transparent"
                        border.width: 1
                        border.color: page.authMethod === "token" ? page.colors.accent : page.colors.border

                        Column {
                            anchors.left: parent.left
                            anchors.leftMargin: 12
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 1
                            Text {
                                text: qsTr("Paste an API token")
                                color: page.colors.text
                                font.pixelSize: Math.round(12 * appSettings.fontScale)
                            }
                            Text {
                                text: qsTr("For tools without OAuth, or a read-only token")
                                color: page.colors.muted
                                font.pixelSize: Math.round(10 * appSettings.fontScale)
                                textFormat: Text.PlainText
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.authMethod = "token"
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: 40
                        radius: 10
                        visible: page.authMethod === "token"
                        color: "transparent"
                        border.width: 1
                        border.color: tokenInput.activeFocus ? page.colors.accent : page.colors.border

                        TextInput {
                            id: tokenInput
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            verticalAlignment: TextInput.AlignVCenter
                            color: page.colors.text
                            selectionColor: page.colors.accent
                            selectedTextColor: page.colors.accentText
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                            selectByMouse: true
                            clip: true
                            echoMode: TextInput.Password
                            onTextChanged: page.token = text
                        }
                        Text {
                            x: 12
                            anchors.verticalCenter: parent.verticalCenter
                            visible: tokenInput.text.length === 0
                            text: qsTr("token …")
                            color: page.colors.muted
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                        }
                    }

                    Text {
                        width: parent.width
                        text: qsTr("You can revoke this at any time. The UI never stores raw provider keys.")
                        color: page.colors.muted
                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                        wrapMode: Text.WordWrap
                        textFormat: Text.PlainText
                    }
                }

                // ------------------------------------------------ connecting
                Column {
                    id: connectingStep
                    width: parent.width
                    spacing: 12
                    visible: page.step === "connecting"

                    Item {
                        width: parent.width
                        height: 120
                        Row {
                            anchors.centerIn: parent
                            spacing: 10

                            Repeater {
                                model: 3
                                Rectangle {
                                    required property int index
                                    width: 8
                                    height: 8
                                    radius: 4
                                    color: page.colors.accent
                                    opacity: 0.3
                                    SequentialAnimation on opacity {
                                        loops: Animation.Infinite
                                        PauseAnimation { duration: index * 160 }
                                        NumberAnimation { to: 1; duration: 240 }
                                        NumberAnimation { to: 0.3; duration: 320 }
                                    }
                                }
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: page.authMethod === "oauth" ? qsTr("Waiting for your browser…")
                                                                  : qsTr("Checking the token…")
                                color: page.colors.muted
                                font.pixelSize: Math.round(12 * appSettings.fontScale)
                            }
                        }
                    }
                }

                // --------------------------------------------------- settings
                Column {
                    id: settingsStep
                    width: parent.width
                    y: detailStep.y + detailStep.height + 14
                    spacing: 8
                    visible: page.step === "connected" && page.openId !== ""
                             && page.pluginById(page.openId).status === "connected"

                    Rectangle {
                        width: parent.width
                        height: 1
                        color: page.colors.border
                    }

                    Text {
                        text: qsTr("SETTINGS")
                        color: page.colors.muted
                        font.pixelSize: Math.round(10 * appSettings.fontScale)
                        font.letterSpacing: 1
                    }

                    Row {
                        width: parent.width
                        spacing: 8

                        Text {
                            width: 90
                            anchors.verticalCenter: parent.verticalCenter
                            text: qsTr("Sync every")
                            color: page.colors.text
                            font.pixelSize: Math.round(11 * appSettings.fontScale)
                        }
                        Repeater {
                            model: ["5m", "15m", "1h"]

                            Rectangle {
                                required property string modelData
                                width: 46
                                height: 24
                                radius: 12
                                color: page.option(page.openId, "interval", "15m") === modelData ? page.colors.accent : "transparent"
                                border.width: 1
                                border.color: page.option(page.openId, "interval", "15m") === modelData ? page.colors.accent : page.colors.border

                                Text {
                                    anchors.centerIn: parent
                                    text: modelData
                                    color: page.option(page.openId, "interval", "15m") === modelData ? page.colors.accentText : page.colors.muted
                                    font.pixelSize: Math.round(10 * appSettings.fontScale)
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: page.setOption(page.openId, "interval", modelData)
                                }
                            }
                        }
                    }

                    Item {
                        width: parent.width
                        height: 26

                        Text {
                            width: parent.width - 50
                            anchors.verticalCenter: parent.verticalCenter
                            text: qsTr("Allow bots to write to this connection")
                            color: page.colors.text
                            font.pixelSize: Math.round(11 * appSettings.fontScale)
                            elide: Text.ElideRight
                            textFormat: Text.PlainText
                        }
                        Rectangle {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            width: 36
                            height: 20
                            radius: 10
                            color: page.option(page.openId, "writes", false) ? page.colors.accent : page.colors.raised
                            border.width: 1
                            border.color: page.option(page.openId, "writes", false) ? page.colors.accent : page.colors.border

                            Rectangle {
                                width: 14
                                height: 14
                                radius: 7
                                y: 2
                                x: page.option(page.openId, "writes", false) ? parent.width - 16 : 3
                                color: page.option(page.openId, "writes", false) ? page.colors.accentText : page.colors.muted
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: page.setOption(page.openId, "writes", !page.option(page.openId, "writes", false))
                            }
                        }
                    }
                }

                // ---------------------------------------------------- confirm
                Column {
                    id: confirmStep
                    width: parent.width
                    spacing: 14
                    visible: page.step === "confirm"

                    Text {
                        width: parent.width
                        text: qsTr("Disconnect ") + (page.openId !== "" ? page.pluginById(page.openId).name : "") + "?"
                        color: page.colors.text
                        font.pixelSize: Math.round(15 * appSettings.fontScale)
                        font.weight: Font.DemiBold
                        wrapMode: Text.WordWrap
                        textFormat: Text.PlainText
                    }
                    Text {
                        width: parent.width
                        text: qsTr("Bots lose access immediately. Stored credentials are removed from this machine; runs that used the connection keep their ledger entries.")
                        color: page.colors.muted
                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                        wrapMode: Text.WordWrap
                        textFormat: Text.PlainText
                    }

                    Rectangle {
                        width: parent.width
                        height: 42
                        radius: 10
                        color: page.colors.surface
                        border.width: 1
                        border.color: page.colors.border

                        Row {
                            anchors.centerIn: parent
                            spacing: 8
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "!"
                                color: page.colors.red
                                font.pixelSize: Math.round(12 * appSettings.fontScale)
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: qsTr("2 bots currently use this connection")
                                color: page.colors.muted
                                font.pixelSize: Math.round(11 * appSettings.fontScale)
                                textFormat: Text.PlainText
                            }
                        }
                    }

                }

                }

                // ---------------------------------------------------- footer
                Rectangle {
                    width: parent.width
                    height: 1
                    color: page.colors.border
                }

                Item {
                    width: parent.width
                    height: 34

                    Rectangle {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        width: statusRow.implicitWidth + 20
                        height: 24
                        radius: 12
                        color: page.colors.raised
                        visible: page.step === "detail" || page.step === "connected"

                        Row {
                            id: statusRow
                            anchors.centerIn: parent
                            spacing: 6

                            Rectangle {
                                width: 6
                                height: 6
                                radius: 3
                                anchors.verticalCenter: parent.verticalCenter
                                color: page.openId !== "" ? page.statusColor(page.pluginById(page.openId).status)
                                                          : page.colors.muted
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: page.openId !== ""
                                      ? page.statusLabel(page.pluginById(page.openId).status)
                                        + (page.pluginById(page.openId).account.length > 0
                                           ? " · " + page.pluginById(page.openId).account : "")
                                      : ""
                                color: page.colors.text
                                opacity: 0.7
                                font.pixelSize: Math.round(10 * appSettings.fontScale)
                                textFormat: Text.PlainText
                            }
                        }
                    }

                    Row {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 8

                        // Confirm keeps its actions in the footer like every
                        // other step, so the card never ends on empty space.
                        Rectangle {
                            visible: page.step === "confirm"
                            width: keepText.implicitWidth + 26
                            height: 34
                            radius: 17
                            color: keepArea.containsMouse ? page.colors.raised : "transparent"
                            border.width: 1
                            border.color: page.colors.border

                            Text {
                                id: keepText
                                anchors.centerIn: parent
                                text: qsTr("Keep it")
                                color: page.colors.text
                                font.pixelSize: Math.round(12 * appSettings.fontScale)
                            }
                            MouseArea {
                                id: keepArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: page.step = "connected"
                            }
                        }
                        Rectangle {
                            visible: page.step === "confirm"
                            width: confirmText.implicitWidth + 28
                            height: 34
                            radius: 17
                            color: page.colors.red

                            Text {
                                id: confirmText
                                anchors.centerIn: parent
                                text: qsTr("Disconnect")
                                color: "#ffffff"
                                font.pixelSize: Math.round(12 * appSettings.fontScale)
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    page.setStatus(page.openId, "available")
                                    page.step = "detail"
                                }
                            }
                        }

                        Rectangle {
                            visible: page.step === "auth"
                            width: backText.implicitWidth + 24
                            height: 34
                            radius: 17
                            color: backArea.containsMouse ? page.colors.raised : "transparent"
                            border.width: 1
                            border.color: page.colors.border

                            Text {
                                id: backText
                                anchors.centerIn: parent
                                text: qsTr("Back")
                                color: page.colors.text
                                font.pixelSize: Math.round(12 * appSettings.fontScale)
                            }
                            MouseArea {
                                id: backArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: page.step = "detail"
                            }
                        }

                        Rectangle {
                            visible: page.step === "auth"
                                  || (page.openId !== "" && page.step !== "connecting" && page.step !== "confirm"
                                      && page.pluginById(page.openId).status !== "connected")
                            width: actionText.implicitWidth + 32
                            height: 34
                            radius: 17
                            color: page.colors.accent
                            border.width: 1
                            border.color: page.colors.accent

                            Text {
                                id: actionText
                                anchors.centerIn: parent
                                text: page.step === "auth" ? qsTr("Authorize") : qsTr("Connect")
                                color: page.colors.accentText
                                font.pixelSize: Math.round(12 * appSettings.fontScale)
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (page.step === "auth") {
                                        page.step = "connecting"
                                        connectTimer.restart()
                                    } else {
                                        page.openPluginAuth(page.openId)
                                    }
                                }
                            }
                        }

                        Rectangle {
                            visible: page.step !== "auth" && page.step !== "connecting" && page.step !== "confirm"
                                  && page.openId !== ""
                                  && page.pluginById(page.openId).status === "connected"
                            width: disconnectText.implicitWidth + 28
                            height: 34
                            radius: 17
                            color: disconnectArea.containsMouse ? page.colors.raised : "transparent"
                            border.width: 1
                            border.color: disconnectArea.containsMouse ? page.colors.red : page.colors.border

                            Text {
                                id: disconnectText
                                anchors.centerIn: parent
                                text: qsTr("Disconnect")
                                color: disconnectArea.containsMouse ? page.colors.red : page.colors.muted
                                font.pixelSize: Math.round(12 * appSettings.fontScale)
                            }
                            MouseArea {
                                id: disconnectArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: page.step = "confirm"
                            }
                        }
                    }
                }
            }
        }
    }

    Timer {
        id: connectTimer
        interval: 1200
        onTriggered: {
            page.setStatus(page.openId, "connected")
            page.step = "connected"
        }
    }
}
