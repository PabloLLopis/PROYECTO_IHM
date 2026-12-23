#ifndef SIMULADORINVERNADERO_H
#define SIMULADORINVERNADERO_H

// ---------------------------------------------------------------------------
// SIMULADOR DEL INVERNADERO
// Simula los 3 invernaderos (1 s real = 1 min simulado). Es una clase C++ con
// propiedades y señales que la aplicación usa solo a través de su interfaz pública:
// solo ControladorInvernadero la llama (leerSimulador, controlAutomatico y
// enviarAlSimulador).
// ---------------------------------------------------------------------------

#include <QObject>
#include <QTimer>
#include <QVector>

class SimuladorInvernadero : public QObject
{
    Q_OBJECT
    Q_PROPERTY(double tempExterior READ tempExterior NOTIFY actualizado)
    Q_PROPERTY(double humExterior READ humExterior NOTIFY actualizado)
    Q_PROPERTY(double radiacion READ radiacion NOTIFY actualizado)
    Q_PROPERTY(QString hora READ hora NOTIFY actualizado)
    Q_PROPERTY(bool aguaDisponible READ aguaDisponible NOTIFY actualizado)

public:
    static constexpr int NumInvernaderos = 3;
    static constexpr int NumSectores = 3;

    explicit SimuladorInvernadero(QObject *parent = nullptr);

    double tempExterior() const { return m_tempExt; }
    double humExterior() const { return m_humExt; }
    double radiacion() const { return m_rad; }
    QString hora() const;
    int minutoDelDia() const { return m_minuto % 1440; }
    bool aguaDisponible() const { return m_agua; }

    // Lecturas de sensores. Un sensor sin datos devuelve NaN.
    Q_INVOKABLE double temperatura(int inv) const;
    Q_INVOKABLE double humedad(int inv) const;
    Q_INVOKABLE double humedadSuelo(int inv, int sector) const;
    Q_INVOKABLE bool bombaAveriada(int inv) const;

    // Estado real de los actuadores
    Q_INVOKABLE bool bomba(int inv) const;
    Q_INVOKABLE bool valvula(int inv, int sector) const;
    Q_INVOKABLE int ventana(int inv) const;
    Q_INVOKABLE bool calefaccion(int inv) const;
    Q_INVOKABLE int malla(int inv) const;

    // Órdenes a los actuadores
    Q_INVOKABLE void setBomba(int inv, bool on);
    Q_INVOKABLE void setValvula(int inv, int sector, bool abierta);
    Q_INVOKABLE void setVentana(int inv, int porcentaje);
    Q_INVOKABLE void setCalefaccion(int inv, bool on);
    Q_INVOKABLE void setMalla(int inv, int porcentaje);

    // Fallos provocados para la demostración: "helada", "bomba", "sensor", "agua"
    Q_INVOKABLE void provocarFallo(const QString &tipo, int inv);
    Q_INVOKABLE void repararFallos();

signals:
    void actualizado();

private:
    struct Inv {
        double temp = 18, hum = 75;
        double suelo[NumSectores] = {30, 30, 30};
        bool bomba = false, calef = false, bombaRota = false, sensorOk = true;
        bool valv[NumSectores] = {false, false, false};
        int ventana = 0, malla = 0;
    };
    void paso();

    QTimer m_timer;
    QVector<Inv> m_inv;
    int m_minuto = 18 * 60;   // la simulación empieza a las 18:00
    double m_tempExt = 4, m_humExt = 82, m_rad = 0;
    bool m_agua = true, m_frio = false;
};

#endif
