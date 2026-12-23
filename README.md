<div align="center">

# 🌱 Invernadero automatizado · Interfaz de supervisión

### Proyecto de IHM · Entrega 5 · Aplicación

Aplicación **Qt Quick (QML)** con la lógica en **C++**, conectada al simulador del invernadero.
Parte del prototipo navegable de la Entrega 4.

![Qt 6](https://img.shields.io/badge/Qt-6-41CD52?logo=qt&logoColor=white)
![QML](https://img.shields.io/badge/Interfaz-QML-2C3E50)
![C++](https://img.shields.io/badge/Lógica-C%2B%2B-00599C?logo=cplusplus&logoColor=white)
![MinGW 64](https://img.shields.io/badge/Kit-MinGW%2064%20bits-555555)
![Entrega](https://img.shields.io/badge/Entrega-5-orange)

*Trabajo hecho por César Lozano Grau*

</div>

---

## 📑 Contenido

- [🛠️ Compilar y ejecutar en el laboratorio](#️-compilar-y-ejecutar-en-el-laboratorio)
- [👤 Usuarios de prueba](#-usuarios-de-prueba)
- [🗂️ Estructura](#️-estructura)
- [🔥 Demostración con fallos](#-demostración-con-fallos)
- [🤖 Declaración de uso de IA](#-declaración-de-uso-de-ia)

---

## 🛠️ Compilar y ejecutar en el laboratorio

1. Abrir `invernadero_app.pro` en **Qt Creator** (Qt 6, kit **MinGW 64 bits**).
2. Compilar y ejecutar con <kbd>Ctrl</kbd> + <kbd>R</kbd>.
3. Elegir la plataforma:

| Plataforma | Resolución | Cómo arrancarla |
| --- | --- | --- |
| 🖐️ **Panel de la caseta** | 1024 × 600 | Sin argumentos |
| 🖥️ **Ordenador de la oficina** | 1920 × 1080 | Añadir `--oficina` en *Projects → Run → Command line arguments* |

> [!NOTE]
> Si la pantalla es menor que 1920 × 1080, en modo oficina la ventana se abre maximizada.

---

## 👤 Usuarios de prueba

| Usuario | Rol | PIN |
| --- | --- | :---: |
| Vicente | Encargado | `1111` |
| Laura | Técnica | `2222` |
| Operario | Operario | `3333` |
| Gerente | Gerente | `4444` |

---

## 🗂️ Estructura

### ⚙️ Lógica (C++)

| Archivo | Qué hace |
| --- | --- |
| `simuladorinvernadero.h/.cpp` | Simulador de los 3 invernaderos (1 s real = 1 min simulado). |
| `controladorinvernadero.h/.cpp` | Lógica: control automático, alarmas, órdenes, roles, programación con revisión, tendencias. |
| `historico.h/.cpp` | Histórico de alarmas y eventos en `historico.csv` (carpeta de datos de la aplicación). |

### 🎨 Interfaz (QML)

| Archivo | Qué hace |
| --- | --- |
| `main.qml` | Ventana: cabecera con «Volver» y ruta, menú lateral, banda de alarmas y pantalla actual. |
| `Tema.qml` | Sistema de diseño: colores, tipografía (Bahnschrift), radios y bordes en un solo sitio. |
| `Icono.qml` | Iconos propios del grupo, dibujados con QtQuick.Shapes (sin imágenes ni bibliotecas de terceros). |
| `HeaderBar`, `NavBar`, `AlarmBanner`, `BigButton`, `GraficaTemp` | Componentes comunes. |
| `*View.qml` | Pantallas: Inicio (C0P), Detalle (C3), Mando (C4/C5), Alarmas (C6/C7), Tendencias (C8), Programación (C9/C10), Revisar cambios (C11), Histórico (C12), Usuario (C2). |
| `PanelPruebas.qml` | Panel de pruebas (F9) para provocar fallos en el simulador. No forma parte de la interfaz de los usuarios. |

### 🧩 Arquitectura

```mermaid
flowchart LR
    QML["🎨 Interfaz QML<br/>main.qml · *View.qml"] -->|solo usa el objeto ctrl| CTRL["⚙️ Controlador<br/>controladorinvernadero"]
    CTRL -->|leerSimulador · controlAutomatico · enviarAlSimulador| SIM["🌡️ Simulador<br/>simuladorinvernadero"]
    CTRL --> HIST["📜 Histórico<br/>historico.csv"]
```

La interfaz solo usa el objeto `ctrl`; el controlador es el único que llama al simulador,
desde `leerSimulador()`, `controlAutomatico()` y `enviarAlSimulador()` en `controladorinvernadero.cpp`.

---

## 🔥 Demostración con fallos

Pulsar <kbd>F9</kbd> para abrir el panel de pruebas y provocar:

- ❄️ **Helada**
- 🚱 **Corte de agua**
- 🔧 **Bomba averiada**
- 📡 **Sensor sin datos**

> [!TIP]
> Con la helada, el invernadero 3 (calefacción en manual y apagada) da el aviso de riesgo en unos
> segundos y la alarma de helada en menos de un minuto.

**«Reparar todos los fallos»** devuelve las temperaturas y el suministro a la normalidad.

---

## 🤖 Declaración de uso de IA

**Herramienta:** Claude (Anthropic).

Se ha usado para generar el simulador, el controlador en C++ y la adaptación de las vistas QML a partir
de las Entregas 1–4, y después para:

- las correcciones de usabilidad tras la evaluación heurística (cambios pendientes visibles, confirmaciones, gráficas con umbrales),
- el sistema de diseño (`Tema.qml`),
- los iconos (`Icono.qml`),
- el menú lateral y el botón «Volver» en la cabecera.

El grupo ha revisado, probado y justificado todos los cambios.
