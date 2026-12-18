import QtQuick
import QtQuick.Layouts

Rectangle {
    height: 62
    color: "#F8F8F8"
    property string currentTab: "Inicio"
    property bool canGoBack: false

    signal navigate(string tab)
    signal goBack()

    Rectangle { anchors.top: parent.top; width: parent.width; height: 1.5; color: "#222222" }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 4
        spacing: 4

        Repeater {
            model: canGoBack
                   ? ["Atrás", "Inicio", "Alarmas", "Program.", "Histórico", "Usuario"]
                   : ["Inicio", "Alarmas", "Program.", "Histórico", "Usuario"]

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 4
                color: currentTab === modelData ? "#FFFFFF" : "transparent"
                border.color: currentTab === modelData ? "#111111" : "#CCCCCC"
                border.width: currentTab === modelData ? 2 : 1

                Text {
                    anchors.centerIn: parent
                    text: modelData
                    font.pixelSize: 16
                    font.bold: currentTab === modelData
                    color: "#111111"
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        if (modelData === "Atrás") goBack()
                        else navigate(modelData)
                    }
                }
            }
        }
    }
}