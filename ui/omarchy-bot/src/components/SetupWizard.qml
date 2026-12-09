import QtQuick
import QtQuick.Layouts

// First-run setup, also reopenable from Settings. Three steps: which CLIs are
// signed in, what the crew may read, and the starter crew. The source choices
// write straight into the persisted settings, so they survive a restart.
Item {
    id: root

    property var colors
    property bool shown: false
    property int step: 0

    signal finished()
    signal closed()

    visible: shown
    z: 80

    function begin() {
        step = 0
        shown = true
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.55)

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.shown = false
                root.closed()
            }
        }
    }

    Rectangle {
        width: 500
        height: 436
        anchors.centerIn: parent
        radius: 18
        color: root.colors.background
        border.width: 1
        border.color: root.colors.border

        MouseArea { anchors.fill: parent }

        Column {
            anchors.fill: parent
            anchors.margins: 22
            spacing: 14

            Item {
                width: parent.width
                height: 34

                Column {
                    spacing: 2
                    Text {
                        text: qsTr("Set up Omarchy Bot")
                        color: root.colors.text
                        font.pixelSize: Math.round(16 * appSettings.fontScale)
                        font.weight: Font.DemiBold
                    }
                    Text {
                        text: qsTr("Step ") + (root.step + 1) + qsTr(" of 3 · ")
                              + (root.step === 0 ? qsTr("agents") : root.step === 1 ? qsTr("sources") : qsTr("starter crew"))
                        color: root.colors.muted
                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                    }
                }

                Rectangle {
                    width: 26
                    height: 26
                    radius: 13
                    anchors.right: parent.right
                    anchors.top: parent.top
                    color: wizardClose.containsMouse ? root.colors.raised : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "✕"
                        color: root.colors.muted
                        font.pixelSize: Math.round(12 * appSettings.fontScale)
                    }
                    MouseArea {
                        id: wizardClose
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.shown = false
                            root.closed()
                        }
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 1
                color: root.colors.border
            }

            Item {
                width: parent.width
                height: 282
                clip: true

                // ------------------------------------------------------ agents
                Column {
                    anchors.fill: parent
                    visible: root.step === 0
                    spacing: 8

                    Text {
                        width: parent.width
                        text: qsTr("These CLIs are already signed in on this machine. Omarchy Bot uses those sessions — no API keys.")
                        color: root.colors.muted
                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                        wrapMode: Text.WordWrap
                        textFormat: Text.PlainText
                    }

                    Repeater {
                        model: [
                            { name: "Claude Code", cmd: "claude -p", ver: "2.1.4" },
                            { name: "Codex CLI", cmd: "codex exec", ver: "0.9.1" },
                            { name: "OpenCode", cmd: "opencode run", ver: "1.2.0" }
                        ]

                        Rectangle {
                            required property var modelData
                            width: parent.width
                            height: 52
                            radius: 10
                            color: root.colors.surface
                            border.width: 1
                            border.color: root.colors.border

                            Column {
                                x: 12
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 2
                                Text {
                                    text: modelData.name
                                    color: root.colors.text
                                    font.pixelSize: Math.round(12 * appSettings.fontScale)
                                }
                                Text {
                                    text: modelData.cmd + " · v" + modelData.ver
                                    color: root.colors.muted
                                    font.pixelSize: Math.round(10 * appSettings.fontScale)
                                }
                            }
                            Row {
                                anchors.right: parent.right
                                anchors.rightMargin: 12
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 5
                                Rectangle {
                                    width: 6
                                    height: 6
                                    radius: 3
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: root.colors.green
                                }
                                Text {
                                    text: qsTr("signed in")
                                    color: root.colors.green
                                    font.pixelSize: Math.round(10 * appSettings.fontScale)
                                }
                            }
                        }
                    }

                    Item { width: 1; height: 2 }

                    Text {
                        width: parent.width
                        text: qsTr("Signed in as abullah · quotas are read from each CLI's own session file.")
                        color: root.colors.muted
                        font.pixelSize: Math.round(10 * appSettings.fontScale)
                        textFormat: Text.PlainText
                    }
                }

                // ----------------------------------------------------- sources
                Column {
                    anchors.fill: parent
                    visible: root.step === 1
                    spacing: 10

                    Text {
                        width: parent.width
                        text: qsTr("Pick what the crew may read. These are the same switches as Settings → Permissions, and they apply to every bot.")
                        color: root.colors.muted
                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                        wrapMode: Text.WordWrap
                        textFormat: Text.PlainText
                    }

                    Item {
                        width: parent.width
                        height: 34
                        Rectangle {
                            x: 0
                            anchors.verticalCenter: parent.verticalCenter
                            width: 16
                            height: 16
                            radius: 5
                            color: root.colors.accent
                            Text {
                                anchors.centerIn: parent
                                text: "✓"
                                color: root.colors.accentText
                                font.pixelSize: Math.round(9 * appSettings.fontScale)
                            }
                        }
                        Text {
                            x: 28
                            anchors.verticalCenter: parent.verticalCenter
                            text: qsTr("Your notes and documents")
                            color: root.colors.text
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                        }
                    }

                    Repeater {
                        model: [
                            { key: "allowWrites", name: qsTr("Project files and git history"), off: qsTr("bots observe, but never write") },
                            { key: "allowNetwork", name: qsTr("Browser history and web research"), off: qsTr("stays local only") },
                            { key: "allowSend", name: qsTr("Email, calendar and sending"), off: qsTr("drafts need your approval") }
                        ]

                        Item {
                            required property var modelData
                            width: parent.width
                            height: 34

                            Rectangle {
                                x: 0
                                anchors.verticalCenter: parent.verticalCenter
                                width: 16
                                height: 16
                                radius: 5
                                color: appSettings[modelData.key] ? root.colors.accent : "transparent"
                                border.width: 1
                                border.color: appSettings[modelData.key] ? root.colors.accent : root.colors.border

                                Text {
                                    visible: appSettings[modelData.key]
                                    anchors.centerIn: parent
                                    text: "✓"
                                    color: root.colors.accentText
                                    font.pixelSize: Math.round(9 * appSettings.fontScale)
                                }
                            }
                            Text {
                                x: 28
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData.name
                                color: root.colors.text
                                font.pixelSize: Math.round(12 * appSettings.fontScale)
                                textFormat: Text.PlainText
                            }
                            Text {
                                visible: !appSettings[modelData.key]
                                x: parent.width - width
                                anchors.verticalCenter: parent.verticalCenter
                                width: Math.min(implicitWidth, 190)
                                horizontalAlignment: Text.AlignRight
                                elide: Text.ElideRight
                                text: modelData.off
                                color: root.colors.muted
                                font.pixelSize: Math.round(10 * appSettings.fontScale)
                                textFormat: Text.PlainText
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: appSettings[modelData.key] = !appSettings[modelData.key]
                            }
                        }
                    }
                }

                // ------------------------------------------------------- crew
                Column {
                    anchors.fill: parent
                    visible: root.step === 2
                    spacing: 8

                    Text {
                        width: parent.width
                        text: qsTr("Three bots to start. They observe first and only propose — nothing leaves this machine without you.")
                        color: root.colors.muted
                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                        wrapMode: Text.WordWrap
                        textFormat: Text.PlainText
                    }

                    Repeater {
                        model: [
                            { name: "Archivist", role: qsTr("Memory and continuity"), kind: "archivist", tone: "cyan" },
                            { name: "Mechanic", role: qsTr("Fixes failing tests"), kind: "mechanic", tone: "orange" },
                            { name: "Researcher", role: qsTr("Prior art and evidence"), kind: "researcher", tone: "blue" }
                        ]

                        Rectangle {
                            required property var modelData
                            width: parent.width
                            height: 56
                            radius: 10
                            color: root.colors.surface
                            border.width: 1
                            border.color: root.colors.border

                            BotAvatar {
                                x: 12
                                y: 14
                                size: 28
                                kind: modelData.kind
                                tone: root.colors[modelData.tone]
                                colors: root.colors
                            }
                            Column {
                                x: 50
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 2
                                Text {
                                    text: modelData.name
                                    color: root.colors.text
                                    font.pixelSize: Math.round(12 * appSettings.fontScale)
                                    font.weight: Font.DemiBold
                                }
                                Text {
                                    text: modelData.role
                                    color: root.colors.muted
                                    font.pixelSize: Math.round(10 * appSettings.fontScale)
                                }
                            }
                            Text {
                                anchors.right: parent.right
                                anchors.rightMargin: 12
                                anchors.verticalCenter: parent.verticalCenter
                                text: "✓"
                                color: root.colors.green
                                font.pixelSize: Math.round(12 * appSettings.fontScale)
                            }
                        }
                    }
                }
            }

            Item {
                width: parent.width
                height: 34

                Rectangle {
                    visible: root.step > 0
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    width: backText.implicitWidth + 24
                    height: 34
                    radius: 17
                    color: backArea.containsMouse ? root.colors.raised : "transparent"
                    border.width: 1
                    border.color: root.colors.border

                    Text {
                        id: backText
                        anchors.centerIn: parent
                        text: qsTr("Back")
                        color: root.colors.text
                        font.pixelSize: Math.round(12 * appSettings.fontScale)
                    }
                    MouseArea {
                        id: backArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.step = root.step - 1
                    }
                }

                Rectangle {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: nextText.implicitWidth + 32
                    height: 34
                    radius: 17
                    color: root.colors.accent

                    Text {
                        id: nextText
                        anchors.centerIn: parent
                        text: root.step === 2 ? qsTr("Start watching") : qsTr("Continue")
                        color: root.colors.accentText
                        font.pixelSize: Math.round(12 * appSettings.fontScale)
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (root.step < 2) {
                                root.step = root.step + 1
                            } else {
                                appSettings.onboarded = true
                                root.shown = false
                                root.finished()
                            }
                        }
                    }
                }
            }
        }
    }
}
