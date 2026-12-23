import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import App 1.0

// C11 · Revisar y confirmar cambios: nada se aplica sin confirmar (RNF-03).
// Cada cambio se puede quitar por separado; descartar todo también pide confirmación.
Item {
    id: root
    function dos(n) { return (n < 10 ? "0" : "") + n }
    // Cómo quedará la programación del sector después de aplicar (antes → después)
    function resultado(c) {
        if (c.tipo !== "riego" && c.tipo !== "quitar") return ""
        var actual = ctrl.riegos(c.inv, c.sector), l = ctrl.cambiosPendientes, r = []
        for (var i = 0; i < actual.length; ++i) {
            var quitado = false
            for (var j = 0; j < l.length; ++j)
                if (l[j].tipo === "quitar" && l[j].inv === c.inv && l[j].sector === c.sector && l[j].indice === i) quitado = true
            if (!quitado) r.push(actual[i].texto)
        }
        for (var k = 0; k < l.length; ++k)
            if (l[k].tipo === "riego" && l[k].inv === c.inv && l[k].sector === c.sector)
                r.push(dos(l[k].hora) + ":" + dos(l[k].minuto) + " · " + l[k].duracion + " min")
        var antes = []
        for (var a = 0; a < actual.length; ++a) antes.push(actual[a].texto)
        return "Sector " + (c.sector + 1) + ", cada día — antes: " + (antes.length ? antes.join(", ") : "ninguno")
               + "  →  después: " + (r.length ? r.join(", ") : "ninguno")
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 10

        Text {
            text: ctrl.cambiosPendientes.length > 0 ? "Se aplicarán estos " + ctrl.cambiosPendientes.length + " cambio(s):" : "No hay cambios pendientes"
            font.pixelSize: 20; font.bold: true; color: Tema.tinta
        }

        ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 8
            clip: true
            model: ctrl.cambiosPendientes
            delegate: Rectangle {
                width: ListView.view.width
                height: detalle.visible ? 70 : 54
                radius: Tema.radioTarjeta
                color: Tema.superficie
                border.color: Tema.borde
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14; anchors.rightMargin: 6
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2
                        Text { Layout.fillWidth: true; text: modelData.texto; font.pixelSize: 16; font.bold: true; color: Tema.tinta; elide: Text.ElideRight }
                        Text {
                            id: detalle
                            Layout.fillWidth: true
                            visible: text !== ""
                            text: root.resultado(modelData)
                            font.pixelSize: 13; color: Tema.tintaSecundaria; elide: Text.ElideRight
                        }
                    }
                    BigButton { implicitWidth: 110; implicitHeight: 44; text: "Quitar"; onClicked: ctrl.quitarCambio(index) }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 16
            // Acción destructiva: secundaria, más estrecha y separada de «Aplicar»
            BigButton {
                Layout.preferredWidth: 260
                enabled: ctrl.cambiosPendientes.length > 0
                text: "Descartar todos…"
                onClicked: confirmarDescartar.open()
            }
            Item { Layout.fillWidth: true }
            BigButton {
                Layout.preferredWidth: 420
                primary: true
                enabled: ctrl.cambiosPendientes.length > 0
                text: "Aplicar cambios ›"
                onClicked: confirmar.open()
            }
        }
    }

    Popup {
        id: confirmar
        anchors.centerIn: parent
        width: 540
        height: 240
        modal: true
        focus: true
        background: Rectangle { radius: Tema.radioVentana; color: Tema.superficie; border.color: Tema.tinta; border.width: Tema.bordeMedio }
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 24
            spacing: 14
            Text { text: "¿Aplicar " + ctrl.cambiosPendientes.length + " cambio(s)?"; font.pixelSize: 22; font.bold: true; color: Tema.tinta }
            Text {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                text: "Se aplican al momento y quedan registrados en el histórico con tu nombre y la hora."
                font.pixelSize: 15
                color: Tema.tintaSecundaria
            }
            Item { Layout.fillHeight: true }
            RowLayout {
                Layout.fillWidth: true
                spacing: 14
                BigButton { Layout.fillWidth: true; text: "Cancelar"; onClicked: confirmar.close() }
                BigButton {
                    Layout.fillWidth: true
                    primary: true
                    text: "Aplicar"
                    onClicked: { ctrl.aplicarCambios(); confirmar.close(); window.switchTab("Program.") }
                }
            }
        }
    }

    // Descartar también se confirma: es irreversible
    Popup {
        id: confirmarDescartar
        anchors.centerIn: parent
        width: 540
        height: 240
        modal: true
        focus: true
        background: Rectangle { radius: Tema.radioVentana; color: Tema.superficie; border.color: Tema.tinta; border.width: Tema.bordeMedio }
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 24
            spacing: 14
            Text { text: "¿Descartar " + ctrl.cambiosPendientes.length + " cambio(s)?"; font.pixelSize: 22; font.bold: true; color: Tema.tinta }
            Text {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                text: "Se perderán todos los cambios pendientes y no se puede deshacer. Si solo sobra uno, usa «Quitar» en su fila."
                font.pixelSize: 15
                color: Tema.tintaSecundaria
            }
            Item { Layout.fillHeight: true }
            RowLayout {
                Layout.fillWidth: true
                spacing: 14
                BigButton { Layout.fillWidth: true; primary: true; text: "No, mantenerlos"; onClicked: confirmarDescartar.close() }
                BigButton {
                    Layout.fillWidth: true
                    text: "Sí, descartar"
                    onClicked: { ctrl.descartarCambios(); confirmarDescartar.close(); window.switchTab("Program.") }
                }
            }
        }
    }
}
