import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import App 1.0

// Panel de pruebas (F9): provoca fallos en el simulador para la demostración.
// No forma parte de la interfaz de los usuarios.
Popup {
    id: panel
    anchors.centerIn: parent
    width: 560
    height: 330
    modal: true
    focus: true
    background: Rectangle { radius: 10; color: "#FFFFFF"; border.color: "#111111"; border.width: 2 }

    function provocar(tipo, inv, texto) {
        simulador.provocarFallo(tipo, inv)
        panel.close()
        window.mostrarAviso(texto)
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 10
        Text { text: "Panel de pruebas del simulador"; font.pixelSize: 20; font.bold: true }
        Text { text: "Hora simulada: " + simulador.hora + " · exterior " + simulador.tempExterior.toFixed(1) + " °C"; font.pixelSize: 14; color: "#555555" }
        GridLayout {
            columns: 2
            rowSpacing: 8
            columnSpacing: 8
            Layout.fillWidth: true
            // Cada fallo cierra el panel y avisa de qué esperar, para que se vea la reacción de la interfaz
            BigButton { Layout.fillWidth: true; text: "Helada (frío exterior)"; onClicked: panel.provocar("helada", -1, "Helada provocada: el Inv. 3 (calefacción apagada) dará aviso en unos segundos y alarma en menos de 1 min") }
            BigButton { Layout.fillWidth: true; text: "Corte de agua"; onClicked: panel.provocar("agua", -1, "Corte de agua provocado") }
            BigButton { Layout.fillWidth: true; text: "Bomba averiada · Inv. 1"; onClicked: panel.provocar("bomba", 0, "Bomba del Inv. 1 averiada") }
            BigButton { Layout.fillWidth: true; text: "Sensor sin datos · Inv. 2"; onClicked: panel.provocar("sensor", 1, "Sensor del Inv. 2 sin datos") }
        }
        Item { Layout.fillHeight: true }
        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            BigButton {
                Layout.fillWidth: true
                text: "Reparar todos los fallos"
                onClicked: {
                    simulador.repararFallos()
                    panel.close()
                    window.mostrarAviso("Fallos reparados: temperaturas y suministro vuelven a la normalidad")
                }
            }
            BigButton { Layout.fillWidth: true; primary: true; text: "Cerrar"; onClicked: panel.close() }
        }
    }
}
