import QtQuick
import App 1.0

Rectangle {
    height: 44
    color: "#FFFFFF"
    property string breadcrumb: "Inicio"

    Row {
        anchors.left: parent.left
        anchors.leftMargin: 20
        anchors.verticalCenter: parent.verticalCenter
        Text {
            text: breadcrumb
            font.pixelSize: 19
            font.bold: true
            color: "#111111"
        }
    }

    Text {
        anchors.right: parent.right
        anchors.rightMargin: 20
        anchors.verticalCenter: parent.verticalCenter
        text: AppState.horaActual + " · " + AppState.usuarioNombre + " (" + AppState.usuarioRol + ")"
        font.pixelSize: 15
        color: "#333333"
    }

    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 1
        color: "#CCCCCC"
    }
}