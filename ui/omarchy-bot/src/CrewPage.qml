import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "components"

// The crew: every bot as a card with a living avatar, grouped by department.
// Mock data for now — no backend, but the states and layout are the real ones.
Item {
    id: page

    property var colors
    property var bots
    property string filter: "All"
    property var selected: null

    signal openChat(string botId)
    signal openBot(string botId)

    readonly property var departments: ["All", "Leadership", "Engineering", "Design", "Research",
                                        "Product", "Growth", "Media", "Ops"]

    // Roles you can hire. Each is a full bot template, not just a label.
    readonly property var hireTemplates: [
        { name: "Writer", role: "Posts, demos, changelog", dept: "Media", tone: "red", kind: "storyteller" },
        { name: "Designer", role: "UI and design system", dept: "Design", tone: "magenta", kind: "designer" },
        { name: "Researcher", role: "Prior art and evidence", dept: "Research", tone: "blue", kind: "researcher" },
        { name: "Fixer", role: "Fixes failing tests", dept: "Engineering", tone: "orange", kind: "mechanic" },
        { name: "Analyst", role: "Metrics and charts", dept: "Research", tone: "blue", kind: "analyst" },
        { name: "Support", role: "Triage and replies", dept: "Growth", tone: "green", kind: "support" }
    ]

    // hire flow (mock): pick a role -> shape the job -> review
    property bool hireOpen: false
    property int hireStep: 0
    property int hirePick: -1
    property string hireName: ""
    property string hireSchedule: "Every morning"
    property string hireAutonomy: "Propose only"
    property bool hireRead: true
    property bool hireWorkspace: true

    function openHire() {
        hireStep = 0
        hirePick = -1
        hireName = ""
        hireSchedule = "Every morning"
        hireAutonomy = "Propose only"
        hireRead = true
        hireWorkspace = true
        hireOpen = true
    }

    function pickRole(index) {
        hirePick = index
        hireName = hireTemplates[index].name
    }

    function hireScheduleText() {
        if (hireSchedule === "Every morning")
            return "tomorrow 07:00"
        if (hireSchedule === "Weekly")
            return "Mon 09:00"
        return "on demand"
    }

    function stepName() {
        if (hireStep === 0)
            return qsTr("pick a role")
        if (hireStep === 1)
            return qsTr("shape the job")
        return qsTr("review")
    }

    function hireReview() {
        if (hirePick < 0)
            return []
        var t = hireTemplates[hirePick]
        return [
            { label: qsTr("Name"), value: hireName },
            { label: qsTr("Role"), value: t.role },
            { label: qsTr("Department"), value: t.dept },
            { label: qsTr("Schedule"), value: hireSchedule },
            { label: qsTr("Autonomy"), value: hireAutonomy },
            { label: qsTr("Access"), value: hireRead
                                              ? (hireWorkspace ? qsTr("read workspace · open PRs") : qsTr("read workspace"))
                                              : qsTr("no access yet") }
        ]
    }

    function hireBot() {
        if (hirePick < 0)
            return
        var t = hireTemplates[hirePick]
        bots.append({
            botId: "hired-" + Date.now(),
            name: hireName.length > 0 ? hireName : t.name,
            role: t.role,
            dept: t.dept,
            state: "idle",
            detail: "Hired just now · first run " + (hireSchedule === "On demand" ? "when asked" : hireSchedule.toLowerCase()),
            nextRun: hireScheduleText(),
            badge: 0,
            progress: 0.0,
            tone: t.tone,
            kind: t.kind,
            activity: "hired just now\nno runs yet\nstarting with read-only access"
        })
        hireOpen = false
        filter = "All"
        select(bots.count - 1)
    }

    function stateLabel(state) {
        if (state === "waiting_approval")
            return qsTr("waiting for you")
        if (state === "paused")
            return qsTr("paused")
        return state
    }

    function stateColor(state) {
        if (state === "working" || state === "done")
            return colors.green
        if (state === "thinking")
            return colors.blue
        if (state === "waiting_approval")
            return colors.yellow
        if (state === "blocked")
            return colors.red
        return colors.muted
    }

    function select(index) {
        var bot = bots.get(index)
        if (!bot)
            return
        selected = {
            index: index,
            botId: bot.botId,
            name: bot.name,
            role: bot.role,
            dept: bot.dept,
            state: bot.state,
            detail: bot.detail,
            nextRun: bot.nextRun,
            badge: bot.badge,
            progress: bot.progress,
            tone: bot.tone,
            kind: bot.kind,
            activity: bot.activity
        }
    }

    function syncSelected() {
        if (selected === null)
            return
        var bot = bots.get(selected.index)
        if (!bot)
            return
        select(selected.index)
    }

    function runBot() {
        if (selected === null)
            return
        bots.setProperty(selected.index, "state", "working")
        bots.setProperty(selected.index, "progress", 0.12)
        syncSelected()
        runTimer.botIndex = selected.index
        runTimer.restart()
    }

    function togglePause() {
        if (selected === null)
            return
        var paused = selected.state === "paused"
        bots.setProperty(selected.index, "state", paused ? "idle" : "paused")
        syncSelected()
    }

    Timer {
        id: runTimer
        property int botIndex: -1
        interval: 4200
        onTriggered: {
            if (botIndex < 0 || !page.bots.get(botIndex))
                return
            page.bots.setProperty(botIndex, "state", "done")
            page.bots.setProperty(botIndex, "progress", 1)
            if (page.selected !== null && page.selected.index === botIndex)
                page.syncSelected()
            doneTimer.botIndex = botIndex
            doneTimer.restart()
        }
    }
    Timer {
        id: doneTimer
        property int botIndex: -1
        interval: 1600
        onTriggered: {
            if (botIndex < 0 || !page.bots.get(botIndex))
                return
            page.bots.setProperty(botIndex, "state", "idle")
            page.bots.setProperty(botIndex, "progress", 0)
            if (page.selected !== null && page.selected.index === botIndex)
                page.syncSelected()
        }
    }

    component FilterChip: Rectangle {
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

    component ActionButton: Rectangle {
        id: button
        property string label: ""
        property bool danger: false
        signal tapped()

        width: buttonText.implicitWidth + 24
        height: 30
        radius: 15
        color: hover.containsMouse ? page.colors.raised : "transparent"
        border.width: 1
        border.color: button.danger ? page.colors.border : page.colors.accent
        opacity: page.selected && page.selected.state === "paused" ? 0.55 : 1

        Text {
            id: buttonText
            anchors.centerIn: parent
            text: button.label
            color: button.danger ? page.colors.muted : page.colors.text
            font.pixelSize: Math.round(12 * appSettings.fontScale)
            textFormat: Text.PlainText
        }
        MouseArea {
            id: hover
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: button.tapped()
        }
    }

    component HireChip: Rectangle {
        id: chip
        property string label: ""
        property bool current: false
        signal tapped()

        width: chipLabel.implicitWidth + 20
        height: 26
        radius: 13
        color: chip.current ? page.colors.raised : "transparent"
        border.width: 1
        border.color: chip.current ? page.colors.accent : page.colors.border

        Text {
            id: chipLabel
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

    component ToggleRow: Item {
        id: toggle
        property string label: ""
        property bool on: false
        signal toggled()

        height: 26
        width: parent ? parent.width : 0

        Rectangle {
            x: 0
            anchors.verticalCenter: parent.verticalCenter
            width: 15
            height: 15
            radius: 4
            color: toggle.on ? page.colors.accent : "transparent"
            border.width: 1
            border.color: toggle.on ? page.colors.accent : page.colors.border

            Text {
                visible: toggle.on
                anchors.centerIn: parent
                text: "✓"
                color: page.colors.accentText
                font.pixelSize: Math.round(9 * appSettings.fontScale)
            }
        }
        Text {
            x: 25
            anchors.verticalCenter: parent.verticalCenter
            text: toggle.label
            color: page.colors.text
            font.pixelSize: Math.round(12 * appSettings.fontScale)
            textFormat: Text.PlainText
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: toggle.toggled()
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // ------------------------------------------------------------ header
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 62

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 28
                anchors.rightMargin: 22

                Column {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: page.bots.count + qsTr(" bots · 4 working · 2 waiting for you")
                        color: page.colors.muted
                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                        textFormat: Text.PlainText
                    }
                }

                Rectangle {
                    width: hireRow.implicitWidth + 22
                    height: 30
                    radius: 15
                    color: hireArea.containsMouse ? page.colors.raised : "transparent"
                    border.width: 1
                    border.color: page.colors.border

                    Row {
                        id: hireRow
                        anchors.centerIn: parent
                        spacing: 6
                        Text {
                            text: "＋"
                            color: page.colors.muted
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                        }
                        Text {
                            text: qsTr("Hire a bot")
                            color: page.colors.text
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                        }
                    }
                    MouseArea {
                        id: hireArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: page.openHire()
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

        // ----------------------------------------------------------- filters
        Flow {
            Layout.fillWidth: true
            Layout.leftMargin: 28
            Layout.rightMargin: 22
            Layout.topMargin: 12
            Layout.preferredHeight: implicitHeight
            spacing: 6

            Repeater {
                model: page.departments

                FilterChip {
                    required property string modelData
                    label: modelData
                    current: page.filter === modelData
                    onTapped: page.filter = modelData
                }
            }
        }

        // -------------------------------------------------------------- body
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.topMargin: 14
            Layout.leftMargin: 28
            Layout.rightMargin: 22
            Layout.bottomMargin: 22
            spacing: 14

            ScrollView {
                id: crewScroll
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                contentWidth: availableWidth
                ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

                Flow {
                    id: crewGrid
                    width: crewScroll.availableWidth
                    spacing: 12

                    // Cards stay useful between ~280 and ~420 px wide, so the
                    // column count follows the viewport instead of being 3.
                    readonly property int columns: Math.max(1, Math.min(5, Math.round(width / 330)))

                    Repeater {
                        model: page.bots

                        Rectangle {
                            id: card
                            width: Math.floor((crewGrid.width - (crewGrid.columns - 1) * 12) / crewGrid.columns)
                            height: 152
                            radius: 14
                            color: page.colors.surface
                            border.width: 1
                            border.color: page.selected !== null && page.selected.index === index
                                          ? page.colors.accent : page.colors.border
                            visible: page.filter === "All" || model.dept === page.filter

                            BotAvatar {
                                id: avatar
                                x: 16
                                y: 18
                                size: 44
                                kind: model.kind
                                state: model.state
                                tone: page.colors[model.tone]
                                colors: page.colors
                                phase: index % 5
                            }

                            Text {
                                x: 72
                                y: 20
                                width: parent.width - 92
                                text: model.name
                                color: page.colors.text
                                font.pixelSize: Math.round(14 * appSettings.fontScale)
                                font.weight: Font.DemiBold
                                elide: Text.ElideRight
                                textFormat: Text.PlainText
                            }
                            Text {
                                x: 72
                                y: 38
                                width: parent.width - 92
                                text: model.role
                                color: page.colors.muted
                                font.pixelSize: Math.round(11 * appSettings.fontScale)
                                elide: Text.ElideRight
                                textFormat: Text.PlainText
                            }

                            // state
                            Row {
                                x: 16
                                y: 74
                                spacing: 6

                                Rectangle {
                                    width: 6
                                    height: 6
                                    radius: 3
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: page.stateColor(model.state)

                                    SequentialAnimation on opacity {
                                        loops: Animation.Infinite
                                        running: model.state === "working" || model.state === "thinking"
                                        NumberAnimation { to: 0.35; duration: 700 }
                                        NumberAnimation { to: 1; duration: 700 }
                                    }
                                }
                                Text {
                                    text: page.stateLabel(model.state)
                                    color: page.stateColor(model.state)
                                    font.pixelSize: Math.round(11 * appSettings.fontScale)
                                    textFormat: Text.PlainText
                                }
                            }

                            Text {
                                x: 16
                                y: 94
                                width: parent.width - 32
                                text: model.detail
                                color: page.colors.text
                                opacity: 0.82
                                font.pixelSize: Math.round(12 * appSettings.fontScale)
                                elide: Text.ElideRight
                                textFormat: Text.PlainText
                            }

                            // progress for working bots
                            Rectangle {
                                visible: model.state === "working"
                                x: 16
                                y: 116
                                width: parent.width - 32
                                height: 3
                                radius: 1.5
                                color: page.colors.raised

                                Rectangle {
                                    width: parent.width * Math.max(0.05, Math.min(1, model.progress))
                                    height: parent.height
                                    radius: 1.5
                                    color: page.colors.accent
                                }
                            }

                            Text {
                                x: 16
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 12
                                text: model.dept
                                color: page.colors.muted
                                font.pixelSize: Math.round(10 * appSettings.fontScale)
                                font.letterSpacing: 0.8
                                textFormat: Text.PlainText
                            }
                            Text {
                                anchors.right: parent.right
                                anchors.rightMargin: 16
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 12
                                text: model.nextRun
                                color: page.colors.muted
                                font.pixelSize: Math.round(10 * appSettings.fontScale)
                                textFormat: Text.PlainText
                            }

                            // approvals badge
                            Rectangle {
                                visible: model.badge > 0
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.rightMargin: 12
                                anchors.topMargin: 10
                                width: badgeText.implicitWidth + 12
                                height: 18
                                radius: 9
                                color: page.colors.yellow

                                Text {
                                    id: badgeText
                                    anchors.centerIn: parent
                                    text: model.badge
                                    color: page.colors.accentText
                                    font.pixelSize: Math.round(10 * appSettings.fontScale)
                                    font.bold: true
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: page.select(index)
                            }
                        }
                    }
                }
            }

            // ---------------------------------------------------- bot detail
            Rectangle {
                visible: page.selected !== null
                // Narrow windows give the cards the space back.
                Layout.preferredWidth: page.width < 900 ? 240 : 300
                Layout.fillHeight: true
                radius: 16
                color: page.colors.surface
                border.width: 1
                border.color: page.colors.border

                // close the detail panel
                Rectangle {
                    id: closeDetail
                    anchors.top: parent.top
                    anchors.right: parent.right
                    anchors.topMargin: 10
                    anchors.rightMargin: 10
                    width: 24
                    height: 24
                    radius: 12
                    color: closeDetailArea.containsMouse ? page.colors.raised : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "✕"
                        color: page.colors.muted
                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                    }
                    MouseArea {
                        id: closeDetailArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: page.selected = null
                    }
                }

                Column {
                    visible: page.selected !== null
                    anchors.fill: parent
                    anchors.margins: 18
                    spacing: 12

                    Row {
                        width: parent.width
                        spacing: 10

                        BotAvatar {
                            size: 58
                            kind: page.selected ? page.selected.kind : "mechanic"
                            state: page.selected ? page.selected.state : "idle"
                            tone: page.selected ? page.colors[page.selected.tone] : page.colors.orange
                            colors: page.colors
                        }

                        Column {
                            width: parent.width - 80
                            spacing: 2

                            Text {
                                width: parent.width
                                text: page.selected ? page.selected.name : ""
                                color: page.colors.text
                                font.pixelSize: Math.round(15 * appSettings.fontScale)
                                font.weight: Font.DemiBold
                                elide: Text.ElideRight
                                textFormat: Text.PlainText
                            }
                            Text {
                                width: parent.width
                                text: page.selected ? page.selected.role + " · " + page.selected.dept : ""
                                color: page.colors.muted
                                font.pixelSize: Math.round(11 * appSettings.fontScale)
                                elide: Text.ElideRight
                                textFormat: Text.PlainText
                            }
                            Row {
                                spacing: 5
                                Rectangle {
                                    width: 6
                                    height: 6
                                    radius: 3
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: page.selected ? page.stateColor(page.selected.state)
                                                         : page.colors.muted
                                }
                                Text {
                                    text: page.selected ? page.stateLabel(page.selected.state) : ""
                                    color: page.selected ? page.stateColor(page.selected.state)
                                                         : page.colors.muted
                                    font.pixelSize: Math.round(11 * appSettings.fontScale)
                                }
                            }
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: 1
                        color: page.colors.border
                    }

                    Text {
                        width: parent.width
                        text: page.selected ? page.selected.detail : ""
                        color: page.colors.text
                        font.pixelSize: Math.round(12 * appSettings.fontScale)
                        wrapMode: Text.WordWrap
                        textFormat: Text.PlainText
                    }

                    Text {
                        text: qsTr("ACTIVITY")
                        color: page.colors.muted
                        font.pixelSize: Math.round(10 * appSettings.fontScale)
                        font.letterSpacing: 1
                    }
                    Text {
                        width: parent.width
                        text: page.selected ? page.selected.activity : ""
                        color: page.colors.muted
                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                        lineHeight: 1.4
                        wrapMode: Text.WordWrap
                        textFormat: Text.PlainText
                    }

                    Text {
                        text: qsTr("POWER")
                        color: page.colors.muted
                        font.pixelSize: Math.round(10 * appSettings.fontScale)
                        font.letterSpacing: 1
                    }
                    Flow {
                        width: parent.width
                        spacing: 5

                        Repeater {
                            model: ["read", "workspace", "approval"]

                            Rectangle {
                                required property string modelData
                                width: powerText.implicitWidth + 14
                                height: 20
                                radius: 10
                                color: "transparent"
                                border.width: 1
                                border.color: page.colors.border

                                Text {
                                    id: powerText
                                    anchors.centerIn: parent
                                    text: modelData
                                    color: page.colors.muted
                                    font.pixelSize: Math.round(10 * appSettings.fontScale)
                                }
                            }
                        }
                    }

                    Item { width: 1; height: 2 }

                    Row {
                        spacing: 8

                        ActionButton {
                            label: qsTr("Run now")
                            onTapped: page.runBot()
                        }
                        ActionButton {
                            label: page.selected && page.selected.state === "paused"
                                   ? qsTr("Resume") : qsTr("Pause")
                            danger: true
                            onTapped: page.togglePause()
                        }
                    }

                    Item { width: 1; height: 2 }

                    Rectangle {
                        width: parent.width
                        height: 30
                        radius: 15
                        color: chatArea.containsMouse ? page.colors.raised : "transparent"
                        border.width: 1
                        border.color: page.colors.border

                        Text {
                            anchors.centerIn: parent
                            text: qsTr("Ask this bot")
                            color: page.colors.text
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                        }
                        MouseArea {
                            id: chatArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.openChat(page.selected ? page.selected.botId : "")
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: 30
                        radius: 15
                        color: page.colors.accent

                        Text {
                            anchors.centerIn: parent
                            text: qsTr("Open bot page")
                            color: page.colors.accentText
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.openBot(page.selected ? page.selected.botId : "")
                        }
                    }
                }
            }
        }
    }
    // ------------------------------------------------------------ hire flow
    Rectangle {
        id: hireScrim
        anchors.fill: parent
        z: 50
        visible: page.hireOpen
        color: Qt.rgba(0, 0, 0, 0.55)

        MouseArea {
            anchors.fill: parent
            onClicked: page.hireOpen = false
        }

        Rectangle {
            id: hireCard
            width: 520
            height: 452
            anchors.centerIn: parent
            radius: 18
            color: page.colors.background
            border.width: 1
            border.color: page.colors.border

            MouseArea { anchors.fill: parent }

            Column {
                anchors.fill: parent
                anchors.margins: 22
                spacing: 14

                // ------------------------------------------------------ header
                Item {
                    width: parent.width
                    height: 34

                    Column {
                        spacing: 2

                        Text {
                            text: qsTr("Hire a bot")
                            color: page.colors.text
                            font.pixelSize: Math.round(16 * appSettings.fontScale)
                            font.weight: Font.DemiBold
                        }
                        Text {
                            text: qsTr("Step ") + (page.hireStep + 1) + " · " + page.stepName()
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
                        color: hireCloseArea.containsMouse ? page.colors.raised : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: "✕"
                            color: page.colors.muted
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                        }
                        MouseArea {
                            id: hireCloseArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.hireOpen = false
                        }
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 1
                    color: page.colors.border
                }

                // ------------------------------------------------ step body
                Item {
                    width: parent.width
                    height: 297
                    clip: true

                    // step 1 — pick a role
                    Flow {
                        anchors.fill: parent
                        visible: page.hireStep === 0
                        spacing: 10

                        Repeater {
                            model: page.hireTemplates

                            Rectangle {
                                required property int index
                                required property var modelData

                                width: 152
                                height: 84
                                radius: 12
                                color: page.hirePick === index ? page.colors.raised : "transparent"
                                border.width: 1
                                border.color: page.hirePick === index ? page.colors.accent : page.colors.border

                                BotAvatar {
                                    x: 12
                                    y: 12
                                    size: 30
                                    kind: modelData.kind
                                    tone: page.colors[modelData.tone]
                                    colors: page.colors
                                    phase: index
                                }
                                Text {
                                    x: 50
                                    y: 14
                                    width: parent.width - 60
                                    text: modelData.name
                                    color: page.colors.text
                                    font.pixelSize: Math.round(12 * appSettings.fontScale)
                                    font.weight: Font.DemiBold
                                    elide: Text.ElideRight
                                    textFormat: Text.PlainText
                                }
                                Text {
                                    x: 50
                                    y: 31
                                    width: parent.width - 60
                                    text: modelData.dept
                                    color: page.colors.muted
                                    font.pixelSize: Math.round(10 * appSettings.fontScale)
                                    elide: Text.ElideRight
                                    textFormat: Text.PlainText
                                }
                                Text {
                                    x: 12
                                    y: 52
                                    width: parent.width - 24
                                    text: modelData.role
                                    color: page.colors.muted
                                    font.pixelSize: Math.round(10 * appSettings.fontScale)
                                    wrapMode: Text.WordWrap
                                    maximumLineCount: 2
                                    elide: Text.ElideRight
                                    textFormat: Text.PlainText
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: page.pickRole(index)
                                }
                            }
                        }
                    }

                    // step 2 — shape the job
                    Column {
                        anchors.fill: parent
                        visible: page.hireStep === 1
                        spacing: 12

                        Text {
                            text: qsTr("NAME")
                            color: page.colors.muted
                            font.pixelSize: Math.round(10 * appSettings.fontScale)
                            font.letterSpacing: 1
                        }
                        Rectangle {
                            width: parent.width
                            height: 40
                            radius: 10
                            color: "transparent"
                            border.width: 1
                            border.color: hireNameInput.activeFocus ? page.colors.accent : page.colors.border

                            TextInput {
                                id: hireNameInput
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                verticalAlignment: TextInput.AlignVCenter
                                color: page.colors.text
                                selectionColor: page.colors.accent
                                selectedTextColor: page.colors.accentText
                                font.pixelSize: Math.round(13 * appSettings.fontScale)
                                selectByMouse: true
                                clip: true
                                Component.onCompleted: text = page.hireName
                                onVisibleChanged: if (visible) text = page.hireName
                                onTextChanged: page.hireName = text
                            }
                        }

                        Text {
                            text: qsTr("SCHEDULE")
                            color: page.colors.muted
                            font.pixelSize: Math.round(10 * appSettings.fontScale)
                            font.letterSpacing: 1
                        }
                        Row {
                            spacing: 6
                            Repeater {
                                model: [qsTr("Every morning"), qsTr("Weekly"), qsTr("On demand")]
                                HireChip {
                                    required property string modelData
                                    label: modelData
                                    current: page.hireSchedule === modelData
                                    onTapped: page.hireSchedule = modelData
                                }
                            }
                        }

                        Text {
                            text: qsTr("AUTONOMY")
                            color: page.colors.muted
                            font.pixelSize: Math.round(10 * appSettings.fontScale)
                            font.letterSpacing: 1
                        }
                        Row {
                            spacing: 6
                            Repeater {
                                model: [qsTr("Propose only"), qsTr("Act with approval")]
                                HireChip {
                                    required property string modelData
                                    label: modelData
                                    current: page.hireAutonomy === modelData
                                    onTapped: page.hireAutonomy = modelData
                                }
                            }
                        }

                        Text {
                            text: qsTr("ACCESS")
                            color: page.colors.muted
                            font.pixelSize: Math.round(10 * appSettings.fontScale)
                            font.letterSpacing: 1
                        }
                        ToggleRow {
                            label: qsTr("Read my workspace and notes")
                            on: page.hireRead
                            onToggled: page.hireRead = !page.hireRead
                        }
                        ToggleRow {
                            label: qsTr("May open draft pull requests")
                            on: page.hireWorkspace
                            onToggled: page.hireWorkspace = !page.hireWorkspace
                        }
                    }

                    // step 3 — review
                    Column {
                        anchors.fill: parent
                        visible: page.hireStep === 2
                        spacing: 10

                        Row {
                            spacing: 12

                            BotAvatar {
                                size: 44
                                kind: page.hirePick >= 0 ? page.hireTemplates[page.hirePick].kind : "mechanic"
                                tone: page.hirePick >= 0 ? page.colors[page.hireTemplates[page.hirePick].tone] : page.colors.muted
                                colors: page.colors
                            }
                            Column {
                                spacing: 2
                                Text {
                                    text: page.hireName
                                    color: page.colors.text
                                    font.pixelSize: Math.round(14 * appSettings.fontScale)
                                    font.weight: Font.DemiBold
                                    textFormat: Text.PlainText
                                }
                                Text {
                                    text: page.hirePick >= 0 ? page.hireTemplates[page.hirePick].dept : ""
                                    color: page.colors.muted
                                    font.pixelSize: Math.round(11 * appSettings.fontScale)
                                    textFormat: Text.PlainText
                                }
                            }
                        }

                        Rectangle {
                            width: parent.width
                            height: 1
                            color: page.colors.border
                        }

                        Repeater {
                            model: page.hireReview()

                            Item {
                                required property var modelData
                                width: parent.width
                                height: 26

                                Text {
                                    anchors.left: parent.left
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 96
                                    text: modelData.label
                                    color: page.colors.muted
                                    font.pixelSize: Math.round(11 * appSettings.fontScale)
                                    textFormat: Text.PlainText
                                }
                                Text {
                                    anchors.left: parent.left
                                    anchors.leftMargin: 96
                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modelData.value
                                    color: page.colors.text
                                    font.pixelSize: Math.round(12 * appSettings.fontScale)
                                    elide: Text.ElideRight
                                    textFormat: Text.PlainText
                                }
                            }
                        }

                        Text {
                            width: parent.width
                            text: qsTr("It starts read-only. Anything it wants to send, publish or merge waits for your approval.")
                            color: page.colors.muted
                            font.pixelSize: Math.round(11 * appSettings.fontScale)
                            wrapMode: Text.WordWrap
                            textFormat: Text.PlainText
                        }
                    }
                }

                // ------------------------------------------------------ footer
                Item {
                    width: parent.width
                    height: 34

                    Text {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("You can change this later")
                        color: page.colors.muted
                        font.pixelSize: Math.round(10 * appSettings.fontScale)
                        textFormat: Text.PlainText
                    }

                    Rectangle {
                        id: hireContinue
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        width: hireContinueText.implicitWidth + 32
                        height: 34
                        radius: 17
                        property bool blocked: page.hireStep === 0 && page.hirePick < 0
                        color: blocked ? "transparent" : page.colors.accent
                        border.width: 1
                        border.color: blocked ? page.colors.border : page.colors.accent

                        Text {
                            id: hireContinueText
                            anchors.centerIn: parent
                            text: page.hireStep === 2 ? qsTr("Hire bot") : qsTr("Continue")
                            color: hireContinue.blocked ? page.colors.muted : page.colors.accentText
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                        }
                        MouseArea {
                            anchors.fill: parent
                            enabled: !hireContinue.blocked
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (page.hireStep < 2)
                                    page.hireStep = page.hireStep + 1
                                else
                                    page.hireBot()
                            }
                        }
                    }

                    Rectangle {
                        visible: page.hireStep > 0
                        anchors.right: hireContinue.left
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        width: hireBackText.implicitWidth + 24
                        height: 34
                        radius: 17
                        color: hireBackArea.containsMouse ? page.colors.raised : "transparent"
                        border.width: 1
                        border.color: page.colors.border

                        Text {
                            id: hireBackText
                            anchors.centerIn: parent
                            text: qsTr("Back")
                            color: page.colors.text
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                        }
                        MouseArea {
                            id: hireBackArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.hireStep = page.hireStep - 1
                        }
                    }
                }
            }
        }
    }

}
