pragma Singleton
import QtQuick

// Estado de navegación de la interfaz.
// En la Entrega 5 los datos ya no están aquí: vienen del controlador en C++ (ctrl),
// que a su vez lee el simulador.
QtObject {
    id: root

    // Navegación
    property int invernaderoSeleccionado: 3      // 1, 2 o 3
    property int actuadorSeleccionado: 3         // 0 bomba, 1 válvulas, 2 ventanas, 3 calefacción, 4 mallas
    property int sectorSeleccionado: 0           // 0, 1 o 2: sector con el que se abre la tendencia (C8)
    property bool abrirEditorRiego: false        // Programación abre el editor del sector elegido (desde Tendencias)
    property int alarmaSeleccionada: -1          // id de la alarma abierta en C6
}
