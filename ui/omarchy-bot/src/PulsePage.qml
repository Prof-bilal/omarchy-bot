import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "components"

// Pulse: what the crew noticed and is doing right now. This is the daily
// surface; the weekly Brief is where the thinking is judged.
Item {
    id: page

    property var colors
    // Mirrors settings.onboarded; the wizard itself lives in Main so it can
    // also open on first launch and from Settings.
    property bool setupDone: false
    property var settings

    signal requestSetup()
    property string captured: ""
    property int captureCount: 0

    property var themes: [
        { title: "Your review loop is the bottleneck", body: "Three of your last five merges waited on the same 10:00 review. Mechanics finish at night, you review at noon.", sources: ["git", "sessions"], tone: "blue" },
        { title: "The ledger keeps retrying blind", body: "Four rate-limit hits this week came from a writer with no backoff. A retry policy is a one-file change.", sources: ["git", "runs"], tone: "orange" },
        { title: "Nobody reads the release notes", body: "Posts shipped two Fridays in a row with no open. The changelog line that got clicked was the demo gif.", sources: ["browser", "blog"], tone: "magenta" }
    ]

    property var running: [
        { bot: "Mechanic", kind: "mechanic", tone: "orange", task: "Fix test_order_total in web-app", progress: 0.62 },
        { bot: "Designer", kind: "designer", tone: "magenta", task: "3 variants for the onboarding step", progress: 0.35 }
    ]

    function capture() {
        if (captured.trim().length === 0)
            return
        captureCount = captureCount + 1
        captured = ""
        captureInput.text = ""
    }

    // --------------------------------------------------------------- layout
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
                        text: qsTr("Tuesday 8 Dec · last capture 12m ago · next brief in 4 days")
                        color: page.colors.muted
                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                        textFormat: Text.PlainText
                    }
                }

                Row {
                    spacing: 6
                    Rectangle {
                        width: 6
                        height: 6
                        radius: 3
                        anchors.verticalCenter: parent.verticalCenter
                        color: page.colors.green
                    }
                    Text {
                        text: qsTr("watching quietly")
                        color: page.colors.muted
                        font.pixelSize: Math.round(11 * appSettings.fontScale)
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
            contentWidth: availableWidth
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: 28
            Layout.rightMargin: 22
            Layout.topMargin: 16
            Layout.bottomMargin: 22
            clip: true
            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

            Column {
                width: parent.width
                spacing: 14

                // setup banner
                Rectangle {
                    visible: !page.setupDone
                    width: parent.width
                    height: 64
                    radius: 14
                    color: page.colors.surface
                    border.width: 1
                    border.color: page.colors.border

                    Column {
                        x: 16
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 3
                        Text {
                            text: qsTr("Finish setup · 2 of 4 done")
                            color: page.colors.text
                            font.pixelSize: Math.round(13 * appSettings.fontScale)
                            font.weight: Font.DemiBold
                        }
                        Text {
                            text: qsTr("Detect your agents, choose what it can read, hire a starter crew.")
                            color: page.colors.muted
                            font.pixelSize: Math.round(11 * appSettings.fontScale)
                            textFormat: Text.PlainText
                        }
                    }

                    Rectangle {
                        anchors.right: parent.right
                        anchors.rightMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        width: setupText.implicitWidth + 28
                        height: 32
                        radius: 16
                        color: setupArea.containsMouse ? page.colors.raised : "transparent"
                        border.width: 1
                        border.color: page.colors.accent

                        Text {
                            id: setupText
                            anchors.centerIn: parent
                            text: qsTr("Finish setup")
                            color: page.colors.text
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                        }
                        MouseArea {
                            id: setupArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.requestSetup()
                        }
                    }
                }

                // capture
                Rectangle {
                    width: parent.width
                    height: 52
                    radius: 14
                    color: page.colors.surface
                    border.width: 1
                    border.color: captureInput.activeFocus ? page.colors.accent : page.colors.border

                    Text {
                        x: 16
                        anchors.verticalCenter: parent.verticalCenter
                        text: "＋"
                        color: page.colors.muted
                        font.pixelSize: Math.round(14 * appSettings.fontScale)
                    }
                    TextInput {
                        id: captureInput
                        x: 40
                        width: parent.width - 180
                        anchors.verticalCenter: parent.verticalCenter
                        color: page.colors.text
                        selectionColor: page.colors.accent
                        selectedTextColor: page.colors.accentText
                        font.pixelSize: Math.round(13 * appSettings.fontScale)
                        clip: true
                        selectByMouse: true
                        onTextChanged: page.captured = text
                        onAccepted: page.capture()
                    }
                    Text {
                        x: 40
                        anchors.verticalCenter: parent.verticalCenter
                        visible: captureInput.text.length === 0
                        text: qsTr("Capture a thought — it becomes material for the brief")
                        color: page.colors.muted
                        font.pixelSize: Math.round(12 * appSettings.fontScale)
                    }
                    Text {
                        visible: page.captureCount > 0
                        anchors.right: captureButton.left
                        anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        text: page.captureCount + qsTr(" captured")
                        color: page.colors.green
                        font.pixelSize: Math.round(10 * appSettings.fontScale)
                    }
                    Rectangle {
                        id: captureButton
                        anchors.right: parent.right
                        anchors.rightMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        width: 76
                        height: 32
                        radius: 16
                        color: page.colors.accent

                        Text {
                            anchors.centerIn: parent
                            text: qsTr("Capture")
                            color: page.colors.accentText
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.capture()
                        }
                    }
                }

                // stats
                Row {
                    width: parent.width
                    spacing: 12

                    Repeater {
                        model: [
                            { k: qsTr("THEMES NOTICED"), v: "3", d: qsTr("since yesterday"), tone: "blue" },
                            { k: qsTr("RUNS VERIFIED"), v: "6", d: qsTr("all with evidence"), tone: "green" },
                            { k: qsTr("WAITING ON YOU"), v: "6", d: qsTr("1 merge, 4 sends"), tone: "yellow" }
                        ]

                        Rectangle {
                            required property var modelData
                            width: (parent.width - 24) / 3
                            height: 74
                            radius: 14
                            color: page.colors.surface
                            border.width: 1
                            border.color: page.colors.border

                            Column {
                                x: 14
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 2
                                Text {
                                    text: modelData.k
                                    color: page.colors.muted
                                    font.pixelSize: Math.round(9 * appSettings.fontScale)
                                    font.letterSpacing: 1
                                }
                                Text {
                                    text: modelData.v
                                    color: page.colors[modelData.tone]
                                    font.pixelSize: Math.round(20 * appSettings.fontScale)
                                    font.weight: Font.DemiBold
                                }
                                Text {
                                    text: modelData.d
                                    color: page.colors.muted
                                    font.pixelSize: Math.round(10 * appSettings.fontScale)
                                    textFormat: Text.PlainText
                                }
                            }
                        }
                    }
                }

                Row {
                    width: parent.width
                    spacing: 14

                    Column {
                        width: parent.width - 274
                        spacing: 10

                        SectionLabel {
                            colors: page.colors
                            title: qsTr("WHAT IT NOTICED")
                        }

                        Repeater {
                            model: page.themes

                            Rectangle {
                                required property var modelData
                                width: parent.width
                                height: 106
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
                                    font.pixelSize: Math.round(13 * appSettings.fontScale)
                                    font.weight: Font.DemiBold
                                    elide: Text.ElideRight
                                    textFormat: Text.PlainText
                                }
                                Text {
                                    x: 14
                                    y: 36
                                    width: parent.width - 28
                                    height: 44
                                    text: modelData.body
                                    color: page.colors.text
                                    opacity: 0.78
                                    font.pixelSize: Math.round(11 * appSettings.fontScale)
                                    wrapMode: Text.WordWrap
                                    elide: Text.ElideRight
                                    textFormat: Text.PlainText
                                }
                                Row {
                                    x: 14
                                    y: 84
                                    spacing: 5

                                    Repeater {
                                        model: modelData.sources

                                        Rectangle {
                                            required property string modelData
                                            width: sourceText.implicitWidth + 14
                                            height: 18
                                            radius: 9
                                            color: "transparent"
                                            border.width: 1
                                            border.color: page.colors.border

                                            Text {
                                                id: sourceText
                                                anchors.centerIn: parent
                                                text: modelData
                                                color: page.colors.muted
                                                font.pixelSize: Math.round(9 * appSettings.fontScale)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Column {
                        width: 260
                        spacing: 10

                        SectionLabel {
                            colors: page.colors
                            title: qsTr("RUNNING NOW")
                        }

                        Repeater {
                            model: page.running

                            Rectangle {
                                required property var modelData
                                width: parent.width
                                height: 74
                                radius: 14
                                color: page.colors.surface
                                border.width: 1
                                border.color: page.colors.border

                                BotAvatar {
                                    x: 12
                                    y: 12
                                    size: 26
                                    kind: modelData.kind
                                    tone: page.colors[modelData.tone]
                                    colors: page.colors
                                    state: "working"
                                }
                                Text {
                                    x: 46
                                    y: 13
                                    width: parent.width - 58
                                    text: modelData.task
                                    color: page.colors.text
                                    font.pixelSize: Math.round(11 * appSettings.fontScale)
                                    elide: Text.ElideRight
                                    textFormat: Text.PlainText
                                }
                                Text {
                                    x: 46
                                    y: 30
                                    text: modelData.bot
                                    color: page.colors.muted
                                    font.pixelSize: Math.round(10 * appSettings.fontScale)
                                }
                                Rectangle {
                                    x: 12
                                    y: 56
                                    width: parent.width - 24
                                    height: 3
                                    radius: 1.5
                                    color: page.colors.raised

                                    Rectangle {
                                        width: parent.width * modelData.progress
                                        height: parent.height
                                        radius: 1.5
                                        color: page.colors.accent
                                    }
                                }
                            }
                        }

                        SectionLabel {
                            colors: page.colors
                            title: qsTr("NEXT BRIEF")
                        }

                        Rectangle {
                            width: parent.width
                            height: 148
                            radius: 14
                            color: page.colors.surface
                            border.width: 1
                            border.color: page.colors.border

                            Text {
                                x: 14
                                y: 12
                                text: qsTr("Sunday 06:00 · in 4d")
                                color: page.colors.text
                                font.pixelSize: Math.round(12 * appSettings.fontScale)
                                font.weight: Font.DemiBold
                            }
                            Column {
                                x: 14
                                y: 36
                                width: parent.width - 28
                                spacing: 6

                                Repeater {
                                    model: [
                                        qsTr("4 ideas researched, 1 verified"),
                                        qsTr("2 projects strengthened"),
                                        qsTr("1 thing worth marketing")
                                    ]

                                    Row {
                                        required property string modelData
                                        spacing: 6
                                        Text {
                                            text: "·"
                                            color: page.colors.muted
                                            font.pixelSize: Math.round(11 * appSettings.fontScale)
                                        }
                                        Text {
                                            text: modelData
                                            color: page.colors.muted
                                            font.pixelSize: Math.round(11 * appSettings.fontScale)
                                            textFormat: Text.PlainText
                                        }
                                    }
                                }
                            }
                            Rectangle {
                                x: 14
                                y: 112
                                width: parent.width - 28
                                height: 26
                                radius: 13
                                color: "transparent"
                                border.width: 1
                                border.color: page.colors.border

                                Text {
                                    anchors.centerIn: parent
                                    text: qsTr("Open last brief")
                                    color: page.colors.text
                                    font.pixelSize: Math.round(11 * appSettings.fontScale)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
