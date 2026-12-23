import QtQuick
import App 1.0

// Evolución de la temperatura de un invernadero en las últimas 6 horas, con el umbral de helada
// (2 °C) en discontinua. Se usa en las tarjetas de Inicio y en el detalle del invernadero.
// Solo se dibuja si hay sitio (alto ≥ 84 px): en el panel pequeño puede no aparecer.
Item {
    id: zonaGrafica
    property int inv: 0          // índice del invernadero (0..2)
    property real k: 1           // escala de letra (1 caseta, 1,3 oficina)
    property int refresco: 0
    Connections { target: ctrl; function onDatosCambiados() { zonaGrafica.refresco++ } }
    readonly property bool cabe: height >= 84
    property var valores: { var r = zonaGrafica.refresco; return ctrl.serie(zonaGrafica.inv, "temp", 0, 360) }
    onValoresChanged: grafica.requestPaint()
    onHeightChanged: grafica.requestPaint()

    Rectangle {
        visible: zonaGrafica.cabe
        anchors.top: parent.top
        width: parent.width; height: 1; color: Tema.bordeSuave
    }
    Row {
        visible: zonaGrafica.cabe
        anchors.top: parent.top; anchors.topMargin: 8
        spacing: 6
        Icono { nombre: "grafica"; tamano: 16 * zonaGrafica.k; grosor: 1.8; color: Tema.tintaSecundaria }
        Text { text: "Temperatura, 6 h  ·  - - helada"; font.pixelSize: 13 * zonaGrafica.k; color: Tema.tintaSecundaria }
    }
    Canvas {
        id: grafica
        visible: zonaGrafica.cabe
        anchors.fill: parent
        anchors.topMargin: 32 * zonaGrafica.k
        anchors.bottomMargin: 4
        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            var v = zonaGrafica.valores
            if (!zonaGrafica.cabe || v.length < 2) return
            var izq = 34, abajo = height - 18
            var mn = Math.floor(Math.min(2, Math.min.apply(null, v)) - 1), mx = Math.ceil(Math.max.apply(null, v) + 1)
            function py(x) { return abajo - (x - mn) / (mx - mn) * (abajo - 12) }
            // Rejilla y valores del eje (°C)
            // Paso del eje para que las etiquetas no se amontonen (una cada 24 px como mínimo)
            var paso = 1
            while ((mx - mn) / paso > (abajo - 6) / (44 * zonaGrafica.k)) paso = paso === 1 ? 2 : paso === 2 ? 5 : paso * 2
            ctx.font = Tema.fuenteCanvas(Math.round(12 * zonaGrafica.k), false)
            ctx.lineWidth = 1
            for (var t = Math.ceil(mn / paso) * paso; t <= mx; t += paso) {
                ctx.strokeStyle = String(Tema.rejilla)
                ctx.beginPath(); ctx.moveTo(izq, py(t)); ctx.lineTo(width, py(t)); ctx.stroke()
                ctx.fillStyle = String(Tema.tintaTenue)
                ctx.fillText(t + "°", 2, py(t) + 4)
            }
            ctx.fillText("hace 6 h", izq, height - 2)
            ctx.fillText("ahora", width - ctx.measureText("ahora").width - 2, height - 2)
            // Umbral de helada
            ctx.strokeStyle = String(Tema.tinta); ctx.lineWidth = 1.5
            ctx.setLineDash([6, 5])
            ctx.beginPath(); ctx.moveTo(izq, py(2)); ctx.lineTo(width, py(2)); ctx.stroke()
            ctx.setLineDash([])
            // Curva
            ctx.strokeStyle = String(Tema.acento); ctx.lineWidth = 2.5
            ctx.beginPath()
            for (var k = 0; k < v.length; k++) {
                var x = izq + (width - izq - 6) * k / (v.length - 1)
                if (k === 0) ctx.moveTo(x, py(v[k])); else ctx.lineTo(x, py(v[k]))
            }
            ctx.stroke()
            ctx.fillStyle = String(Tema.acento)
            ctx.beginPath(); ctx.arc(width - 6, py(v[v.length - 1]), 4, 0, 2 * Math.PI); ctx.fill()
        }
    }
}

