import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "components"

// Ledger: the append-only record the core writes to `.omarchy_bot/ledger.jsonl`.
// One row per event — run started, iteration verified, rate limited, machine
// alert — newest first, with the raw JSON of each record on demand.
Item {
    id: page

    property var colors
    property string filter: "All"
    property string openRecord: ""

    readonly property var filters: [qsTr("All"), qsTr("Runs"), qsTr("Verified"),
                                    qsTr("Failed"), qsTr("Rate limited"), qsTr("System")]

    readonly property var records: ledger.entries
    readonly property int total: ledger.entries.length

    function kindOf(entry) {
        var event = entry.event
        if (event === "run_started")
            return qsTr("Runs")
        if (event === "iteration_verified")
            return entry.passed === true ? qsTr("Verified") : qsTr("Failed")
        if (event === "rate_limited")
            return qsTr("Rate limited")
        return qsTr("System")
    }

    function kindColor(kind) {
        if (kind === qsTr("Verified"))
            return colors.green
        if (kind === qsTr("Failed"))
            return colors.red
        if (kind === qsTr("Rate limited"))
            return colors.yellow
        if (kind === qsTr("Runs"))
            return colors.blue
        return colors.muted
    }

    function timeOf(entry) {
        return Qt.formatTime(new Date(entry.ts * 1000), "hh:mm")
    }

    function dayOf(entry) {
        return Qt.formatDate(new Date(entry.ts * 1000), "yyyy-MM-dd")
    }

    function dayLabel(entry) {
        const day = new Date(entry.ts * 1000)
        const today = new Date()
        const yesterday = new Date()
        yesterday.setDate(today.getDate() - 1)
        if (Qt.formatDate(day, "yyyy-MM-dd") === Qt.formatDate(today, "yyyy-MM-dd"))
            return qsTr("TODAY")
        if (Qt.formatDate(day, "yyyy-MM-dd") === Qt.formatDate(yesterday, "yyyy-MM-dd"))
            return qsTr("YESTERDAY")
        return Qt.formatDate(day, "ddd d MMM").toUpperCase()
    }

    function titleOf(entry) {
        if (entry.event === "run_started")
            return entry.task ? entry.task : entry.event
        if (entry.event === "iteration_verified")
            return qsTr("Iteration ") + entry.iter + (entry.passed === true ? qsTr(" verified") : qsTr(" failed"))
        if (entry.event === "rate_limited")
            return (entry.adapter || qsTr("an agent")) + qsTr(" rate limited at iteration ") + entry.iter
        if (entry.event === "pc_health_alert")
            return qsTr("Machine health alert")
        return entry.event
    }

    function metaOf(entry) {
        if (entry.event === "run_started")
            return (entry.bot_id || "") + " → " + (entry.worktree || qsTr("no worktree"))
        if (entry.event === "iteration_verified")
            return (entry.bot_id || "") + " · " + (entry.adapter || "")
                   + (entry.error_sig ? " · " + entry.error_sig : "")
        if (entry.event === "rate_limited")
            return (entry.bot_id || "") + " · " + (entry.adapter || "")
        if (entry.event === "pc_health_alert")
            return qsTr("RAM ") + entry.ram + qsTr("% · disk ") + entry.disk + "%"
        return entry.bot_id || ""
    }

    function visibleRecords() {
        var out = []
        for (var i = 0; i < records.length; i++) {
            var entry = records[i]
            if (filter !== "All" && kindOf(entry) !== filter)
                continue
            out.push(entry)
        }
        return out
    }

    function rows() {
        var out = []
        var lastDay = ""
        var visible = visibleRecords()
        for (var i = 0; i < visible.length; i++) {
            var entry = visible[i]
            var day = dayOf(entry)
            if (day !== lastDay) {
                out.push({ header: dayLabel(entry) })
                lastDay = day
            }
            out.push({ entry: entry, key: (entry.ts || 0) + "-" + i })
        }
        return out
    }

    function copyAll() {
        var visible = visibleRecords()
        var lines = []
        for (var i = 0; i < visible.length; i++)
            lines.push(JSON.stringify(visible[i]))
        clip.text = lines.join("\n")
        clip.selectAll()
        clip.copy()
        toast.show(lines.length + qsTr(" ledger records copied as JSONL"))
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
                        width: parent.width
                        text: page.total + qsTr(" records · append-only · ")
                              + (ledger.path.split("/").slice(-2).join("/"))
                        color: page.colors.muted
                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                        elide: Text.ElideMiddle
                        textFormat: Text.PlainText
                    }
                }

                Rectangle {
                    width: copyRow.implicitWidth + 22
                    height: 30
                    radius: 15
                    color: copyArea.containsMouse ? page.colors.raised : "transparent"
                    border.width: 1
                    border.color: page.colors.border
                    opacity: page.total > 0 ? 1 : 0.4

                    Row {
                        id: copyRow
                        anchors.centerIn: parent
                        spacing: 6

                        Text {
                            text: "↧"
                            color: page.colors.muted
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                        }
                        Text {
                            text: qsTr("Copy JSONL")
                            color: page.colors.text
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                        }
                    }
                    MouseArea {
                        id: copyArea
                        anchors.fill: parent
                        enabled: page.total > 0
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: page.copyAll()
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

        ScrollView {
            id: ledgerView
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: 28
            Layout.rightMargin: 22
            Layout.topMargin: 14
            Layout.bottomMargin: 22
            clip: true
            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

            Column {
                width: ledgerView.availableWidth
                spacing: 6

                // Nothing has run yet, or the ledger is somewhere else.
                Column {
                    visible: page.total === 0
                    width: parent.width
                    topPadding: 90
                    spacing: 8

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: ledger.exists ? qsTr("The ledger is empty")
                                            : qsTr("No ledger on this machine yet")
                        color: page.colors.text
                        font.pixelSize: Math.round(15 * appSettings.fontScale)
                        font.weight: Font.DemiBold
                        textFormat: Text.PlainText
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: Math.min(parent.width, 460)
                        horizontalAlignment: Text.AlignHCenter
                        text: qsTr("Every bounded run appends a record here: the intent, the CLI that ran it, each iteration's verifier result and any rate limit.")
                        color: page.colors.muted
                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                        wrapMode: Text.WordWrap
                        textFormat: Text.PlainText
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: ledger.path
                        color: page.colors.muted
                        opacity: 0.8
                        font.family: "monospace"
                        font.pixelSize: Math.round(9 * appSettings.fontScale)
                        textFormat: Text.PlainText
                    }
                }

                Repeater {
                    model: page.rows()

                    Item {
                        id: ledgerRow
                        required property var modelData

                        readonly property var record: modelData.entry !== undefined ? modelData.entry
                                                  : ({ event: "", bot_id: "", task: "", worktree: "",
                                                       adapter: "", iter: 0, error_sig: "", ts: 0 })
                        readonly property bool isDay: modelData.header !== undefined
                        readonly property bool open: !isDay && page.openRecord === modelData.key

                        width: parent.width
                        height: isDay ? 28 : (open ? 62 + 104 : 62)

                        Text {
                            visible: ledgerRow.isDay
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 4
                            text: ledgerRow.isDay ? modelData.header : ""
                            color: page.colors.muted
                            font.pixelSize: Math.round(9 * appSettings.fontScale)
                            font.letterSpacing: 1
                            textFormat: Text.PlainText
                        }

                        Rectangle {
                            visible: !ledgerRow.isDay
                            width: parent.width
                            height: 62
                            radius: 12
                            color: ledgerRow.open ? page.colors.raised : page.colors.surface
                            border.width: 1
                            border.color: ledgerRow.open ? page.colors.accent : page.colors.border

                            Text {
                                x: 14
                                y: 14
                                width: 44
                                text: page.timeOf(ledgerRow.record)
                                color: page.colors.muted
                                font.family: "monospace"
                                font.pixelSize: Math.round(10 * appSettings.fontScale)
                                textFormat: Text.PlainText
                            }

                            Text {
                                x: 62
                                y: 12
                                width: parent.width - 250
                                text: page.titleOf(ledgerRow.record)
                                color: page.colors.text
                                font.pixelSize: Math.round(12 * appSettings.fontScale)
                                elide: Text.ElideRight
                                textFormat: Text.PlainText
                            }

                            Text {
                                x: 62
                                y: 32
                                width: parent.width - 62 - 190
                                text: page.metaOf(ledgerRow.record)
                                color: page.colors.muted
                                font.family: "monospace"
                                font.pixelSize: Math.round(9 * appSettings.fontScale)
                                elide: Text.ElideRight
                                textFormat: Text.PlainText
                            }

                            Rectangle {
                                anchors.right: parent.right
                                anchors.rightMargin: 14
                                anchors.verticalCenter: parent.verticalCenter
                                width: stateText.implicitWidth + 16
                                height: 20
                                radius: 10
                                color: "transparent"
                                border.width: 1
                                border.color: Qt.rgba(page.kindColor(page.kindOf(ledgerRow.record)).r,
                                                      page.kindColor(page.kindOf(ledgerRow.record)).g,
                                                      page.kindColor(page.kindOf(ledgerRow.record)).b, 0.4)

                                Text {
                                    id: stateText
                                    anchors.centerIn: parent
                                    text: page.kindOf(ledgerRow.record)
                                    color: page.kindColor(page.kindOf(ledgerRow.record))
                                    font.pixelSize: Math.round(9 * appSettings.fontScale)
                                    textFormat: Text.PlainText
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: page.openRecord = ledgerRow.open ? "" : ledgerRow.modelData.key
                            }
                        }

                        // The record exactly as the JSONL holds it.
                        Rectangle {
                            visible: ledgerRow.open
                            y: 68
                            width: parent.width
                            height: 92
                            radius: 10
                            color: page.colors.background
                            border.width: 1
                            border.color: page.colors.border
                            clip: true

                            Text {
                                anchors.fill: parent
                                anchors.margins: 10
                                text: JSON.stringify(ledgerRow.record, null, 2)
                                color: page.colors.muted
                                font.family: "monospace"
                                font.pixelSize: Math.round(9 * appSettings.fontScale)
                                wrapMode: Text.WrapAnywhere
                                textFormat: Text.PlainText
                            }
                        }
                    }
                }

                Text {
                    visible: page.total > 0 && page.rows().length === 0
                    width: parent.width
                    text: qsTr("Nothing under this filter.")
                    color: page.colors.muted
                    font.pixelSize: Math.round(11 * appSettings.fontScale)
                    textFormat: Text.PlainText
                }
            }
        }
    }

    TextEdit {
        id: clip
        visible: false
        width: 1
        height: 1
    }

    Toast {
        id: toast
        colors: page.colors
    }
}
