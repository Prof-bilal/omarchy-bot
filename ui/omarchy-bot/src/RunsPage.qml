import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "components"

// Runs: every bounded attempt, with the verifier result that decided it.
// Mock data — one row per run, detail on the right.
Item {
    id: page

    property var colors
    property string filter: "All"
    property int selected: -1
    property string detailTab: "checks"
    property bool newOpen: false
    property string newTask: ""

    // The detail rail only has room for the summary, so a run also opens as a
    // full page with the whole log and diff.
    signal openRun(int index, var run)

    readonly property var filters: ["All", "Running", "Verified", "Failed", "Aborted"]

    property var runs: [
        { bot: "Mechanic", kind: "mechanic", tone: "orange", task: "Fix test_order_total in web-app",
          state: "running", iter: 3, maxIter: 5, passed: 3, total: 4, duration: "4m 12s",
          worktree: "exp-42", tier: "codex · tier 2", checks: ["tests/test_orders.py · passed", "tests/test_cart.py · passed", "verifier exit 0 · passed", "no new warnings · failed"],
          log: "iter 3/5 · worktree exp-42\nverifier: 3 passed, 1 failed\nescalated to codex (tier 2)",
          diff: ["--- a/web-app/tests/conftest.py", "+++ b/web-app/tests/conftest.py", "@@ -18,7 +18,7 @@", " @pytest.fixture", "-def app(db):", "+def app(db_session):", "     return create_app(db_session)", " ", "@@ -41,3 +41,4 @@", " def total():", "-    return sum(items)", "+    return sum(items, Decimal(0))", "+    # keep the ledger total exact"],
          iters: [{ n: 1, checks: "1/4", state: "failed", note: "guessed a race in the fixture" }, { n: 2, checks: "2/4", state: "failed", note: "reordered fixtures, cart still failed" }, { n: 3, checks: "3/4", state: "running", note: "escalated to tier 2" }] },
        { bot: "Auditor", kind: "auditor", tone: "orange", task: "Scan payments/ for unsafe shell calls",
          state: "running", iter: 1, maxIter: 3, passed: 2, total: 2, duration: "1m 40s",
          worktree: "ro · payments", tier: "claude · tier 1", checks: ["grep rule shell-exec · passed", "secret scan · passed"],
          log: "read-only sweep\n2 findings queued\nredacted 1 secret-looking string" },
        { bot: "Designer", kind: "designer", tone: "magenta", task: "3 variants for the onboarding step",
          state: "running", iter: 2, maxIter: 3, passed: 1, total: 3, duration: "8m 02s",
          worktree: "exp-44", tier: "claude · tier 2", checks: ["exports 3 frames at 2x · passed", "contrast AA · failed", "token drift · failed"],
          log: "exported 3 frames at 2x\ncontrast check: 2 of 14 tokens below AA\nwaiting on a wider palette" },
        { bot: "Archivist", kind: "archivist", tone: "cyan", task: "Write today's theme card",
          state: "verified", iter: 1, maxIter: 1, passed: 4, total: 4, duration: "22s",
          worktree: "ro · notes", tier: "claude · tier 1", checks: ["3 sources cited · passed", "no duplicate themes · passed", "card stored · passed", "index updated · passed"],
          log: "indexed 41 notes\n2 themes merged\ncard written to memory" },
        { bot: "Mechanic", kind: "mechanic", tone: "orange", task: "Add retry to the ledger writer",
          state: "verified", iter: 2, maxIter: 5, passed: 6, total: 6, duration: "6m 51s",
          worktree: "exp-41", tier: "codex · tier 2", checks: ["tests/test_ledger.py · passed", "tests/test_replay.py · passed", "verifier exit 0 · passed"],
          log: "iter 2/5 · worktree exp-41\nwrote 14 lines, 1 test\nverifier exit 0",
          diff: ["--- a/api-neo/ledger/writer.py", "+++ b/api-neo/ledger/writer.py", "@@ -22,6 +22,12 @@", " def write(entry):", "+    for attempt in range(3):", "+        try:", "+            return _write(entry)", "+        except RateLimited:", "+            sleep(2 ** attempt)", "-    return _write(entry)"],
          iters: [{ n: 1, checks: "2/6", state: "failed", note: "retried without backoff" }, { n: 2, checks: "6/6", state: "verified", note: "backoff + a replay test" }] },
        { bot: "Researcher", kind: "researcher", tone: "blue", task: "Prior art for the diff-reviewer idea",
          state: "verified", iter: 3, maxIter: 4, passed: 3, total: 3, duration: "12m 18s",
          worktree: "ro · web", tier: "claude · tier 1", checks: ["7 sources with URLs · passed", "2 projects archived · passed", "claims quoted · passed"],
          log: "7 sources found\n2 projects archived\n1 paper to read" },
        { bot: "PM", kind: "pm", tone: "cyan", task: "Split Q1 scope into stories",
          state: "verified", iter: 2, maxIter: 3, passed: 3, total: 3, duration: "5m 09s",
          worktree: "ro · roadmap", tier: "claude · tier 1", checks: ["9 stories with criteria · passed", "no duplicates · passed", "links to epics · passed"],
          log: "9 stories drafted\n3 need acceptance criteria\n2 moved to backlog" },
        { bot: "Mechanic", kind: "mechanic", tone: "orange", task: "Fix the flaky upload test",
          state: "failed", iter: 5, maxIter: 5, passed: 2, total: 4, duration: "18m 40s",
          worktree: "exp-39", tier: "codex · tier 2", checks: ["tests/test_upload.py · failed", "tests/test_retry.py · passed", "verifier exit 1 · failed", "no new warnings · passed"],
          log: "iter 5/5 · budget exhausted\nverifier exit 1\nhypothesis: race in the fixture\nnothing merged" },
        { bot: "Curator", kind: "curator", tone: "orange", task: "Prune stale branches in api-neo",
          state: "verified", iter: 1, maxIter: 2, passed: 2, total: 2, duration: "1m 04s",
          worktree: "ro · api-neo", tier: "claude · tier 1", checks: ["6 branches older than 90d · passed", "no unmerged commits · passed"],
          log: "6 stale branches listed\n0 with unmerged work\nproposal queued for approval" },
        { bot: "Video Editor", kind: "video", tone: "red", task: "Render the demo at 1080p",
          state: "aborted", iter: 1, maxIter: 2, passed: 0, total: 2, duration: "2m 30s",
          worktree: "exp-45", tier: "local · gpu", checks: ["render 71% · aborted", "captions aligned · passed"],
          log: "render 71% (gpu)\nuser aborted\npartial file kept in worktree" },
        { bot: "Sales", kind: "sales", tone: "green", task: "Draft outreach for 4 qualified leads",
          state: "verified", iter: 1, maxIter: 2, passed: 3, total: 3, duration: "3m 12s",
          worktree: "ro · crm", tier: "claude · tier 1", checks: ["4 drafts written · passed", "no sends · passed", "personalisation cited · passed"],
          log: "12 leads qualified\n4 drafts ready\nnothing sent" },
        { bot: "Support", kind: "support", tone: "green", task: "Triage yesterday's mail",
          state: "failed", iter: 2, maxIter: 2, passed: 1, total: 3, duration: "4m 44s",
          worktree: "ro · mail", tier: "claude · tier 1", checks: ["6 threads triaged · passed", "connector reachable · failed", "replies drafted · failed"],
          log: "mail connector rate limited\n6 threads triaged\nretry scheduled in 18m" }
    ]

    function stateColor(state) {
        if (state === "running")
            return colors.blue
        if (state === "verified")
            return colors.green
        if (state === "failed")
            return colors.red
        return colors.muted
    }

    function visibleRuns() {
        var out = []
        for (var i = 0; i < runs.length; i++) {
            var r = runs[i]
            if (filter === "All" || r.state === filter.toLowerCase())
                out.push({ run: r, index: i })
        }
        return out
    }

    // The run does not exist until the core does; starting one here opens the
    // same shape the loop will report: a bounded attempt with a queued verifier.
    function startRun() {
        var task = newTask.trim()
        if (task.length === 0)
            return

        var run = {
            bot: "Mechanic", kind: "mechanic", tone: "orange", task: task,
            state: "running", iter: 1, maxIter: 5, passed: 0, total: 0, duration: "0s",
            worktree: "exp-46", tier: qsTr("claude · tier 1"),
            checks: [qsTr("verifier queued")],
            log: qsTr("iter 1/5 · worktree exp-46\nverifier queued\nnothing merged")
        }

        runs = [run].concat(runs)
        filter = "All"
        selected = 0
        newTask = ""
        newOpen = false
        toast.show(qsTr("Run started · 5 iterations at most, the verifier decides"))
    }

    function abortAt(index) {
        if (index < 0 || index >= runs.length)
            return

        var copy = runs.slice()
        var next = {}
        for (var key in copy[index])
            next[key] = copy[index][key]
        next.state = "aborted"
        next.log = next.log + qsTr("\nuser aborted\nworktree kept")
        copy[index] = next
        runs = copy
        toast.show(qsTr("Run aborted · worktree kept, nothing merged"))
    }

    function abortSelected() {
        page.abortAt(selected)
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // header
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 56

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 28
                anchors.rightMargin: 22

                Column {
                    Layout.fillWidth: true
                    spacing: 2
                    Text {
                        text: qsTr("3 running · 6 verified today · every result has a verifier")
                        color: page.colors.muted
                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                        textFormat: Text.PlainText
                    }
                }

                Rectangle {
                    width: newRunRow.implicitWidth + 22
                    height: 30
                    radius: 15
                    color: newRunArea.containsMouse ? page.colors.raised : "transparent"
                    border.width: 1
                    border.color: page.colors.border

                    Row {
                        id: newRunRow
                        anchors.centerIn: parent
                        spacing: 6
                        Text {
                            text: "＋"
                            color: page.colors.muted
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                        }
                        Text {
                            text: qsTr("New run")
                            color: page.colors.text
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                        }
                    }
                    MouseArea {
                        id: newRunArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: page.newOpen = true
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
                model: page.filters

                Chip {
                    required property string modelData
                    colors: page.colors
                    label: modelData
                    current: page.filter === modelData
                    onTapped: page.filter = modelData
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.topMargin: 14
            Layout.leftMargin: 28
            Layout.rightMargin: 22
            Layout.bottomMargin: 22
            spacing: 14

            ScrollView {
                contentWidth: availableWidth
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

                Column {
                    width: parent.width
                    spacing: 6

                    Repeater {
                        model: page.visibleRuns()

                        Rectangle {
                            id: runRow
                            required property var modelData

                            width: parent.width
                            height: 72
                            radius: 12
                            color: page.selected === modelData.index ? page.colors.raised : page.colors.surface
                            border.width: 1
                            border.color: page.selected === modelData.index ? page.colors.accent : page.colors.border

                            BotAvatar {
                                x: 14
                                y: 14
                                size: 28
                                kind: modelData.run.kind
                                tone: page.colors[modelData.run.tone]
                                colors: page.colors
                            }

                            Text {
                                x: 54
                                y: 13
                                width: parent.width - 190
                                text: modelData.run.task
                                color: page.colors.text
                                font.pixelSize: Math.round(13 * appSettings.fontScale)
                                elide: Text.ElideRight
                                textFormat: Text.PlainText
                            }
                            Row {
                                x: 54
                                y: 32
                                spacing: 6

                                Text {
                                    text: modelData.run.bot
                                    color: page.colors.muted
                                    font.pixelSize: Math.round(10 * appSettings.fontScale)
                                }
                                Text {
                                    text: "·"
                                    color: page.colors.muted
                                    font.pixelSize: Math.round(10 * appSettings.fontScale)
                                }
                                Text {
                                    text: modelData.run.worktree
                                    color: page.colors.muted
                                    font.pixelSize: Math.round(10 * appSettings.fontScale)
                                }
                                Text {
                                    text: "·"
                                    color: page.colors.muted
                                    font.pixelSize: Math.round(10 * appSettings.fontScale)
                                }
                                Text {
                                    text: "iter " + modelData.run.iter + "/" + modelData.run.maxIter
                                    color: page.colors.muted
                                    font.pixelSize: Math.round(10 * appSettings.fontScale)
                                }
                            }

                            Rectangle {
                                visible: modelData.run.state === "running"
                                x: 54
                                y: 54
                                width: parent.width - 190
                                height: 3
                                radius: 1.5
                                color: page.colors.raised

                                Rectangle {
                                    width: parent.width * Math.max(0.06, modelData.run.iter / modelData.run.maxIter)
                                    height: parent.height
                                    radius: 1.5
                                    color: page.colors.blue
                                }
                            }

                            Row {
                                anchors.right: parent.right
                                anchors.rightMargin: 14
                                anchors.top: parent.top
                                anchors.topMargin: 14
                                spacing: 8

                                Rectangle {
                                    width: 6
                                    height: 6
                                    radius: 3
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: page.stateColor(modelData.run.state)
                                }
                                Text {
                                    text: modelData.run.state
                                    color: page.stateColor(modelData.run.state)
                                    font.pixelSize: Math.round(11 * appSettings.fontScale)
                                    textFormat: Text.PlainText
                                }
                            }

                            Text {
                                anchors.right: parent.right
                                anchors.rightMargin: 14
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 14
                                text: modelData.run.passed + "/" + modelData.run.total
                                      + qsTr(" checks · ") + modelData.run.duration
                                color: page.colors.muted
                                font.pixelSize: Math.round(10 * appSettings.fontScale)
                                textFormat: Text.PlainText
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: page.selected = modelData.index
                            }
                        }
                    }
                }
            }

            // detail
            Rectangle {
                visible: page.selected >= 0
                Layout.preferredWidth: 320
                Layout.fillHeight: true
                radius: 16
                color: page.colors.surface
                border.width: 1
                border.color: page.colors.border

                Rectangle {
                    width: 24
                    height: 24
                    radius: 12
                    anchors.top: parent.top
                    anchors.right: parent.right
                    anchors.topMargin: 10
                    anchors.rightMargin: 10
                    color: runCloseArea.containsMouse ? page.colors.raised : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "✕"
                        color: page.colors.muted
                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                    }
                    MouseArea {
                        id: runCloseArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: page.selected = -1
                    }
                }

                Column {
                    visible: page.selected >= 0
                    anchors.fill: parent
                    anchors.margins: 18
                    spacing: 12

                    Text {
                        text: page.selected >= 0 ? page.runs[page.selected].bot : ""
                        color: page.colors.text
                        font.pixelSize: Math.round(15 * appSettings.fontScale)
                        font.weight: Font.DemiBold
                        textFormat: Text.PlainText
                    }
                    Text {
                        width: parent.width
                        text: page.selected >= 0 ? page.runs[page.selected].task : ""
                        color: page.colors.text
                        opacity: 0.85
                        font.pixelSize: Math.round(12 * appSettings.fontScale)
                        wrapMode: Text.WordWrap
                        textFormat: Text.PlainText
                    }

                    Row {
                        spacing: 6
                        Rectangle {
                            width: 6
                            height: 6
                            radius: 3
                            anchors.verticalCenter: parent.verticalCenter
                            color: page.selected >= 0 ? page.stateColor(page.runs[page.selected].state) : page.colors.muted
                        }
                        Text {
                            text: page.selected >= 0 ? page.runs[page.selected].state : ""
                            color: page.selected >= 0 ? page.stateColor(page.runs[page.selected].state) : page.colors.muted
                            font.pixelSize: Math.round(11 * appSettings.fontScale)
                            textFormat: Text.PlainText
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: 1
                        color: page.colors.border
                    }

                    SectionLabel {
                        colors: page.colors
                        title: qsTr("RUN")
                    }
                    Grid {
                        width: parent.width
                        columns: 2
                        rowSpacing: 6
                        columnSpacing: 18

                        Repeater {
                            model: page.selected >= 0 ? [
                                { k: qsTr("iterations"), v: page.runs[page.selected].iter + "/" + page.runs[page.selected].maxIter },
                                { k: qsTr("duration"), v: page.runs[page.selected].duration },
                                { k: qsTr("worktree"), v: page.runs[page.selected].worktree },
                                { k: qsTr("model"), v: page.runs[page.selected].tier }
                            ] : []

                            Row {
                                required property var modelData
                                spacing: 6
                                Text {
                                    text: modelData.k
                                    color: page.colors.muted
                                    font.pixelSize: Math.round(10 * appSettings.fontScale)
                                    width: 60
                                }
                                Text {
                                    text: modelData.v
                                    color: page.colors.text
                                    font.pixelSize: Math.round(11 * appSettings.fontScale)
                                    textFormat: Text.PlainText
                                }
                            }
                        }
                    }

                    Row {
                        spacing: 14

                        Repeater {
                            model: [
                                { key: "checks", label: qsTr("Checks") },
                                { key: "diff", label: qsTr("Diff") },
                                { key: "iters", label: qsTr("Iterations") }
                            ]

                            Item {
                                required property var modelData
                                width: tabLabel.implicitWidth
                                height: 24

                                Text {
                                    id: tabLabel
                                    text: modelData.label
                                    color: page.detailTab === modelData.key ? page.colors.text : page.colors.muted
                                    font.pixelSize: Math.round(11 * appSettings.fontScale)
                                }
                                Rectangle {
                                    anchors.bottom: parent.bottom
                                    width: parent.width
                                    height: 1
                                    color: page.detailTab === modelData.key ? page.colors.accent : "transparent"
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: page.detailTab = modelData.key
                                }
                            }
                        }
                    }

                    Item {
                        width: parent.width
                        height: 160
                        clip: true

                        // verifier checks
                        Column {
                            visible: page.detailTab === "checks"
                            width: parent.width
                            spacing: 5

                            Repeater {
                                model: page.selected >= 0 ? page.runs[page.selected].checks : []

                                Row {
                                    required property string modelData
                                    width: parent.width
                                    spacing: 6

                                    Text {
                                        text: modelData.indexOf("failed") >= 0 ? "✕" : "✓"
                                        color: modelData.indexOf("failed") >= 0 ? page.colors.red : page.colors.green
                                        font.pixelSize: Math.round(10 * appSettings.fontScale)
                                        width: 12
                                    }
                                    Text {
                                        width: parent.width - 20
                                        text: modelData.replace(" · passed", "").replace(" · failed", "")
                                        color: page.colors.text
                                        opacity: 0.8
                                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                                        wrapMode: Text.WordWrap
                                        textFormat: Text.PlainText
                                    }
                                }
                            }
                        }

                        // diff
                        Flickable {
                            visible: page.detailTab === "diff"
                            width: parent.width
                            height: parent.height
                            contentHeight: diffColumn.height
                            clip: true

                            Column {
                                id: diffColumn
                                width: parent.width
                                spacing: 1

                                Repeater {
                                    model: page.selected >= 0 && page.runs[page.selected].diff ? page.runs[page.selected].diff : []

                                    Text {
                                        required property string modelData
                                        width: diffColumn.width
                                        text: modelData
                                        color: modelData.indexOf("+") === 0 && modelData.indexOf("+++") !== 0 ? page.colors.green
                                             : modelData.indexOf("-") === 0 && modelData.indexOf("---") !== 0 ? page.colors.red
                                             : modelData.indexOf("@@") === 0 ? page.colors.accent
                                             : page.colors.muted
                                        font.family: "monospace"
                                        font.pixelSize: Math.round(9 * appSettings.fontScale)
                                        wrapMode: Text.WrapAnywhere
                                        textFormat: Text.PlainText
                                    }
                                }

                                Text {
                                    visible: !(page.selected >= 0 && page.runs[page.selected].diff)
                                    width: parent.width
                                    text: qsTr("This run was read-only — it never touched a file.")
                                    color: page.colors.muted
                                    font.pixelSize: Math.round(10 * appSettings.fontScale)
                                    wrapMode: Text.WordWrap
                                }
                            }
                        }

                        // iterations
                        Flickable {
                            visible: page.detailTab === "iters"
                            width: parent.width
                            height: parent.height
                            contentHeight: iterColumn.height
                            clip: true

                            Column {
                                id: iterColumn
                                width: parent.width
                                spacing: 5

                                Repeater {
                                    model: page.selected >= 0 && page.runs[page.selected].iters ? page.runs[page.selected].iters : []

                                    Item {
                                        required property var modelData
                                        width: parent.width
                                        height: 40

                                        Rectangle {
                                            x: 0
                                            y: 4
                                            width: 44
                                            height: 18
                                            radius: 9
                                            color: page.colors.raised

                                            Text {
                                                anchors.centerIn: parent
                                                text: qsTr("iter ") + modelData.n
                                                color: page.colors.muted
                                                font.pixelSize: Math.round(9 * appSettings.fontScale)
                                            }
                                        }
                                        Text {
                                            x: 52
                                            y: 2
                                            width: parent.width - 100
                                            text: modelData.note
                                            color: page.colors.text
                                            opacity: 0.85
                                            font.pixelSize: Math.round(10 * appSettings.fontScale)
                                            elide: Text.ElideRight
                                            textFormat: Text.PlainText
                                        }
                                        Text {
                                            x: 52
                                            y: 18
                                            text: modelData.checks + qsTr(" checks")
                                            color: page.colors.muted
                                            font.pixelSize: Math.round(9 * appSettings.fontScale)
                                        }
                                        Text {
                                            anchors.right: parent.right
                                            anchors.rightMargin: 2
                                            y: 10
                                            text: modelData.state
                                            color: modelData.state === "verified" ? page.colors.green
                                                 : modelData.state === "running" ? page.colors.blue : page.colors.red
                                            font.pixelSize: Math.round(9 * appSettings.fontScale)
                                        }
                                    }
                                }

                                Text {
                                    visible: !(page.selected >= 0 && page.runs[page.selected].iters)
                                    width: parent.width
                                    text: qsTr("No iteration history for this run.")
                                    color: page.colors.muted
                                    font.pixelSize: Math.round(10 * appSettings.fontScale)
                                }
                            }
                        }
                    }

                    SectionLabel {
                        colors: page.colors
                        title: qsTr("LOG")
                    }
                    Rectangle {
                        width: parent.width
                        height: 64
                        radius: 8
                        color: page.colors.raised

                        Text {
                            anchors.fill: parent
                            anchors.margins: 10
                            text: page.selected >= 0 ? page.runs[page.selected].log : ""
                            color: page.colors.muted
                            font.family: "monospace"
                            font.pixelSize: Math.round(10 * appSettings.fontScale)
                            wrapMode: Text.WordWrap
                            textFormat: Text.PlainText
                        }
                    }

                    // The rail is a summary; the full page is where the log
                    // and diff get room. Abort stays here because it applies
                    // to the run that is already in view.
                    Row {
                        visible: page.selected >= 0
                        spacing: 8

                        Rectangle {
                            width: 116
                            height: 30
                            radius: 15
                            color: fullRunArea.containsMouse ? page.colors.raised : "transparent"
                            border.width: 1
                            border.color: page.colors.border

                            Text {
                                anchors.centerIn: parent
                                text: qsTr("Open full run")
                                color: page.colors.text
                                font.pixelSize: Math.round(11 * appSettings.fontScale)
                            }
                            MouseArea {
                                id: fullRunArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: page.openRun(page.selected, page.runs[page.selected])
                            }
                        }
                    }

                    Row {
                        visible: page.selected >= 0 && page.runs[page.selected].state === "running"
                        spacing: 8

                        Rectangle {
                            width: 90
                            height: 30
                            radius: 15
                            color: abortArea.containsMouse ? Qt.rgba(page.colors.red.r, page.colors.red.g, page.colors.red.b, 0.12) : "transparent"
                            border.width: 1
                            border.color: page.colors.red

                            Text {
                                anchors.centerIn: parent
                                text: qsTr("Abort")
                                color: page.colors.red
                                font.pixelSize: Math.round(12 * appSettings.fontScale)
                            }
                            MouseArea {
                                id: abortArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: page.abortSelected()
                            }
                        }
                    }
                }
            }
        }
    }

    // --------------------------------------------------------------- new run
    Rectangle {
        anchors.fill: parent
        z: 50
        visible: page.newOpen
        color: Qt.rgba(0, 0, 0, 0.55)

        MouseArea {
            anchors.fill: parent
            onClicked: page.newOpen = false
        }

        Rectangle {
            width: 440
            height: body.implicitHeight + 44
            anchors.centerIn: parent
            radius: 18
            color: page.colors.background
            border.width: 1
            border.color: page.colors.border

            MouseArea { anchors.fill: parent }

            Column {
                id: body
                anchors.fill: parent
                anchors.margins: 22
                spacing: 12

                Text {
                    text: qsTr("New run")
                    color: page.colors.text
                    font.pixelSize: Math.round(16 * appSettings.fontScale)
                    font.weight: Font.DemiBold
                    textFormat: Text.PlainText
                }
                Text {
                    width: parent.width
                    text: qsTr("Bounded: 5 iterations at most, its own worktree, and the verifier decides whether it counts.")
                    color: page.colors.muted
                    font.pixelSize: Math.round(11 * appSettings.fontScale)
                    wrapMode: Text.WordWrap
                    textFormat: Text.PlainText
                }

                Rectangle {
                    width: parent.width
                    height: 38
                    radius: 10
                    color: page.colors.raised
                    border.width: 1
                    border.color: runTaskInput.activeFocus ? page.colors.accent : page.colors.border

                    TextInput {
                        id: runTaskInput
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        verticalAlignment: TextInput.AlignVCenter
                        color: page.colors.text
                        selectionColor: page.colors.accent
                        selectedTextColor: page.colors.accentText
                        font.pixelSize: Math.round(12 * appSettings.fontScale)
                        clip: true
                        selectByMouse: true
                        focus: page.newOpen
                        text: page.newTask
                        onTextChanged: page.newTask = text
                        onAccepted: page.startRun()
                    }
                    Text {
                        x: 12
                        anchors.verticalCenter: parent.verticalCenter
                        visible: runTaskInput.text.length === 0
                        text: qsTr("What should the crew do?")
                        color: page.colors.muted
                        font.pixelSize: Math.round(12 * appSettings.fontScale)
                        textFormat: Text.PlainText
                    }
                }

                Item {
                    width: parent.width
                    height: 30

                    Row {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 8

                        Rectangle {
                            width: 76
                            height: 30
                            radius: 15
                            color: "transparent"
                            border.width: 1
                            border.color: page.colors.border

                            Text {
                                anchors.centerIn: parent
                                text: qsTr("Cancel")
                                color: page.colors.text
                                font.pixelSize: Math.round(12 * appSettings.fontScale)
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: page.newOpen = false
                            }
                        }

                        Rectangle {
                            width: 92
                            height: 30
                            radius: 15
                            color: page.newTask.trim().length > 0 ? page.colors.accent : page.colors.raised

                            Text {
                                anchors.centerIn: parent
                                text: qsTr("Start run")
                                color: page.newTask.trim().length > 0 ? page.colors.accentText : page.colors.muted
                                font.pixelSize: Math.round(12 * appSettings.fontScale)
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: page.startRun()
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
