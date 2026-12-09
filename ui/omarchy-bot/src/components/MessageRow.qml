import QtQuick
import QtQuick.Layouts

// One message: the user as a right-aligned bubble, the assistant as a dot and
// full-width prose, with an optional code card, attachment chips or a run card.
Item {
    id: row

    property string sender: "assistant"
    property string body: ""
    property string code: ""
    property string agent: "claude"
    property string kind: "text"          // text | run
    property string attachments: ""       // comma-separated file names
    property string runTask: ""
    property string runState: ""
    property string runChecks: ""
    property string runWorktree: ""
    property var colors
    property real fontScale: 1

    readonly property bool mine: sender === "user"
    readonly property var attachmentList: attachments.length > 0 ? attachments.split(",") : []
    readonly property color stateColor: runState === "verified" ? colors.green
                                       : runState === "failed" ? colors.red
                                       : runState === "running" ? colors.blue
                                       : colors.muted

    implicitHeight: mine ? userColumn.height : assistant.implicitHeight

    Column {
        id: userColumn
        visible: row.mine
        anchors.right: parent.right
        width: Math.min(parent.width * 0.72, Math.max(220, parent.width * 0.72))
        spacing: 6

        Rectangle {
            id: bubble
            width: parent.width
            height: bubbleText.implicitHeight + 18
            radius: 14
            color: row.colors.raised
            border.color: row.colors.border
            border.width: 1

            Text {
                id: bubbleText
                anchors.fill: parent
                anchors.margins: 9
                text: row.body
                color: row.colors.text
                font.pixelSize: Math.round(14 * row.fontScale)
                wrapMode: Text.WordWrap
                textFormat: Text.PlainText
            }
        }

        Flow {
            width: parent.width
            spacing: 4
            layoutDirection: Qt.RightToLeft

            Repeater {
                model: row.attachmentList

                Rectangle {
                    required property string modelData
                    width: chipText.implicitWidth + 24
                    height: 22
                    radius: 11
                    color: "transparent"
                    border.width: 1
                    border.color: row.colors.border

                    Row {
                        anchors.centerIn: parent
                        spacing: 5
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "▤"
                            color: row.colors.muted
                            font.pixelSize: Math.round(9 * appSettings.fontScale)
                        }
                        Text {
                            id: chipText
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData
                            color: row.colors.muted
                            font.pixelSize: Math.round(10 * appSettings.fontScale)
                            textFormat: Text.PlainText
                        }
                    }
                }
            }
        }
    }

    Column {
        id: assistant
        visible: !row.mine
        width: Math.min(row.width - 24, 680)
        spacing: 10

        Item {
            width: parent.width
            height: Math.max(22, bodyText.height)

            AgentAvatar {
                size: 22
                agent: row.agent
                colors: row.colors
            }
            Text {
                id: bodyText
                x: 32
                width: parent.width - 32
                text: row.body
                color: row.colors.text
                font.pixelSize: Math.round(14 * row.fontScale)
                lineHeight: 1.35
                wrapMode: Text.WordWrap
                textFormat: Text.PlainText
            }
        }

        CodeCard {
            visible: row.code !== ""
            x: 32
            width: parent.width - 32
            code: row.code
            colors: row.colors
        }

        // A tool call: the run a /run message started.
        Rectangle {
            visible: row.kind === "run"
            x: 32
            width: parent.width - 32
            height: runColumn.height + 24
            radius: 12
            color: row.colors.surface
            border.width: 1
            border.color: row.colors.border

            Column {
                id: runColumn
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.margins: 12
                spacing: 6

                Row {
                    width: parent.width
                    spacing: 6

                    Rectangle {
                        width: 6
                        height: 6
                        radius: 3
                        anchors.verticalCenter: parent.verticalCenter
                        color: row.stateColor
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.runState
                        color: row.stateColor
                        font.pixelSize: Math.round(10 * appSettings.fontScale)
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "· " + row.runWorktree
                        color: row.colors.muted
                        font.pixelSize: Math.round(10 * appSettings.fontScale)
                        textFormat: Text.PlainText
                    }
                }
                Text {
                    width: parent.width
                    text: row.runTask
                    color: row.colors.text
                    font.pixelSize: Math.round(12 * appSettings.fontScale)
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                }
                Text {
                    width: parent.width
                    text: row.runChecks
                    color: row.colors.muted
                    font.pixelSize: Math.round(10 * appSettings.fontScale)
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                }
            }
        }
    }
}
