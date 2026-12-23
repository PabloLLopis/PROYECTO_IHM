import QtQuick
import QtQuick.Layouts
import App 1.0

// C1 · Banda de alarmas (RF-11). Siempre ocupa el mismo alto para que la pantalla no salte al
// aparecer una alarma (estabilidad, destino común). Sin alarmas muestra el estado «todo en orden».
// Prioridad por forma, color y texto: triángulo y rojo = alarma alta; rombo y ámbar = aviso.
Rectangle {
    id: banner
    // Alarma alta o media más prioritaria sin reconocer (la lista ya viene ordenada)
    property var alarma: {
        var l = ctrl.alarmas
        for (var i = 0; i < l.length; ++i)
            if (!l[i].reconocida && l[i].prioridad !== "baja")
                return l[i]
        return null
    }
    property int otras: {
        var n = 0, l = ctrl.alarmas
        for (var i = 0; i < l.length; ++i) if (!l[i].reconocida) n++
        return Math.max(0, n - (alarma ? 1 : 0))
    }
    property bool alta: alarma !== null && alarma.prioridad === "alta"
    property color tinta: alta ? Tema.tintaInversa : Tema.tinta

    height: 56
    color: alarma === null ? Tema.bandaOk : alta ? Tema.alarma : Tema.aviso
    border.color: alarma === null ? Tema.bordeSuave : alta ? Tema.alarmaBorde : Tema.avisoBorde
    border.width: alarma === null ? 1 : 2.5

    signal clicked(int id)

    MouseArea {
        anchors.fill: parent
        enabled: banner.alarma !== null || banner.otras > 0
        cursorShape: Qt.PointingHandCursor
        onClicked: banner.alarma !== null ? banner.clicked(banner.alarma.id) : window.switchTab("Alarmas")
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 8
        spacing: 12

        // Icono: ✓ sin alarmas, rombo = aviso, triángulo = alarma
        Item {
            Layout.preferredWidth: 28; Layout.preferredHeight: 28
            // ✓ todo en orden; círculo = solo avisos leves (prioridad baja), igual que en la lista de alarmas
            Text {
                visible: banner.alarma === null && banner.otras === 0
                anchors.centerIn: parent
                text: "✓"; font.pixelSize: 20; font.bold: true; color: Tema.ok
            }
            Rectangle {
                visible: banner.alarma === null && banner.otras > 0
                anchors.centerIn: parent
                width: 18; height: 18; radius: 9
                color: "transparent"; border.color: Tema.tinta; border.width: 2
            }
            Rectangle {
                visible: banner.alarma !== null && !banner.alta
                anchors.centerIn: parent
                width: 21; height: 21; rotation: 45
                color: Tema.superficie; border.color: Tema.tinta; border.width: Tema.bordeMedio
            }
            Text {
                visible: banner.alarma !== null && !banner.alta
                anchors.centerIn: parent
                text: "!"; font.bold: true; font.pixelSize: 15; color: Tema.tinta
            }
            Text {
                visible: banner.alta
                anchors.centerIn: parent
                text: "▲"; font.pixelSize: 26; color: Tema.tintaInversa
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            Text {
                Layout.fillWidth: true
                elide: Text.ElideRight
                text: banner.alarma === null ? (banner.otras > 0 ? "Sin alarmas urgentes · " + banner.otras + " aviso(s) leve(s) en Alarmas"
                                                                  : "Sin alarmas pendientes")
                      : (banner.alta ? "ALARMA: " : "AVISO: ") + banner.alarma.tipo + " · " + banner.alarma.invNombre
                        + (banner.otras > 0 ? "   (+" + banner.otras + " más)" : "")
                font.pixelSize: banner.alarma === null ? 15 : 17
                font.bold: banner.alarma !== null
                color: banner.alarma === null ? Tema.tintaSecundaria : banner.tinta
            }
            Text {
                visible: banner.alarma !== null
                Layout.fillWidth: true
                elide: Text.ElideRight
                text: banner.alarma ? banner.alarma.que + " · desde las " + banner.alarma.hora : ""
                font.pixelSize: 14
                color: banner.tinta
            }
        }

        // Acciones directas sobre la alarma
        Rectangle {
            visible: banner.alarma !== null
            Layout.preferredWidth: 150; Layout.preferredHeight: 44
            radius: Tema.radioBoton
            color: banner.alta ? Tema.superficie : Tema.primario
            Text {
                anchors.centerIn: parent
                text: "Qué hacer ›"; font.pixelSize: 15; font.bold: true
                color: banner.alta ? Tema.alarma : Tema.tintaInversa
            }
            MouseArea { anchors.fill: parent; onClicked: banner.clicked(banner.alarma.id) }
        }
        Rectangle {
            visible: banner.alarma !== null && ctrl.permisos.reconocer
            Layout.preferredWidth: 120; Layout.preferredHeight: 44
            radius: Tema.radioBoton
            color: "transparent"
            border.color: banner.tinta; border.width: 2
            Text {
                anchors.centerIn: parent
                text: "Reconocer"; font.pixelSize: 15; font.bold: true; color: banner.tinta
            }
            MouseArea { anchors.fill: parent; onClicked: ctrl.reconocerAlarma(banner.alarma.id) }
        }
    }
}
