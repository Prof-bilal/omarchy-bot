import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "components"

// Weekly Brief: the crew's research, judged. Each item carries evidence and a
// verdict, and only the ones you adopt turn into work.
Item {
    id: page

    property var colors
    property string filter: "All"
    property var decided: ({})
    property int week: 49
    property bool weekOpen: false
    property bool rerunning: false

    signal askAbout(string title)

    function rerunBrief() {
        if (rerunning)
            return
        rerunning = true
        rerunTimer.restart()
    }

    readonly property var filters: ["All", "Verified", "Partial", "Killed", "New"]

    property var weekData: ({
        49: [
        { id: "b1", verdict: "verified", tone: "green",
          title: "A diff reviewer that reads the last three commits",
          evidence: "7 projects do this and 2 are dead. The gap is isolation: none of them run in a worktree, so reviewers fight the working tree.",
          effort: "M", sources: ["7 repos", "2 papers", "your git log"],
          proposal: "Hire an Auditor variant that reviews only after a verifier passes, and attaches the diff to the run card." },
        { id: "b2", verdict: "partial", tone: "yellow",
          title: "Retry policy for the ledger writer",
          evidence: "The failure is reproducible in 4 of 9 runs, but only under the replayer. A naive backoff hides the race instead of fixing it.",
          effort: "S", sources: ["runs", "test_replay.py"],
          proposal: "Ship the backoff, but add a verifier that runs the replayer 20 times before merging." },
        { id: "b3", verdict: "killed", tone: "red",
          title: "A Chrome extension for one-click captures",
          evidence: "Research killed this: the clipboard path already drops into memory, and a browser extension triples the install surface for no new signal.",
          effort: "L", sources: ["issues", "competitors"],
          proposal: "Revisit only if browser history becomes an allowed source." },
        { id: "b4", verdict: "new", tone: "blue",
          title: "Market the angle: verified work, not vibes",
          evidence: "Every competitor markets speed. Your runs all carry a verifier result, and nobody in this space shows one.",
          effort: "S", sources: ["3 posts", "launch thread"],
          proposal: "Storyteller drafts a launch post around verifier screenshots; publish waits for your approval." }
        ],
        48: [
        { id: "c1", verdict: "verified", tone: "green",
          title: "Verifier output as the run's receipt",
          evidence: "Three runs this week were trusted only because the verifier line was visible on the card. Nobody opened the log.",
          effort: "S", sources: ["runs", "sessions"],
          proposal: "Put the verifier result on every surface that mentions a run, not just the detail panel." },
        { id: "c2", verdict: "killed", tone: "red",
          title: "Voice capture for the composer",
          evidence: "Killed: the transcript path needs a model call, and the keyboard is faster for short thoughts anyway.",
          effort: "M", sources: ["notes"],
          proposal: "Revisit when there is a local whisper daemon." }
        ],
        47: [
        { id: "d1", verdict: "partial", tone: "yellow",
          title: "Automatic brief summarisation",
          evidence: "Summaries were good but lost the evidence links, which is the only part that makes a claim checkable.",
          effort: "M", sources: ["briefs"],
          proposal: "Keep the links inline; a summary without them is just an opinion." },
        { id: "d2", verdict: "new", tone: "blue",
          title: "Quarterly review of what the crew got wrong",
          evidence: "Nine kills and two reverts this quarter, none reviewed. The pattern is worth one page.",
          effort: "S", sources: ["ledger"],
          proposal: "Analyst drafts it after the next brief." }
        ]
    })

    readonly property var items: weekData[week] || []

    function verdictColor(v) {
        if (v === "verified")
            return colors.green
        if (v === "partial")
            return colors.yellow
        if (v === "killed")
            return colors.red
        return colors.blue
    }

    function visibleItems() {
        var out = []
        for (var i = 0; i < items.length; i++) {
            if (filter === "All" || items[i].verdict === filter.toLowerCase())
                out.push(items[i])
        }
        return out
    }

    function adopt(id) {
        var list = items.slice()
        for (var i = 0; i < list.length; i++) {
            if (list[i].id === id) {
                var copy = {}
                for (var k in list[i])
                    copy[k] = list[i][k]
                copy.adopted = true
                list[i] = copy
            }
        }
        var next = {}
        for (var w in weekData)
            next[w] = weekData[w]
        next[week] = list
        weekData = next
    }

    function countFor(verdict) {
        var n = 0
        for (var i = 0; i < items.length; i++)
            if (items[i].verdict === verdict)
                n++
        return n
    }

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

                Column {
                    Layout.fillWidth: true
                    spacing: 2
                    Text {
                        text: page.week === 49
                              ? page.items.length + qsTr(" ideas · ") + page.countFor("verified") + qsTr(" verified · ")
                                + page.countFor("partial") + qsTr(" partial · ") + page.countFor("killed") + qsTr(" killed · ran Sunday 06:00")
                              : page.items.length + qsTr(" ideas · ") + page.countFor("verified") + qsTr(" verified · archived")
                        color: page.colors.muted
                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                        elide: Text.ElideRight
                        width: parent.width
                        textFormat: Text.PlainText
                    }
                }

                // Week picker: the archive of past briefs.
                Rectangle {
                    width: weekRow.implicitWidth + 22
                    height: 30
                    radius: 15
                    color: weekArea.containsMouse || page.weekOpen ? page.colors.raised : "transparent"
                    border.width: 1
                    border.color: page.weekOpen ? page.colors.accent : page.colors.border

                    Row {
                        id: weekRow
                        anchors.centerIn: parent
                        spacing: 6
                        Text {
                            text: qsTr("Week ") + page.week
                            color: page.colors.text
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                        }
                        Text {
                            text: "⌄"
                            color: page.colors.muted
                            font.pixelSize: Math.round(9 * appSettings.fontScale)
                        }
                    }
                    MouseArea {
                        id: weekArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: page.weekOpen = !page.weekOpen
                    }
                }

                Item { width: 8; height: 1 }

                Rectangle {
                    width: rerunRow.implicitWidth + 22
                    height: 30
                    radius: 15
                    color: rerunArea.containsMouse ? page.colors.raised : "transparent"
                    border.width: 1
                    border.color: page.colors.border

                    Row {
                        id: rerunRow
                        anchors.centerIn: parent
                        spacing: 6
                        Text {
                            text: "↻"
                            color: page.colors.muted
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                        }
                        Text {
                            text: page.rerunning ? qsTr("Running…") : qsTr("Run brief now")
                            color: page.rerunning ? page.colors.muted : page.colors.text
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                        }
                    }
                    MouseArea {
                        id: rerunArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: page.rerunBrief()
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
            Layout.leftMargin: 28
            Layout.rightMargin: 22
            Layout.topMargin: 14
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
                    spacing: 10

                    Repeater {
                        model: page.visibleItems()

                        Rectangle {
                            required property var modelData
                            width: parent.width
                            height: 240
                            radius: 14
                            color: page.colors.surface
                            border.width: 1
                            border.color: page.colors.border

                            Rectangle {
                                x: 14
                                y: 14
                                width: verdictText.implicitWidth + 16
                                height: 20
                                radius: 10
                                color: Qt.rgba(page.verdictColor(modelData.verdict).r,
                                               page.verdictColor(modelData.verdict).g,
                                               page.verdictColor(modelData.verdict).b, 0.16)
                                border.width: 1
                                border.color: Qt.rgba(page.verdictColor(modelData.verdict).r,
                                                      page.verdictColor(modelData.verdict).g,
                                                      page.verdictColor(modelData.verdict).b, 0.5)

                                Text {
                                    id: verdictText
                                    anchors.centerIn: parent
                                    text: modelData.verdict.toUpperCase()
                                    color: page.verdictColor(modelData.verdict)
                                    font.pixelSize: Math.round(9 * appSettings.fontScale)
                                    font.letterSpacing: 0.8
                                }
                            }

                            Text {
                                x: 14
                                y: 42
                                width: parent.width - 28
                                text: modelData.title
                                color: page.colors.text
                                font.pixelSize: Math.round(14 * appSettings.fontScale)
                                font.weight: Font.DemiBold
                                elide: Text.ElideRight
                                textFormat: Text.PlainText
                            }

                            Text {
                                x: 14
                                y: 66
                                width: parent.width - 28
                                height: 42
                                text: modelData.evidence
                                color: page.colors.text
                                opacity: 0.78
                                font.pixelSize: Math.round(11 * appSettings.fontScale)
                                wrapMode: Text.WordWrap
                                elide: Text.ElideRight
                                textFormat: Text.PlainText
                            }

                            Text {
                                x: 14
                                y: 112
                                width: parent.width - 28
                                text: qsTr("PROPOSAL")
                                color: page.colors.muted
                                font.pixelSize: Math.round(9 * appSettings.fontScale)
                                font.letterSpacing: 1
                            }
                            Text {
                                x: 14
                                y: 126
                                width: parent.width - 28
                                height: 32
                                text: modelData.proposal
                                color: page.colors.text
                                opacity: 0.85
                                font.pixelSize: Math.round(11 * appSettings.fontScale)
                                wrapMode: Text.WordWrap
                                elide: Text.ElideRight
                                textFormat: Text.PlainText
                            }

                            Row {
                                x: 14
                                y: 168
                                spacing: 6

                                Repeater {
                                    model: modelData.sources

                                    Rectangle {
                                        required property string modelData
                                        width: briefSource.implicitWidth + 14
                                        height: 18
                                        radius: 9
                                        color: "transparent"
                                        border.width: 1
                                        border.color: page.colors.border

                                        Text {
                                            id: briefSource
                                            anchors.centerIn: parent
                                            text: modelData
                                            color: page.colors.muted
                                            font.pixelSize: Math.round(9 * appSettings.fontScale)
                                        }
                                    }
                                }
                                Text {
                                    text: qsTr("effort ") + modelData.effort
                                    color: page.colors.muted
                                    font.pixelSize: Math.round(9 * appSettings.fontScale)
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }

                            Row {
                                x: 14
                                y: 200
                                spacing: 8

                                Rectangle {
                                    visible: !modelData.adopted
                                    width: adoptText.implicitWidth + 28
                                    height: 28
                                    radius: 14
                                    color: modelData.verdict === "killed" ? "transparent" : page.colors.accent
                                    border.width: 1
                                    border.color: modelData.verdict === "killed" ? page.colors.border : page.colors.accent

                                    Text {
                                        id: adoptText
                                        anchors.centerIn: parent
                                        text: qsTr("Adopt idea")
                                        color: modelData.verdict === "killed" ? page.colors.muted : page.colors.accentText
                                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                                    }
                                    MouseArea {
                                        anchors.fill: parent
                                        enabled: modelData.verdict !== "killed"
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: page.adopt(modelData.id)
                                    }
                                }

                                Rectangle {
                                    visible: modelData.adopted === true
                                    width: adoptedText.implicitWidth + 24
                                    height: 28
                                    radius: 14
                                    color: "transparent"
                                    border.width: 1
                                    border.color: page.colors.green

                                    Text {
                                        id: adoptedText
                                        anchors.centerIn: parent
                                        text: "✓ " + qsTr("Adopted · queued for the crew")
                                        color: page.colors.green
                                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                                    }
                                }

                                Item {
                                    width: askWhyText.implicitWidth
                                    height: askWhyText.implicitHeight
                                    anchors.verticalCenter: parent.verticalCenter

                                    Text {
                                        id: askWhyText
                                        anchors.fill: parent
                                        text: qsTr("Ask why")
                                        color: askWhyArea.containsMouse ? page.colors.text : page.colors.muted
                                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                                    }
                                    MouseArea {
                                        id: askWhyArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: page.askAbout(modelData.title)
                                    }
                                }
                            }
                        }
                    }
                }
            }

            Column {
                width: 250
                spacing: 10

                SectionLabel {
                    colors: page.colors
                    title: qsTr("SCORECARD")
                }

                Rectangle {
                    width: parent.width
                    height: 156
                    radius: 14
                    color: page.colors.surface
                    border.width: 1
                    border.color: page.colors.border

                    Column {
                        x: 16
                        y: 14
                        width: parent.width - 32
                        spacing: 10

                        Repeater {
                            model: [
                                { k: qsTr("verified"), n: 1, tone: "green" },
                                { k: qsTr("partial"), n: 1, tone: "yellow" },
                                { k: qsTr("killed"), n: 1, tone: "red" },
                                { k: qsTr("new"), n: 1, tone: "blue" }
                            ]

                            Item {
                                required property var modelData
                                width: parent.width
                                height: 20

                                Text {
                                    anchors.left: parent.left
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modelData.k
                                    color: page.colors.muted
                                    font.pixelSize: Math.round(11 * appSettings.fontScale)
                                }
                                Rectangle {
                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 90
                                    height: 4
                                    radius: 2
                                    color: page.colors.raised

                                    Rectangle {
                                        width: parent.width * 0.5 * modelData.n
                                        height: parent.height
                                        radius: 2
                                        color: page.colors[modelData.tone]
                                    }
                                }
                                Text {
                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    anchors.rightMargin: 100
                                    text: modelData.n
                                    color: page.colors.text
                                    font.pixelSize: Math.round(10 * appSettings.fontScale)
                                }
                            }
                        }
                    }
                }

                SectionLabel {
                    colors: page.colors
                    title: qsTr("HOW IT WAS MADE")
                }
                Rectangle {
                    width: parent.width
                    // Follows the text: at a larger text size the third line
                    // wraps and a fixed height would clip it.
                    height: howText.implicitHeight + 28
                    radius: 14
                    color: page.colors.surface
                    border.width: 1
                    border.color: page.colors.border

                    Text {
                        id: howText
                        x: 14
                        y: 14
                        width: parent.width - 28
                        text: qsTr("Archivist read 41 notes and 6 sessions.\nResearcher checked 7 sources.\nAnalyst compared 2 weeks of git.")
                        color: page.colors.muted
                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                        lineHeight: 1.5
                        wrapMode: Text.WordWrap
                        textFormat: Text.PlainText
                    }
                }

                SectionLabel {
                    colors: page.colors
                    title: qsTr("NEXT BRIEF")
                }
                Text {
                    width: parent.width
                    text: qsTr("Sunday 06:00 · tier 1 only, no quota spent")
                    color: page.colors.muted
                    font.pixelSize: Math.round(11 * appSettings.fontScale)
                    wrapMode: Text.WordWrap
                    textFormat: Text.PlainText
                }
            }
        }
    }

    // --------------------------------------------------------- week archive
    Rectangle {
        visible: page.weekOpen
        anchors.fill: parent
        color: "transparent"
        z: 30

        MouseArea {
            anchors.fill: parent
            onClicked: page.weekOpen = false
        }
    }

    Rectangle {
        visible: page.weekOpen
        x: page.width - 300
        y: 62
        width: 172
        height: weekColumn.height + 16
        radius: 12
        color: page.colors.background
        border.width: 1
        border.color: page.colors.border
        z: 31

        Column {
            id: weekColumn
            x: 8
            y: 8
            width: parent.width - 16
            spacing: 2

            Repeater {
                model: [
                    { n: 49, label: qsTr("Week 49 · current"), detail: qsTr("4 ideas") },
                    { n: 48, label: qsTr("Week 48"), detail: qsTr("2 ideas") },
                    { n: 47, label: qsTr("Week 47"), detail: qsTr("2 ideas") }
                ]

                Rectangle {
                    required property var modelData
                    width: parent.width
                    height: 34
                    radius: 8
                    color: page.week === modelData.n ? page.colors.raised
                         : weekPickArea.containsMouse ? page.colors.raised : "transparent"

                    Column {
                        x: 10
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 0
                        Text {
                            text: modelData.label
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
                        visible: page.week === modelData.n
                        anchors.right: parent.right
                        anchors.rightMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: "✓"
                        color: page.colors.accent
                        font.pixelSize: Math.round(10 * appSettings.fontScale)
                    }
                    MouseArea {
                        id: weekPickArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            page.week = modelData.n
                            page.weekOpen = false
                        }
                    }
                }
            }
        }
    }

    Timer {
        id: rerunTimer
        interval: 1400
        onTriggered: {
            page.rerunning = false
            toast.show(qsTr("Brief re-run queued · tier 1 first, then the verifier decides"))
        }
    }

    Toast {
        id: toast
        colors: page.colors
    }
}
