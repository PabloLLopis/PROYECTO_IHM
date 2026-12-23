import QtQuick
import QtQuick.Layouts
import App 1.0

// C7 · Lista de alarmas activas, ordenadas por prioridad y hora
Item {
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 12

        Text { text: "Alarmas activas (" + ctrl.alarmas.length + ")"; font.pixelSize: 20; font.bold: true; color: Tema.tinta }

        Text {
            visible: ctrl.alarmas.length === 0
            text: "No hay alarmas activas"
            font.pixelSize: 17; color: Tema.tintaTenue
        }

        ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 8
            clip: true
            model: ctrl.alarmas
            delegate: Rectangle {
                width: ListView.view.width
                height: 62
                radius: Tema.radioTarjeta
                color: modelData.prioridad === "alta" ? Tema.alarmaFondo : modelData.prioridad === "media" ? Tema.avisoFondo : Tema.superficie
                border.color: modelData.prioridad === "alta" ? Tema.alarma : Tema.borde
                border.width: modelData.reconocida ? 1 : 2
                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 16
                    // Forma por prioridad: triángulo alta, rombo media, círculo baja
                    Text {
                        text: modelData.prioridad === "alta" ? "▲" : modelData.prioridad === "media" ? "◆" : "○"
                        font.pixelSize: 22
                        color: modelData.prioridad === "alta" ? Tema.alarma : Tema.tinta
                    }
                    Text { text: modelData.hora; font.weight: Tema.pesoCifra; font.pixelSize: 15; color: Tema.tinta }
                    Text {
                        text: modelData.tipo + " · " + modelData.invNombre
                        Layout.fillWidth: true; font.pixelSize: 15; font.bold: !modelData.reconocida; color: Tema.tinta
                        elide: Text.ElideRight
                    }
                    Text { text: modelData.reconocida ? "Reconocida" : "Sin reconocer"; color: Tema.tintaTenue; font.pixelSize: 14 }
                    Text { text: "›"; font.pixelSize: 22; color: Tema.acento }
                }
                MouseArea { anchors.fill: parent; onClicked: window.abrirAlarma(modelData.id) }
            }
        }
    }
}
