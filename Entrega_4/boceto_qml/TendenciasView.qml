import QtQuick
import QtQuick.Layouts
import App 1.0

Item {
    id: root
    property string variableSel: "Humedad suelo"
    property string intervaloSel: "Semana"
    property string sectorSel: "S3"

    RowLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 16

        // Selector de Variable
        ColumnLayout {
            Layout.preferredWidth: 210
            Layout.fillHeight: true
            spacing: 10

            Text { text: "Variable"; font.pixelSize: 18; font.bold: true }

            Repeater {
                model: ["Temperatura", "Humedad aire", "Humedad suelo", "Radiación"]
                BigButton {
                    Layout.fillWidth: true
                    text: (root.variableSel === modelData ? "(•) " : "( ) ") + modelData
                    selected: root.variableSel === modelData
                    onClicked: {
                        root.variableSel = modelData
                        chartCanvas.requestPaint()
                    }
                }
            }
            Item { Layout.fillHeight: true }
        }

        // Zona derecha: Filtros + Gráfica + Acciones
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Repeater {
                    model: ["Hora", "Día", "Semana"]
                    BigButton {
                        width: 105; implicitHeight: 46
                        text: (root.intervaloSel === modelData ? "(•) " : "( ) ") + modelData
                        selected: root.intervaloSel === modelData
                        onClicked: { root.intervaloSel = modelData; chartCanvas.requestPaint() }
                    }
                }
                Item { Layout.fillWidth: true }
                Repeater {
                    model: ["S1", "S2", "S3"]
                    BigButton {
                        width: 75; implicitHeight: 46
                        text: (root.sectorSel === modelData ? "(•) " : "( ) ") + modelData
                        selected: root.sectorSel === modelData
                        onClicked: { root.sectorSel = modelData; chartCanvas.requestPaint() }
                    }
                }
            }

            // Gráfica con Canvas (incluye triángulos de riego como en el boceto)
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 8
                border.color: "#444444"

                Canvas {
                    id: chartCanvas
                    anchors.fill: parent
                    anchors.margins: 16

                    onPaint: {
                        var ctx = getContext("2d")
                        ctx.clearRect(0, 0, width, height)

                        var left = 36, right = width - 16, top = 24, bottom = height - 28
                        var w = right - left, h = bottom - top

                        // Líneas guía horizontales
                        ctx.strokeStyle = "#E0E0E0"
                        ctx.lineWidth = 1
                        ctx.font = "12px sans-serif"
                        ctx.fillStyle = "#666666"
                        for (var i = 0; i <= 4; i++) {
                            var y = top + (h * i / 4)
                            ctx.beginPath()
                            ctx.moveTo(left, y)
                            ctx.lineTo(right, y)
                            ctx.stroke()
                            ctx.fillText(String(80 - i * 20), 6, y + 4)
                        }

                        // Curva de evolución simulada (7 ciclos diarios)
                        ctx.strokeStyle = "#111111"
                        ctx.lineWidth = 2.5
                        ctx.beginPath()
                        var ciclos = 7
                        for (var c = 0; c < ciclos; c++) {
                            var x0 = left + (w * c / ciclos)
                            var x1 = left + (w * (c + 1) / ciclos)
                            var picoY = top + h * (root.variableSel === "Humedad suelo" ? 0.14 : 0.35)
                            var valleY = top + h * (root.variableSel === "Humedad suelo" ? 0.28 : 0.55)
                            if (c === 0) ctx.moveTo(x0, picoY)
                            else ctx.lineTo(x0, picoY)
                            ctx.quadraticCurveTo(x0 + (x1 - x0) * 0.4, valleY, x1 - 4, valleY)

                            // Triángulo marcador de riego (▲) en la base
                            ctx.fillStyle = "#111111"
                            ctx.fillText("▲", x0 - 4, bottom - 4)
                        }
                        ctx.stroke()

                        // Leyenda superior derecha
                        ctx.fillText("▲ Riego", right - 60, 14)
                        ctx.fillText(root.intervaloSel === "Semana" ? "hace 7 días" : "inicio", left, height - 4)
                        ctx.fillText("ahora", right - 36, height - 4)
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 12
                BigButton {
                    Layout.fillWidth: true
                    text: "Exportar datos (CSV)"
                }
                BigButton {
                    Layout.fillWidth: true
                    primary: true
                    text: "Añadir riego en este sector ›"
                    onClicked: window.switchTab("Program.")
                }
            }
        }
    }
}