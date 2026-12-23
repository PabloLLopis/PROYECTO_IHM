import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import App 1.0

// C9 + C10 · Programación del riego y consignas de clima (RF-07, RF-08).
// Nada se aplica aquí: los cambios quedan pendientes hasta revisarlos en C11 (RNF-03),
// pero se ven en su sitio (en el sector o junto a la consigna) y se pueden deshacer uno a uno.
// Gestalt: el riego nuevo se edita dentro de su sector (proximidad); los cambios pendientes
// llevan borde discontinuo y etiqueta (semejanza); «Revisar cambios» solo aparece cuando hay
// cambios (figura-fondo); sin permiso la vista es de solo lectura (simplicidad).
Item {
    id: root
    property bool tabRiego: true
    property int invProg: AppState.invernaderoSeleccionado
    property int version: 0     // fuerza a releer los datos tras aplicar o descartar cambios
    Connections { target: ctrl; function onCambiosCambiados() { root.version++ } }

    // ---- Riego nuevo: se edita dentro de la tarjeta de su sector (-1 = ninguno abierto)
    property int sectorEditando: -1
    property int horaNueva: 17
    property int minNueva: 0
    property int durNueva: 10
    function dos(n) { return (n < 10 ? "0" : "") + n }
    function abrirEditor(sector) {
        // Por defecto, la próxima hora en punto (evita proponer una hora que ya ha pasado)
        var h = parseInt(ctrl.hora.split(":")[0])
        root.horaNueva = isNaN(h) ? 17 : (h + 1) % 24
        root.minNueva = 0
        root.durNueva = 10
        root.sectorEditando = sector
    }
    Component.onCompleted: {
        if (AppState.abrirEditorRiego) {
            AppState.abrirEditorRiego = false
            root.tabRiego = true
            if (ctrl.permisos.programar) root.abrirEditor(AppState.sectorSeleccionado)
        }
    }

    // ---- Consigna en edición
    property int consignaSel: 0
    property var consignas: { var v = root.version; return ctrl.consignas(invProg - 1) }
    property var consigna: consignas.length > consignaSel ? consignas[consignaSel] : ({ nombre: "", unidad: "", valor: 0, min: 0, max: 0 })
    property string entradaValor: ""
    property real valorNumerico: entradaValor === "" ? NaN : parseFloat(entradaValor.replace(",", "."))
    property bool fueraDeRango: entradaValor !== "" && (isNaN(valorNumerico) || valorNumerico < consigna.min || valorNumerico > consigna.max)
    property bool puedeEditar: root.tabRiego ? ctrl.permisos.programar : ctrl.permisos.consignas
    function fmt(v) { return (Math.round(v * 10) / 10).toString().replace(".", ",") }

    // Cambios pendientes con su posición en la lista (para deshacerlos uno a uno)
    function pendientes(tipo, inv, sector) {
        var v = root.version, l = ctrl.cambiosPendientes, r = []
        for (var i = 0; i < l.length; ++i)
            if (l[i].tipo === tipo && l[i].inv === inv && (sector < 0 || l[i].sector === sector)) {
                // Objeto JS nuevo: los mapas que llegan de C++ no admiten propiedades añadidas
                var c = l[i]
                r.push({ tipo: c.tipo, inv: c.inv, sector: c.sector, indice: c.indice, hora: c.hora,
                         minuto: c.minuto, duracion: c.duracion, valor: c.valor, posicion: i })
            }
        return r
    }

    // Pestaña de texto subrayada: distinta de los selectores para que no se lea como el mismo grupo
    component Pestana: Item {
        id: pestana
        property string texto
        property bool activa: false
        signal pulsada()
        implicitWidth: etiqueta.implicitWidth + 36
        implicitHeight: 50
        Text {
            id: etiqueta
            anchors.centerIn: parent
            text: pestana.texto
            font.pixelSize: 19
            font.bold: pestana.activa
            color: pestana.activa ? Tema.tinta : Tema.tintaSecundaria
        }
        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width; height: 5
            color: Tema.acento
            visible: pestana.activa
        }
        MouseArea { anchors.fill: parent; onClicked: pestana.pulsada() }
    }

    // Etiqueta pequeña («pendiente», «se quitará»)
    component Etiqueta: Rectangle {
        property string texto
        implicitWidth: t.implicitWidth + 12; implicitHeight: 22; radius: 11
        color: Tema.superficie; border.color: Tema.tinta; border.width: Tema.bordeFino
        Text { id: t; anchors.centerIn: parent; text: parent.texto; font.pixelSize: 12; font.bold: true; color: Tema.tinta }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 10

        // Pestañas Riego / Clima · invernadero · revisar cambios
        RowLayout {
            Layout.fillWidth: true
            spacing: 4

            Pestana { texto: "Riego"; activa: root.tabRiego; onPulsada: root.tabRiego = true }
            Pestana { texto: "Clima"; activa: !root.tabRiego; onPulsada: { root.tabRiego = false; root.sectorEditando = -1 } }

            Item { implicitWidth: 28 }

            Repeater {
                model: [1, 2, 3]
                BigButton {
                    implicitWidth: 104; implicitHeight: 48
                    text: "Inv. " + modelData
                    selected: root.invProg === modelData
                    onClicked: { root.invProg = modelData; root.entradaValor = ""; root.sectorEditando = -1 }
                }
            }

            Item { Layout.fillWidth: true }

            // Solo aparece cuando hay algo que revisar
            BigButton {
                visible: ctrl.cambiosPendientes.length > 0
                implicitWidth: 220; implicitHeight: 48
                primary: true
                icono: "revisar"
                text: "Revisar cambios (" + ctrl.cambiosPendientes.length + ") ›"
                onClicked: window.openPage("qrc:/RevisarCambiosView.qml", "Programación › Revisar cambios", "Program.")
            }
        }
        Rectangle { Layout.fillWidth: true; Layout.topMargin: -10; height: 1; color: Tema.bordeSuave }

        // Sin permiso: se explica quién puede programar (RF-10)
        Rectangle {
            visible: !root.puedeEditar
            Layout.fillWidth: true
            height: 50
            radius: Tema.radioTarjeta
            color: Tema.superficieSuave
            border.color: Tema.borde
            RowLayout {
                anchors.fill: parent
                anchors.margins: 6
                anchors.leftMargin: 12
                Text {
                    Layout.fillWidth: true
                    text: ctrl.usuario === "" ? "Solo consulta. Identifícate como encargado o técnica para cambiar la programación."
                                              : "Tu rol (" + ctrl.rol + ") solo puede consultar la programación."
                    font.pixelSize: 15
                    color: Tema.tinta
                    elide: Text.ElideRight
                }
                BigButton { visible: ctrl.usuario === ""; implicitHeight: 40; icono: "usuario"; text: "Identificarse ›"; onClicked: window.switchTab("Usuario") }
            }
        }

        // ================= C9: Programas de riego por sector =================
        RowLayout {
            visible: root.tabRiego
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12

            Repeater {
                model: [1, 2, 3]
                Rectangle {
                    id: tarjeta
                    property int sector: modelData - 1
                    property bool editando: root.sectorEditando === sector
                    // Mientras se edita un sector, los demás quedan en segundo plano y no se pueden tocar
                    property bool bloqueada: root.sectorEditando >= 0 && !editando
                    property var lista: { var v = root.version; return ctrl.riegos(root.invProg - 1, sector) }
                    property var nuevos: root.pendientes("riego", root.invProg - 1, sector)
                    property var quitados: root.pendientes("quitar", root.invProg - 1, sector)
                    // Filas: riegos actuales (marcando los que se quitarán) y riegos nuevos pendientes
                    property var filas: {
                        var r = []
                        for (var i = 0; i < lista.length; ++i) {
                            var q = -1
                            for (var j = 0; j < quitados.length; ++j) if (quitados[j].indice === i) q = quitados[j].posicion
                            r.push({ texto: lista[i].texto, estado: q >= 0 ? "quitar" : "actual", indice: i, cambio: q })
                        }
                        for (var k = 0; k < nuevos.length; ++k)
                            r.push({ texto: root.dos(nuevos[k].hora) + ":" + root.dos(nuevos[k].minuto) + " · " + nuevos[k].duracion + " min",
                                     estado: "nuevo", indice: -1, cambio: nuevos[k].posicion })
                        return r
                    }
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: Tema.radioTarjeta
                    color: Tema.superficie
                    opacity: bloqueada ? 0.45 : 1
                    enabled: !bloqueada
                    border.color: editando ? Tema.tinta : Tema.borde
                    border.width: editando ? Tema.bordeGrueso : Tema.bordeFino

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 6

                        Text { text: "Sector " + modelData; font.pixelSize: 20; font.bold: true; color: Tema.tinta }

                        Text {
                            visible: tarjeta.filas.length === 0
                            text: "Sin riegos programados"
                            font.pixelSize: 15; color: Tema.tintaSecundaria
                        }

                        // Lista de riegos (se desplaza si no cabe)
                        ListView {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            clip: true
                            spacing: 4
                            model: tarjeta.filas
                            delegate: Rectangle {
                                width: ListView.view.width
                                height: 44
                                radius: Tema.radioBoton
                                color: modelData.estado === "nuevo" ? Tema.superficieSuave : "transparent"
                                // Pendiente = borde discontinuo (simulado con un borde punteado de Canvas)
                                Canvas {
                                    anchors.fill: parent
                                    visible: modelData.estado === "nuevo"
                                    onPaint: {
                                        var c = getContext("2d"); c.clearRect(0, 0, width, height)
                                        c.strokeStyle = String(Tema.tinta); c.lineWidth = 1.5; c.setLineDash([5, 4])
                                        c.strokeRect(1, 1, width - 2, height - 2)
                                    }
                                }
                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 6; anchors.rightMargin: 2
                                    spacing: 6
                                    Text {
                                        text: modelData.texto
                                        font.pixelSize: 16
                                        font.strikeout: modelData.estado === "quitar"
                                        color: modelData.estado === "quitar" ? Tema.tintaTenue : Tema.tinta
                                    }
                                    Etiqueta { visible: modelData.estado === "nuevo"; texto: "pendiente" }
                                    Etiqueta { visible: modelData.estado === "quitar"; texto: "se quitará" }
                                    Item { Layout.fillWidth: true }
                                    BigButton {
                                        visible: root.puedeEditar
                                        implicitWidth: modelData.estado === "actual" ? 82 : 96
                                        implicitHeight: 40
                                        text: modelData.estado === "actual" ? "Quitar" : "Deshacer"
                                        onClicked: {
                                            if (modelData.estado === "actual") ctrl.quitarRiego(root.invProg - 1, tarjeta.sector, modelData.indice)
                                            else ctrl.quitarCambio(modelData.cambio)
                                        }
                                    }
                                }
                            }
                        }

                        // Editor del riego nuevo, dentro de su sector
                        ColumnLayout {
                            visible: tarjeta.editando
                            Layout.fillWidth: true
                            spacing: 4
                            Rectangle { Layout.fillWidth: true; height: 1; color: Tema.bordeSuave }
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6
                                Text { text: "Hora"; font.pixelSize: 15; color: Tema.tintaSecundaria; Layout.preferredWidth: 66 }
                                BigButton { implicitWidth: 48; implicitHeight: 42; text: "−"; onClicked: root.horaNueva = (root.horaNueva + 23) % 24 }
                                Text {
                                    text: root.dos(root.horaNueva) + ":" + root.dos(root.minNueva)
                                    font.pixelSize: 20; font.weight: Tema.pesoCifra; color: Tema.tinta
                                    horizontalAlignment: Text.AlignHCenter; Layout.preferredWidth: 62
                                }
                                BigButton { implicitWidth: 48; implicitHeight: 42; text: "+"; onClicked: root.horaNueva = (root.horaNueva + 1) % 24 }
                            }
                            // Minutos: las cuatro opciones a la vista
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 4
                                Text { text: "Minutos"; font.pixelSize: 15; color: Tema.tintaSecundaria; Layout.preferredWidth: 66 }
                                Repeater {
                                    model: [0, 15, 30, 45]
                                    BigButton {
                                        Layout.fillWidth: true
                                        implicitWidth: 50; implicitHeight: 42
                                        text: ":" + root.dos(modelData)
                                        selected: root.minNueva === modelData
                                        onClicked: root.minNueva = modelData
                                    }
                                }
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6
                                Text { text: "Duración"; font.pixelSize: 15; color: Tema.tintaSecundaria; Layout.preferredWidth: 66 }
                                BigButton { implicitWidth: 48; implicitHeight: 42; text: "−"; onClicked: root.durNueva = Math.max(5, root.durNueva - 5) }
                                Text { text: root.durNueva + " min"; font.pixelSize: 18; font.weight: Tema.pesoCifra; color: Tema.tinta; horizontalAlignment: Text.AlignHCenter; Layout.preferredWidth: 62 }
                                BigButton { implicitWidth: 48; implicitHeight: 42; text: "+"; onClicked: root.durNueva = Math.min(60, root.durNueva + 5) }
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8
                                BigButton { Layout.fillWidth: true; implicitHeight: 46; text: "Cancelar"; onClicked: root.sectorEditando = -1 }
                                BigButton {
                                    Layout.fillWidth: true; implicitHeight: 46
                                    primary: true
                                    text: "Guardar"
                                    onClicked: {
                                        ctrl.anadirRiego(root.invProg - 1, tarjeta.sector, root.horaNueva, root.minNueva, root.durNueva)
                                        root.sectorEditando = -1
                                    }
                                }
                            }
                        }

                        BigButton {
                            visible: root.puedeEditar && !tarjeta.editando
                            Layout.fillWidth: true
                            implicitHeight: 48
                            icono: "mas"
                            text: "Añadir riego"
                            onClicked: root.abrirEditor(tarjeta.sector)
                        }
                    }
                }
            }
        }

        // ================= C10: Consignas de clima + teclado táctil =================
        RowLayout {
            visible: !root.tabRiego
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 18

            // Lista de consignas con su valor a la vista (y el pendiente, si lo hay)
            ColumnLayout {
                Layout.preferredWidth: root.puedeEditar ? 270 : 420
                Layout.fillHeight: true
                spacing: 8
                Repeater {
                    model: root.consignas
                    Rectangle {
                        property bool elegida: root.consignaSel === index
                        property var pend: {
                            var p = root.pendientes("consigna", root.invProg - 1, -1)
                            for (var i = 0; i < p.length; ++i) if (p[i].indice === index) return p[i]
                            return null
                        }
                        Layout.fillWidth: true
                        Layout.preferredHeight: 66
                        // Mismo aspecto que BigButton normal/selected (semejanza: es un selector)
                        radius: Tema.radioBoton
                        color: elegida ? Tema.seleccion : Tema.superficie
                        border.color: elegida ? Tema.tinta : Tema.bordeControl
                        border.width: elegida ? Tema.bordeGrueso : Tema.bordeFino
                        ColumnLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10; anchors.rightMargin: 8
                            anchors.topMargin: 4; anchors.bottomMargin: 4
                            spacing: 0
                            Text {
                                Layout.fillWidth: true
                                text: modelData.nombre
                                wrapMode: Text.WordWrap
                                maximumLineCount: 2
                                font.pixelSize: 14
                                font.bold: parent.parent.elegida
                                color: Tema.tinta
                            }
                            Text {
                                text: root.fmt(modelData.valor) + " " + modelData.unidad
                                      + (parent.parent.pend ? "  →  " + root.fmt(parent.parent.pend.valor) + " " + modelData.unidad + " (pendiente)" : "")
                                font.pixelSize: 15; font.weight: Tema.pesoCifra; color: Tema.tinta
                            }
                        }
                        MouseArea { anchors.fill: parent; onClicked: { root.consignaSel = index; root.entradaValor = "" } }
                    }
                }
                Item { Layout.fillHeight: true }
            }

            // Teclado numérico (alto fijo: nunca se desplaza)
            GridLayout {
                visible: root.puedeEditar
                columns: 3
                rowSpacing: 8
                columnSpacing: 8
                Layout.preferredWidth: 250
                Layout.alignment: Qt.AlignTop

                Repeater {
                    model: ["1", "2", "3", "4", "5", "6", "7", "8", "9", ",", "0", "⌫"]
                    BigButton {
                        Layout.fillWidth: true
                        implicitHeight: 60
                        tamano: 24
                        text: modelData
                        onClicked: {
                            if (modelData === "⌫") {
                                root.entradaValor = root.entradaValor.slice(0, -1)
                            } else if (modelData === ",") {
                                if (root.entradaValor.length > 0 && root.entradaValor.indexOf(",") < 0) root.entradaValor += ","
                            } else if (root.entradaValor.length < 5) {
                                root.entradaValor += modelData
                            }
                        }
                    }
                }
            }

            // Valor y validación (todos los elementos con alto fijo)
            ColumnLayout {
                visible: root.puedeEditar
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 10

                Text {
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    text: root.consigna.nombre + " · Invernadero " + root.invProg
                    font.pixelSize: 18; font.bold: true; color: Tema.tinta
                }
                Text { text: "Valor actual: " + root.fmt(root.consigna.valor) + " " + root.consigna.unidad; font.pixelSize: 16; color: Tema.tintaSecundaria }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 60
                    radius: Tema.radioBoton
                    color: Tema.superficie
                    border.color: root.fueraDeRango ? Tema.alarma : Tema.tinta
                    border.width: Tema.bordeMedio
                    Text {
                        anchors.centerIn: parent
                        text: (root.entradaValor === "" ? "--" : root.entradaValor) + " " + root.consigna.unidad
                        font.pixelSize: 28; font.weight: Tema.pesoCifra; color: Tema.tinta
                    }
                }

                // Mensaje en un hueco fijo: o el rango permitido, o el error (no empuja nada)
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 54
                    radius: Tema.radioBoton
                    color: root.fueraDeRango ? Tema.alarmaCampo : Tema.superficieSuave
                    border.color: root.fueraDeRango ? Tema.alarma : Tema.bordeSuave
                    Text {
                        anchors.fill: parent
                        anchors.margins: 8
                        verticalAlignment: Text.AlignVCenter
                        wrapMode: Text.WordWrap
                        text: root.fueraDeRango
                              ? "✗ " + root.entradaValor + " " + root.consigna.unidad + " está fuera de rango. Usa un valor entre "
                                + root.consigna.min + " y " + root.consigna.max + " " + root.consigna.unidad + "."
                              : "Rango permitido: " + root.consigna.min + " a " + root.consigna.max + " " + root.consigna.unidad
                        font.pixelSize: 14
                        font.bold: root.fueraDeRango
                        color: root.fueraDeRango ? Tema.alarmaOscuro : Tema.tintaSecundaria
                    }
                }

                Item { Layout.fillHeight: true }

                Text {
                    visible: root.entradaValor === ""
                    text: "Escribe el nuevo valor con el teclado"
                    font.pixelSize: 14; color: Tema.tintaSecundaria
                }
                BigButton {
                    Layout.fillWidth: true
                    primary: true
                    enabled: root.entradaValor !== "" && !root.fueraDeRango
                    text: "Añadir a los cambios pendientes"
                    onClicked: {
                        var error = ctrl.cambiarConsigna(root.invProg - 1, root.consignaSel, root.valorNumerico)
                        if (error === "") root.entradaValor = ""
                    }
                }
            }
        }
    }
}
