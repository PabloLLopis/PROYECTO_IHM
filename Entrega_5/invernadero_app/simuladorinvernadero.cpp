#include "simuladorinvernadero.h"
#include <QtMath>
#include <limits>

// Cada segundo real avanza un minuto de simulación
SimuladorInvernadero::SimuladorInvernadero(QObject *parent)
    : QObject(parent), m_inv(NumInvernaderos)
{
    // Estado inicial coherente con los escenarios de la Entrega 2
    m_inv[0].temp = 17.5; m_inv[0].suelo[0] = 33; m_inv[0].suelo[1] = 30; m_inv[0].suelo[2] = 30;
    m_inv[1].temp = 17.0; m_inv[1].suelo[0] = 35; m_inv[1].suelo[1] = 52; m_inv[1].suelo[2] = 31;
    m_inv[2].temp = 7.5;  m_inv[2].suelo[0] = 34; m_inv[2].suelo[1] = 32; m_inv[2].suelo[2] = 33;
    m_inv[2].ventana = 20;

    connect(&m_timer, &QTimer::timeout, this, &SimuladorInvernadero::paso);
    m_timer.start(1000);
}

QString SimuladorInvernadero::hora() const
{
    const int m = minutoDelDia();
    return QStringLiteral("%1:%2").arg(m / 60, 2, 10, QLatin1Char('0')).arg(m % 60, 2, 10, QLatin1Char('0'));
}

static bool valido(int inv) { return inv >= 0 && inv < SimuladorInvernadero::NumInvernaderos; }
static bool validoS(int s) { return s >= 0 && s < SimuladorInvernadero::NumSectores; }

double SimuladorInvernadero::temperatura(int inv) const
{
    if (!valido(inv)) return 0;
    if (!m_inv[inv].sensorOk) return std::numeric_limits<double>::quiet_NaN();
    return m_inv[inv].temp;
}
double SimuladorInvernadero::humedad(int inv) const { return valido(inv) ? m_inv[inv].hum : 0; }
double SimuladorInvernadero::humedadSuelo(int inv, int s) const { return valido(inv) && validoS(s) ? m_inv[inv].suelo[s] : 0; }
bool SimuladorInvernadero::bombaAveriada(int inv) const { return valido(inv) && m_inv[inv].bombaRota; }
bool SimuladorInvernadero::bomba(int inv) const { return valido(inv) && m_inv[inv].bomba; }
bool SimuladorInvernadero::valvula(int inv, int s) const { return valido(inv) && validoS(s) && m_inv[inv].valv[s]; }
int SimuladorInvernadero::ventana(int inv) const { return valido(inv) ? m_inv[inv].ventana : 0; }
bool SimuladorInvernadero::calefaccion(int inv) const { return valido(inv) && m_inv[inv].calef; }
int SimuladorInvernadero::malla(int inv) const { return valido(inv) ? m_inv[inv].malla : 0; }

void SimuladorInvernadero::setBomba(int inv, bool on) { if (valido(inv)) m_inv[inv].bomba = on; }
void SimuladorInvernadero::setValvula(int inv, int s, bool a) { if (valido(inv) && validoS(s)) m_inv[inv].valv[s] = a; }
void SimuladorInvernadero::setVentana(int inv, int p) { if (valido(inv)) m_inv[inv].ventana = qBound(0, p, 100); }
void SimuladorInvernadero::setCalefaccion(int inv, bool on) { if (valido(inv)) m_inv[inv].calef = on; }
void SimuladorInvernadero::setMalla(int inv, int p) { if (valido(inv)) m_inv[inv].malla = qBound(0, p, 100); }

void SimuladorInvernadero::provocarFallo(const QString &tipo, int inv)
{
    if (tipo == QLatin1String("agua")) { m_agua = false; return; }
    // Helada: entra de golpe una masa de aire a -4 °C, para que en la demostración se vea en
    // menos de un minuto dónde falla la protección (el invernadero con la calefacción apagada)
    if (tipo == QLatin1String("helada")) { m_frio = true; m_tempExt = -4.0; return; }
    if (!valido(inv)) return;
    if (tipo == QLatin1String("bomba")) m_inv[inv].bombaRota = true;
    else if (tipo == QLatin1String("sensor")) m_inv[inv].sensorOk = false;
}

void SimuladorInvernadero::repararFallos()
{
    // Vuelta a la normalidad para repetir la demostración: sin fallos, el exterior vuelve a su
    // temperatura normal de inmediato y los invernaderos recuperan su temperatura inicial
    m_agua = true;
    m_frio = false;
    const double h = minutoDelDia() / 60.0;
    m_tempExt = 2.0 + 5.0 * qSin((h - 9.0) / 24.0 * 2 * M_PI);
    static const double tempInicial[NumInvernaderos] = {17.5, 17.0, 7.5};
    for (int k = 0; k < NumInvernaderos; ++k) {
        Inv &i = m_inv[k];
        i.bombaRota = false;
        i.sensorOk = true;
        i.temp = tempInicial[k];
    }
    emit actualizado();
}

void SimuladorInvernadero::paso()
{
    ++m_minuto;
    const double h = minutoDelDia() / 60.0;

    // Exterior: noche fría de invierno; con el fallo "helada" baja hasta -4 °C
    const double objetivoExt = m_frio ? -4.0 : 2.0 + 5.0 * qSin((h - 9.0) / 24.0 * 2 * M_PI);
    m_tempExt += (objetivoExt - m_tempExt) * (m_frio ? 0.05 : 0.02);
    m_rad = qMax(0.0, 700.0 * qSin((h - 7.0) / 12.0 * M_PI));
    if (h < 7 || h > 19) m_rad = 0;
    m_humExt = 85 - m_rad / 40.0;

    for (Inv &i : m_inv) {
        // Temperatura interior: pérdidas con el exterior, ventilación, sol y calefacción
        const double perdidas = (0.006 + 0.0006 * i.ventana) * (i.temp - m_tempExt);
        const double sol = 0.0012 * m_rad * (1.0 - i.malla / 150.0);
        const double calor = i.calef ? 0.12 : 0.0;
        i.temp += -perdidas + sol * 0.05 + calor;
        i.hum = qBound(40.0, 75.0 + (12 - i.temp) * 0.8 - i.ventana * 0.1, 98.0);

        // Riego: solo hay caudal con bomba en marcha, sin avería y con agua
        const bool caudal = i.bomba && !i.bombaRota && m_agua;
        for (int s = 0; s < NumSectores; ++s) {
            if (caudal && i.valv[s]) i.suelo[s] = qMin(60.0, i.suelo[s] + 0.6);
            else i.suelo[s] = qMax(5.0, i.suelo[s] - (m_rad > 0 ? 0.012 : 0.003));
        }
    }
    emit actualizado();
}
