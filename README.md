# Interfaz de supervisión de un invernadero automatizado

Proyecto de la asignatura Interfaz Humano-Máquina (IHM), tema A: invernadero automatizado.

Aplicación de supervisión del riego y el clima de 3 invernaderos, hecha en Qt 6, con la interfaz en Qt Quick (QML) y la lógica en C++, conectada al simulador del invernadero.

## Grupo

| Miembro | Parte de la aplicación |
| --- | --- |
| César Lozano Grau | P1. Supervisión general |
| Joseba Nares Villanueva | P2. Alarmas |
| Pablo Llopis Sampedro | P3. Tendencias e históricos |
| Jaume Gimeno Ponz | P4. Programación del riego y del clima |

## Compilar y ejecutar en el laboratorio

Requisitos: Qt 6 (la versión instalada en los laboratorios) y Qt Creator, con  el kit MinGW 64 bits.

1. Abrir `Entrega_5/invernadero_app/invernadero_app.pro` en Qt Creator.
2. Elegir el kit **Desktop Qt 6 MinGW 64-bit** y pulsar *Configure Project*.
3. Compilar y ejecutar con Ctrl+R.

Por defecto la aplicación arranca como panel táctil de la caseta (1024 ×  600). Para el ordenador de la oficina (1920 × 1080), añadir el argumento `--oficina` en *Projects → Run → Command line arguments*.

## Para probar la aplicación

- Usuarios de prueba: Vicente (Encargado, PIN 1111), Laura (Técnica, PIN 2222), Operario (Operario, PIN 3333) y Gerente (Gerente, PIN 4444).
- La tecla **F9** abre el panel de pruebas para provocar fallos en el simulador (helada, corte de agua, bomba averiada, sensor sin datos).
- El histórico de alarmas y eventos se guarda en `historico.csv`, en la carpeta de datos de la  aplicación.

## Organización del repositorio

| Carpeta | Contenido |
| --- | --- |
| `Entrega_4/boceto_qml` | Prototipo navegable en QML sin lógica (Entrega 4). |
| `Entrega_5/invernadero_app` | Aplicación conectada al simulador (Entrega 5). |
