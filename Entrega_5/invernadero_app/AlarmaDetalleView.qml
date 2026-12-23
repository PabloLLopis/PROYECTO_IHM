import QtQuick
import QtQuick.Layouts
import App 1.0

// C6 · Detalle de la alarma: qué pasa, qué puede ocurrir y qué hacer, sin códigos (RF-03)
Item {
    property var al: {
        var l = ctrl.alarmas      // se reevalúa cuando cambian las alarmas
        return ctrl.alarma(AppState.alarmaSeleccionada)
    }
    property bool hay: al.id !== undefined

    function consecuencia(tipo) {
        if (tipo === "Riesgo de helada") return "Con 2 °C o menos hay helada: se puede perder cosecha."
        if (tipo === "Helada") return "El cultivo se está dañando por el frío."
        if (tipo === "Corte de agua") return "Si dura horas, el cultivo sufre falta de agua."
        if (tipo === "Bomba averiada") return "El cultivo aguanta unas horas sin riego."
        if (tipo === "Sensor sin datos") return "El control automático no sabe la temperatura real."
        return "Si se mantiene, el cultivo puede sufrir por exceso o falta de agua."
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 14

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: Tema.radioTarjeta
            color: Tema.superficie
            border.color: hay && al.prioridad === "alta" ? Tema.alarma : Tema.tinta
            border.width: 2

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 20
                spacing: 10

                Text {
                    Layout.fillWidth: true
                    text: hay ? (al.prioridad === "alta" ? "ALARMA · " : "Aviso · ") + al.tipo + " · " + al.invNombre
                              : "Esta alarma ya se ha resuelto"
                    font.pixelSize: 22
                    font.bold: true
                    color: Tema.tinta
                    wrapMode: Text.WordWrap
                }
                Text {
                    visible: hay
                    text: hay ? "Desde las " + al.hora + (al.reconocida ? " · Reconocida por " + al.quien + " a las " + al.horaRec : " · Sin reconocer") : ""
                    font.pixelSize: 14; color: Tema.tintaTenue
                }

                Rectangle { Layout.fillWidth: true; height: 1; color: Tema.bordeSuave }

                Text { text: "Qué pasa"; font.bold: true; font.pixelSize: 15; font.capitalization: Font.AllUppercase; font.letterSpacing: Tema.espaciadoRotulo; color: Tema.tintaTenue; visible: hay }
                Text { Layout.fillWidth: true; wrapMode: Text.WordWrap; text: hay ? al.que : ""; font.pixelSize: 17; color: Tema.tinta; visible: hay }

                // Rótulo pegado a su contenido y separado del bloque anterior (proximidad)
                Text { Layout.topMargin: 6; text: "Qué puede ocurrir"; font.bold: true; font.pixelSize: 15; font.capitalization: Font.AllUppercase; font.letterSpacing: Tema.espaciadoRotulo; color: Tema.tintaTenue; visible: hay }
                Text { Layout.fillWidth: true; wrapMode: Text.WordWrap; text: hay ? consecuencia(al.tipo) : ""; font.pixelSize: 17; color: Tema.tinta; visible: hay }

                Text { Layout.topMargin: 6; text: "Qué hacer"; font.bold: true; font.pixelSize: 15; font.capitalization: Font.AllUppercase; font.letterSpacing: Tema.espaciadoRotulo; color: Tema.tintaTenue; visible: hay }
                Text { Layout.fillWidth: true; wrapMode: Text.WordWrap; text: hay ? al.accion : ""; font.pixelSize: 17; font.bold: true; color: Tema.tinta; visible: hay }

                Item { Layout.fillHeight: true }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 16
            visible: hay

            BigButton {
                Layout.fillWidth: true
                text: hay && al.reconocida ? "Reconocida" : "Reconocer"
                enabled: hay && !al.reconocida && (ctrl.permisos.reconocer || ctrl.usuario === "")
                onClicked: {
                    if (ctrl.usuario === "") window.switchTab("Usuario")
                    else ctrl.reconocerAlarma(al.id)
                }
            }

            BigButton {
                Layout.fillWidth: true
                primary: true
                text: hay && al.inv >= 0 && al.act >= 0 ? "Ir al equipo: " + ctrl.invernaderos[al.inv].actuadores[al.act].nombre + " ›"
                                                       : "Ir al invernadero ›"
                onClicked: {
                    var inv = al.inv >= 0 ? al.inv : 0
                    AppState.invernaderoSeleccionado = inv + 1
                    if (al.act >= 0) {
                        AppState.actuadorSeleccionado = al.act
                        // Se queda en la sección Alarmas: la ruta dice de dónde viene el usuario
                        window.openPage("qrc:/MandoActuadorView.qml", "Alarmas › " + ctrl.invernaderos[inv].actuadores[al.act].nombre
                                        + " · Invernadero " + (inv + 1), "Alarmas")
                    } else {
                        window.openPage("qrc:/DetalleInvView.qml", "Alarmas › Invernadero " + (inv + 1), "Alarmas")
                    }
                }
            }
        }
    }
}
