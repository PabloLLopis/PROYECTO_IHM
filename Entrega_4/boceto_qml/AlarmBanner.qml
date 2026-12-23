import QtQuick
import App 1.0

Rectangle {
    id: banner
    height: AppState.alarmaActiva ? 56 : 0
    visible: AppState.alarmaActiva
    color: "#FFF4D6"
    border.color: "#B27A00"
    border.width: 1.5

    signal clicked()

    Row {
        anchors.left: parent.left
        anchors.leftMargin: 20
        anchors.verticalCenter: parent.verticalCenter
        spacing: 14

        Rectangle {
            width: 24; height: 24
            rotation: 45
            color: "transparent"
            border.color: "#111111"
            border.width: 2
            anchors.verticalCenter: parent.verticalCenter
            Text {
                text: "!"
                rotation: -45
                font.bold: true
                font.pixelSize: 15
                anchors.centerIn: parent
            }
        }

        Column {
            Text {
                text: "Aviso: Riesgo de helada en el invernadero 3" + (AppState.alarmaReconocida ? " (Reconocido)" : "")
                font.pixelSize: 15
                font.bold: true
                color: "#111111"
            }
            Text {
                text: "Desde las 18:40 · toca para ver qué hacer"
                font.pixelSize: 13
                color: "#333333"
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: banner.clicked()
    }
}