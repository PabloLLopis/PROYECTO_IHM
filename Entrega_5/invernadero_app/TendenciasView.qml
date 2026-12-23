import QtQuick
import QtQuick.Layouts
import App 1.0

// C8 · Tendencias: evolución de una variable con los datos guardados por el controlador (RF-06)
// Se entra desde el detalle de un invernadero (C3), así que el invernadero ya está elegido
// y coincide con la ruta de la cabecera: no hay selector de invernadero en esta vista.
Item {
    id: root
    property string variableSel: "Humedad suelo"
    property string intervaloSel: "Hora"
    property int sectorSel: AppState.sectorSeleccionado
    readonly property int invSel: AppState.invernaderoSeleccionado - 1
    readonly property var variables: ({ "Temperatura": "temp", "Humedad aire": "hum", "Humedad suelo": "suelo" })
    readonly property var unidades: ({ "Temperatura": "°C", "Humedad aire": "%", "Humedad suelo": "%" })
    readonly property var minutos: ({ "Hora": 60, "Día": 1440, "Semana": 10080 })
    readonly property bool suelo: variableSel === "Humedad suelo"
    readonly property real umbralHelada: 2
    property var valores: []
    property var riegos: []
    property real consignaCalefaccion: NaN

    function actualizar() {
        valores = ctrl.serie(invSel, variables[variableSel], sectorSel, minutos[intervaloSel])
        riegos = suelo ? ctrl.riegosEnSerie(invSel, sectorSel, minutos[intervaloSel]) : []
        var c = ctrl.consignas(invSel)
        consignaCalefaccion = c.length > 0 ? c[0].valor : NaN
        chartCanvas.requestPaint()
    }
    function fmt(v) { return (Math.round(v * 10) / 10).toString().replace(".", ",") }
    Component.onCompleted: actualizar()
    Connections { target: ctrl; function onDatosCambiados() { root.actualizar() } }

    // Grupo de selectores con su rótulo encima (región común + proximidad)
    component Grupo: ColumnLayout {
        property string titulo
        default property alias botones: fila.data
        spacing: 2
        Text { text: parent.titulo; font.pixelSize: 13; font.capitalization: Font.AllUppercase; font.letterSpacing: Tema.espaciadoRotulo; color: Tema.tintaSecundaria }
        RowLayout { id: fila; spacing: 6 }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            spacing: 12
            Grupo {
                titulo: "Variable"
                Repeater {
                    model: ["Temperatura", "Humedad aire", "Humedad suelo"]
                    BigButton {
                        implicitWidth: modoOficina ? 190 : 144; implicitHeight: 46
                        // Con icono solo en la oficina: en el panel no caben icono y nombre completo
                        icono: modoOficina ? ["temperatura", "humedad", "suelo"][index] : ""
                        text: modelData
                        selected: root.variableSel === modelData
                        onClicked: { root.variableSel = modelData; root.actualizar() }
                    }
                }
            }
            Grupo {
                titulo: "Periodo"
                Repeater {
                    model: ["Hora", "Día", "Semana"]
                    BigButton {
                        implicitWidth: 76; implicitHeight: 46
                        text: modelData
                        selected: root.intervaloSel === modelData
                        onClicked: { root.intervaloSel = modelData; root.actualizar() }
                    }
                }
            }
            Item { Layout.fillWidth: true }
            Grupo {
                titulo: "Sector"
                visible: root.suelo
                Repeater {
                    model: [1, 2, 3]
                    BigButton {
                        implicitWidth: 54; implicitHeight: 46
                        text: String(modelData)
                        selected: root.sectorSel === index
                        onClicked: { root.sectorSel = index; root.actualizar() }
                    }
                }
            }
        }

        // Gráfica: valor actual, curva, rango normal / umbrales y riegos (▲)
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: Tema.radioTarjeta
            color: Tema.superficie
            border.color: Tema.borde

            // Valor actual y leyenda, arriba de la gráfica
            RowLayout {
                id: cabecera
                anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                anchors.margins: 12
                Text {
                    text: root.valores.length > 0
                          ? "Ahora: " + root.fmt(root.valores[root.valores.length - 1]) + " " + root.unidades[root.variableSel]
                            + (root.suelo ? " · Sector " + (root.sectorSel + 1) : "")
                          : ""
                    font.pixelSize: 18; font.weight: Tema.pesoCifra; color: Tema.tinta
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: root.suelo ? "▲ inicio de riego   ▬ rango normal 25–40 %"
                          : root.variableSel === "Temperatura" ? "- - helada (2 °C)   ── calefacción mínima" : ""
                    font.pixelSize: 13; color: Tema.tintaSecundaria
                }
            }

            Text {
                anchors.centerIn: parent
                visible: root.valores.length < 2
                text: "Recogiendo datos del simulador…"
                font.pixelSize: 16; color: Tema.tintaSecundaria
            }
            Text {
                visible: root.suelo && root.valores.length >= 2 && root.riegos.length === 0
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: cabecera.bottom; anchors.topMargin: 6
                text: "Sin riegos en este periodo"
                font.pixelSize: 14; font.italic: true; color: Tema.tintaSecundaria
            }

            Canvas {
                id: chartCanvas
                anchors.fill: parent
                anchors.topMargin: 44
                anchors.leftMargin: 12; anchors.rightMargin: 12; anchors.bottomMargin: 8

                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    var v = root.valores
                    if (v.length < 2) return

                    var left = 52, right = width - 10, top = 34, bottom = height - 26
                    var w = right - left, h = bottom - top
                    var temp = root.variableSel === "Temperatura"
                    var mn = Math.min.apply(null, v), mx = Math.max.apply(null, v)
                    if (root.suelo) { mn = Math.min(mn, 25); mx = Math.max(mx, 40) }
                    if (temp) {
                        mn = Math.min(mn, root.umbralHelada)
                        if (!isNaN(root.consignaCalefaccion)) { mn = Math.min(mn, root.consignaCalefaccion); mx = Math.max(mx, root.consignaCalefaccion) }
                    }
                    // Un poco de margen para que la curva y la banda no toquen los bordes
                    var margen = Math.max(1, (mx - mn) * 0.08)
                    mn -= margen; mx += margen
                    // Marcas regulares y redondas (1, 2, 5, 10…) con 4–6 divisiones
                    var pasos = [1, 2, 5, 10, 20, 50, 100, 200], paso = pasos[pasos.length - 1]
                    for (var p = 0; p < pasos.length; p++)
                        if (Math.ceil(mx / pasos[p]) - Math.floor(mn / pasos[p]) <= 6) { paso = pasos[p]; break }
                    mn = Math.floor(mn / paso) * paso; mx = Math.ceil(mx / paso) * paso
                    if (mx === mn) mx = mn + paso
                    function py(x) { return bottom - (x - mn) / (mx - mn) * h }

                    // Rango normal de humedad del suelo (25–40 %): banda con bordes marcados
                    if (root.suelo) {
                        ctx.fillStyle = String(Tema.rangoFondo)
                        ctx.fillRect(left, py(40), w, py(25) - py(40))
                        ctx.strokeStyle = String(Tema.rangoBorde); ctx.lineWidth = 1.5
                        ctx.beginPath(); ctx.moveTo(left, py(40)); ctx.lineTo(right, py(40)); ctx.stroke()
                        ctx.beginPath(); ctx.moveTo(left, py(25)); ctx.lineTo(right, py(25)); ctx.stroke()
                    }
                    // Líneas guía y etiquetas del eje Y
                    ctx.strokeStyle = String(Tema.rejilla); ctx.lineWidth = 1
                    ctx.font = Tema.fuenteCanvas(13, false); ctx.fillStyle = String(Tema.tintaSecundaria)
                    for (var val = mn; val <= mx + 0.001; val += paso) {
                        var y = py(val)
                        ctx.beginPath(); ctx.moveTo(left, y); ctx.lineTo(right, y); ctx.stroke()
                        ctx.fillText(String(val), 8, y + 4)
                    }
                    // Unidad del eje
                    ctx.font = Tema.fuenteCanvas(13, true)
                    ctx.fillText(root.unidades[root.variableSel], 8, 14)
                    ctx.font = Tema.fuenteCanvas(13, false)

                    // Temperatura: umbral de helada y consigna mínima de calefacción
                    if (temp) {
                        ctx.strokeStyle = String(Tema.tinta); ctx.lineWidth = 2
                        ctx.setLineDash([8, 6])
                        ctx.beginPath(); ctx.moveTo(left, py(root.umbralHelada)); ctx.lineTo(right, py(root.umbralHelada)); ctx.stroke()
                        ctx.setLineDash([])
                        ctx.fillStyle = String(Tema.tinta)
                        ctx.fillText("Helada 2 °C", right - 90, py(root.umbralHelada) - 6)
                        if (!isNaN(root.consignaCalefaccion)) {
                            ctx.strokeStyle = String(Tema.tintaTenue); ctx.lineWidth = 2
                            ctx.beginPath(); ctx.moveTo(left, py(root.consignaCalefaccion)); ctx.lineTo(right, py(root.consignaCalefaccion)); ctx.stroke()
                            ctx.fillStyle = String(Tema.tintaSecundaria)
                            ctx.fillText("Calefacción mín. " + root.fmt(root.consignaCalefaccion) + " °C", right - 190, py(root.consignaCalefaccion) - 6)
                        }
                    }

                    // Curva de la variable
                    ctx.strokeStyle = String(Tema.tinta); ctx.lineWidth = 3
                    ctx.beginPath()
                    for (var k = 0; k < v.length; k++) {
                        var x = left + w * k / (v.length - 1)
                        if (k === 0) ctx.moveTo(x, py(v[k])); else ctx.lineTo(x, py(v[k]))
                    }
                    ctx.stroke()
                    // Último punto, que corresponde a «Ahora»
                    ctx.fillStyle = String(Tema.tinta)
                    ctx.beginPath(); ctx.arc(right, py(v[v.length - 1]), 5, 0, 2 * Math.PI); ctx.fill()

                    // Riegos: triángulo grande en la base
                    ctx.font = Tema.fuenteCanvas(18, false)
                    for (var r = 0; r < root.riegos.length; r++)
                        ctx.fillText("▲", left + w * root.riegos[r] - 7, bottom - 2)

                    // Eje X: inicio, mitad y ahora
                    ctx.font = Tema.fuenteCanvas(13, false); ctx.fillStyle = String(Tema.tintaSecundaria)
                    var ini = root.intervaloSel === "Semana" ? "hace 7 días" : root.intervaloSel === "Día" ? "hace 24 h" : "hace 1 h"
                    var mid = root.intervaloSel === "Semana" ? "hace 3,5 días" : root.intervaloSel === "Día" ? "hace 12 h" : "hace 30 min"
                    ctx.fillText(ini, left, height - 6)
                    ctx.fillText(mid, left + w / 2 - 30, height - 6)
                    ctx.fillText("ahora", right - 38, height - 6)
                }
            }
        }

        // Acciones: solo las que tienen sentido para la variable y el rol
        RowLayout {
            Layout.fillWidth: true
            spacing: 12
            visible: exportar.visible || anadir.visible
            // Solo se muestra a los roles que pueden exportar (técnica y gerente)
            BigButton {
                id: exportar
                Layout.fillWidth: true
                visible: ctrl.permisos.exportar
                icono: "exportar"
                text: "Exportar datos (CSV)"
                onClicked: ctrl.exportarSerie(root.invSel, root.variables[root.variableSel], root.sectorSel, root.minutos[root.intervaloSel])
            }
            // Solo con humedad del suelo (hay un sector concreto) y con permiso para programar
            BigButton {
                id: anadir
                Layout.fillWidth: true
                visible: root.suelo && ctrl.permisos.programar
                icono: "mas"
                text: "Añadir riego en el Sector " + (root.sectorSel + 1) + " ›"
                onClicked: {
                    AppState.sectorSeleccionado = root.sectorSel
                    AppState.abrirEditorRiego = true
                    window.switchTab("Program.")
                }
            }
        }
    }
}
