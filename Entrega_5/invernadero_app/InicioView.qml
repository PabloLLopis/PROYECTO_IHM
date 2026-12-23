import QtQuick
import QtQuick.Layouts
import App 1.0

// C0P · Vista general de los 3 invernaderos (RF-01, RF-12)
// Cada tarjeta resume su invernadero con poca información y bien jerarquizada (simplicidad):
// temperatura y aviso → equipos en manual (solo si los hay) → humedad del suelo en una línea →
// evolución de la temperatura en el espacio restante. El estado de cada equipo está en el detalle.
Item {
    id: root
    property int refresco: 0
    Connections { target: ctrl; function onDatosCambiados() { root.refresco++ } }

    readonly property var iconosEquipo: ["bomba", "valvulas", "ventanas", "calefaccion", "mallas"]
    readonly property real k: modoOficina ? 1.3 : 1     // en la oficina (1920 × 1080) todo algo mayor
    function fmt(v) { return v.toFixed(1).replace(".", ",") }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 14

        Repeater {
            model: ctrl.invernaderos

            Rectangle {
                id: tarjeta
                property var inv: modelData
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: Tema.radioTarjeta
                color: inv.estado === "alarma" ? Tema.alarmaFondoSuave : inv.estado === "aviso" ? Tema.avisoFondoSuave : Tema.superficie
                border.color: inv.estado === "alarma" ? Tema.alarma : inv.estado === "aviso" ? Tema.tinta : Tema.borde
                border.width: inv.estado === "normal" ? Tema.bordeFino : Tema.bordeGrueso

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 14 * root.k
                    spacing: modoOficina ? 12 : 8

                    // ---- Nombre
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        Icono { nombre: "inicio"; tamano: 22 * root.k; color: Tema.acento }
                        Text {
                            Layout.fillWidth: true
                            text: tarjeta.inv.nombre + " · " + tarjeta.inv.cultivo
                            font.pixelSize: 19 * root.k
                            font.bold: true
                            color: Tema.tinta
                            elide: Text.ElideRight
                        }
                    }

                    // ---- Temperatura y tendencia
                    Row {
                        spacing: 8
                        Text {
                            text: tarjeta.inv.temp === undefined ? "-- °C" : root.fmt(tarjeta.inv.temp) + " °C"
                            font.pixelSize: 42 * root.k
                            font.weight: Tema.pesoCifra
                            color: Tema.tinta
                        }
                        Text {
                            visible: tarjeta.inv.bajando
                            text: "↓"
                            font.pixelSize: 32 * root.k
                            color: Tema.tinta
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                    Text { text: tarjeta.inv.tendencia + "  ·  " + tarjeta.inv.humAire + " % humedad"; font.pixelSize: 13 * root.k; color: Tema.tintaTenue }

                    Text {
                        Layout.fillWidth: true
                        text: tarjeta.inv.aviso
                        font.pixelSize: 16 * root.k
                        font.bold: tarjeta.inv.estado !== "normal"
                        color: Tema.tinta
                        wrapMode: Text.WordWrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                    }

                    // ---- Equipos en manual (RF-12): solo aparecen si hay alguno, para no añadir ruido
                    Repeater {
                        model: tarjeta.inv.actuadores
                        Rectangle {
                            visible: modelData.manual
                            Layout.fillWidth: true
                            Layout.preferredHeight: 28 * root.k
                            // Etiqueta de estado en forma de píldora (no es un botón)
                            radius: height / 2
                            color: Tema.tinta
                            Row {
                                anchors.centerIn: parent
                                spacing: 6
                                Icono { nombre: root.iconosEquipo[index]; tamano: 16 * root.k; color: Tema.tintaInversa; anchors.verticalCenter: parent.verticalCenter }
                                Text { text: modelData.nombre + ": manual"; color: Tema.tintaInversa; font.bold: true; font.pixelSize: 14 * root.k; anchors.verticalCenter: parent.verticalCenter }
                            }
                        }
                    }

                    // ---- Humedad del suelo: una sola línea; el sector fuera de rango, en negrita con ◇
                    Text {
                        Layout.fillWidth: true
                        textFormat: Text.StyledText
                        text: "Suelo  " + [0, 1, 2].map(function (i) {
                                  var x = tarjeta.inv.sectores[i]
                                  var t = "S" + (i + 1) + " " + x.humSuelo + " %"
                                  return x.fuera ? "<b>" + t + " ◇</b>" : t
                              }).join("  ·  ")
                        font.pixelSize: 14 * root.k
                        color: Tema.tintaSecundaria
                        elide: Text.ElideRight
                    }


                    // ---- Evolución de la temperatura (solo si queda sitio)
                    GraficaTemp {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        inv: tarjeta.inv.id - 1
                        k: root.k
                    }

                    Text {
                        Layout.alignment: Qt.AlignRight
                        text: "Ver detalle ›"
                        font.pixelSize: 16 * root.k
                        font.bold: true
                        color: Tema.acento
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        AppState.invernaderoSeleccionado = tarjeta.inv.id
                        window.openPage("qrc:/DetalleInvView.qml",
                                        "Inicio › " + tarjeta.inv.nombre, "Inicio")
                    }
                }
            }
        }
    }
}
