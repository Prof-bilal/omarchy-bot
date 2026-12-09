import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "components"

// One bot, full page: what it is doing, what it may touch, and what it did.
Item {
    id: page

    property var colors
    property var bots
    property string botId: ""
    property string tab: "overview"

    signal back()
    signal openChat(string botId)

    function current() {
        if (!bots)
            return null
        for (var i = 0; i < bots.count; i++) {
            var b = bots.get(i)
            if (b.botId === page.botId)
                return b
        }
        return null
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

    function stateLabel(state) {
        if (state === "waiting_approval")
            return qsTr("waiting for you")
        if (state === "paused")
            return qsTr("paused")
        return state
    }

    function activityLines() {
        var b = current()
        if (!b || !b.activity)
            return []
        return b.activity.split("\n")
    }

    function botIndex() {
        if (!bots)
            return -1
        for (var i = 0; i < bots.count; i++)
            if (bots.get(i).botId === page.botId)
                return i
        return -1
    }

    // Pause and Run now write to the shared crew model, so the change is
    // visible on the Crew card and in the sidebar as soon as you go back.
    function togglePause() {
        var i = botIndex()
        if (i < 0)
            return
        var resuming = bots.get(i).state === "paused"
        bots.setProperty(i, "state", resuming ? "idle" : "paused")
        bots.setProperty(i, "detail", resuming ? qsTr("Resumed · waiting for a slot") : qsTr("Paused by you"))
        bots.setProperty(i, "nextRun", resuming ? qsTr("on demand") : qsTr("on hold"))
        toast.show(resuming ? qsTr("Bot resumed") : qsTr("Bot paused · nothing runs until you resume"))
    }

    function runNow() {
        var i = botIndex()
        if (i < 0)
            return
        bots.setProperty(i, "state", "working")
        bots.setProperty(i, "detail", qsTr("Running your request now · worktree exp-46"))
        bots.setProperty(i, "nextRun", qsTr("running now"))
        bots.setProperty(i, "progress", 0.1)
        bots.setProperty(i, "activity", qsTr("iter 1/5 · worktree exp-46\nverifier queued\nnothing merged"))
        toast.show(qsTr("Run started · the verifier still has to agree"))
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // header
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 96

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 28
                anchors.rightMargin: 22
                spacing: 14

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

                BotAvatar {
                    size: 54
                    kind: page.current() ? page.current().kind : "mechanic"
                    tone: page.current() ? page.colors[page.current().tone] : page.colors.muted
                    colors: page.colors
                    state: page.current() ? page.current().state : "idle"
                }

                Column {
                    Layout.fillWidth: true
                    spacing: 3

                    Text {
                        text: page.current() ? page.current().name : qsTr("Bot")
                        color: page.colors.text
                        font.pixelSize: Math.round(18 * appSettings.fontScale)
                        font.weight: Font.DemiBold
                        textFormat: Text.PlainText
                    }
                    Text {
                        text: page.current()
                              ? page.current().role + " · " + page.current().dept : ""
                        color: page.colors.muted
                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                        textFormat: Text.PlainText
                    }
                    Row {
                        spacing: 6
                        Rectangle {
                            width: 6
                            height: 6
                            radius: 3
                            anchors.verticalCenter: parent.verticalCenter
                            color: page.current() ? page.stateColor(page.current().state) : page.colors.muted
                        }
                        Text {
                            text: page.current() ? page.stateLabel(page.current().state) : ""
                            color: page.current() ? page.stateColor(page.current().state) : page.colors.muted
                            font.pixelSize: Math.round(11 * appSettings.fontScale)
                        }
                        Text {
                            text: page.current() ? " · next run " + page.current().nextRun : ""
                            color: page.colors.muted
                            font.pixelSize: Math.round(11 * appSettings.fontScale)
                        }
                    }
                }

                Row {
                    spacing: 8

                    Rectangle {
                        width: 88
                        height: 30
                        radius: 15
                        color: "transparent"
                        border.width: 1
                        border.color: page.colors.border

                        Text {
                            anchors.centerIn: parent
                            text: page.current() && page.current().state === "paused" ? qsTr("Resume") : qsTr("Pause")
                            color: page.colors.text
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.togglePause()
                        }
                    }
                    Rectangle {
                        width: 96
                        height: 30
                        radius: 15
                        color: page.colors.accent

                        Text {
                            anchors.centerIn: parent
                            text: qsTr("Run now")
                            color: page.colors.accentText
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.runNow()
                        }
                    }
                    Rectangle {
                        width: 106
                        height: 30
                        radius: 15
                        color: "transparent"
                        border.width: 1
                        border.color: page.colors.border

                        Text {
                            anchors.centerIn: parent
                            text: qsTr("Ask this bot")
                            color: page.colors.text
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.openChat(page.botId)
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

        // tabs
        Row {
            Layout.leftMargin: 28
            Layout.topMargin: 12
            spacing: 18

            Repeater {
                model: [
                    { id: "overview", label: qsTr("Overview") },
                    { id: "runs", label: qsTr("Runs") },
                    { id: "memory", label: qsTr("Memory") }
                ]

                Item {
                    required property var modelData
                    width: tabText.implicitWidth + 4
                    height: 30

                    Text {
                        id: tabText
                        anchors.centerIn: parent
                        text: modelData.label
                        color: page.tab === modelData.id ? page.colors.text : page.colors.muted
                        font.pixelSize: Math.round(12 * appSettings.fontScale)
                    }
                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: 2
                        radius: 1
                        color: page.tab === modelData.id ? page.colors.accent : "transparent"
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: page.tab = modelData.id
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.leftMargin: 28
            Layout.rightMargin: 22
            Layout.topMargin: 8
            height: 1
            color: page.colors.border
        }

        ScrollView {
            contentWidth: availableWidth
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: 28
            Layout.rightMargin: 22
            Layout.topMargin: 16
            Layout.bottomMargin: 22
            clip: true
            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

            Item {
                width: parent.width
                height: page.tab === "overview" ? overview.height
                      : page.tab === "runs" ? runsTab.height : memoryTab.height

                // -------------------------------------------------- overview
                Row {
                    id: overview
                    width: parent.width
                    visible: page.tab === "overview"
                    spacing: 14

                    Column {
                        width: parent.width - 294
                        spacing: 10

                        SectionLabel {
                            colors: page.colors
                            title: qsTr("ACTIVITY")
                        }

                        Rectangle {
                            width: parent.width
                            height: 26 + page.activityLines().length * 26
                            radius: 14
                            color: page.colors.surface
                            border.width: 1
                            border.color: page.colors.border

                            Column {
                                x: 16
                                y: 14
                                width: parent.width - 32
                                spacing: 8

                                Repeater {
                                    model: page.activityLines()

                                    Item {
                                        required property string modelData
                                        width: parent.width
                                        height: 18

                                        Rectangle {
                                            width: 5
                                            height: 5
                                            radius: 2.5
                                            anchors.verticalCenter: parent.verticalCenter
                                            color: page.colors.muted
                                        }
                                        Text {
                                            x: 12
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: modelData
                                            color: page.colors.text
                                            opacity: 0.8
                                            font.pixelSize: Math.round(11 * appSettings.fontScale)
                                            textFormat: Text.PlainText
                                        }
                                    }
                                }
                            }
                        }

                        SectionLabel {
                            colors: page.colors
                            title: qsTr("SCHEDULE")
                        }
                        Rectangle {
                            width: parent.width
                            height: 52
                            radius: 14
                            color: page.colors.surface
                            border.width: 1
                            border.color: page.colors.border

                            Text {
                                x: 16
                                anchors.verticalCenter: parent.verticalCenter
                                text: page.current() ? page.current().nextRun : ""
                                color: page.colors.text
                                font.pixelSize: Math.round(12 * appSettings.fontScale)
                            }
                            Text {
                                anchors.right: parent.right
                                anchors.rightMargin: 16
                                anchors.verticalCenter: parent.verticalCenter
                                text: qsTr("Edit")
                                color: page.colors.accent
                                font.pixelSize: Math.round(11 * appSettings.fontScale)
                            }
                        }
                    }

                    Column {
                        width: 280
                        spacing: 10

                        SectionLabel {
                            colors: page.colors
                            title: qsTr("POWERS")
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

                        SectionLabel {
                            colors: page.colors
                            title: qsTr("DETAIL")
                        }
                        Rectangle {
                            width: parent.width
                            height: 56
                            radius: 14
                            color: page.colors.surface
                            border.width: 1
                            border.color: page.colors.border

                            Text {
                                anchors.fill: parent
                                anchors.margins: 14
                                text: page.current() ? page.current().detail : ""
                                color: page.colors.text
                                opacity: 0.85
                                font.pixelSize: Math.round(11 * appSettings.fontScale)
                                wrapMode: Text.WordWrap
                                textFormat: Text.PlainText
                            }
                        }

                        SectionLabel {
                            colors: page.colors
                            title: qsTr("RECENT RUNS")
                        }
                        Repeater {
                            model: [
                                { task: qsTr("Add retry to the ledger writer"), state: qsTr("verified"), time: "2h" },
                                { task: qsTr("Fix the flaky upload test"), state: qsTr("failed"), time: "1d" }
                            ]

                            Rectangle {
                                required property var modelData
                                width: parent.width
                                height: 44
                                radius: 12
                                color: page.colors.surface
                                border.width: 1
                                border.color: page.colors.border

                                Text {
                                    x: 12
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width - 80
                                    text: modelData.task
                                    color: page.colors.text
                                    font.pixelSize: Math.round(11 * appSettings.fontScale)
                                    elide: Text.ElideRight
                                }
                                Text {
                                    anchors.right: parent.right
                                    anchors.rightMargin: 12
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modelData.state + " · " + modelData.time
                                    color: modelData.state === "verified" ? page.colors.green : page.colors.red
                                    font.pixelSize: Math.round(9 * appSettings.fontScale)
                                }
                            }
                        }
                    }
                }

                // ------------------------------------------------------ runs
                Column {
                    id: runsTab
                    width: parent.width
                    visible: page.tab === "runs"
                    spacing: 8

                    Repeater {
                        model: [
                            { task: qsTr("Open run · current work"), state: qsTr("running"), checks: "3/4", time: "4m" },
                            { task: qsTr("Previous verified run"), state: qsTr("verified"), checks: "6/6", time: "2h" },
                            { task: qsTr("Aborted after 5 iterations"), state: qsTr("failed"), checks: "2/4", time: "1d" },
                            { task: qsTr("Read-only research sweep"), state: qsTr("verified"), checks: "3/3", time: "2d" }
                        ]

                        Rectangle {
                            required property var modelData
                            width: parent.width
                            height: 64
                            radius: 12
                            color: page.colors.surface
                            border.width: 1
                            border.color: page.colors.border

                            Text {
                                x: 14
                                y: 12
                                width: parent.width - 120
                                text: modelData.task
                                color: page.colors.text
                                font.pixelSize: Math.round(12 * appSettings.fontScale)
                                elide: Text.ElideRight
                            }
                            Text {
                                x: 14
                                y: 32
                                text: modelData.state + " · " + modelData.checks + qsTr(" checks")
                                color: modelData.state === "verified" ? page.colors.green
                                     : modelData.state === "running" ? page.colors.blue
                                     : page.colors.red
                                font.pixelSize: Math.round(10 * appSettings.fontScale)
                            }
                            Text {
                                anchors.right: parent.right
                                anchors.rightMargin: 14
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData.time
                                color: page.colors.muted
                                font.pixelSize: Math.round(10 * appSettings.fontScale)
                            }
                        }
                    }
                }

                // ---------------------------------------------------- memory
                Column {
                    id: memoryTab
                    width: parent.width
                    visible: page.tab === "memory"
                    spacing: 8

                    Repeater {
                        model: [
                            { title: qsTr("Wrote today's theme card"), source: qsTr("notes"), time: "3h" },
                            { title: qsTr("Indexed 41 notes and 6 sessions"), source: qsTr("workspace"), time: "1d" },
                            { title: qsTr("Saved a decision: verifier before merge"), source: qsTr("session"), time: "2d" },
                            { title: qsTr("Read the ledger test suite"), source: qsTr("git"), time: "3d" }
                        ]

                        Rectangle {
                            required property var modelData
                            width: parent.width
                            height: 54
                            radius: 12
                            color: page.colors.surface
                            border.width: 1
                            border.color: page.colors.border

                            Text {
                                x: 14
                                y: 12
                                width: parent.width - 120
                                text: modelData.title
                                color: page.colors.text
                                font.pixelSize: Math.round(12 * appSettings.fontScale)
                                elide: Text.ElideRight
                            }
                            Text {
                                x: 14
                                y: 30
                                text: modelData.source + " · " + modelData.time
                                color: page.colors.muted
                                font.pixelSize: Math.round(10 * appSettings.fontScale)
                            }
                        }
                    }
                }
            }
        }
    }

    Toast {
        id: toast
        colors: page.colors
    }
}
