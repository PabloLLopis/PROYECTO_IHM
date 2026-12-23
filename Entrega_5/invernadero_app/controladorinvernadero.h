#ifndef CONTROLADORINVERNADERO_H
#define CONTROLADORINVERNADERO_H

// Lógica de la aplicación (Entrega 5). La interfaz QML solo habla con esta clase,
// y esta clase solo usa la interfaz pública del simulador.
//  · Control automático de los equipos en automático (Entrega 3 · asignación de funciones)
//  · Alarmas según la tabla de diseño de la Entrega 3 (RF-03, RF-04, RF-05, RF-11, RF-13)
//  · Órdenes manuales, roles (RF-09, RF-10) y cambios con revisión previa (RF-07, RF-08, RNF-03)
//  · Histórico en fichero y series para las tendencias (RF-06)

#include <QObject>
#include <QVariantList>
#include <QVector>
#include "historico.h"

class SimuladorInvernadero;

class ControladorInvernadero : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QVariantList invernaderos READ invernaderos NOTIFY datosCambiados)
    Q_PROPERTY(QVariantMap exterior READ exterior NOTIFY datosCambiados)
    Q_PROPERTY(QString hora READ hora NOTIFY datosCambiados)
    Q_PROPERTY(QVariantList alarmas READ alarmas NOTIFY alarmasCambiadas)
    Q_PROPERTY(QVariantList historico READ historico NOTIFY historicoCambiado)
    Q_PROPERTY(QVariantList cambiosPendientes READ cambiosPendientes NOTIFY cambiosCambiados)
    Q_PROPERTY(QString usuario READ usuario NOTIFY sesionCambiada)
    Q_PROPERTY(QString rol READ rol NOTIFY sesionCambiada)
    Q_PROPERTY(QVariantMap permisos READ permisos NOTIFY sesionCambiada)

public:
    explicit ControladorInvernadero(SimuladorInvernadero *sim, QObject *parent = nullptr);

    QVariantList invernaderos() const;
    QVariantMap exterior() const;
    QString hora() const;
    QVariantList alarmas() const;
    QVariantList historico() const { return m_historico.registros(); }
    QVariantList cambiosPendientes() const;
    QString usuario() const { return m_usuario; }
    QString rol() const { return m_rol; }
    QVariantMap permisos() const;

    // Sesión y permisos (Entrega 3 · 5.2)
    Q_INVOKABLE bool iniciarSesion(const QString &nombre, const QString &pin);
    Q_INVOKABLE void cerrarSesion();
    Q_INVOKABLE bool puede(const QString &accion) const;

    // Alarmas
    Q_INVOKABLE QVariantMap alarma(int id) const;
    Q_INVOKABLE void reconocerAlarma(int id);

    // Mando de actuadores: 0 bomba, 1 válvulas, 2 ventanas, 3 calefacción, 4 mallas
    Q_INVOKABLE bool cambiarModo(int inv, int act, bool manual);
    Q_INVOKABLE bool ordenar(int inv, int act, bool encender);

    // Programación (C9, C10) con revisión antes de aplicar (C11)
    Q_INVOKABLE QVariantList riegos(int inv, int sector) const;
    Q_INVOKABLE QVariantList consignas(int inv) const;
    Q_INVOKABLE void anadirRiego(int inv, int sector, int hora, int minuto, int duracion);
    Q_INVOKABLE void quitarRiego(int inv, int sector, int indice);
    Q_INVOKABLE QString cambiarConsigna(int inv, int indice, double valor);   // "" si es válido
    Q_INVOKABLE void quitarCambio(int indice);   // quita un solo cambio pendiente
    Q_INVOKABLE void aplicarCambios();
    Q_INVOKABLE void descartarCambios();

    // Tendencias: variable "temp", "hum" o "suelo"; minutos = intervalo (60, 1440, 10080)
    Q_INVOKABLE QVariantList serie(int inv, const QString &variable, int sector, int minutos) const;
    Q_INVOKABLE QVariantList riegosEnSerie(int inv, int sector, int minutos) const;

    Q_INVOKABLE QString exportarSerie(int inv, const QString &variable, int sector, int minutos);
    Q_INVOKABLE QString rutaHistorico() const { return m_historico.ruta(); }

signals:
    void datosCambiados();
    void alarmasCambiadas();
    void historicoCambiado();
    void cambiosCambiados();
    void sesionCambiada();
    void mensaje(const QString &texto);

private:
    struct Actuador { QString nombre; bool manual = false; bool on = false; int valor = 0; };
    struct Riego { int hora; int minuto; int duracion; };
    struct Consigna { QString nombre; QString unidad; double valor, min, max; };
    struct Alarma {
        int id; QString clave, tipo, prioridad, que, accion, hora, quien, horaRec;
        int inv; int sector; int act; bool reconocida = false;
    };
    struct Cambio { QString tipo, texto; int inv, sector, indice; Riego riego; double valor; };
    struct Muestra { double temp, hum, suelo[3]; bool riego[3]; };

    void alActualizar();
    void leerSimulador();
    void controlAutomatico();
    void ejecutarRiegos();
    void enviarAlSimulador(int inv);
    void evaluarAlarmas();
    void activarAlarma(const QString &clave, const QString &tipo, const QString &prioridad,
                       int inv, int sector, int act, const QString &que, const QString &accion);
    void registrar(const QString &tipo, int inv, const QString &texto, bool sistema = false);
    QString nombreInv(int inv) const;
    double tendencia(int inv) const;   // °C por hora en los últimos 30 min

    SimuladorInvernadero *m_sim;
    Historico m_historico;
    QString m_usuario, m_rol;

    QVector<double> m_temp, m_hum;
    QVector<QVector<double>> m_suelo;
    QVector<int> m_minutosSinDatos;
    QVector<int> m_minutosConDatos;   // minutos seguidos con datos del sensor (para la tendencia)
    QVector<QVector<Actuador>> m_act;
    QVector<QVector<QVector<Riego>>> m_riegos;
    QVector<QVector<int>> m_riegoRestante;   // minutos que le quedan a un riego en curso
    QVector<QVector<Consigna>> m_consignas;
    QVector<Alarma> m_alarmas;
    QVector<Cambio> m_cambios;
    QVector<QVector<Muestra>> m_muestras;    // una por minuto de simulación, máx. 7 días
    int m_siguienteId = 1;
};

#endif
