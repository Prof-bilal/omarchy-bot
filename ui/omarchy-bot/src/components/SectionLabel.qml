import QtQuick

// Small uppercase section label used across the dashboard pages.
Text {
    property var colors
    property string title: ""

    text: title
    color: colors ? colors.muted : "gray"
    font.pixelSize: 10
    font.letterSpacing: 1.1
    textFormat: Text.PlainText
}
