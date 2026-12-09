import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "components"

// Approvals: the one place where a bot's side effect becomes real.
// Every item is a queued action; nothing is sent, published, merged, paid or
// deleted until you say so here.
Item {
    id: page

    property var colors
    property string filter: "All"
    property string openId: ""
    property string decided: ""      // approved | rejected (for the open item)
    property bool approveAllOpen: false

    readonly property int pendingSends: {
        var n = 0
        for (var i = 0; i < items.length; i++)
            if (items[i].cls === "send")
                n++
        return n
    }

    readonly property var filters: ["All", "Send", "Publish", "Merge", "Spend", "Delete"]

    property var items: [
        { id: "ap-1", cls: "send", bot: "Sales", kind: "sales", tone: "green",
          title: "Send 4 outreach emails", target: "12 leads · stripe + crm", when: "2h",
          body: "Hi Maren — saw you shipped the new pricing page. We help teams like yours keep…",
          effect: "4 emails leave your inbox. They can be recalled for 30 seconds only." },
        { id: "ap-2", cls: "send", bot: "Support", kind: "support", tone: "green",
          title: "Reply to 2 support threads", target: "support@omarchy.dev", when: "3h",
          body: "Thanks for the report — the fixture ordering bug is fixed on main and ships…",
          effect: "2 replies are sent from your support address." },
        { id: "ap-3", cls: "publish", bot: "Storyteller", kind: "storyteller", tone: "red",
          title: "Publish the week-49 release post", target: "blog.omarchy.dev", when: "5h",
          body: "This week: a verifier-first loop, plugin connections, and a new crew page…",
          effect: "The post goes live on your public blog and is submitted to RSS." },
        { id: "ap-4", cls: "merge", bot: "Mechanic", kind: "mechanic", tone: "orange",
          title: "Merge exp-41 into main", target: "api-neo · 1 commit", when: "1d",
          body: "+14 −3 in ledger/writer.py, +22 in tests/test_retry.py. Verifier: 6/6 passed.",
          effect: "main moves forward. The worktree is removed after a clean run." },
        { id: "ap-5", cls: "spend", bot: "Video Editor", kind: "video", tone: "red",
          title: "Render the launch clip at 4K", target: "~40 GPU minutes", when: "1d",
          body: "1080p draft is approved. A 4K render costs roughly 40 GPU minutes on your plan.",
          effect: "Uses 40 GPU minutes of your quota; nothing is published." },
        { id: "ap-6", cls: "delete", bot: "Curator", kind: "curator", tone: "orange",
          title: "Delete 6 stale branches", target: "api-neo · older than 90 days", when: "2d",
          body: "archive/v1-auth, spike/inbox, tmp/replay… No unmerged commits in any of them.",
          effect: "Branches are deleted locally and on origin. Recoverable for 30 days." }
    ]

    property var history: []

    function classColor(cls) {
        if (cls === "send")
            return colors.blue
        if (cls === "publish")
            return colors.magenta
        if (cls === "merge")
            return colors.green
        if (cls === "spend")
            return colors.yellow
        return colors.red
    }

    function visibleItems() {
        var out = []
        for (var i = 0; i < items.length; i++) {
            if (filter === "All" || items[i].cls === filter.toLowerCase())
                out.push(items[i])
        }
        return out
    }

    function itemById(id) {
        for (var i = 0; i < items.length; i++)
            if (items[i].id === id)
                return items[i]
        return null
    }

    function approveAllSends() {
        var sends = []
        for (var i = 0; i < items.length; i++)
            if (items[i].cls === "send")
                sends.push(items[i].id)
        for (var j = 0; j < sends.length; j++)
            page.resolve(sends[j], true)
        page.approveAllOpen = false
    }

    function resolve(id, approval) {
        var it = itemById(id)
        if (!it)
            return
        history.push({ title: it.title, bot: it.bot, ok: approval })
        var next = []
        for (var i = 0; i < items.length; i++)
            if (items[i].id !== id)
                next.push(items[i])
        items = next
        openId = ""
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
                        text: page.items.length + qsTr(" waiting · nothing sends, publishes or merges without you")
                        color: page.colors.muted
                        font.pixelSize: Math.round(11 * appSettings.fontScale)
                        textFormat: Text.PlainText
                    }
                }

                Rectangle {
                    visible: page.pendingSends > 0
                    width: approveAllRow.implicitWidth + 22
                    height: 30
                    radius: 15
                    color: approveAllArea.containsMouse ? page.colors.raised : "transparent"
                    border.width: 1
                    border.color: page.colors.border

                    Row {
                        id: approveAllRow
                        anchors.centerIn: parent
                        spacing: 6
                        Text {
                            text: "✓"
                            color: page.colors.muted
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                        }
                        Text {
                            text: qsTr("Approve all sends")
                            color: page.colors.text
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                        }
                    }
                    MouseArea {
                        id: approveAllArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: page.approveAllOpen = true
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
            id: approvalsView
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: 28
            Layout.rightMargin: 22
            Layout.topMargin: 14
            Layout.bottomMargin: 22
            clip: true
            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

            Column {
                width: approvalsView.availableWidth
                spacing: 8

                Repeater {
                    model: page.visibleItems()

                    Rectangle {
                        id: approvalRow
                        required property var modelData

                        width: parent.width
                        height: 82
                        radius: 12
                        color: page.colors.surface
                        border.width: 1
                        border.color: rowArea.containsMouse ? page.colors.accent : page.colors.border

                        Rectangle {
                            x: 14
                            y: 16
                            width: classText.implicitWidth + 14
                            height: 20
                            radius: 10
                            color: Qt.rgba(page.classColor(modelData.cls).r,
                                           page.classColor(modelData.cls).g,
                                           page.classColor(modelData.cls).b, 0.16)
                            border.width: 1
                            border.color: Qt.rgba(page.classColor(modelData.cls).r,
                                                  page.classColor(modelData.cls).g,
                                                  page.classColor(modelData.cls).b, 0.5)

                            Text {
                                id: classText
                                anchors.centerIn: parent
                                text: modelData.cls.toUpperCase()
                                color: page.classColor(modelData.cls)
                                font.pixelSize: Math.round(9 * appSettings.fontScale)
                                font.letterSpacing: 0.6
                            }
                        }

                        Text {
                            x: 14
                            y: 42
                            width: parent.width - 200
                            text: modelData.title
                            color: page.colors.text
                            font.pixelSize: Math.round(13 * appSettings.fontScale)
                            elide: Text.ElideRight
                            textFormat: Text.PlainText
                        }
                        Text {
                            x: 14
                            y: 61
                            width: parent.width - 200
                            text: modelData.bot + " · " + modelData.target
                            color: page.colors.muted
                            font.pixelSize: Math.round(10 * appSettings.fontScale)
                            elide: Text.ElideRight
                            textFormat: Text.PlainText
                        }

                        Text {
                            anchors.right: parent.right
                            anchors.rightMargin: 16
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.when
                            color: page.colors.muted
                            font.pixelSize: Math.round(10 * appSettings.fontScale)
                        }

                        MouseArea {
                            id: rowArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.openId = modelData.id
                        }
                    }
                }

                Item { width: 1; height: 6 }

                SectionLabel {
                    visible: page.history.length > 0
                    colors: page.colors
                    title: qsTr("DECIDED TODAY")
                }

                Repeater {
                    model: page.history

                    Row {
                        required property var modelData
                        width: parent.width
                        spacing: 8

                        Text {
                            text: modelData.ok ? "✓" : "✕"
                            color: modelData.ok ? page.colors.green : page.colors.red
                            font.pixelSize: Math.round(11 * appSettings.fontScale)
                        }
                        Text {
                            text: modelData.title + " · " + modelData.bot
                            color: page.colors.muted
                            font.pixelSize: Math.round(11 * appSettings.fontScale)
                            textFormat: Text.PlainText
                        }
                    }
                }
            }
        }
    }

    // ------------------------------------------------------------- dialog
    Rectangle {
        anchors.fill: parent
        z: 50
        visible: page.openId !== ""
        color: Qt.rgba(0, 0, 0, 0.55)

        MouseArea {
            anchors.fill: parent
            onClicked: page.openId = ""
        }

        Rectangle {
            width: 500
            height: 372
            anchors.centerIn: parent
            radius: 18
            color: page.colors.background
            border.width: 1
            border.color: page.colors.border

            MouseArea { anchors.fill: parent }

            Column {
                anchors.fill: parent
                anchors.margins: 22
                spacing: 12

                Item {
                    width: parent.width
                    height: 34

                    Row {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 8

                        Rectangle {
                            width: 6
                            height: 6
                            radius: 3
                            anchors.verticalCenter: parent.verticalCenter
                            color: page.openId !== "" ? page.classColor(page.itemById(page.openId).cls) : page.colors.muted
                        }
                        Text {
                            text: page.openId !== "" ? page.itemById(page.openId).cls.toUpperCase() : ""
                            color: page.colors.muted
                            font.pixelSize: Math.round(10 * appSettings.fontScale)
                            font.letterSpacing: 1
                        }
                    }

                    Rectangle {
                        width: 26
                        height: 26
                        radius: 13
                        anchors.right: parent.right
                        anchors.top: parent.top
                        color: approvalClose.containsMouse ? page.colors.raised : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: "✕"
                            color: page.colors.muted
                            font.pixelSize: Math.round(12 * appSettings.fontScale)
                        }
                        MouseArea {
                            id: approvalClose
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.openId = ""
                        }
                    }
                }

                Text {
                    width: parent.width
                    text: page.openId !== "" ? page.itemById(page.openId).title : ""
                    color: page.colors.text
                    font.pixelSize: Math.round(17 * appSettings.fontScale)
                    font.weight: Font.DemiBold
                    wrapMode: Text.WordWrap
                    textFormat: Text.PlainText
                }
                Text {
                    width: parent.width
                    text: page.openId !== "" ? page.itemById(page.openId).bot + " · "
                                               + page.itemById(page.openId).target : ""
                    color: page.colors.muted
                    font.pixelSize: Math.round(11 * appSettings.fontScale)
                    textFormat: Text.PlainText
                }

                Rectangle {
                    width: parent.width
                    height: 1
                    color: page.colors.border
                }

                SectionLabel {
                    colors: page.colors
                    title: qsTr("WHAT WILL HAPPEN")
                }
                Text {
                    width: parent.width
                    text: page.openId !== "" ? page.itemById(page.openId).effect : ""
                    color: page.colors.text
                    opacity: 0.85
                    font.pixelSize: Math.round(12 * appSettings.fontScale)
                    wrapMode: Text.WordWrap
                    textFormat: Text.PlainText
                }

                SectionLabel {
                    colors: page.colors
                    title: qsTr("PREVIEW")
                }
                Rectangle {
                    width: parent.width
                    height: 84
                    radius: 10
                    color: page.colors.surface
                    border.width: 1
                    border.color: page.colors.border

                    Text {
                        anchors.fill: parent
                        anchors.margins: 12
                        text: page.openId !== "" ? page.itemById(page.openId).body : ""
                        color: page.colors.muted
                        font.pixelSize: Math.round(12 * appSettings.fontScale)
                        wrapMode: Text.WordWrap
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                    }
                }

                Item { width: 1; height: 2 }

                Item {
                    width: parent.width
                    height: 34

                    Row {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 8

                        Rectangle {
                            width: rejectText.implicitWidth + 26
                            height: 34
                            radius: 17
                            color: rejectArea.containsMouse ? page.colors.raised : "transparent"
                            border.width: 1
                            border.color: rejectArea.containsMouse ? page.colors.red : page.colors.border

                            Text {
                                id: rejectText
                                anchors.centerIn: parent
                                text: qsTr("Reject")
                                color: rejectArea.containsMouse ? page.colors.red : page.colors.text
                                font.pixelSize: Math.round(12 * appSettings.fontScale)
                            }
                            MouseArea {
                                id: rejectArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: page.resolve(page.openId, false)
                            }
                        }

                        Rectangle {
                            width: approveText.implicitWidth + 32
                            height: 34
                            radius: 17
                            color: page.colors.accent

                            Text {
                                id: approveText
                                anchors.centerIn: parent
                                text: qsTr("Approve")
                                color: page.colors.accentText
                                font.pixelSize: Math.round(12 * appSettings.fontScale)
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: page.resolve(page.openId, true)
                            }
                        }
                    }
                }
            }
        }
    }

    // ------------------------------------------------ approve all sends
    // A bulk send is the one place where a single click fires several side
    // effects, so it asks first and lists what is about to leave.
    Rectangle {
        anchors.fill: parent
        z: 60
        visible: page.approveAllOpen
        color: Qt.rgba(0, 0, 0, 0.55)

        MouseArea {
            anchors.fill: parent
            onClicked: page.approveAllOpen = false
        }

        Rectangle {
            width: 440
            height: approveBody.implicitHeight + 44
            anchors.centerIn: parent
            radius: 18
            color: page.colors.background
            border.width: 1
            border.color: page.colors.border

            MouseArea { anchors.fill: parent }

            Column {
                id: approveBody
                anchors.fill: parent
                anchors.margins: 22
                spacing: 12

                Text {
                    width: parent.width
                    text: qsTr("Approve ") + page.pendingSends
                          + (page.pendingSends === 1 ? qsTr(" send?") : qsTr(" sends?"))
                    color: page.colors.text
                    font.pixelSize: Math.round(16 * appSettings.fontScale)
                    font.weight: Font.DemiBold
                    textFormat: Text.PlainText
                }

                Text {
                    width: parent.width
                    text: qsTr("They leave your inbox immediately, and one click covers all of them. This is the only step in the app that acts without a second look.")
                    color: page.colors.muted
                    font.pixelSize: Math.round(11 * appSettings.fontScale)
                    wrapMode: Text.WordWrap
                    textFormat: Text.PlainText
                }

                Column {
                    width: parent.width
                    spacing: 6

                    Repeater {
                        model: page.items

                        Item {
                            required property var modelData
                            width: parent.width
                            height: modelData.cls === "send" ? 26 : 0
                            visible: modelData.cls === "send"

                            Rectangle {
                                width: 6
                                height: 6
                                radius: 3
                                x: 2
                                anchors.verticalCenter: parent.verticalCenter
                                color: page.classColor("send")
                            }
                            Text {
                                x: 16
                                width: parent.width - 16
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData.title + " · " + modelData.target
                                color: page.colors.text
                                opacity: 0.85
                                font.pixelSize: Math.round(11 * appSettings.fontScale)
                                elide: Text.ElideRight
                                textFormat: Text.PlainText
                            }
                        }
                    }
                }

                Item {
                    width: parent.width
                    height: 34

                    Row {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 8

                        Rectangle {
                            width: cancelAllText.implicitWidth + 26
                            height: 32
                            radius: 16
                            color: "transparent"
                            border.width: 1
                            border.color: page.colors.border

                            Text {
                                id: cancelAllText
                                anchors.centerIn: parent
                                text: qsTr("Cancel")
                                color: page.colors.text
                                font.pixelSize: Math.round(12 * appSettings.fontScale)
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: page.approveAllOpen = false
                            }
                        }

                        Rectangle {
                            width: confirmAllText.implicitWidth + 30
                            height: 32
                            radius: 16
                            color: page.colors.accent

                            Text {
                                id: confirmAllText
                                anchors.centerIn: parent
                                text: qsTr("Approve ") + page.pendingSends
                                      + (page.pendingSends === 1 ? qsTr(" send") : qsTr(" sends"))
                                color: page.colors.accentText
                                font.pixelSize: Math.round(12 * appSettings.fontScale)
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: page.approveAllSends()
                            }
                        }
                    }
                }
            }
        }
    }
}
