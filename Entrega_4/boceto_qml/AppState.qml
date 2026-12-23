pragma Singleton
import QtQuick

QtObject {
    id: root

    // Rol y usuario actual ("Encargado", "Operario", "Técnica", "Gerente")
    property string usuarioNombre: "Vicente"
    property string usuarioRol: "Encargado"
    property string horaActual: "18:40"
    property bool avisosMovil: true

    // Navegación
    property int invernaderoSeleccionado: 3
    property string actuadorSeleccionado: "Calefacción"

    // Estado simulado de los 3 invernaderos
    property var invernaderos: [
        { id: 1, nombre: "Invernadero 1", temp: 21, humAire: 65, tendencia: "estable", estado: "normal", aviso: "Sin avisos", calefManual: false, ventanasAbiertas: 0, s1: 68, s2: 70, s3: 64 },
        { id: 2, nombre: "Invernadero 2", temp: 23, humAire: 68, tendencia: "estable", estado: "normal", aviso: "Sin avisos", calefManual: false, ventanasAbiertas: 0, s1: 65, s2: 78, s3: 66 },
        { id: 3, nombre: "Invernadero 3", temp: 6,  humAire: 71, tendencia: "↓ 1 °C por hora", estado: "aviso", aviso: "Riesgo de helada", calefManual: true, ventanasAbiertas: 20, s1: 64, s2: 65, s3: 66 }
    ]

    // Alarma activa (C1)
    property bool alarmaActiva: true
    property bool alarmaReconocida: false

    // Consigna de clima editable
    property int tempMinimaInv3: 8

    // Programas de riego Inv 1
    property var riegosSector3: [
        { hora: "06:30", duracion: 15 }
    ]

    function resolverHeladaInv3() {
        var copia = JSON.parse(JSON.stringify(invernaderos))
        copia[2].calefManual = false
        copia[2].ventanasAbiertas = 0
        copia[2].estado = "normal"
        copia[2].aviso = "Sin avisos"
        copia[2].tendencia = "↑ Subiendo"
        invernaderos = copia
        alarmaActiva = false
    }
}