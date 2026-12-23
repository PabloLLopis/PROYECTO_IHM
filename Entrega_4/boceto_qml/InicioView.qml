import QtQuick
import QtQuick.Layouts
import App 1.0

Item {
    RowLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 16

        Repeater {
            model: AppState.invernaderos

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 8
                color: modelData.estado === "aviso" ? "#FFFDF5" : "#FFFFFF"
                border.color: modelData.estado === "aviso" ? "#111111" : "#888888"
                border.width: modelData.estado === "aviso" ? 3 : 1.5

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 18
                    spacing: 10

                    Text {
                        text: modelData.nombre
                        font.pixelSize: 20
                        font.bold: true
                    }

                    Row {
                        spacing: 8
                        Text {
                            text: modelData.temp + " °C"
                            font.pixelSize: 44
                            font.bold: true
                        }
                        Text {
                            visible: modelData.estado === "aviso"
                            text: "↓"
                            font.pixelSize: 34
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    Text {
                        text: "~~~~~~~~~~ (última hora)"
                        font.pixelSize: 13
                        color: "#666666"
                    }

                    Text {
                        text: modelData.aviso
                        font.pixelSize: 16
                        font.bold: modelData.estado === "aviso"
                    }

                    Rectangle {
                        visible: modelData.calefManual
                        Layout.fillWidth: true
                        height: 34
                        radius: 6
                        color: "#333333"
                        Text {
                            anchors.centerIn: parent
                            text: "Calefacción: manual"
                            color: "#FFFFFF"
                            font.bold: true
                            font.pixelSize: 14
                        }
                    }

                    Item { Layout.fillHeight: true }

                    Text {
                        Layout.alignment: Qt.AlignRight
                        text: "Ver detalle ›"
                        font.pixelSize: 16
                        font.bold: true
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        AppState.invernaderoSeleccionado = modelData.id
                        window.openPage("qrc:/DetalleInvView.qml",
                                        "Inicio › " + modelData.nombre, "Inicio")
                    }
                }
            }
        }
    }
}