import QtQuick
import QtQuick.Layouts
import App 1.0

// C12 · Histórico de alarmas y eventos, guardado en fichero por el controlador
Item {
    id: root
    property string filtro: "Todo"
    property var lista: ctrl.historico.filter(function (r) { return root.filtro === "Todo" || r.tipo === root.filtro })

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            Text { text: "Histórico de alarmas y eventos"; font.pixelSize: 20; font.bold: true; color: Tema.tinta; Layout.fillWidth: true }
            Repeater {
                model: ["Todo", "Alarma", "Acción", "Cambio", "Sesión"]
                BigButton {
                    implicitWidth: 110; implicitHeight: 46
                    text: modelData
                    selected: root.filtro === modelData
                    onClicked: root.filtro = modelData
                }
            }
        }

        ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 8
            clip: true
            model: root.lista
            delegate: Rectangle {
                width: ListView.view.width
                height: 52
                radius: Tema.radioTarjeta
                color: Tema.superficie
                border.color: Tema.borde
                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 16
                    Text { text: modelData.fecha; font.pixelSize: 13; color: Tema.tintaTenue; Layout.preferredWidth: 150 }
                    Text { text: modelData.tipo; font.bold: modelData.tipo === "Alarma"; font.pixelSize: 15; color: Tema.tinta; Layout.preferredWidth: 70 }
                    Text { text: modelData.inv; font.bold: true; font.pixelSize: 15; color: Tema.tinta; Layout.preferredWidth: 50 }
                    Text { text: modelData.texto; Layout.fillWidth: true; font.pixelSize: 15; color: Tema.tinta; elide: Text.ElideRight }
                    Text { text: modelData.usuario; color: Tema.tintaTenue; font.pixelSize: 14 }
                }
            }
        }
    }
}
