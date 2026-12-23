import QtQuick
import QtQuick.Controls
import App 1.0

// Botón táctil común (RNF-05). Tres aspectos distintos para que no se confundan (ley de semejanza):
//  · primary  → relleno verde pino (Tema.primario): SOLO para la acción principal de la pantalla
//  · selected → fondo salvia, borde grueso y negrita: opción elegida en un selector
//  · normal   → fondo blanco y borde fino
// Tres pesos visuales escalonados (relleno > borde grueso > borde fino) para leer la jerarquía de un vistazo.
// Radio casi recto (Tema.radioBoton): los botones son «placas» rectangulares; las etiquetas
// de estado, en cambio, son píldoras redondeadas y no se confunden con un botón.
// Desactivado: gris salvia con texto legible (contraste 5,4:1).
Button {
    id: control
    implicitHeight: 54
    implicitWidth: 160
    property bool primary: false
    property bool selected: false
    property int tamano: 16        // tamaño del texto

    font.family: Tema.familia

    property string icono: ""      // nombre de un Icono propio, opcional, a la izquierda del texto
    readonly property color colorTexto: !control.enabled ? Tema.tintaDesactivada : control.primary ? Tema.tintaInversa : Tema.tinta

    contentItem: Item {
        implicitWidth: fila.implicitWidth
        implicitHeight: fila.implicitHeight
        Row {
            id: fila
            anchors.centerIn: parent
            spacing: 7
            Icono {
                visible: control.icono !== ""
                anchors.verticalCenter: parent.verticalCenter
                nombre: control.icono
                tamano: Math.round(control.tamano * 1.25)
                color: control.colorTexto
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, control.availableWidth - (control.icono !== "" ? control.tamano * 1.25 + 7 : 0))
                text: control.text
                font.family: Tema.familia
                font.pixelSize: control.tamano
                font.bold: control.primary || control.selected
                color: control.colorTexto
                elide: Text.ElideRight
            }
        }
    }

    background: Rectangle {
        radius: Tema.radioBoton
        color: {
            if (!control.enabled) return Tema.desactivadoFondo
            if (control.primary) return control.pressed ? Tema.primarioPulsado : Tema.primario
            if (control.pressed) return Tema.pulsado
            if (control.selected) return Tema.seleccion
            return Tema.superficie
        }
        border.color: !control.enabled ? Tema.bordeDesactivado
                      : control.primary ? Tema.primario
                      : control.selected ? Tema.tinta : Tema.bordeControl
        border.width: control.selected ? Tema.bordeGrueso : Tema.bordeFino
    }
}
