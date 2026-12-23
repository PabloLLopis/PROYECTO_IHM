import QtQuick
import QtQuick.Shapes
import App 1.0

// Iconos propios del grupo, dibujados como trazos sobre una rejilla de 24 × 24
// (QtQuick.Shapes, incluido en Qt Quick: sin bibliotecas ni imágenes de terceros).
// Todos con el mismo grosor y extremos redondeados para que se lean como una familia (semejanza).
// Uso: Icono { nombre: "alarmas"; tamano: 28; color: Tema.tinta }
Item {
    id: icono
    property string nombre: ""
    property color color: Tema.tinta
    property real grosor: 2
    property int tamano: 24
    implicitWidth: tamano
    implicitHeight: tamano

    readonly property var trazos: ({
        // Navegación
        "inicio":       "M3 20 V11 Q12 1.5 21 11 V20 Z M7.5 20 V8.2 M12 20 V6 M16.5 20 V8.2 M3 14.5 H21",
        "alarmas":      "M6 17 V11 A6 6 0 0 1 18 11 V17 L20 19 H4 Z M10 21.5 A2.2 2.2 0 0 0 14 21.5",
        "programacion": "M4 6 H20 V20 H4 Z M4 10.5 H20 M8 3 V7.5 M16 3 V7.5 M8.5 15 H8.6 M12 15 H12.1 M15.5 15 H15.6",
        "historico":    "M9 6 H20 M9 12 H20 M9 18 H20 M4.5 6 H4.6 M4.5 12 H4.6 M4.5 18 H4.6",
        "usuario":      "M12 12 A4 4 0 1 0 12 4 A4 4 0 1 0 12 12 Z M4.5 21 C4.5 16.5 8 14.5 12 14.5 C16 14.5 19.5 16.5 19.5 21",
        "volver":       "M15 5 L8 12 L15 19",
        "salir":        "M14 4 H19 V20 H14 M10 8 L6 12 L10 16 M6 12 H15",
        // Variables
        "temperatura":  "M10 14.5 V5 A2 2 0 0 1 14 5 V14.5 A4 4 0 1 1 10 14.5 Z M12 9.5 V17",
        "humedad":      "M12 3.5 C9 7.5 6 10.5 6 14 A6 6 0 0 0 18 14 C18 10.5 15 7.5 12 3.5 Z",
        "suelo":        "M12 3 C10 5.8 8.5 7.7 8.5 10 A3.5 3.5 0 0 0 15.5 10 C15.5 7.7 14 5.8 12 3 Z M3 17 H21 M6 20.5 H18",
        "grafica":      "M3 20 H21 M3 20 V4 M6.5 15 L10.5 10.5 L13.5 13.5 L20 7",
        // Equipos (mismo orden que los actuadores: bomba, válvulas, ventanas, calefacción, mallas)
        "bomba":        "M12 4 A8 8 0 1 0 12.01 4 Z M10 8.5 L16 12 L10 15.5 Z",
        "valvulas":     "M4 8 L12 12 L4 16 Z M20 8 L12 12 L20 16 Z M12 12 V6 M9 6 H15",
        "ventanas":     "M4 5 H20 V19 H4 Z M12 5 V19 M4 12 H20",
        "calefaccion":  "M12 3 C13.5 7 18 9 18 14 A6 6 0 0 1 6 14 C6 11 8 9 9 7 C10 10 12 10.5 12 8 Z",
        "mallas":       "M3 6 H21 M3 6 L6 11 L9 6 L12 11 L15 6 L18 11 L21 6 M7 15 V20 M12 15 V20 M17 15 V20",
        // Acciones
        "mas":          "M12 5 V19 M5 12 H19",
        "revisar":      "M5 6 H17 M5 11 H17 M5 16 H11 M14 17 L16.5 19.5 L21 14.5",
        "exportar":     "M12 4 V15 M7 10 L12 15 L17 10 M4 19.5 H20",
        "reloj":        "M12 3 A9 9 0 1 0 12.01 3 Z M12 7.5 V12 L15 14"
    })

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: icono.color
            strokeWidth: icono.grosor
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            scale: Qt.size(icono.width / 24, icono.height / 24)
            PathSvg { path: icono.trazos[icono.nombre] || "" }
        }
    }
}
