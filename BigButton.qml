import QtQuick
import QtQuick.Controls

Button {
    id: control
    implicitHeight: 54
    implicitWidth: 160
    property bool primary: false
    property bool selected: false

    contentItem: Text {
        text: control.text
        font.pixelSize: 16
        font.bold: control.primary || control.selected
        color: (control.primary || control.selected) ? "#FFFFFF" : "#1A1A1A"
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    background: Rectangle {
        radius: 6
        color: {
            if (!control.enabled) return "#E5E5E5"
            if (control.pressed) return "#404040"
            if (control.primary || control.selected) return "#222222"
            return "#FFFFFF"
        }
        border.color: control.enabled ? "#222222" : "#AAAAAA"
        border.width: control.selected ? 2.5 : 1.5
    }
}