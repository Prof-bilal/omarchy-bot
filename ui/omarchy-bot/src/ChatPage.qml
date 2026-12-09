import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "components"

// Conversation surface: header with the model chip, the message list, and the
// composer. It owns no state; everything comes from Main.qml.
Item {
    id: page

    property var colors
    property var settings
    property var messages
    property bool typing: false
    property string title: qsTr("New chat")

    signal send(string text, string attachments)
    signal openSettings()

    property bool voiceNotice: false
    property var pending: []
    property bool attachOpen: false

    property var slashCommands: [
        { cmd: "/run", hint: qsTr("Start a bounded run"), instant: false },
        { cmd: "/fix", hint: qsTr("Start a run framed as a fix"), instant: false },
        { cmd: "/brief", hint: qsTr("Open this week's brief"), instant: true },
        { cmd: "/approvals", hint: qsTr("Show what is waiting for you"), instant: true },
        { cmd: "/memory", hint: qsTr("Search what the crew remembers"), instant: true },
        { cmd: "/clear", hint: qsTr("Start a new chat"), instant: true }
    ]

    // Empty-state starters: the labels are short, the prompts are what lands
    // in the composer, so a click teaches the syntax instead of guessing.
    property var suggestions: [
        { label: qsTr("Fix a failing test"), prompt: qsTr("Fix the failing test in web-app") },
        { label: qsTr("Did the last run verify?"), prompt: qsTr("Did the last run pass its verifier?") },
        { label: qsTr("What needs approval?"), prompt: qsTr("What needs my approval right now?") },
        { label: qsTr("Why did a run stop?"), prompt: qsTr("Why did Mechanic stop at iteration 3?") }
    ]

    property var attachable: [
        { name: "run.log", size: "12 KB" },
        { name: "test_order_total.py", size: "3 KB" },
        { name: "screenshot.png", size: "184 KB" }
    ]

    readonly property bool slashOpen: input.text.startsWith("/") && input.text.indexOf(" ") < 0 && !page.typing

    function toggleAttachment(name) {
        var next = []
        var found = false
        for (var i = 0; i < pending.length; i++) {
            if (pending[i] === name)
                found = true
            else
                next.push(pending[i])
        }
        if (!found)
            next.push(name)
        pending = next
    }

    function submit() {
        if (input.text.trim().length === 0 || page.typing)
            return
        const text = input.text
        const files = pending.join(",")
        input.text = ""
        pending = []
        attachOpen = false
        input.forceActiveFocus()
        page.send(text, files)
    }

    readonly property int bodySize: Math.round(14 * settings.fontScale)

    Timer {
        id: voiceTimer
        interval: 2200
        onTriggered: page.voiceNotice = false
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // ---------------------------------------------------------- header
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 62

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 28
                anchors.rightMargin: 22
                spacing: 10

                Column {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        width: parent.width
                        text: page.title
                        color: page.colors.text
                        font.pixelSize: Math.round(15 * appSettings.fontScale)
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                    }
                    Text {
                        width: parent.width
                        text: qsTr("Bounded, verified, isolated — nothing touches the live tree")
                        color: page.colors.muted
                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                    }
                }

                // -------------------------------------------------- model chip
                Rectangle {
                    id: chip
                    width: chipRow.implicitWidth + 20
                    height: 30
                    radius: 15
                    color: chipArea.containsMouse ? page.colors.raised : "transparent"
                    border.color: page.colors.border
                    border.width: 1

                    Row {
                        id: chipRow
                        anchors.centerIn: parent
                        spacing: 6

                        AgentAvatar {
                            size: 16
                            agent: page.settings.agent
                            colors: page.colors
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            text: page.settings.agent + " · " + page.settings.model
                            color: page.colors.text
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                            textFormat: Text.PlainText
                        }
                        Text {
                            text: "⌄"
                            color: page.colors.muted
                            font.pixelSize: Math.round(11 * appSettings.fontScale)
                        }
                    }
                    MouseArea {
                        id: chipArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: modelPopup.opened ? modelPopup.close() : modelPopup.open()
                    }
                }

                // ------------------------------------------------------ gear
                Rectangle {
                    width: 30
                    height: 30
                    radius: 15
                    color: gearArea.containsMouse ? page.colors.raised : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "⚙"
                        color: page.colors.muted
                        font.pixelSize: Math.round(13 * appSettings.fontScale)
                    }
                    MouseArea {
                        id: gearArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: page.openSettings()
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

        // ------------------------------------------------------- messages
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            ListView {
                id: list
                width: Math.min(parent.width - 56, 760)
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.horizontalCenter: parent.horizontalCenter
                clip: true
                spacing: 22
                topMargin: 26
                bottomMargin: 26
                model: page.messages

                onCountChanged: if (page.settings.autoScroll) Qt.callLater(list.positionViewAtEnd)

                delegate: MessageRow {
                    width: list.width
                    sender: model.sender
                    body: model.body
                    code: model.code
                    agent: model.agent
                    kind: model.kind !== undefined ? model.kind : "text"
                    attachments: model.attachments !== undefined ? model.attachments : ""
                    runTask: model.runTask !== undefined ? model.runTask : ""
                    runState: model.runState !== undefined ? model.runState : ""
                    runChecks: model.runChecks !== undefined ? model.runChecks : ""
                    runWorktree: model.runWorktree !== undefined ? model.runWorktree : ""
                    colors: page.colors
                    fontScale: page.settings.fontScale
                }
            }

            // Keeps the newest content reachable after scrolling up.
            Rectangle {
                visible: !list.atYEnd && list.contentHeight > list.height
                anchors.right: list.right
                anchors.bottom: list.bottom
                anchors.rightMargin: 8
                anchors.bottomMargin: 12
                width: 28
                height: 28
                radius: 14
                color: page.colors.raised
                border.color: page.colors.border
                opacity: 0.95

                Text {
                    anchors.centerIn: parent
                    text: "↓"
                    color: page.colors.text
                    font.pixelSize: Math.round(12 * appSettings.fontScale)
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: list.positionViewAtEnd()
                }
            }

            Column {
                anchors.centerIn: parent
                width: Math.min(parent.width - 120, 420)
                spacing: 8
                visible: list.count === 0

                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: qsTr("Ask for a fix, a test run, or a diagnosis")
                    color: page.colors.text
                    opacity: 0.9
                    font.pixelSize: Math.round(16 * appSettings.fontScale)
                    textFormat: Text.PlainText
                }
                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: qsTr("Everything runs in a git worktree and comes back verified.")
                    color: page.colors.muted
                    font.pixelSize: Math.round(12 * appSettings.fontScale)
                    wrapMode: Text.WordWrap
                    textFormat: Text.PlainText
                }

                Item {
                    width: parent.width
                    height: suggestionGrid.height

                    Grid {
                        id: suggestionGrid
                        anchors.horizontalCenter: parent.horizontalCenter
                        columns: 2
                        spacing: 6

                        Repeater {
                            model: page.suggestions

                            Chip {
                                required property var modelData
                                colors: page.colors
                                label: modelData.label
                                onTapped: {
                                    input.text = modelData.prompt
                                    input.forceActiveFocus()
                                }
                            }
                        }
                    }
                }
            }

            // Typing dots sit under the last message.
            TypingDots {
                visible: page.typing && page.settings.showTyping
                anchors.left: list.left
                anchors.bottom: list.bottom
                anchors.leftMargin: 14
                anchors.bottomMargin: 16
                colors: page.colors
            }
        }

        // ------------------------------------------------------- composer
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: composer.height + 34

            Rectangle {
                id: composer
                width: Math.min(parent.width - 56, 760)
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top

                // A plain TextEdit, not a Material TextArea: the styled control
                // paints its text above its own box under Material, which is
                // what pushed the input off the buttons' axis.
                readonly property int fieldHeight: Math.min(
                    Math.max(input.contentHeight, Math.round(page.bodySize * 1.5)), 120)

                height: Math.max(fieldHeight, 30) + 20 + (page.pending.length > 0 ? 30 : 0)
                radius: page.colors.panelRadius
                color: page.colors.surface
                border.color: input.activeFocus ? page.colors.accent : page.colors.border
                border.width: 1

                Flow {
                    visible: page.pending.length > 0
                    x: 12
                    y: 7
                    width: parent.width - 24
                    spacing: 4

                    Repeater {
                        model: page.pending

                        Rectangle {
                            required property string modelData
                            width: chipRow.implicitWidth + 24
                            height: 20
                            radius: 10
                            color: "transparent"
                            border.width: 1
                            border.color: page.colors.border

                            Row {
                                id: chipRow
                                anchors.centerIn: parent
                                spacing: 5
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modelData
                                    color: page.colors.text
                                    opacity: 0.8
                                    font.pixelSize: Math.round(10 * appSettings.fontScale)
                                    textFormat: Text.PlainText
                                }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "✕"
                                    color: page.colors.muted
                                    font.pixelSize: Math.round(9 * appSettings.fontScale)
                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: page.toggleAttachment(modelData)
                                    }
                                }
                            }
                        }
                    }
                }

                Item {
                    id: inputBox
                    anchors.left: parent.left
                    anchors.leftMargin: 14
                    anchors.right: buttons.left
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: page.pending.length > 0 ? 15 : 0
                    height: composer.fieldHeight

                    Text {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        visible: input.text.length === 0
                        text: qsTr("Ask anything…")
                        color: page.colors.muted
                        font.pixelSize: page.bodySize
                        textFormat: Text.PlainText
                    }

                    TextEdit {
                        id: input
                        width: parent.width
                        // Hug the text and sit centred in the field, so one
                        // line is on the buttons' axis at any text size.
                        height: Math.min(Math.max(input.contentHeight, Math.ceil(page.bodySize * 1.2)), 120)
                        anchors.verticalCenter: parent.verticalCenter
                        color: page.colors.text
                        selectionColor: page.colors.accent
                        selectedTextColor: page.colors.accentText
                        font.pixelSize: page.bodySize
                        wrapMode: TextEdit.Wrap
                        selectByMouse: true
                        textFormat: TextEdit.PlainText
                        clip: true

                        Keys.onPressed: function (event) {
                            if (event.key !== Qt.Key_Return && event.key !== Qt.Key_Enter)
                                return
                            const withModifier = event.modifiers & (Qt.ShiftModifier | Qt.ControlModifier)
                            if (page.settings.enterToSend ? withModifier : !withModifier)
                                return
                            page.submit()
                            event.accepted = true
                        }
                    }
                }

                Row {
                    id: buttons
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6

                    // Attachments: a stand-in picker until the CLI can take paths.
                    Rectangle {
                        width: 30
                        height: 30
                        radius: 15
                        color: attachArea.containsMouse || page.attachOpen ? page.colors.raised : "transparent"

                        NavIcon {
                            anchors.centerIn: parent
                            size: 15
                            source: "qrc:/icons/nav/Paperclip.svg"
                            color: page.pending.length > 0 ? page.colors.accent : page.colors.muted
                        }
                        MouseArea {
                            id: attachArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.attachOpen = !page.attachOpen
                        }
                    }

                    // Voice input. The icon is here; the capture step comes later,
                    // so a click says so instead of pretending to record.
                    Rectangle {
                        width: 30
                        height: 30
                        radius: 15
                        color: micArea.containsMouse ? page.colors.raised : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: "\u{F036C}"
                            color: page.colors.muted
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: Math.round(15 * appSettings.fontScale)
                        }
                        MouseArea {
                            id: micArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                page.voiceNotice = true
                                voiceTimer.restart()
                                input.forceActiveFocus()
                            }
                        }
                    }

                    Rectangle {
                        width: 30
                        height: 30
                        radius: 15
                        color: page.typing ? page.colors.raised : page.colors.accent
                        opacity: input.text.trim().length === 0 ? 0.4 : 1

                        Text {
                            anchors.centerIn: parent
                            text: page.typing ? "\u25A0" : "\u2191"
                            color: page.typing ? page.colors.muted : page.colors.accentText
                            font.pixelSize: Math.round(13 * appSettings.fontScale)
                        }
                        MouseArea {
                            anchors.fill: parent
                            enabled: input.text.trim().length > 0 && !page.typing
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.submit()
                        }
                    }
                }
            }

            // Slash commands: type / in an empty-ish composer.
            Rectangle {
                visible: page.slashOpen && input.activeFocus
                anchors.left: composer.left
                anchors.bottom: composer.top
                anchors.bottomMargin: 6
                width: Math.min(composer.width, 420)
                height: slashColumn.height + 16
                radius: 12
                color: page.colors.background
                border.width: 1
                border.color: page.colors.border
                z: 10

                Column {
                    id: slashColumn
                    x: 8
                    y: 8
                    width: parent.width - 16
                    spacing: 2

                    Repeater {
                        model: page.slashCommands

                        Rectangle {
                            required property var modelData
                            width: parent.width
                            height: 32
                            radius: 8
                            color: cmdArea.containsMouse ? page.colors.raised : "transparent"

                            Row {
                                x: 10
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 10
                                Text {
                                    width: 66
                                    text: modelData.cmd
                                    color: page.colors.text
                                    font.pixelSize: Math.round(11 * appSettings.fontScale)
                                    textFormat: Text.PlainText
                                }
                                Text {
                                    text: modelData.hint
                                    color: page.colors.muted
                                    font.pixelSize: Math.round(11 * appSettings.fontScale)
                                    textFormat: Text.PlainText
                                }
                            }
                            MouseArea {
                                id: cmdArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (modelData.instant) {
                                        input.text = ""
                                        page.send(modelData.cmd, "")
                                    } else {
                                        input.text = modelData.cmd + " "
                                        input.forceActiveFocus()
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // Attachment picker; the CLI gets the names once paths are wired.
            Rectangle {
                visible: page.attachOpen
                anchors.left: composer.left
                anchors.bottom: composer.top
                anchors.bottomMargin: 6
                width: 300
                height: attachColumn.height + 16
                radius: 12
                color: page.colors.background
                border.width: 1
                border.color: page.colors.border
                z: 10

                Column {
                    id: attachColumn
                    x: 8
                    y: 8
                    width: parent.width - 16
                    spacing: 2

                    Repeater {
                        model: page.attachable

                        Rectangle {
                            required property var modelData
                            width: parent.width
                            height: 34
                            radius: 8
                            color: fileArea.containsMouse ? page.colors.raised : "transparent"

                            Text {
                                x: 10
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width - 80
                                text: modelData.name
                                color: page.colors.text
                                font.pixelSize: Math.round(11 * appSettings.fontScale)
                                elide: Text.ElideRight
                                textFormat: Text.PlainText
                            }
                            Text {
                                anchors.right: parent.right
                                anchors.rightMargin: 12
                                anchors.verticalCenter: parent.verticalCenter
                                text: page.pending.indexOf(modelData.name) >= 0 ? "✓" : modelData.size
                                color: page.pending.indexOf(modelData.name) >= 0 ? page.colors.accent : page.colors.muted
                                font.pixelSize: Math.round(10 * appSettings.fontScale)
                            }
                            MouseArea {
                                id: fileArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: page.toggleAttachment(modelData.name)
                            }
                        }
                    }
                }
            }

            Text {
                anchors.top: composer.bottom
                anchors.left: composer.left
                anchors.topMargin: 7
                width: composer.width
                text: page.voiceNotice ? qsTr("Voice input is not wired yet — the mic lands with the capture step")
                                       : page.settings.enterToSend ? qsTr("Enter to send · Shift+Enter for a new line")
                                                                   : qsTr("Ctrl+Enter to send")
                color: page.voiceNotice ? page.colors.accent : page.colors.muted
                font.pixelSize: Math.round(11 * appSettings.fontScale)
                textFormat: Text.PlainText
            }
        }
    }

    // ------------------------------------------------------- model picker
    Popup {
        id: modelPopup
        width: 268
        x: page.width - width - 22
        y: 54
        padding: 8
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

        background: Rectangle {
            radius: 12
            color: page.colors.raised
            border.color: page.colors.border
            border.width: 1
        }

        contentItem: Column {
            spacing: 2

            Repeater {
                model: [
                    { name: "opencode", tier: "free", models: ["opencode/grok-code"] },
                    { name: "claude", tier: "subscription", models: ["sonnet-4", "opus-4"] },
                    { name: "codex", tier: "subscription", models: ["gpt-5-codex", "o4-mini"] }
                ]

                Column {
                    id: agentSection
                    required property var modelData
                    readonly property string agentName: modelData.name
                    width: parent.width
                    spacing: 1

                    Item {
                        width: agentSection.width
                        height: agentLabel.implicitHeight + 9

                        Text {
                            id: agentLabel
                            x: 8
                            y: 6
                            text: agentSection.modelData.name + "  ·  " + agentSection.modelData.tier
                            color: page.colors.muted
                            font.pixelSize: Math.round(10 * appSettings.fontScale)
                            textFormat: Text.PlainText
                        }
                    }

                    Repeater {
                        model: agentSection.modelData.models

                        Rectangle {
                            required property string modelData
                            width: agentSection.width
                            height: 28
                            radius: 7
                            color: rowArea.containsMouse ? page.colors.surface : "transparent"

                            Text {
                                anchors.left: parent.left
                                anchors.leftMargin: 8
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData
                                color: page.colors.text
                                font.pixelSize: Math.round(12 * appSettings.fontScale)
                                textFormat: Text.PlainText
                            }
                            Text {
                                visible: page.settings.agent === agentSection.agentName
                                         && page.settings.model === modelData
                                anchors.right: parent.right
                                anchors.rightMargin: 8
                                anchors.verticalCenter: parent.verticalCenter
                                text: "✓"
                                color: page.colors.accent
                                font.pixelSize: Math.round(11 * appSettings.fontScale)
                            }
                            MouseArea {
                                id: rowArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    page.settings.agent = agentSection.agentName
                                    page.settings.model = modelData
                                    modelPopup.close()
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
