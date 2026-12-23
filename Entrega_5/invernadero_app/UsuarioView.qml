import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import App 1.0

// C2 · Identificación de usuario (RF-10). Sin sesión se pide usuario y PIN;
// con sesión se muestra la ficha y se puede cerrar.
Item {
    id: root
    property string elegido: ""
    property string pin: ""
    property string error: ""

    // --- Sin sesión: identificación con PIN ---
    RowLayout {
        visible: ctrl.usuario === ""
        anchors.fill: parent
        anchors.margins: 20
        spacing: 20

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12
            Text { text: "¿Quién eres?"; font.pixelSize: 20; font.bold: true; color: Tema.tinta }
            Repeater {
                model: ["Vicente", "Laura", "Operario", "Gerente"]
                BigButton {
                    Layout.fillWidth: true
                    text: modelData
                    selected: root.elegido === modelData
                    onClicked: { root.elegido = modelData; root.error = "" }
                }
            }
            Text { visible: root.error !== ""; text: root.error; color: Tema.alarma; font.pixelSize: 15; font.bold: true }
            Item { Layout.fillHeight: true }
        }

        ColumnLayout {
            Layout.fillHeight: true
            spacing: 10
            Text { text: "PIN: " + (root.pin.length > 0 ? "● ".repeat(root.pin.length) : "—"); font.pixelSize: 22; font.weight: Tema.pesoCifra; color: Tema.tinta }
            GridLayout {
                columns: 3
                rowSpacing: 8
                columnSpacing: 8
                Repeater {
                    model: ["1", "2", "3", "4", "5", "6", "7", "8", "9", "Borrar", "0", "Entrar"]
                    BigButton {
                        implicitWidth: 100
                        text: modelData
                        primary: modelData === "Entrar"
                        enabled: modelData === "Entrar" ? (root.pin.length === 4 && root.elegido !== "")
                               : modelData === "Borrar" ? root.pin.length > 0 : root.pin.length < 4
                        onClicked: {
                            if (modelData === "Borrar") { root.pin = root.pin.slice(0, -1); return }
                            if (modelData !== "Entrar") { root.pin += modelData; return }
                            if (ctrl.iniciarSesion(root.elegido, root.pin)) {
                                root.pin = ""; root.error = ""
                                window.switchTab("Inicio")
                            } else {
                                root.pin = ""
                                root.error = "PIN incorrecto. Vuelve a intentarlo."
                            }
                        }
                    }
                }
            }
        }
    }

    // --- Con sesión: ficha de usuario ---
    RowLayout {
        visible: ctrl.usuario !== ""
        anchors.fill: parent
        anchors.margins: 20
        spacing: 20

        // Tarjeta izquierda con iniciales
        Rectangle {
            Layout.preferredWidth: 300
            Layout.fillHeight: true
            radius: Tema.radioTarjeta
            color: Tema.superficie
            border.color: Tema.borde

            Column {
                anchors.centerIn: parent
                spacing: 12
                Rectangle {
                    width: 84; height: 84; radius: 42
                    // Monograma con el color de marca (única superficie de acento fuera de la cabecera)
                    color: Tema.acento
                    border.color: Tema.acento; border.width: 2
                    anchors.horizontalCenter: parent.horizontalCenter
                    Text {
                        anchors.centerIn: parent
                        text: ctrl.usuario.slice(0, 1).toUpperCase()
                        font.pixelSize: 26; font.bold: true
                        font.letterSpacing: Tema.espaciadoRotulo
                        color: Tema.tintaInversa
                    }
                }
                Text {
                    text: ctrl.usuario
                    font.pixelSize: 24; font.bold: true; color: Tema.tinta
                    anchors.horizontalCenter: parent.horizontalCenter
                }
                Text {
                    text: ctrl.rol
                    font.pixelSize: 17; color: Tema.tintaTenue
                    anchors.horizontalCenter: parent.horizontalCenter
                }
            }
        }

        // Permisos del rol (Entrega 3 · 5.2) y cierre de sesión
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 14

            Rectangle {
                Layout.fillWidth: true; Layout.fillHeight: true; radius: Tema.radioTarjeta; color: Tema.superficie; border.color: Tema.borde
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 18; spacing: 8
                    Text { text: "Qué puedes hacer"; font.pixelSize: 17; font.bold: true; color: Tema.tinta }
                    Text { text: (ctrl.permisos.mandar ? "✓ " : "✗ ") + "Mandar equipos en manual"; font.pixelSize: 16; color: Tema.tinta }
                    Text { text: (ctrl.permisos.reconocer ? "✓ " : "✗ ") + "Reconocer alarmas"; font.pixelSize: 16; color: Tema.tinta }
                    Text { text: (ctrl.permisos.programar ? "✓ " : "✗ ") + "Programar el riego"; font.pixelSize: 16; color: Tema.tinta }
                    Text { text: (ctrl.permisos.consignas ? "✓ " : "✗ ") + "Cambiar consignas de clima"; font.pixelSize: 16; color: Tema.tinta }
                    Text { text: (ctrl.permisos.exportar ? "✓ " : "✗ ") + "Exportar datos"; font.pixelSize: 16; color: Tema.tinta }
                    Item { Layout.fillHeight: true }
                    // Cerrar sesión: acción secundaria, del tamaño justo y en la esquina (no compite con el contenido)
                    BigButton {
                        Layout.alignment: Qt.AlignRight
                        implicitWidth: 210
                        implicitHeight: 48
                        icono: "salir"
                        text: "Cerrar sesión"
                        onClicked: ctrl.cerrarSesion()
                    }
                }
            }
        }
    }
}
