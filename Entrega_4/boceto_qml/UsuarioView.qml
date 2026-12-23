import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import App 1.0

Item {
    RowLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 20

        // Tarjeta izquierda con iniciales
        Rectangle {
            Layout.preferredWidth: 300
            Layout.fillHeight: true
            radius: 8
            border.color: "#444444"

            Column {
                anchors.centerIn: parent
                spacing: 12
                Rectangle {
                    width: 84; height: 84; radius: 42
                    border.color: "#111111"; border.width: 2
                    anchors.horizontalCenter: parent.horizontalCenter
                    Text {
                        anchors.centerIn: parent
                        text: AppState.usuarioNombre.slice(0, 2).toUpperCase()
                        font.pixelSize: 26; font.bold: true
                    }
                }
                Text {
                    text: AppState.usuarioNombre
                    font.pixelSize: 24; font.bold: true
                    anchors.horizontalCenter: parent.horizontalCenter
                }
                Text {
                    text: AppState.usuarioRol
                    font.pixelSize: 17; color: "#555555"
                    anchors.horizontalCenter: parent.horizontalCenter
                }
                Text {
                    text: "Último acceso: hoy, 18:40"
                    font.pixelSize: 13; color: "#777777"
                    anchors.horizontalCenter: parent.horizontalCenter
                }
            }
        }

        // Tarjetas derechas de configuración y cambio de rol
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 14

            Rectangle {
                Layout.fillWidth: true; height: 84; radius: 8; border.color: "#666666"
                RowLayout {
                    anchors.fill: parent; anchors.margins: 18
                    Column {
                        Text { text: "Avisos de alarma en el móvil"; font.pixelSize: 17; font.bold: true }
                        Text { text: AppState.avisosMovil ? "Activados" : "Desactivados"; font.pixelSize: 14; color: "#555555" }
                    }
                    Item { Layout.fillWidth: true }
                    Switch {
                        checked: AppState.avisosMovil
                        onToggled: AppState.avisosMovil = checked
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true; height: 84; radius: 8; border.color: "#666666"
                RowLayout {
                    anchors.fill: parent; anchors.margins: 18
                    Column {
                        Text { text: "Invernaderos que ves"; font.pixelSize: 17; font.bold: true }
                        Text { text: "1, 2 y 3"; font.pixelSize: 14; color: "#555555" }
                    }
                    Item { Layout.fillWidth: true }
                    BigButton { width: 120; implicitHeight: 46; text: "Cambiar" }
                }
            }

            Rectangle {
                Layout.fillWidth: true; Layout.fillHeight: true; radius: 8; border.color: "#666666"
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 18
                    Text { text: "Cambiar perfil (para pruebas de roles RF-10)"; font.pixelSize: 17; font.bold: true }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10
                        BigButton {
                            Layout.fillWidth: true
                            text: "Vicente (Encargado)"
                            selected: AppState.usuarioNombre === "Vicente"
                            onClicked: { AppState.usuarioNombre = "Vicente"; AppState.usuarioRol = "Encargado" }
                        }
                        BigButton {
                            Layout.fillWidth: true
                            text: "Laura (Técnica)"
                            selected: AppState.usuarioNombre === "Laura"
                            onClicked: { AppState.usuarioNombre = "Laura"; AppState.usuarioRol = "Técnica" }
                        }
                        BigButton {
                            Layout.fillWidth: true
                            text: "Operario"
                            selected: AppState.usuarioRol === "Operario"
                            onClicked: { AppState.usuarioNombre = "Operario 1"; AppState.usuarioRol = "Operario" }
                        }
                    }
                }
            }
        }
    }
}