pragma Singleton
import QtQuick

// Sistema de diseño: paleta, tipografía, radios y bordes en un solo sitio.
// ISA-101 / RNF-01: los neutros tienen un matiz verde-salvia (invernadero) pero son
// de baja saturación; el color saturado queda reservado a las alarmas (rojo) y avisos (ámbar).
QtObject {
    id: tema

    // ---- Tinta (texto)
    readonly property color tinta: "#1A211C"              // texto principal y bordes fuertes (16,4:1 sobre blanco)
    readonly property color tintaSecundaria: "#414B44"    // texto de apoyo (9,1:1)
    readonly property color tintaTenue: "#59625B"         // metadatos, rótulos pequeños (6,3:1)
    readonly property color tintaDesactivada: "#55605A"   // texto de controles desactivados (5,4:1 sobre su fondo)
    readonly property color tintaApagada: "#8C948D"       // texto apagado (controles sin efecto)
    readonly property color tintaInversa: "#FFFFFF"

    // ---- Superficies (figura-fondo: fondo salvia, tarjetas blancas encima)
    readonly property color fondo: "#F3F4F0"              // fondo de la ventana
    readonly property color superficie: "#FFFFFF"         // tarjetas, paneles, ventanas emergentes
    readonly property color superficieSuave: "#EAEDE7"    // avisos informativos, etiquetas «automático»
    readonly property color barra: "#E5E9E2"              // barra de navegación inferior
    readonly property color seleccion: "#DCE3D9"          // opción elegida en un selector
    readonly property color pulsado: "#C8D1C6"            // realimentación al pulsar
    readonly property color desactivadoFondo: "#E8EBE6"

    // ---- Bordes
    readonly property color borde: "#858E86"              // tarjetas en estado normal (3,4:1)
    readonly property color bordeControl: "#3C463F"       // botones normales (9,8:1)
    readonly property color bordeSuave: "#C5CCC3"         // separadores finos
    readonly property color bordeBarra: "#AEB6AD"         // pestañas inactivas de la barra inferior
    readonly property color bordeDesactivado: "#A3AAA4"
    readonly property real bordeFino: 1.5
    readonly property real bordeMedio: 2.5
    readonly property real bordeGrueso: 3

    // ---- Acento de marca (verde pino, sobrio: no compite con las alarmas)
    readonly property color acento: "#2B4C3E"             // marca, «aquí estás» (barra y pestaña activas)
    readonly property color primario: "#1E3A2F"           // relleno del botón de acción principal
    readonly property color primarioPulsado: "#335648"

    // ---- Estados anómalos (los únicos colores saturados)
    readonly property color alarma: "#B00020"
    readonly property color alarmaBorde: "#6E0014"
    readonly property color alarmaOscuro: "#800000"
    readonly property color alarmaFondo: "#FDE2E2"
    readonly property color alarmaFondoSuave: "#FFF5F5"
    readonly property color alarmaCampo: "#FFEAEA"
    readonly property color aviso: "#FFD25E"
    readonly property color avisoBorde: "#7A5600"
    readonly property color avisoFondo: "#FFF4D6"
    readonly property color avisoFondoSuave: "#FFFDF5"
    readonly property color ok: "#2F6B3F"
    readonly property color bandaOk: "#EEF2EC"

    // ---- Gráficas
    readonly property color rejilla: "#D5DBD3"
    readonly property color rangoFondo: "#DCE5DC"
    readonly property color rangoBorde: "#5C6F5C"

    // ---- Tipografía (Bahnschrift: DIN industrial de Windows 10/11; respaldo Segoe UI en main.cpp)
    readonly property string familia: "Bahnschrift"
    readonly property int pesoCifra: Font.DemiBold        // cifras grandes; si no existe SemiBold, Qt usa Bold
    readonly property real espaciadoRotulo: 1.0           // rótulos en mayúsculas
    function fuenteCanvas(px, negrita) { return (negrita ? "bold " : "") + px + "px Bahnschrift, sans-serif" }

    // ---- Radios (estilo industrial: casi rectos; solo las etiquetas de estado son «píldora»)
    readonly property int radioBoton: 3
    readonly property int radioTarjeta: 4
    readonly property int radioVentana: 6
}
