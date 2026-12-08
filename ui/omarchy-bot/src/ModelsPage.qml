import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "components"

// Models: which subscription CLI does what, how much headroom is left, and when
// the crew is allowed to escalate to the stronger (paid) tier.
Item {
    id: page

    property var colors
    property int escalation: 2

    property var agents: [
        { name: "Claude Code", cmd: "claude -p", version: "2.1.4", state: qsTr("signed in"),
          model: "sonnet-4", tier: 1, used: 0.42, runs: 28, limit: qsTr("resets 18:00") },
        { name: "Codex CLI", cmd: "codex exec", version: "0.9.1", state: qsTr("signed in"),
          model: "gpt-5-codex", tier: 2, used: 0.71, runs: 12, limit: qsTr("cooldown until 14:20") },
        { name: "OpenCode", cmd: "opencode run", version: "1.2.0", state: qsTr("signed in"),
          model: "qwen3-coder", tier: 1, used: 0.18, runs: 6, limit: qsTr("free tier") }
    ]

    property var routing: [
        { task: qsTr("Fixes and refactors"), tier1: "opencode · qwen3-coder", tier2: "codex · gpt-5-codex" },
        { task: qsTr("Review, planning, brief"), tier1: "claude · sonnet-4", tier2: "claude · opus-4" },
        { task: qsTr("Research and reading"), tier1: "claude · sonnet-4", tier2: "claude · opus-4" },
        { task: qsTr("Captions and media copy"), tier1: "claude · sonnet-4", tier2: "codex · gpt-5-codex" }
    ]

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
                        text: qsTr("3 agents detected · uses your CLI sessions · no raw API keys")
                        color: page.colors.muted
                        font.pixelSize: 11
                        textFormat: Text.PlainText
                    }
                }

                Rectangle {
                    width: detectRow.implicitWidth + 22
                    height: 30
                    radius: 15
                    color: detectArea.containsMouse ? page.colors.raised : "transparent"
                    border.width: 1
                    border.color: page.colors.border

                    Row {
                        id: detectRow
                        anchors.centerIn: parent
                        spacing: 6
                        Text {
                            text: "↻"
                            color: page.colors.muted
                            font.pixelSize: 12
                        }
                        Text {
                            text: qsTr("Detect again")
                            color: page.colors.text
                            font.pixelSize: 12
                        }
                    }
                    MouseArea {
                        id: detectArea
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

        ScrollView {
            id: modelsView
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: 28
            Layout.rightMargin: 22
            Layout.topMargin: 16
            Layout.bottomMargin: 22
            clip: true
            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

            Column {
                width: modelsView.availableWidth
                spacing: 16

                SectionLabel {
                    colors: page.colors
                    title: qsTr("AGENTS")
                }

                Flow {
                    id: agentFlow
                    width: parent.width
                    spacing: 12

                    // Three agents side by side, two once the window is narrow.
                    readonly property int columns: width < 760 ? 2 : 3

                    Repeater {
                        model: page.agents

                        Rectangle {
                            required property var modelData
                            width: Math.floor((agentFlow.width - (agentFlow.columns - 1) * 12) / agentFlow.columns)
                            height: 148
                            radius: 14
                            color: page.colors.surface
                            border.width: 1
                            border.color: page.colors.border

                            Text {
                                x: 14
                                y: 14
                                text: modelData.name
                                color: page.colors.text
                                font.pixelSize: 13
                                font.weight: Font.DemiBold
                            }
                            Text {
                                x: 14
                                y: 32
                                text: modelData.cmd + " · v" + modelData.version
                                color: page.colors.muted
                                font.pixelSize: 9
                            }

                            Row {
                                x: 14
                                y: 52
                                spacing: 5
                                Rectangle {
                                    width: 6
                                    height: 6
                                    radius: 3
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: page.colors.green
                                }
                                Text {
                                    text: modelData.state
                                    color: page.colors.green
                                    font.pixelSize: 10
                                }
                            }

                            Text {
                                x: 14
                                y: 74
                                text: modelData.model + qsTr(" · tier ") + modelData.tier
                                color: page.colors.text
                                opacity: 0.85
                                font.pixelSize: 11
                                textFormat: Text.PlainText
                            }

                            Rectangle {
                                x: 14
                                y: 98
                                width: parent.width - 28
                                height: 4
                                radius: 2
                                color: page.colors.raised

                                Rectangle {
                                    width: parent.width * modelData.used
                                    height: parent.height
                                    radius: 2
                                    color: modelData.used > 0.65 ? page.colors.yellow : page.colors.green
                                }
                            }

                            Text {
                                x: 14
                                y: 108
                                text: Math.round(modelData.used * 100) + qsTr("% of quota · ") + modelData.limit
                                color: page.colors.muted
                                font.pixelSize: 9
                                textFormat: Text.PlainText
                            }

                            Text {
                                x: 14
                                y: 124
                                text: modelData.runs + qsTr(" runs this week")
                                color: page.colors.muted
                                font.pixelSize: 9
                            }
                        }
                    }
                }

                SectionLabel {
                    colors: page.colors
                    title: qsTr("ROUTING")
                }

                Rectangle {
                    width: parent.width
                    height: 30 + page.routing.length * 34
                    radius: 14
                    color: page.colors.surface
                    border.width: 1
                    border.color: page.colors.border

                    Row {
                        x: 16
                        y: 10
                        width: parent.width - 32
                        spacing: 0

                        Text {
                            width: parent.width * 0.34
                            text: qsTr("TASK")
                            color: page.colors.muted
                            font.pixelSize: 9
                            font.letterSpacing: 1
                        }
                        Text {
                            width: parent.width * 0.33
                            text: qsTr("TIER 1 · FREE")
                            color: page.colors.muted
                            font.pixelSize: 9
                            font.letterSpacing: 1
                        }
                        Text {
                            width: parent.width * 0.33
                            text: qsTr("TIER 2 · AFTER ESCALATION")
                            color: page.colors.muted
                            font.pixelSize: 9
                            font.letterSpacing: 1
                        }
                    }

                    Column {
                        x: 16
                        y: 30
                        width: parent.width - 32

                        Repeater {
                            model: page.routing

                            Item {
                                required property var modelData
                                width: parent.width
                                height: 34

                                Rectangle {
                                    anchors.bottom: parent.bottom
                                    width: parent.width
                                    height: 1
                                    color: page.colors.border
                                    opacity: 0.6
                                }
                                Text {
                                    width: parent.width * 0.34
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modelData.task
                                    color: page.colors.text
                                    font.pixelSize: 11
                                    textFormat: Text.PlainText
                                }
                                Text {
                                    x: parent.width * 0.34
                                    width: parent.width * 0.33
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modelData.tier1
                                    color: page.colors.muted
                                    font.pixelSize: 11
                                    textFormat: Text.PlainText
                                }
                                Text {
                                    x: parent.width * 0.67
                                    width: parent.width * 0.33
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modelData.tier2
                                    color: page.colors.text
                                    opacity: 0.7
                                    font.pixelSize: 11
                                    textFormat: Text.PlainText
                                }
                            }
                        }
                    }
                }

                SectionLabel {
                    colors: page.colors
                    title: qsTr("ESCALATION")
                }

                Rectangle {
                    width: parent.width
                    height: 76
                    radius: 14
                    color: page.colors.surface
                    border.width: 1
                    border.color: page.colors.border

                    Text {
                        x: 16
                        y: 14
                        text: qsTr("Escalate to tier 2 after")
                        color: page.colors.text
                        font.pixelSize: 12
                    }
                    Row {
                        x: 16
                        y: 36
                        spacing: 6

                        Repeater {
                            model: [1, 2, 3]

                            Rectangle {
                                required property int modelData
                                width: 30
                                height: 26
                                radius: 13
                                color: page.escalation === modelData ? page.colors.accent : "transparent"
                                border.width: 1
                                border.color: page.escalation === modelData ? page.colors.accent : page.colors.border

                                Text {
                                    anchors.centerIn: parent
                                    text: modelData
                                    color: page.escalation === modelData ? page.colors.accentText : page.colors.muted
                                    font.pixelSize: 11
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: page.escalation = modelData
                                }
                            }
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: qsTr("failed tier-1 attempts, or on partial progress")
                            color: page.colors.muted
                            font.pixelSize: 10
                            textFormat: Text.PlainText
                        }
                    }
                }
            }
        }
    }
}
