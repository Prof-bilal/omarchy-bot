import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "components"

// Memory: what the crew captured, where it came from, and what you can switch
// off or forget. Sources are local by default; nothing leaves the machine.
Item {
    id: page

    property var colors
    property string query: ""

    readonly property var visibleEvents: filteredEvents()

    function filteredEvents() {
        var q = query.trim().toLowerCase()
        var out = []
        for (var i = 0; i < events.length; i++) {
            var e = events[i]
            if (q.length === 0
                    || e.title.toLowerCase().indexOf(q) >= 0
                    || e.source.toLowerCase().indexOf(q) >= 0
                    || e.type.toLowerCase().indexOf(q) >= 0
                    || e.day.toLowerCase().indexOf(q) >= 0)
                out.push(e)
        }
        return out
    }

    function visibleThemes() {
        var q = query.trim().toLowerCase()
        if (q.length === 0)
            return themes
        var out = []
        for (var i = 0; i < themes.length; i++)
            if (themes[i].title.toLowerCase().indexOf(q) >= 0
                    || themes[i].body.toLowerCase().indexOf(q) >= 0)
                out.push(themes[i])
        return out
    }

    property var sources: [
        { name: qsTr("Projects and git"), on: true, detail: qsTr("12 repos · commits, diffs, branches") },
        { name: qsTr("Notes and documents"), on: true, detail: qsTr("41 notes · markdown, pdf text") },
        { name: qsTr("Terminal sessions"), on: true, detail: qsTr("6 sessions this week") },
        { name: qsTr("Browser history"), on: false, detail: qsTr("off — would capture every page") },
        { name: qsTr("Email"), on: false, detail: qsTr("off — connect the Gmail plugin first") }
    ]

    property var themes: [
        { title: "How you review", body: "You read diffs top-down and revert anything without a test. 6 observations.", when: "updated 2h ago", tone: "blue" },
        { title: "Where you get stuck", body: "Fixture ordering, twice this month. Both times the fix was in conftest.", when: "updated 1d ago", tone: "orange" },
        { title: "What you ship", body: "Small, verified changes on Wednesdays. Nothing lands on Fridays.", when: "updated 3d ago", tone: "green" }
    ]

    property var events: [
        { day: qsTr("TODAY"), type: "note", tone: "cyan", title: qsTr("Wrote: “verifier before merge, always”"), source: "notes/2026-12-08.md", time: "12m" },
        { day: qsTr("TODAY"), type: "git", tone: "orange", title: qsTr("Merged exp-41 · retry policy for the ledger writer"), source: "api-neo", time: "1h" },
        { day: qsTr("TODAY"), type: "session", tone: "magenta", title: qsTr("Chat: “why does the fixture order matter?”"), source: "chat · chief", time: "3h" },
        { day: qsTr("YESTERDAY"), type: "git", tone: "orange", title: qsTr("Aborted exp-39 after 5 iterations"), source: "web-app", time: "1d" },
        { day: qsTr("YESTERDAY"), type: "feed", tone: "blue", title: qsTr("Saved: “isolation beats model size”"), source: "rss · pragmatic engineer", time: "1d" },
        { day: qsTr("YESTERDAY"), type: "note", tone: "cyan", title: qsTr("Wrote: “weekly brief should end with one action”"), source: "notes/2026-12-07.md", time: "1d" }
    ]

    function toggleSource(index) {
        var next = []
        for (var i = 0; i < sources.length; i++) {
            var s = { name: sources[i].name, on: sources[i].on, detail: sources[i].detail }
            if (i === index)
                s.on = !s.on
            next.push(s)
        }
        sources = next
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
                        width: parent.width
                        text: qsTr("1,284 events · 41 themes · stored in ~/.local/state/omarchy-bot")
                        color: page.colors.muted
                        font.pixelSize: 11
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                    }
                }

                Rectangle {
                    width: 210
                    height: 30
                    radius: 15
                    color: page.colors.surface
                    border.width: 1
                    border.color: searchInput.activeFocus ? page.colors.accent : page.colors.border

                    Text {
                        x: 12
                        anchors.verticalCenter: parent.verticalCenter
                        text: "⌕"
                        color: page.colors.muted
                        font.pixelSize: 12
                    }
                    TextInput {
                        id: searchInput
                        x: 26
                        width: parent.width - 38
                        anchors.verticalCenter: parent.verticalCenter
                        color: page.colors.text
                        selectionColor: page.colors.accent
                        selectedTextColor: page.colors.accentText
                        font.pixelSize: 11
                        clip: true
                        selectByMouse: true
                        onTextChanged: page.query = text
                    }
                    Text {
                        x: 26
                        anchors.verticalCenter: parent.verticalCenter
                        visible: searchInput.text.length === 0
                        text: qsTr("Search memory")
                        color: page.colors.muted
                        font.pixelSize: 11
                    }
                }

                Item { width: 2; height: 1 }

                Rectangle {
                    width: exportRow.implicitWidth + 22
                    height: 30
                    radius: 15
                    color: exportArea.containsMouse ? page.colors.raised : "transparent"
                    border.width: 1
                    border.color: page.colors.border

                    Row {
                        id: exportRow
                        anchors.centerIn: parent
                        spacing: 6
                        Text {
                            text: "↧"
                            color: page.colors.muted
                            font.pixelSize: 12
                        }
                        Text {
                            text: qsTr("Export")
                            color: page.colors.text
                            font.pixelSize: 12
                        }
                    }
                    MouseArea {
                        id: exportArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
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
            Layout.leftMargin: 28
            Layout.rightMargin: 22
            Layout.topMargin: 16
            Layout.bottomMargin: 22
            spacing: 14

            // timeline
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
                        model: page.visibleEvents

                        Item {
                            required property var modelData
                            required property int index
                            width: parent.width
                            height: 62

                            Text {
                                visible: index === 0 || page.visibleEvents[index - 1].day !== modelData.day
                                text: modelData.day
                                color: page.colors.muted
                                font.pixelSize: 9
                                font.letterSpacing: 1.1
                            }

                            Rectangle {
                                y: 16
                                width: parent.width
                                height: 46
                                radius: 10
                                color: page.colors.surface
                                border.width: 1
                                border.color: page.colors.border

                                Rectangle {
                                    x: 12
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: typeText.implicitWidth + 12
                                    height: 18
                                    radius: 9
                                    color: Qt.rgba(page.colors[modelData.tone].r,
                                                   page.colors[modelData.tone].g,
                                                   page.colors[modelData.tone].b, 0.14)

                                    Text {
                                        id: typeText
                                        anchors.centerIn: parent
                                        text: modelData.type.toUpperCase()
                                        color: page.colors[modelData.tone]
                                        font.pixelSize: 8
                                        font.letterSpacing: 0.6
                                    }
                                }
                                Text {
                                    x: typeText.parent.width + 26
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width - typeText.parent.width - 176
                                    text: modelData.title
                                    color: page.colors.text
                                    font.pixelSize: 12
                                    elide: Text.ElideRight
                                    textFormat: Text.PlainText
                                }
                                Text {
                                    anchors.right: parent.right
                                    anchors.rightMargin: 12
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modelData.source + " · " + modelData.time
                                    color: page.colors.muted
                                    font.pixelSize: 9
                                    textFormat: Text.PlainText
                                }
                            }
                        }
                    }

                    Item {
                        visible: page.visibleEvents.length === 0
                        width: parent.width
                        height: 120

                        Column {
                            anchors.centerIn: parent
                            spacing: 4
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: qsTr("Nothing matches \u201C") + page.query + "\u201D"
                                color: page.colors.text
                                font.pixelSize: 12
                                textFormat: Text.PlainText
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: qsTr("Try a source like git, or a word from a note.")
                                color: page.colors.muted
                                font.pixelSize: 10
                            }
                        }
                    }
                }
            }

            // rail
            Column {
                width: 280
                spacing: 10

                SectionLabel {
                    colors: page.colors
                    title: qsTr("WHAT IT KNOWS")
                }

                Repeater {
                    model: page.visibleThemes()

                    Rectangle {
                        required property var modelData
                        width: parent.width
                        height: 74
                        radius: 14
                        color: page.colors.surface
                        border.width: 1
                        border.color: page.colors.border

                        Rectangle {
                            x: 14
                            y: 16
                            width: 6
                            height: 6
                            radius: 3
                            color: page.colors[modelData.tone]
                        }
                        Text {
                            x: 30
                            y: 12
                            width: parent.width - 44
                            text: modelData.title
                            color: page.colors.text
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                            elide: Text.ElideRight
                            textFormat: Text.PlainText
                        }
                        Text {
                            x: 14
                            y: 32
                            width: parent.width - 28
                            height: 28
                            text: modelData.body
                            color: page.colors.text
                            opacity: 0.75
                            font.pixelSize: 10
                            wrapMode: Text.WordWrap
                            elide: Text.ElideRight
                            textFormat: Text.PlainText
                        }
                        Text {
                            x: 14
                            y: 58
                            text: modelData.when
                            color: page.colors.muted
                            font.pixelSize: 9
                        }
                    }
                }

                SectionLabel {
                    colors: page.colors
                    title: qsTr("SOURCES")
                }

                Repeater {
                    model: page.sources

                    Rectangle {
                        id: sourceRow
                        required property var modelData
                        required property int index

                        width: parent.width
                        height: 46
                        radius: 12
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
                                font.pixelSize: 11
                                textFormat: Text.PlainText
                            }
                            Text {
                                text: modelData.detail
                                color: page.colors.muted
                                font.pixelSize: 9
                                textFormat: Text.PlainText
                            }
                        }

                        Rectangle {
                            anchors.right: parent.right
                            anchors.rightMargin: 12
                            anchors.verticalCenter: parent.verticalCenter
                            width: 34
                            height: 18
                            radius: 9
                            color: modelData.on ? page.colors.accent : page.colors.raised
                            border.width: 1
                            border.color: modelData.on ? page.colors.accent : page.colors.border

                            Rectangle {
                                width: 12
                                height: 12
                                radius: 6
                                y: 2
                                x: sourceRow.modelData.on ? parent.width - 15 : 3
                                color: sourceRow.modelData.on ? page.colors.accentText : page.colors.muted
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: page.toggleSource(sourceRow.index)
                            }
                        }
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 30
                    radius: 15
                    color: forgetArea.containsMouse ? page.colors.raised : "transparent"
                    border.width: 1
                    border.color: forgetArea.containsMouse ? page.colors.red : page.colors.border

                    Text {
                        anchors.centerIn: parent
                        text: qsTr("Forget the last 24 hours")
                        color: forgetArea.containsMouse ? page.colors.red : page.colors.muted
                        font.pixelSize: 11
                    }
                    MouseArea {
                        id: forgetArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                    }
                }
            }
        }
    }
}
