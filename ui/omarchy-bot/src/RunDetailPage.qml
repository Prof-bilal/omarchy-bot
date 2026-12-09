import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "components"

// One bounded run, full width: the verifier checks, the diff the worktree
// actually produced, every iteration, and the raw log. The Runs rail is only a
// summary — this is the screen a failed verifier is debugged on.
Item {
    id: page

    property var colors
    property var run: null
    property string tab: "log"
    readonly property bool hasRun: run ? true : false

    signal back()
    signal abort()

    readonly property var tabs: [
        { key: "log", label: qsTr("Log") },
        { key: "diff", label: qsTr("Diff") },
        { key: "checks", label: qsTr("Checks") },
        { key: "iters", label: qsTr("Iterations") }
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

    function stateNote(state) {
        if (state === "running")
            return qsTr("the verifier has not decided yet")
        if (state === "verified")
            return qsTr("the verifier passed this run")
        if (state === "failed")
            return qsTr("budget exhausted · nothing merged")
        return qsTr("stopped by you · worktree kept")
    }

    function copyText(text) {
        if (text.length === 0)
            return
        clip.text = text
        clip.selectAll()
        clip.copy()
        toast.show(qsTr("Copied to the clipboard"))
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // -------------------------------------------------------------- header
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 64

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 28
                anchors.rightMargin: 22
                spacing: 12

                Rectangle {
                    width: 28
                    height: 28
                    radius: 14
                    Layout.alignment: Qt.AlignVCenter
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
                    Layout.alignment: Qt.AlignVCenter
                    size: 28
                    kind: page.run ? page.run.kind : "mechanic"
                    tone: page.run ? page.colors[page.run.tone] : page.colors.muted
                    colors: page.colors
                }

                Column {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        width: parent.width
                        text: page.run ? page.run.task : qsTr("No run selected")
                        color: page.colors.text
                        font.pixelSize: Math.round(14 * appSettings.fontScale)
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                    }
                    Text {
                        text: page.run
                              ? page.run.bot + " · " + page.run.worktree + " · " + page.run.tier
                              : ""
                        color: page.colors.muted
                        font.pixelSize: Math.round(10 * appSettings.fontScale)
                        textFormat: Text.PlainText
                    }
                }

                Row {
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 6

                    Rectangle {
                        width: 6
                        height: 6
                        radius: 3
                        anchors.verticalCenter: parent.verticalCenter
                        color: page.run ? page.stateColor(page.run.state) : page.colors.muted
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: page.run ? page.run.state : ""
                        color: page.run ? page.stateColor(page.run.state) : page.colors.muted
                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                        textFormat: Text.PlainText
                    }
                }

                Rectangle {
                    visible: page.hasRun && page.run.state === "running"
                    width: 78
                    height: 30
                    radius: 15
                    Layout.alignment: Qt.AlignVCenter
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
                        onClicked: page.abort()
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

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: 28
            Layout.rightMargin: 22
            Layout.topMargin: 16
            Layout.bottomMargin: 18

            Column {
                anchors.fill: parent
                spacing: 14

                // ------------------------------------------------------ meta
                Rectangle {
                    width: parent.width
                    height: 72
                    radius: 14
                    color: page.colors.surface
                    border.width: 1
                    border.color: page.colors.border

                    readonly property var cells: page.run ? [
                        { k: qsTr("ITERATIONS"), v: page.run.iter + " / " + page.run.maxIter },
                        { k: qsTr("DURATION"), v: page.run.duration },
                        { k: qsTr("VERIFIER"), v: page.run.passed + " / " + page.run.total + qsTr(" checks") },
                        { k: qsTr("MODEL"), v: page.run.tier },
                        { k: qsTr("WORKTREE"), v: page.run.worktree }
                    ] : []

                    Row {
                        anchors.fill: parent
                        anchors.leftMargin: 18
                        anchors.rightMargin: 18

                        Repeater {
                            model: parent.parent.cells

                            Item {
                                required property var modelData
                                required property int index
                                width: (parent.width - 8) / 5
                                height: parent.height

                                Rectangle {
                                    visible: index > 0
                                    width: 1
                                    height: 34
                                    y: 19
                                    x: -4
                                    color: page.colors.border
                                    opacity: 0.6
                                }
                                Text {
                                    x: 10
                                    y: 16
                                    text: modelData.k
                                    color: page.colors.muted
                                    font.pixelSize: Math.round(9 * appSettings.fontScale)
                                    font.letterSpacing: 0.9
                                    textFormat: Text.PlainText
                                }
                                Text {
                                    x: 10
                                    y: 34
                                    width: parent.width - 14
                                    text: modelData.v
                                    color: page.colors.text
                                    font.pixelSize: Math.round(12 * appSettings.fontScale)
                                    elide: Text.ElideRight
                                    textFormat: Text.PlainText
                                }
                            }
                        }
                    }
                }

                // ------------------------------------------------------ tabs
                Item {
                    width: parent.width
                    height: 30

                    Row {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 16

                        Repeater {
                            model: page.tabs

                            Item {
                                required property var modelData
                                width: tabLabel.implicitWidth
                                height: 30

                                Text {
                                    id: tabLabel
                                    anchors.centerIn: parent
                                    text: modelData.label
                                    color: page.tab === modelData.key ? page.colors.text : page.colors.muted
                                    font.pixelSize: Math.round(11 * appSettings.fontScale)
                                }
                                Rectangle {
                                    anchors.bottom: parent.bottom
                                    width: parent.width
                                    height: 1
                                    color: page.tab === modelData.key ? page.colors.accent : "transparent"
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: page.tab = modelData.key
                                }
                            }
                        }
                    }

                    Rectangle {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        width: copyLabel.implicitWidth + 20
                        height: 24
                        radius: 12
                        color: copyArea.containsMouse ? page.colors.raised : "transparent"
                        border.width: 1
                        border.color: page.colors.border

                        Text {
                            id: copyLabel
                            anchors.centerIn: parent
                            text: page.tab === "diff" ? qsTr("Copy diff") : qsTr("Copy log")
                            color: page.colors.muted
                            font.pixelSize: Math.round(10 * appSettings.fontScale)
                        }
                        MouseArea {
                            id: copyArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (!page.run)
                                    return
                                if (page.tab === "diff")
                                    page.copyText(page.run.diff ? page.run.diff.join("\n") : "")
                                else
                                    page.copyText(page.run.log)
                            }
                        }
                    }
                }

                // --------------------------------------------------- content
                Rectangle {
                    width: parent.width
                    height: parent.height - 162
                    radius: 14
                    color: page.colors.surface
                    border.width: 1
                    border.color: page.colors.border
                    clip: true

                    // -------------------------------------------------- log
                    Flickable {
                        id: logView
                        visible: page.tab === "log"
                        anchors.fill: parent
                        anchors.margins: 16
                        contentHeight: logText.implicitHeight
                        clip: true
                        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

                        Text {
                            id: logText
                            width: logView.width - 12
                            text: page.run
                                  ? page.run.log + "\n\n" + qsTr("— verifier —") + "\n"
                                    + page.run.passed + qsTr(" of ") + page.run.total + qsTr(" checks passed")
                                    + "\n" + page.stateNote(page.run.state)
                                  : ""
                            color: page.colors.muted
                            font.family: "monospace"
                            font.pixelSize: Math.round(11 * appSettings.fontScale)
                            lineHeight: 1.35
                            wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                            textFormat: Text.PlainText
                        }
                    }

                    // ------------------------------------------------- diff
                    Flickable {
                        id: diffView
                        visible: page.tab === "diff"
                        anchors.fill: parent
                        anchors.margins: 16
                        contentHeight: diffColumn.height
                        clip: true
                        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

                        Column {
                            id: diffColumn
                            width: diffView.width - 12
                            spacing: 1

                            Repeater {
                                model: page.run && page.run.diff ? page.run.diff : []

                                Text {
                                    required property string modelData
                                    width: diffColumn.width
                                    text: modelData
                                    color: modelData.indexOf("+") === 0 && modelData.indexOf("+++") !== 0 ? page.colors.green
                                         : modelData.indexOf("-") === 0 && modelData.indexOf("---") !== 0 ? page.colors.red
                                         : modelData.indexOf("@@") === 0 ? page.colors.accent
                                         : page.colors.muted
                                    font.family: "monospace"
                                    font.pixelSize: Math.round(11 * appSettings.fontScale)
                                    wrapMode: Text.WrapAnywhere
                                    textFormat: Text.PlainText
                                }
                            }

                            Text {
                                visible: !(page.run && page.run.diff)
                                width: parent.width
                                text: qsTr("This run never touched a file — it was read-only, so there is no diff to review.")
                                color: page.colors.muted
                                font.pixelSize: Math.round(11 * appSettings.fontScale)
                                font.family: "monospace"
                                wrapMode: Text.WordWrap
                            }
                        }
                    }

                    // ----------------------------------------------- checks
                    Flickable {
                        id: checksView
                        visible: page.tab === "checks"
                        anchors.fill: parent
                        anchors.margins: 16
                        contentHeight: checksColumn.height
                        clip: true
                        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

                        Column {
                            id: checksColumn
                            width: checksView.width - 12
                            spacing: 8

                            Text {
                                width: parent.width
                                text: qsTr("Independently checked by the orchestrator. An agent's own \"done\" does not count.")
                                color: page.colors.muted
                                font.pixelSize: Math.round(10 * appSettings.fontScale)
                                wrapMode: Text.WordWrap
                                textFormat: Text.PlainText
                            }

                            Repeater {
                                model: page.run ? page.run.checks : []

                                Rectangle {
                                    required property string modelData
                                    width: parent.width
                                    height: 36
                                    radius: 9
                                    color: page.colors.raised

                                    Text {
                                        x: 12
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: modelData.indexOf("failed") >= 0 ? "✕" : "✓"
                                        color: modelData.indexOf("failed") >= 0 ? page.colors.red : page.colors.green
                                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                                        width: 14
                                    }
                                    Text {
                                        x: 32
                                        width: parent.width - 44
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: modelData.replace(" · passed", "").replace(" · failed", "")
                                        color: page.colors.text
                                        opacity: 0.85
                                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                                        elide: Text.ElideRight
                                        textFormat: Text.PlainText
                                    }
                                }
                            }
                        }
                    }

                    // ------------------------------------------- iterations
                    Flickable {
                        id: itersView
                        visible: page.tab === "iters"
                        anchors.fill: parent
                        anchors.margins: 16
                        contentHeight: itersColumn.height
                        clip: true
                        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

                        Column {
                            id: itersColumn
                            width: itersView.width - 12
                            spacing: 10

                            Repeater {
                                model: page.run && page.run.iters ? page.run.iters : []

                                Item {
                                    required property var modelData
                                    width: parent.width
                                    height: 44

                                    Rectangle {
                                        x: 0
                                        y: 2
                                        width: 52
                                        height: 20
                                        radius: 10
                                        color: page.colors.raised

                                        Text {
                                            anchors.centerIn: parent
                                            text: qsTr("iter ") + modelData.n
                                            color: page.colors.muted
                                            font.pixelSize: Math.round(10 * appSettings.fontScale)
                                        }
                                    }
                                    Text {
                                        x: 64
                                        y: 1
                                        width: parent.width - 140
                                        text: modelData.note
                                        color: page.colors.text
                                        opacity: 0.85
                                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                                        elide: Text.ElideRight
                                        textFormat: Text.PlainText
                                    }
                                    Text {
                                        x: 64
                                        y: 22
                                        text: modelData.checks + qsTr(" checks · ")
                                              + (modelData.state === "verified" ? qsTr("accepted")
                                                 : modelData.state === "running" ? qsTr("in progress") : qsTr("rejected"))
                                        color: page.colors.muted
                                        font.pixelSize: Math.round(10 * appSettings.fontScale)
                                        textFormat: Text.PlainText
                                    }
                                    Rectangle {
                                        anchors.right: parent.right
                                        anchors.rightMargin: 2
                                        y: 16
                                        width: 6
                                        height: 6
                                        radius: 3
                                        color: modelData.state === "verified" ? page.colors.green
                                             : modelData.state === "running" ? page.colors.blue : page.colors.red
                                    }
                                }
                            }

                            Text {
                                visible: !(page.run && page.run.iters)
                                width: parent.width
                                text: qsTr("No iteration history for this run.")
                                color: page.colors.muted
                                font.pixelSize: Math.round(11 * appSettings.fontScale)
                                textFormat: Text.PlainText
                            }
                        }
                    }
                }

                // --------------------------------------------------- footer
                Item {
                    width: parent.width
                    height: 18

                    Text {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width * 0.58
                        text: qsTr("Nothing merges from this screen — a merge is its own approval.")
                        color: page.colors.muted
                        font.pixelSize: Math.round(10 * appSettings.fontScale)
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                    }
                    Text {
                        visible: page.hasRun && page.run.state === "running"
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width * 0.40
                        horizontalAlignment: Text.AlignRight
                        text: qsTr("Abort keeps the worktree for inspection.")
                        color: page.colors.muted
                        font.pixelSize: Math.round(10 * appSettings.fontScale)
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                    }
                }
            }
        }
    }

    // Offscreen clipboard, the same pattern the other pages use.
    TextEdit {
        id: clip
        visible: false
    }

    Toast {
        id: toast
        colors: page.colors
    }
}
