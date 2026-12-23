import QtQuick
import QtQuick.Layouts
import App 1.0

Item {
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 14

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 8
            border.color: "#222222"
            border.width: 2

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 20
                spacing: 12

                Text {
                    text: AppState.alarmaActiva
                          ? "Aviso · Riesgo de helada en el invernadero 3"
                          : "No hay alarmas activas en este momento"
                    font.pixelSize: 22
                    font.bold: true
                }

                Rectangle { Layout.fillWidth: true; height: 1; color: "#CCCCCC" }

                Text { text: "Qué pasa"; font.bold: true; font.pixelSize: 15; color: "#555555"; visible: AppState.alarmaActiva }
                Text { text: "6 °C y bajando 1 °C por hora. Calefacción en manual y apagada."; font.pixelSize: 17; visible: AppState.alarmaActiva }

                Text { text: "Qué puede ocurrir"; font.bold: true; font.pixelSize: 15; color: "#555555"; visible: AppState.alarmaActiva }
                Text { text: "Con 2 °C o menos hay helada: se puede perder cosecha."; font.pixelSize: 17; visible: AppState.alarmaActiva }

                Text { text: "Qué hacer"; font.bold: true; font.pixelSize: 15; color: "#555555"; visible: AppState.alarmaActiva }
                Text { text: "Pasa la calefacción a automático y cierra las ventanas."; font.pixelSize: 17; font.bold: true; visible: AppState.alarmaActiva }

                Item { Layout.fillHeight: true }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 16
            visible: AppState.alarmaActiva

            BigButton {
                Layout.fillWidth: true
                text: AppState.alarmaReconocida ? "Reconocida ✓" : "Reconocer"
                enabled: AppState.usuarioRol !== "Gerente"
                onClicked: AppState.alarmaReconocida = true
            }

            BigButton {
                Layout.fillWidth: true
                primary: true
                text: "Ir al equipo: Calefacción ›"
                onClicked: {
                    AppState.invernaderoSeleccionado = 3
                    AppState.actuadorSeleccionado = "Calefacción"
                    window.openPage("qrc:/MandoActuadorView.qml",
                                    "Inicio › Inv. 3 › Calefacción", "Inicio")
                }
            }
        }
    }
}