import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import App 1.0

Item {
    id: root
    property bool modoManual: false
    property string ordenElegida: "Encender"
    property string ultimaOrden: "Ninguna todavía"

    RowLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 20

        // Columna izquierda: Estado real y última orden
        ColumnLayout {
            Layout.preferredWidth: 360
            Layout.fillHeight: true
            spacing: 14

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 8
                border.color: "#444444"
                Column {
                    anchors.margins: 18
                    anchors.fill: parent
                    spacing: 10
                    Text { text: "Estado real"; color: "#555555"; font.pixelSize: 15 }
                    Text {
                        text: AppState.invernaderos[AppState.invernaderoSeleccionado - 1].calefManual ? "Apagada" : "En automático"
                        font.pixelSize: 32; font.bold: true
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 8
                border.color: "#444444"
                Column {
                    anchors.margins: 18
                    anchors.fill: parent
                    spacing: 10
                    Text { text: "Última orden"; color: "#555555"; font.pixelSize: 15 }
                    Text { text: root.ultimaOrden; font.pixelSize: 20; font.bold: true }
                }
            }
        }

        // Columna derecha: Selector de modo y orden
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 14

            Text { text: "Modo"; font.pixelSize: 18; font.bold: true }
            RowLayout {
                Layout.fillWidth: true
                spacing: 12
                BigButton {
                    Layout.fillWidth: true
                    text: (root.modoManual ? "(•) " : "( ) ") + "Manual"
                    selected: root.modoManual
                    onClicked: root.modoManual = true
                }
                BigButton {
                    Layout.fillWidth: true
                    text: (!root.modoManual ? "(•) " : "( ) ") + "Automático"
                    selected: !root.modoManual
                    onClicked: root.modoManual = false
                }
            }

            Text { text: "Orden (solo en manual)"; font.pixelSize: 18; font.bold: true; opacity: root.modoManual ? 1.0 : 0.4 }
            RowLayout {
                Layout.fillWidth: true
                spacing: 12
                BigButton {
                    Layout.fillWidth: true
                    text: "Encender"
                    enabled: root.modoManual
                    selected: root.modoManual && root.ordenElegida === "Encender"
                    onClicked: root.ordenElegida = "Encender"
                }
                BigButton {
                    Layout.fillWidth: true
                    text: "Apagar"
                    enabled: root.modoManual
                    selected: root.modoManual && root.ordenElegida === "Apagar"
                    onClicked: root.ordenElegida = "Apagar"
                }
            }

            Item { Layout.fillHeight: true }

            BigButton {
                Layout.fillWidth: true
                primary: true
                enabled: AppState.usuarioRol !== "Gerente"
                text: "Revisar y enviar orden ›"
                onClicked: confirmPopup.open()
            }
        }
    }

    // Contenedor C5: Confirmación modal
    Popup {
        id: confirmPopup
        anchors.centerIn: parent
        width: 540
        height: 260
        modal: true
        focus: true

        background: Rectangle {
            radius: 10
            color: "#FFFFFF"
            border.color: "#111111"
            border.width: 2.5
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 24
            spacing: 14

            Text { text: "Confirmar orden"; font.pixelSize: 22; font.bold: true }
            Text {
                text: "Invernadero " + AppState.invernaderoSeleccionado + " · " + AppState.actuadorSeleccionado
                font.pixelSize: 17; font.bold: true
            }
            Text {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                text: root.modoManual
                      ? ("Orden manual: " + root.ordenElegida + ". Se enviará al equipo.")
                      : "Pasar a automático. Se enviará al equipo y se mostrará cuando lo confirme."
                font.pixelSize: 15
            }

            Item { Layout.fillHeight: true }

            RowLayout {
                Layout.fillWidth: true
                spacing: 14
                BigButton {
                    Layout.fillWidth: true
                    text: "Cancelar"
                    onClicked: confirmPopup.close()
                }
                BigButton {
                    Layout.fillWidth: true
                    primary: true
                    text: root.modoManual ? root.ordenElegida : "Pasar a automático"
                    onClicked: {
                        if (!root.modoManual && AppState.invernaderoSeleccionado === 3) {
                            AppState.resolverHeladaInv3()
                        }
                        root.ultimaOrden = root.modoManual ? ("Manual: " + root.ordenElegida) : "Automático activado"
                        confirmPopup.close()
                    }
                }
            }
        }
    }
}