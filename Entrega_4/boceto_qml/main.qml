import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import App 1.0

ApplicationWindow {
    id: window
    width: 1024
    height: 600
    minimumWidth: 1024
    minimumHeight: 600
    visible: true
    title: "Supervisión de Invernaderos - IHM"
    color: "#FFFFFF"

    property string currentBreadcrumb: "Inicio"
    property string activeTab: "Inicio"

    function openPage(componentUrl, crumb, tab) {
        currentBreadcrumb = crumb
        if (tab) activeTab = tab
        stack.push(componentUrl)
    }

    function switchTab(tabName) {
        activeTab = tabName
        stack.clear()
        if (tabName === "Inicio") {
            currentBreadcrumb = "Inicio"
            stack.push("qrc:/InicioView.qml")
        } else if (tabName === "Alarmas") {
            currentBreadcrumb = "Alarmas › Detalle"
            stack.push("qrc:/AlarmaDetalleView.qml")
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

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        HeaderBar {
            Layout.fillWidth: true
            breadcrumb: window.currentBreadcrumb
        }

        AlarmBanner {
            Layout.fillWidth: true
            onClicked: openPage("qrc:/AlarmaDetalleView.qml", "Alarmas › Detalle", "Alarmas")
        }

        StackView {
            id: stack
            Layout.fillWidth: true
            Layout.fillHeight: true
            initialItem: "qrc:/InicioView.qml"
        }

        NavBar {
            Layout.fillWidth: true
            currentTab: window.activeTab
            canGoBack: stack.depth > 1
            onNavigate: (tab) => switchTab(tab)
            onGoBack: {
                stack.pop()
                if (stack.depth === 1) {
                    currentBreadcrumb = activeTab
                }
            }
        }
    }
}