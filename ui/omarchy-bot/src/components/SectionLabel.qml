import QtQuick

// Small uppercase section label used across the dashboard pages.
Text {
    property var colors
    property string title: ""

    text: title
    color: colors ? colors.muted : "gray"
    font.pixelSize: Math.round(10 * appSettings.fontScale)
    font.letterSpacing: 1.1
    textFormat: Text.PlainText
}
