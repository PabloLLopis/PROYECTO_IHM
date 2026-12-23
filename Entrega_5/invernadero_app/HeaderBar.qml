import QtQuick
import App 1.0

// Cabecera: [‹ Volver] | ruta · hora/usuario. Alto fijo de 44 px.
// «Volver» está aquí, junto a la ruta sobre la que actúa (proximidad, destino común), y no en la
// barra inferior: así no se confunde con las pestañas de sección (semejanza) ni se pulsa sin querer.
// Solo aparece cuando hay a dónde volver; en las pantallas de sección la ruta empieza en el borde.
Rectangle {
    id: cabecera
    height: 44
    color: Tema.superficie
    property string breadcrumb: "Inicio"
    property bool canGoBack: false
    signal goBack()

    // Ruta: los niveles anteriores en tinta tenue y el actual en tinta fuerte
    function rutaFormateada() {
        var partes = breadcrumb.split(" › ")
        if (partes.length < 2) return breadcrumb
        var ultima = partes.pop()
        return "<font color='" + Tema.tintaTenue + "'>" + partes.join(" › ") + " › </font>" + ultima
    }

    // Botón «‹ Volver»: zona táctil de 120 × 44 (toda la altura), dibujo algo más pequeño dentro
    Item {
        id: volver
        visible: cabecera.canGoBack
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: visible ? 120 : 0

        Rectangle {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 4
            anchors.topMargin: 5
            anchors.bottomMargin: 5
            radius: Tema.radioBoton
            color: zonaVolver.pressed ? Tema.acento : "transparent"
            border.color: zonaVolver.pressed ? Tema.acento : Tema.tinta
            border.width: Tema.bordeFino

            Row {
                anchors.centerIn: parent
                spacing: 6
                Icono {
                    anchors.verticalCenter: parent.verticalCenter
                    nombre: "volver"
                    tamano: 20
                    grosor: 2.4
                    color: zonaVolver.pressed ? Tema.tintaInversa : Tema.tinta
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Volver"
                    font.family: Tema.familia
                    font.pixelSize: 16
                    font.bold: true
                    color: zonaVolver.pressed ? Tema.tintaInversa : Tema.tinta
                }
            }
        }

        MouseArea {
            id: zonaVolver
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: cabecera.goBack()
        }
    }

    // Separador vertical entre «Volver» y la ruta
    Rectangle {
        id: separador
        visible: cabecera.canGoBack
        anchors.left: volver.right
        anchors.leftMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        width: 1
        height: 26
        color: Tema.bordeBarra
    }

    Text {
        anchors.left: cabecera.canGoBack ? separador.right : parent.left
        anchors.leftMargin: cabecera.canGoBack ? 14 : 20
        anchors.right: hora.left
        anchors.rightMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        text: cabecera.rutaFormateada()
        textFormat: Text.StyledText
        elide: Text.ElideLeft
        font.family: Tema.familia
        font.pixelSize: 19
        font.bold: true
        color: Tema.tinta
    }

    Text {
        id: hora
        anchors.right: parent.right
        anchors.rightMargin: 20
        anchors.verticalCenter: parent.verticalCenter
        text: ctrl.hora + " · " + (ctrl.usuario === "" ? "Sin sesión" : ctrl.usuario + " (" + ctrl.rol + ")")
        font.family: Tema.familia
        font.pixelSize: 15
        color: Tema.tintaSecundaria
    }

    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 1
        color: Tema.bordeSuave
    }
}
