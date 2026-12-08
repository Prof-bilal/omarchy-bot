import QtQuick
import OmarchyBot 1.0

// A 24px outline icon from Devigner Icons (icons.devigner.cc), drawn in the
// current palette colour by the SvgIcon item.
Item {
    id: root

    property string source: ""
    property color color: "white"
    property int size: 16

    implicitWidth: size
    implicitHeight: size
    width: size
    height: size

    SvgIcon {
        anchors.fill: parent
        source: root.source
        color: root.color
    }
}
