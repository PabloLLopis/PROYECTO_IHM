import QtQuick
import QtQuick.Layouts
import App 1.0

Item {
    property var inv: AppState.invernaderos[AppState.invernaderoSeleccionado - 1]

    RowLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 16

        // Panel izquierdo: Temperatura y humedad del suelo por sector
        Rectangle {
            Layout.preferredWidth: 330
            Layout.fillHeight: true
            radius: 8
            border.color: "#444444"
            border.width: 1.5

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: inv.temp + " °C"
                        font.pixelSize: 42
                        font.bold: true
                    }
                    Column {
                        Layout.alignment: Qt.AlignRight
                        Text { text: "Humedad aire " + inv.humAire + " %"; font.pixelSize: 14 }
                        Text { text: inv.tendencia; font.pixelSize: 13; color: "#555555" }
                    }
                }

                Text { text: "Humedad del suelo por sector"; font.pixelSize: 14; color: "#444444" }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Repeater {
                        model: [
                            { sec: "Sector 1", val: inv.s1 },
                            { sec: "Sector 2", val: inv.s2 },
                            { sec: "Sector 3", val: inv.s3 }
                        ]
                        Rectangle {
                            Layout.fillWidth: true
                            height: 68
                            radius: 6
                            border.color: "#666666"
                            Column {
                                anchors.centerIn: parent
                                Text { text: modelData.sec; font.pixelSize: 13; anchors.horizontalCenter: parent.horizontalCenter }
                                Text { text: modelData.val + " %"; font.pixelSize: 18; font.bold: true; anchors.horizontalCenter: parent.horizontalCenter }
                            }
                        }
                    }
                }

                Item { Layout.fillHeight: true }

                BigButton {
                    Layout.fillWidth: true
                    text: "Ver tendencia ›"
                    onClicked: window.openPage("qrc:/TendenciasView.qml",
                                               "Inicio › " + inv.nombre + " › Tendencias", "Inicio")
                }
            }
        }

        // Panel derecho: Cuadrícula de actuadores
        GridLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: 2
            rowSpacing: 12
            columnSpacing: 12

            Repeater {
                model: [
                    { nombre: "Bomba", estado: "Parada", manual: false },
                    { nombre: "Válvulas", estado: "Cerradas", manual: false },
                    { nombre: "Ventanas", estado: inv.ventanasAbiertas > 0 ? "Abiertas " + inv.ventanasAbiertas + " %" : "Cerradas", manual: inv.ventanasAbiertas > 0 },
                    { nombre: "Calefacción", estado: inv.calefManual ? "Apagada" : "Encendida (Auto)", manual: inv.calefManual },
                    { nombre: "Mallas", estado: "Recogidas", manual: false }
                ]

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 8
                    border.color: modelData.manual ? "#111111" : "#888888"
                    border.width: modelData.manual ? 2.5 : 1.5

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 14
                        Text { text: modelData.nombre; font.pixelSize: 18; font.bold: true }
                        Text { text: modelData.estado; font.pixelSize: 15; color: "#444444" }
                        Item { Layout.fillHeight: true }
                        Rectangle {
                            width: 130; height: 32; radius: 5
                            color: modelData.manual ? "#333333" : "#FFFFFF"
                            border.color: "#222222"
                            Text {
                                anchors.centerIn: parent
                                text: modelData.manual ? "Manual" : "Automático"
                                color: modelData.manual ? "#FFFFFF" : "#111111"
                                font.bold: true
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            AppState.actuadorSeleccionado = modelData.nombre
                            window.openPage("qrc:/MandoActuadorView.qml",
                                            "Inicio › Inv. " + inv.id + " › " + modelData.nombre, "Inicio")
                        }
                    }
                }
            }
        }
    }
}