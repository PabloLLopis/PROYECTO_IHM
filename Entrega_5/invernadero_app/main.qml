import QtQuick
import QtQuick.Window
import QtQuick.Controls
import QtQuick.Layouts
import App 1.0

ApplicationWindow {
    id: window
    width: modoOficina ? 1920 : 1024
    height: modoOficina ? 1080 : 600
    minimumWidth: 1024
    minimumHeight: 600
    visible: true
    visibility: modoOficina && (Screen.width < 1920 || Screen.height < 1080) ? Window.Maximized : Window.AutomaticVisibility
    title: "Supervisión de Invernaderos - IHM"
    color: Tema.fondo
    // Tipografía común (Bahnschrift) para los controles; los Text la toman de QGuiApplication (main.cpp)
    font.family: Tema.familia

    property string currentBreadcrumb: "Inicio"
    property string activeTab: "Inicio"

    // Migas de pan de las páginas abiertas encima de la pestaña, para restaurarlas al volver atrás
    property var migas: []

    function openPage(componentUrl, crumb, tab) {
        var m = migas.slice(); m.push(currentBreadcrumb); migas = m
        currentBreadcrumb = crumb
        if (tab) activeTab = tab
        stack.push(componentUrl)
    }

    function switchTab(tabName) {
        activeTab = tabName
        migas = []
        stack.clear()
        if (tabName === "Inicio") {
            currentBreadcrumb = "Inicio"
            stack.push("qrc:/InicioView.qml")
        } else if (tabName === "Alarmas") {
            currentBreadcrumb = "Alarmas"
            stack.push("qrc:/AlarmasView.qml")
        } else if (tabName === "Program.") {
            currentBreadcrumb = "Programación"
            stack.push("qrc:/ProgramacionView.qml")
        } else if (tabName === "Histórico") {
            currentBreadcrumb = "Histórico"
            stack.push("qrc:/HistoricoView.qml")
        } else if (tabName === "Usuario") {
            currentBreadcrumb = "Usuario"
            stack.push("qrc:/UsuarioView.qml")
        }
    }

    // Vuelve a la pantalla anterior y restaura su ruta
    function volver() {
        if (stack.depth <= 1) return
        stack.pop()
        var m = migas.slice()
        currentBreadcrumb = m.length > 0 ? m.pop() : activeTab
        migas = m
    }

    // Abre el detalle (C6) de una alarma
    function abrirAlarma(id) {
        AppState.alarmaSeleccionada = id
        openPage("qrc:/AlarmaDetalleView.qml", "Alarmas › Detalle", "Alarmas")
    }

    // Cabecera arriba a todo el ancho; debajo, el menú lateral a la izquierda y, a su derecha,
    // la banda de alarmas y la pantalla actual
    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        HeaderBar {
            Layout.fillWidth: true
            breadcrumb: window.currentBreadcrumb
            canGoBack: stack.depth > 1
            onGoBack: window.volver()
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            NavBar {
                Layout.fillHeight: true
                currentTab: window.activeTab
                onNavigate: (tab) => switchTab(tab)
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 0

                AlarmBanner {
                    Layout.fillWidth: true
                    onClicked: (id) => window.abrirAlarma(id)
                }

                StackView {
                    id: stack
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    initialItem: "qrc:/InicioView.qml"
                }
            }
        }
    }

    // Mensajes breves del sistema (confirmaciones, permisos)
    Rectangle {
        id: aviso
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 24
        width: textoAviso.implicitWidth + 40
        height: 46
        radius: Tema.radioBoton
        color: Tema.tinta
        opacity: 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: 200 } }
        Text { id: textoAviso; anchors.centerIn: parent; color: Tema.tintaInversa; font.pixelSize: 15 }
        Timer { id: ocultar; interval: 4500; onTriggered: aviso.opacity = 0 }
    }
    function mostrarAviso(texto) {
        textoAviso.text = texto
        aviso.opacity = 0.95
        ocultar.restart()
    }
    Connections {
        target: ctrl
        function onMensaje(texto) { window.mostrarAviso(texto) }
    }

    // Panel de pruebas para provocar fallos en el simulador durante la demostración (F9)
    PanelPruebas { id: panelPruebas }
    Shortcut { sequence: "F9"; onActivated: panelPruebas.open() }

    // Ordenador de la oficina: volver también con Esc, Retroceso o el botón «atrás» del ratón
    Shortcut { sequences: ["Esc", "Backspace"]; enabled: stack.depth > 1; onActivated: window.volver() }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.BackButton
        onClicked: window.volver()
    }
}
