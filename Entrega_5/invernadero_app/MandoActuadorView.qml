import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import App 1.0

// C4 · Mando del actuador (RF-09). Cada orden pasa por la confirmación C5 (RNF-03).
Item {
    id: root
    property int invIndice: AppState.invernaderoSeleccionado - 1
    property var inv: ctrl.invernaderos[invIndice]
    property var act: inv.actuadores[AppState.actuadorSeleccionado]
    // Lo que el usuario elige antes de revisar y enviar
    property bool modoManual: act.manual
    property bool encender: !act.on
    property string ultimaOrden: "Ninguna todavía"

    // Verbos propios de cada equipo: 0 bomba, 1 válvulas, 2 ventanas, 3 calefacción, 4 mallas
    readonly property var verboOn: ["Poner en marcha", "Abrir", "Abrir", "Encender", "Extender"]
    readonly property var verboOff: ["Parar", "Cerrar", "Cerrar", "Apagar", "Recoger"]
    property string textoOn: verboOn[AppState.actuadorSeleccionado]
    property string textoOff: verboOff[AppState.actuadorSeleccionado]

    function textoOrden() {
        if (root.modoManual !== root.act.manual)
            return root.modoManual ? "Pasar a manual" : "Pasar a automático"
        return root.encender ? root.textoOn : root.textoOff
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 20

        // Columna izquierda: Estado real y última orden
        ColumnLayout {
            Layout.preferredWidth: 360
            Layout.fillHeight: true
            spacing: 14

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: Tema.radioTarjeta
                color: Tema.superficie
                border.color: Tema.borde
                Column {
                    anchors.margins: 18
                    anchors.fill: parent
                    spacing: 10
                    Text { text: "Estado real · " + root.act.nombre; color: Tema.tintaTenue; font.pixelSize: 15; font.capitalization: Font.AllUppercase; font.letterSpacing: Tema.espaciadoRotulo }
                    Text { text: root.act.estado; font.pixelSize: 32; font.weight: Tema.pesoCifra; color: Tema.tinta }
                    Rectangle {
                        width: modoReal.implicitWidth + 20; height: 28; radius: 14
                        color: root.act.manual ? Tema.tinta : Tema.superficieSuave
                        Text {
                            id: modoReal
                            anchors.centerIn: parent
                            text: root.act.manual ? "Modo manual" : "Modo automático"
                            color: root.act.manual ? Tema.tintaInversa : Tema.tintaSecundaria
                            font.pixelSize: 13
                            font.bold: root.act.manual
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: Tema.radioTarjeta
                color: Tema.superficie
                border.color: Tema.borde
                Column {
                    anchors.margins: 18
                    anchors.fill: parent
                    spacing: 10
                    Text { text: "Última orden"; color: Tema.tintaTenue; font.pixelSize: 15; font.capitalization: Font.AllUppercase; font.letterSpacing: Tema.espaciadoRotulo }
                    Text { text: root.ultimaOrden; font.pixelSize: 20; font.bold: true; color: Tema.tinta }
                }
            }
        }

        // Columna derecha: Selector de modo y orden
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 14

            Text { text: "Modo"; font.pixelSize: 18; font.bold: true; color: Tema.tinta }
            RowLayout {
                Layout.fillWidth: true
                spacing: 12
                BigButton {
                    Layout.fillWidth: true
                    text: "Manual"
                    selected: root.modoManual
                    onClicked: root.modoManual = true
                }
                BigButton {
                    Layout.fillWidth: true
                    text: "Automático"
                    selected: !root.modoManual
                    onClicked: root.modoManual = false
                }
            }

            // Las órdenes solo se pueden dar a un equipo que ya está en manual
            Text { text: "Orden (solo en manual)"; font.pixelSize: 18; font.bold: true; color: Tema.tinta; opacity: root.act.manual && root.modoManual ? 1.0 : 0.4 }
            RowLayout {
                Layout.fillWidth: true
                spacing: 12
                BigButton {
                    Layout.fillWidth: true
                    text: root.textoOn
                    enabled: root.act.manual && root.modoManual
                    selected: enabled && root.encender
                    onClicked: root.encender = true
                }
                BigButton {
                    Layout.fillWidth: true
                    text: root.textoOff
                    enabled: root.act.manual && root.modoManual
                    selected: enabled && !root.encender
                    onClicked: root.encender = false
                }
            }

            Item { Layout.fillHeight: true }

            BigButton {
                Layout.fillWidth: true
                primary: true
                enabled: ctrl.permisos.mandar || ctrl.usuario === ""
                text: ctrl.usuario === "" ? "Identifícate para dar órdenes ›" : "Revisar y enviar orden ›"
                onClicked: {
                    if (ctrl.usuario === "") window.switchTab("Usuario")
                    else confirmPopup.open()
                }
            }
        }
    }

    // Contenedor C5: Confirmación modal
    Popup {
        id: confirmPopup
        anchors.centerIn: parent
        width: 540
        height: 260
        modal: true
        focus: true

        background: Rectangle {
            radius: Tema.radioVentana
            color: Tema.superficie
            border.color: Tema.tinta
            border.width: Tema.bordeMedio
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 24
            spacing: 14

            Text { text: "Confirmar orden"; font.pixelSize: 22; font.bold: true; color: Tema.tinta }
            Text {
                text: root.inv.nombre + " · " + root.act.nombre
                font.pixelSize: 17; font.bold: true; color: Tema.tinta
            }
            Text {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                text: root.textoOrden() + ". La orden queda registrada a tu nombre."
                font.pixelSize: 15
                color: Tema.tintaSecundaria
            }

            Item { Layout.fillHeight: true }

            RowLayout {
                Layout.fillWidth: true
                spacing: 14
                BigButton {
                    Layout.fillWidth: true
                    text: "Cancelar"
                    onClicked: confirmPopup.close()
                }
                BigButton {
                    Layout.fillWidth: true
                    primary: true
                    text: root.textoOrden()
                    onClicked: {
                        var orden = root.textoOrden()
                        var ok = (root.modoManual !== root.act.manual)
                                 ? ctrl.cambiarModo(root.invIndice, AppState.actuadorSeleccionado, root.modoManual)
                                 : ctrl.ordenar(root.invIndice, AppState.actuadorSeleccionado, root.encender)
                        if (ok) root.ultimaOrden = orden
                        confirmPopup.close()
                    }
                }
            }
        }
    }
}
