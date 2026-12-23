import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import App 1.0

Item {
    id: root
    property bool tabRiego: true
    property int invProg: 1
    property string entradaTemp: String(AppState.tempMinimaInv3)
    property int valorNumerico: parseInt(entradaTemp) || 0
    property bool fueraDeRango: valorNumerico < 5 || valorNumerico > 40

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 14

        // Barra superior de pestañas Riego / Clima e invernadero
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            BigButton {
                width: 130
                text: (root.tabRiego ? "(•) " : "( ) ") + "Riego"
                selected: root.tabRiego
                onClicked: root.tabRiego = true
            }
            BigButton {
                width: 130
                text: (!root.tabRiego ? "(•) " : "( ) ") + "Clima"
                selected: !root.tabRiego
                onClicked: root.tabRiego = false
            }

            Item { width: 20 }

            Repeater {
                model: [1, 2, 3]
                BigButton {
                    width: 110
                    text: (root.invProg === modelData ? "(•) " : "( ) ") + "Inv. " + modelData
                    selected: root.invProg === modelData
                    onClicked: root.invProg = modelData
                }
            }

            Item { Layout.fillWidth: true }
        }

        // Vista C9: Programas de riego por sector
        RowLayout {
            visible: root.tabRiego
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 14

            Repeater {
                model: [1, 2, 3]
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 8
                    border.color: modelData === 3 ? "#111111" : "#888888"
                    border.width: modelData === 3 ? 2.5 : 1.5

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 16
                        spacing: 12

                        Text { text: "Sector " + modelData; font.pixelSize: 20; font.bold: true }

                        RowLayout {
                            Layout.fillWidth: true
                            Text { text: "06:30 · 15 min"; font.pixelSize: 16 }
                            Item { Layout.fillWidth: true }
                            BigButton { width: 95; implicitHeight: 44; text: "Quitar" }
                        }

                        RowLayout {
                            visible: modelData === 3 && AppState.riegosSector3.length > 1
                            Layout.fillWidth: true
                            Text { text: "17:00 · 10 min"; font.pixelSize: 16; font.bold: true }
                            Item { Layout.fillWidth: true }
                            BigButton {
                                width: 95; implicitHeight: 44; text: "Quitar"
                                onClicked: AppState.riegosSector3 = [{ hora: "06:30", duracion: 15 }]
                            }
                        }

                        Item { Layout.fillHeight: true }

                        BigButton {
                            Layout.fillWidth: true
                            primary: true
                            text: "Añadir riego"
                            enabled: AppState.usuarioRol === "Encargado" || AppState.usuarioRol === "Técnica"
                            onClicked: {
                                if (modelData === 3) {
                                    AppState.riegosSector3 = [
                                        { hora: "06:30", duracion: 15 },
                                        { hora: "17:00", duracion: 10 }
                                    ]
                                }
                            }
                        }
                    }
                }
            }
        }

        // Vista C10: Consigna de temperatura mínima + teclado táctil
        RowLayout {
            visible: !root.tabRiego
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 24

            // Teclado numérico grande
            GridLayout {
                columns: 3
                rowSpacing: 8
                columnSpacing: 8
                Layout.preferredWidth: 340
                Layout.fillHeight: true

                Repeater {
                    model: ["1", "2", "3", "4", "5", "6", "7", "8", "9", "Borrar", "0"]
                    BigButton {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        text: modelData
                        onClicked: {
                            if (modelData === "Borrar") {
                                root.entradaTemp = root.entradaTemp.slice(0, -1)
                            } else if (root.entradaTemp.length < 3) {
                                root.entradaTemp += modelData
                            }
                        }
                    }
                }
            }

            // Panel de validación de rango
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 14

                Text {
                    text: "Temperatura mínima · Invernadero " + root.invProg
                    font.pixelSize: 20; font.bold: true
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 64
                    radius: 6
                    border.color: root.fueraDeRango ? "#B00020" : "#111111"
                    border.width: 2.5
                    Text {
                        anchors.centerIn: parent
                        text: (root.entradaTemp === "" ? "--" : root.entradaTemp) + " °C"
                        font.pixelSize: 30; font.bold: true
                    }
                }

                Text { text: "Rango permitido: 5 a 40 °C"; font.pixelSize: 16 }

                Rectangle {
                    visible: root.fueraDeRango
                    Layout.fillWidth: true
                    height: 64
                    radius: 6
                    color: "#FFEAEA"
                    border.color: "#B00020"
                    Text {
                        anchors.centerIn: parent
                        text: root.valorNumerico + " °C está fuera de rango.\nIntroduce un valor entre 5 y 40 °C."
                        font.pixelSize: 15; font.bold: true; color: "#800000"
                    }
                }

                Item { Layout.fillHeight: true }

                BigButton {
                    Layout.fillWidth: true
                    primary: true
                    enabled: !root.fueraDeRango && (AppState.usuarioRol === "Encargado" || AppState.usuarioRol === "Técnica")
                    text: "Usar este valor"
                    onClicked: AppState.tempMinimaInv3 = root.valorNumerico
                }
            }
        }
    }
}