import QtQuick
import QtQuick.Layouts
import App 1.0

// Menú lateral izquierdo: las 5 secciones de primer nivel, cada una con icono y nombre,
// siempre en el mismo sitio (memoria espacial con guantes). Al estar en vertical deja libre
// toda la altura para el contenido, que es la dimensión que falta en el panel de 1024 × 600.
// La sección activa: fondo claro y franja de acento a la izquierda (el verde pino = «aquí estás»).
// «Volver» no está aquí sino en la cabecera, junto a la ruta.
Rectangle {
    id: barra
    implicitWidth: modoOficina ? 132 : 106
    color: Tema.barra
    property string currentTab: "Inicio"
    // Alarmas sin reconocer, para el contador sobre el icono
    property int pendientes: {
        var n = 0, l = ctrl.alarmas
        for (var i = 0; i < l.length; ++i) if (!l[i].reconocida) n++
        return n
    }
    property bool hayAlta: {
        var l = ctrl.alarmas
        for (var i = 0; i < l.length; ++i) if (!l[i].reconocida && l[i].prioridad === "alta") return true
        return false
    }

    signal navigate(string tab)

    Rectangle { anchors.right: parent.right; width: 1.5; height: parent.height; color: Tema.bordeBarra }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 6
        anchors.rightMargin: 7.5
        spacing: 6

        Repeater {
            // clave de la sección · nombre visible · icono
            model: [["Inicio", "Inicio", "inicio"], ["Alarmas", "Alarmas", "alarmas"],
                    ["Program.", "Programación", "programacion"], ["Histórico", "Histórico", "historico"],
                    ["Usuario", "Usuario", "usuario"]]

            Rectangle {
                id: boton
                property bool activo: barra.currentTab === modelData[0]
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.maximumHeight: 120
                radius: Tema.radioBoton
                color: zona.pressed ? Tema.pulsado : activo ? Tema.superficie : "transparent"
                border.color: activo ? Tema.tinta : "transparent"
                border.width: activo ? Tema.bordeFino : 0

                // Franja de acento de la sección activa
                Rectangle {
                    visible: boton.activo
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.margins: Tema.bordeFino
                    width: 5
                    color: Tema.acento
                }

                Column {
                    anchors.centerIn: parent
                    spacing: 6
                    Item {
                        width: 32; height: 32
                        anchors.horizontalCenter: parent.horizontalCenter
                        Icono {
                            anchors.fill: parent
                            nombre: modelData[2]
                            tamano: 32
                            grosor: boton.activo ? 2.4 : 2
                            color: boton.activo ? Tema.acento : Tema.tinta
                        }
                        // Contador de alarmas sin reconocer (rojo si hay alguna de prioridad alta)
                        Rectangle {
                            visible: modelData[0] === "Alarmas" && barra.pendientes > 0
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.rightMargin: -10
                            anchors.topMargin: -6
                            width: Math.max(22, cuenta.implicitWidth + 10); height: 22; radius: 11
                            color: barra.hayAlta ? Tema.alarma : Tema.aviso
                            border.color: barra.hayAlta ? Tema.alarmaBorde : Tema.avisoBorde
                            border.width: 1.5
                            Text {
                                id: cuenta
                                anchors.centerIn: parent
                                text: barra.pendientes
                                font.pixelSize: 13; font.bold: true
                                color: barra.hayAlta ? Tema.tintaInversa : Tema.tinta
                            }
                        }
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: modelData[1]
                        font.pixelSize: modoOficina ? 15 : 12.5
                        font.bold: boton.activo
                        color: Tema.tinta
                    }
                }

                MouseArea {
                    id: zona
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: barra.navigate(modelData[0])
                }
            }
        }
        Item { Layout.fillHeight: true }
    }
}
