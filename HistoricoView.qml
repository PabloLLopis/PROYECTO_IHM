import QtQuick
import QtQuick.Layouts

Item {
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 12

        Text { text: "Histórico de alarmas y eventos (C12)"; font.pixelSize: 20; font.bold: true }

        ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 8
            model: [
                { hora: "18:40", inv: "Inv. 3", desc: "Aviso: Riesgo de helada (6 °C, calefacción en manual)", user: "Sistema" },
                { hora: "14:15", inv: "Inv. 2", desc: "Aviso: Humedad del suelo alta en Sector 2 (78 %)", user: "Sistema" },
                { hora: "07:10", inv: "Inv. 1", desc: "Riego programado ejecutado en Sector 3 (15 min)", user: "Automático" }
            ]
            delegate: Rectangle {
                width: ListView.view.width
                height: 58
                radius: 6
                border.color: "#888888"
                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 16
                    Text { text: modelData.hora; font.bold: true; font.pixelSize: 15 }
                    Text { text: modelData.inv; font.bold: true; font.pixelSize: 15 }
                    Text { text: modelData.desc; Layout.fillWidth: true; font.pixelSize: 15 }
                    Text { text: modelData.user; color: "#555555"; font.pixelSize: 14 }
                }
            }
        }
    }
}