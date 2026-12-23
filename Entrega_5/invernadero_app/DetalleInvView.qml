import QtQuick
import QtQuick.Layouts
import App 1.0

// C3 · Detalle del invernadero: ambiente, humedad del suelo por sector y equipos (RF-02, RF-12)
Item {
    property var inv: ctrl.invernaderos[AppState.invernaderoSeleccionado - 1]

    RowLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 16

        // Panel izquierdo: Temperatura y humedad del suelo por sector
        Rectangle {
            Layout.preferredWidth: modoOficina ? 560 : 330
            Layout.fillHeight: true
            radius: Tema.radioTarjeta
            color: Tema.superficie
            border.color: Tema.borde
            border.width: Tema.bordeFino

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                // Temperatura con su tendencia justo debajo (proximidad): la caída de temperatura
                // es el dato clave para anticipar una helada, así que se resalta cuando baja.
                Column {
                    Layout.fillWidth: true
                    spacing: 2
                    Row {
                        spacing: 6
                        Icono { nombre: "temperatura"; tamano: 34; grosor: 2.2; color: Tema.tinta; anchors.verticalCenter: parent.verticalCenter }
                        Text {
                            text: inv.temp === undefined ? "-- °C" : inv.temp.toFixed(1).replace(".", ",") + " °C"
                            font.pixelSize: 42
                            font.weight: Tema.pesoCifra
                            color: Tema.tinta
                        }
                    }
                    Text {
                        text: inv.tendencia
                        font.pixelSize: 17
                        font.bold: inv.bajando
                        color: Tema.tinta
                    }
                }
                Row {
                    spacing: 6
                    Icono { nombre: "humedad"; tamano: 17; grosor: 1.8; color: Tema.tintaSecundaria; anchors.verticalCenter: parent.verticalCenter }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Aire " + inv.humAire + " % · exterior " + ctrl.exterior.temp.toFixed(1).replace(".", ",") + " °C"
                        font.pixelSize: 14; color: Tema.tintaSecundaria
                    }
                }

                Row {
                    spacing: 6
                    Icono { nombre: "suelo"; tamano: 17; grosor: 1.8; color: Tema.tintaSecundaria; anchors.verticalCenter: parent.verticalCenter }
                    Text { anchors.verticalCenter: parent.verticalCenter; text: "Suelo por sector (normal 25–40 %)"; font.pixelSize: 14; color: Tema.tintaSecundaria }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Repeater {
                        model: inv.sectores
                        // Tarjeta pulsable: el chevron indica que abre la tendencia del sector
                        Rectangle {
                            Layout.fillWidth: true
                            height: 76
                            radius: Tema.radioBoton
                            color: Tema.superficie
                            border.color: modelData.fuera ? Tema.tinta : Tema.bordeControl
                            border.width: modelData.fuera ? Tema.bordeGrueso : Tema.bordeFino
                            Column {
                                anchors.centerIn: parent
                                Text { text: modelData.nombre + (modelData.regando ? " · riego" : ""); font.pixelSize: 13; color: Tema.tintaSecundaria; anchors.horizontalCenter: parent.horizontalCenter }
                                Text { text: modelData.humSuelo + " % ›"; font.pixelSize: 19; font.weight: Tema.pesoCifra; color: Tema.tinta; anchors.horizontalCenter: parent.horizontalCenter }
                                Text {
                                    text: modelData.fuera ? "◇ fuera de rango" : "en rango"
                                    font.pixelSize: 12; font.bold: modelData.fuera
                                    color: modelData.fuera ? Tema.tinta : Tema.tintaTenue
                                    anchors.horizontalCenter: parent.horizontalCenter
                                }
                            }
                            // Pulsar un sector abre su tendencia con ese sector ya elegido
                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    AppState.sectorSeleccionado = index
                                    window.openPage("qrc:/TendenciasView.qml",
                                                    "Inicio › " + inv.nombre + " › Tendencias", "Inicio")
                                }
                            }
                        }
                    }
                }

                Text { text: "Datos de las " + ctrl.hora; font.pixelSize: 13; color: Tema.tintaTenue }

                // Evolución de la temperatura en el hueco libre (si cabe)
                GraficaTemp {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    inv: AppState.invernaderoSeleccionado - 1
                    k: modoOficina ? 1.3 : 1
                }

                BigButton {
                    Layout.fillWidth: true
                    icono: "grafica"
                    text: "Ver tendencia ›"
                    onClicked: {
                        AppState.sectorSeleccionado = 0
                        window.openPage("qrc:/TendenciasView.qml",
                                        "Inicio › " + inv.nombre + " › Tendencias", "Inicio")
                    }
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
                model: inv.actuadores

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: Tema.radioTarjeta
                    color: Tema.superficie
                    border.color: modelData.manual ? Tema.tinta : Tema.borde
                    border.width: modelData.manual ? Tema.bordeMedio : Tema.bordeFino

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 14
                        RowLayout {
                            Layout.fillWidth: true
                            Icono {
                                nombre: ["bomba", "valvulas", "ventanas", "calefaccion", "mallas"][index]
                                tamano: 24
                                color: modelData.on ? Tema.acento : Tema.tinta
                            }
                            Text { text: modelData.nombre; font.pixelSize: 18; font.bold: true; color: Tema.tinta; Layout.fillWidth: true }
                            Text { text: "›"; font.pixelSize: 24; font.bold: true; color: Tema.acento }
                        }
                        Text { text: modelData.estado; font.pixelSize: 16; color: Tema.tintaSecundaria }
                        Item { Layout.fillHeight: true }
                        // Modo como etiqueta de estado (no pulsable por sí misma): en manual se invierte el contraste
                        Rectangle {
                            Layout.preferredWidth: modoTxt.implicitWidth + 20; Layout.preferredHeight: 28; radius: 14
                            color: modelData.manual ? Tema.tinta : Tema.superficieSuave
                            Text {
                                id: modoTxt
                                anchors.centerIn: parent
                                text: modelData.manual ? "Modo manual" : "Modo automático"
                                color: modelData.manual ? Tema.tintaInversa : Tema.tintaSecundaria
                                font.pixelSize: 13
                                font.bold: modelData.manual
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            AppState.actuadorSeleccionado = index
                            window.openPage("qrc:/MandoActuadorView.qml",
                                            "Inicio › " + inv.nombre + " › " + modelData.nombre, "Inicio")
                        }
                    }
                }
            }
        }
    }
}
