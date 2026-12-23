#include "controladorinvernadero.h"
#include <cmath>
#include "simuladorinvernadero.h"
#include <QtMath>
#include <QDir>
#include <QFile>
#include <QStandardPaths>
#include <QTextStream>
#include <algorithm>

static const int NI = SimuladorInvernadero::NumInvernaderos;
static const int NS = SimuladorInvernadero::NumSectores;
static const double SueloMin = 25, SueloMax = 40;          // rango normal de humedad del suelo (%)
static const double UmbralRiesgoHelada = 6, UmbralHelada = 2; // Entrega 3 · diseño de las alarmas

static QString num(double v, int d = 1) { return QLocale(QLocale::Spanish).toString(v, 'f', d); }

ControladorInvernadero::ControladorInvernadero(SimuladorInvernadero *sim, QObject *parent)
    : QObject(parent), m_sim(sim),
      m_temp(NI, 0), m_hum(NI, 0), m_suelo(NI, QVector<double>(NS, 0)), m_minutosSinDatos(NI, 0), m_minutosConDatos(NI, 0),
      m_act(NI), m_riegos(NI, QVector<QVector<Riego>>(NS)), m_riegoRestante(NI, QVector<int>(NS, 0)),
      m_consignas(NI), m_muestras(NI)
{
    for (int i = 0; i < NI; ++i) {
        m_act[i] = { {QStringLiteral("Bomba")}, {QStringLiteral("Válvulas")}, {QStringLiteral("Ventanas")},
                     {QStringLiteral("Calefacción")}, {QStringLiteral("Mallas")} };
        m_consignas[i] = {
            {QStringLiteral("Temperatura mínima de calefacción"), QStringLiteral("°C"), 8, 4, 15},
            {QStringLiteral("Temperatura de ventilación"), QStringLiteral("°C"), 26, 18, 35},
            {QStringLiteral("Humedad máxima de ventilación"), QStringLiteral("%"), 85, 60, 95},
            {QStringLiteral("Radiación para sombrear"), QStringLiteral("W/m²"), 600, 300, 900} };
        for (int s = 0; s < NS; ++s)
            m_riegos[i][s] = { {8, s * 15, 15} };   // un riego por la mañana en cada sector
    }
    // Escenario 1.2: alguien dejó la calefacción del invernadero 3 en manual y apagada
    m_act[2][3].manual = true;

    connect(m_sim, &SimuladorInvernadero::actualizado, this, &ControladorInvernadero::alActualizar);
    connect(&m_historico, &Historico::cambiado, this, &ControladorInvernadero::historicoCambiado);
    registrar(QStringLiteral("Sesión"), -1, QStringLiteral("Arranque de la aplicación"));
}

// ------------------------------------------------------------------ ciclo
void ControladorInvernadero::alActualizar()
{
    leerSimulador();
    ejecutarRiegos();
    controlAutomatico();
    evaluarAlarmas();
    emit datosCambiados();
}

void ControladorInvernadero::leerSimulador()
{
    for (int i = 0; i < NI; ++i) {
        const double t = m_sim->temperatura(i);
        if (qIsNaN(t)) { ++m_minutosSinDatos[i]; m_minutosConDatos[i] = 0; }
        else { m_temp[i] = t; m_minutosSinDatos[i] = 0; ++m_minutosConDatos[i]; }
        m_hum[i] = m_sim->humedad(i);
        Muestra m{m_temp[i], m_hum[i], {}, {}};
        for (int s = 0; s < NS; ++s) {
            m_suelo[i][s] = m_sim->humedadSuelo(i, s);
            m.suelo[s] = m_suelo[i][s];
            m.riego[s] = m_sim->valvula(i, s) && m_sim->bomba(i);
        }
        // Estado real de los actuadores
        m_act[i][0].on = m_sim->bomba(i);
        bool alguna = false;
        for (int s = 0; s < NS; ++s) alguna = alguna || m_sim->valvula(i, s);
        m_act[i][1].on = alguna;
        m_act[i][2].valor = m_sim->ventana(i);
        m_act[i][3].on = m_sim->calefaccion(i);
        m_act[i][4].valor = m_sim->malla(i);

        m_muestras[i].append(m);
        if (m_muestras[i].size() > 10080) m_muestras[i].removeFirst();
    }
}

// Riegos programados: el sistema los ejecuta en los sectores con válvulas en automático
void ControladorInvernadero::ejecutarRiegos()
{
    const int ahora = m_sim->minutoDelDia();
    for (int i = 0; i < NI; ++i) {
        if (m_act[i][1].manual) continue;
        for (int s = 0; s < NS; ++s) {
            for (const Riego &r : m_riegos[i][s])
                if (r.hora * 60 + r.minuto == ahora) {
                    m_riegoRestante[i][s] = r.duracion;
                    registrar(QStringLiteral("Acción"), i, QStringLiteral("Riego programado del sector %1 (%2 min)").arg(s + 1).arg(r.duracion), true);
                }
            if (m_riegoRestante[i][s] > 0) --m_riegoRestante[i][s];
        }
    }
}

// Control automático: solo actúa sobre los equipos en automático
void ControladorInvernadero::controlAutomatico()
{
    const bool agua = m_sim->aguaDisponible();
    for (int i = 0; i < NI; ++i) {
        const Consigna &tMin = m_consignas[i][0], &tVen = m_consignas[i][1], &hMax = m_consignas[i][2], &rSom = m_consignas[i][3];
        bool regando = false;
        for (int s = 0; s < NS; ++s) regando = regando || m_riegoRestante[i][s] > 0;

        if (!m_act[i][1].manual)
            for (int s = 0; s < NS; ++s) m_sim->setValvula(i, s, m_riegoRestante[i][s] > 0);
        // Ante corte de agua o avería, el sistema para la bomba aunque esté en manual (Entrega 3 · 5.1)
        if (!agua || m_sim->bombaAveriada(i)) m_sim->setBomba(i, false);
        else if (!m_act[i][0].manual) m_sim->setBomba(i, regando);

        if (!m_act[i][3].manual) {
            if (m_temp[i] < tMin.valor) m_sim->setCalefaccion(i, true);
            else if (m_temp[i] > tMin.valor + 0.3) m_sim->setCalefaccion(i, false);
        }
        if (!m_act[i][2].manual) {
            int v = 0;
            if (m_temp[i] < tMin.valor + 1.0) v = 0;                       // con frío, cerradas
            else if (m_temp[i] > tVen.valor + 4) v = 100;
            else if (m_temp[i] > tVen.valor) v = 50;
            else if (m_hum[i] > hMax.valor) v = 25;
            m_sim->setVentana(i, v);
        }
        if (!m_act[i][4].manual)
            m_sim->setMalla(i, m_sim->radiacion() > rSom.valor ? 50 : 0);
    }
}

// ------------------------------------------------------------------ alarmas
void ControladorInvernadero::activarAlarma(const QString &clave, const QString &tipo, const QString &prioridad,
                                           int inv, int sector, int act, const QString &que, const QString &accion)
{
    for (Alarma &a : m_alarmas)
        if (a.clave == clave) { a.que = que; a.accion = accion; return; }   // sigue activa: actualiza el texto
    Alarma a{m_siguienteId++, clave, tipo, prioridad, que, accion, m_sim->hora(), QString(), QString(), inv, sector, act};
    m_alarmas.append(a);
    registrar(QStringLiteral("Alarma"), inv, tipo + QStringLiteral(": ") + que, true);
}

void ControladorInvernadero::evaluarAlarmas()
{
    QStringList activas;
    auto activar = [&](const QString &clave, const QString &tipo, const QString &prio, int inv, int sector, int act,
                       const QString &que, const QString &accion) {
        activas << clave;
        activarAlarma(clave, tipo, prio, inv, sector, act, que, accion);
    };

    if (!m_sim->aguaDisponible())
        activar(QStringLiteral("agua"), QStringLiteral("Corte de agua"), QStringLiteral("alta"), -1, -1, 0,
                QStringLiteral("No hay agua para regar. El sistema ha parado las bombas."),
                QStringLiteral("Revisa el suministro de agua. Los riegos se reanudan al volver el agua."));

    for (int i = 0; i < NI; ++i) {
        const QString inv = QString::number(i);
        if (m_minutosSinDatos[i] >= 1)
            activar(QStringLiteral("sensor") + inv, QStringLiteral("Sensor sin datos"), QStringLiteral("alta"), i, -1, -1,
                    QStringLiteral("El sensor de temperatura interior no da datos desde hace %1 min.").arg(m_minutosSinDatos[i]),
                    QStringLiteral("Revisa el sensor. Mientras tanto, comprueba la temperatura en el invernadero."));
        else {
            const double t = m_temp[i], tend = tendencia(i);
            const Actuador &cal = m_act[i][3];
            const QString estadoCal = cal.manual ? (cal.on ? QStringLiteral("en manual y encendida") : QStringLiteral("en manual y apagada"))
                                                 : (cal.on ? QStringLiteral("encendida") : QStringLiteral("apagada"));
            const QString accion = cal.manual ? QStringLiteral("Pasa la calefacción a automático y cierra las ventanas.")
                                              : QStringLiteral("Comprueba que la calefacción funciona y cierra las ventanas.");
            if (t <= UmbralHelada)
                activar(QStringLiteral("helada") + inv, QStringLiteral("Helada"), QStringLiteral("alta"), i, -1, 3,
                        QStringLiteral("%1 °C. La calefacción está %2.").arg(num(t), estadoCal),
                        accion + QStringLiteral(" Si no arranca, llama al instalador."));
            else if (t <= UmbralRiesgoHelada && tend < 0)
                activar(QStringLiteral("riesgo") + inv, QStringLiteral("Riesgo de helada"), QStringLiteral("media"), i, -1, 3,
                        QStringLiteral("%1 °C y bajando %2 °C por hora. La calefacción está %3.").arg(num(t), num(-tend), estadoCal),
                        accion);
            // El riesgo de helada sigue activo hasta que la temperatura vuelve por encima del umbral (RF-13)
            else if (t <= UmbralRiesgoHelada + 0.5)
                for (const Alarma &a : m_alarmas) if (a.clave == QStringLiteral("riesgo") + inv) activas << a.clave;
        }
        if (m_sim->bombaAveriada(i))
            activar(QStringLiteral("bomba") + inv, QStringLiteral("Bomba averiada"), QStringLiteral("media"), i, -1, 0,
                    QStringLiteral("La bomba de riego está en fallo. Los riegos de este invernadero no se hacen."),
                    QStringLiteral("Revisa la bomba o avisa al instalador."));
        for (int s = 0; s < NS; ++s) {
            const double h = m_suelo[i][s];
            if (h < SueloMin || h > SueloMax)
                activar(QStringLiteral("suelo%1_%2").arg(i).arg(s), QStringLiteral("Humedad del suelo fuera de rango"),
                        QStringLiteral("baja"), i, s, 1,
                        QStringLiteral("Sector %1: %2 % (rango normal %3–%4 %).").arg(s + 1).arg(num(h, 0)).arg(SueloMin).arg(SueloMax),
                        h > SueloMax ? QStringLiteral("Revisa el riego del sector %1: hay demasiada agua.").arg(s + 1)
                                     : QStringLiteral("Revisa el riego del sector %1: falta agua.").arg(s + 1));
        }
    }

    // Se cierran solas las que ya no cumplen la condición (Entrega 3 · 5.1)
    for (int k = m_alarmas.size() - 1; k >= 0; --k)
        if (!activas.contains(m_alarmas[k].clave)) {
            registrar(QStringLiteral("Alarma"), m_alarmas[k].inv, QStringLiteral("Resuelta: ") + m_alarmas[k].tipo, true);
            m_alarmas.removeAt(k);
        }
    emit alarmasCambiadas();
}

double ControladorInvernadero::tendencia(int inv) const
{
    const auto &m = m_muestras[inv];
    if (m.size() < 31) return 0;
    // Si el sensor ha estado sin datos en los últimos 30 min, la tendencia no es fiable
    if (m_minutosConDatos[inv] < 30) return 0;
    return (m.last().temp - m[m.size() - 31].temp) * 2.0;   // diferencia en 30 min, en °C por hora
}

QVariantList ControladorInvernadero::alarmas() const
{
    static const QStringList orden{QStringLiteral("alta"), QStringLiteral("media"), QStringLiteral("baja")};
    QVector<Alarma> l = m_alarmas;
    std::stable_sort(l.begin(), l.end(), [](const Alarma &a, const Alarma &b) {
        const int pa = orden.indexOf(a.prioridad), pb = orden.indexOf(b.prioridad);
        return pa != pb ? pa < pb : a.hora > b.hora;
    });
    QVariantList r;
    for (const Alarma &a : l)
        r << QVariantMap{{"id", a.id}, {"tipo", a.tipo}, {"prioridad", a.prioridad}, {"inv", a.inv},
                         {"invNombre", nombreInv(a.inv)}, {"sector", a.sector}, {"act", a.act},
                         {"que", a.que}, {"accion", a.accion}, {"hora", a.hora},
                         {"reconocida", a.reconocida}, {"quien", a.quien}, {"horaRec", a.horaRec}};
    return r;
}

QVariantMap ControladorInvernadero::alarma(int id) const
{
    for (const QVariant &v : alarmas())
        if (v.toMap().value("id").toInt() == id) return v.toMap();
    return {};
}

void ControladorInvernadero::reconocerAlarma(int id)
{
    if (!puede(QStringLiteral("reconocer"))) { emit mensaje(QStringLiteral("Tu rol no permite reconocer alarmas")); return; }
    for (Alarma &a : m_alarmas)
        if (a.id == id && !a.reconocida) {
            a.reconocida = true;
            a.quien = m_usuario;
            a.horaRec = m_sim->hora();
            registrar(QStringLiteral("Alarma"), a.inv, QStringLiteral("Reconocida: ") + a.tipo);
            emit alarmasCambiadas();
            emit mensaje(QStringLiteral("Alarma reconocida. Sigue activa mientras dure la causa."));
        }
}

// ------------------------------------------------------------------ datos para la interfaz
QString ControladorInvernadero::nombreInv(int inv) const
{
    return inv < 0 ? QStringLiteral("Todos los invernaderos") : QStringLiteral("Invernadero %1").arg(inv + 1);
}

QString ControladorInvernadero::hora() const { return m_sim->hora(); }

QVariantMap ControladorInvernadero::exterior() const
{
    return {{"temp", m_sim->tempExterior()}, {"hum", m_sim->humExterior()}, {"rad", m_sim->radiacion()},
            {"agua", m_sim->aguaDisponible()}};
}

QVariantList ControladorInvernadero::invernaderos() const
{
    static const QStringList cultivos{QStringLiteral("Tomate"), QStringLiteral("Tomate"), QStringLiteral("Pimiento")};
    const QVariantList als = alarmas();
    QVariantList r;
    for (int i = 0; i < NI; ++i) {
        QString estado = QStringLiteral("normal"), aviso = QStringLiteral("Sin avisos");
        for (const QVariant &v : als) {
            const QVariantMap a = v.toMap();
            if (a["inv"].toInt() != i && a["inv"].toInt() != -1) continue;
            if (estado == QLatin1String("normal")) aviso = a["tipo"].toString();
            if (a["prioridad"] == QLatin1String("alta")) { estado = QStringLiteral("alarma"); aviso = a["tipo"].toString(); break; }
            estado = QStringLiteral("aviso");
        }
        QVariantList sectores, acts;
        for (int s = 0; s < NS; ++s)
            sectores << QVariantMap{{"nombre", QStringLiteral("Sector %1").arg(s + 1)}, {"humSuelo", qRound(m_suelo[i][s])},
                                    {"fuera", m_suelo[i][s] < SueloMin || m_suelo[i][s] > SueloMax},
                                    {"regando", m_sim->valvula(i, s) && m_sim->bomba(i)}};
        bool algunoManual = false;
        for (int a = 0; a < m_act[i].size(); ++a) {
            const Actuador &x = m_act[i][a];
            QString est;
            switch (a) {
            case 0: est = x.on ? QStringLiteral("En marcha") : QStringLiteral("Parada"); break;
            case 1: est = x.on ? QStringLiteral("Abiertas") : QStringLiteral("Cerradas"); break;
            case 2: est = x.valor ? QStringLiteral("Abiertas %1 %").arg(x.valor) : QStringLiteral("Cerradas"); break;
            case 3: est = x.on ? QStringLiteral("Encendida") : QStringLiteral("Apagada"); break;
            default: est = x.valor ? QStringLiteral("Extendidas %1 %").arg(x.valor) : QStringLiteral("Recogidas"); break;
            }
            if (a == 0 && m_sim->bombaAveriada(i)) est = QStringLiteral("Averiada");
            algunoManual = algunoManual || x.manual;
            acts << QVariantMap{{"nombre", x.nombre}, {"estado", est}, {"manual", x.manual}, {"on", x.on || x.valor > 0}};
        }
        const double tend = tendencia(i);
        r << QVariantMap{{"id", i + 1}, {"nombre", nombreInv(i)}, {"cultivo", cultivos[i]},
                         {"temp", m_minutosSinDatos[i] > 0 ? QVariant() : QVariant(m_temp[i])},
                         {"humAire", qRound(m_hum[i])},
                         {"tendencia", m_minutosSinDatos[i] > 0 ? QStringLiteral("Sin datos del sensor")
                                     : tend < -0.5 ? QStringLiteral("↓ %1 °C por hora").arg(num(-tend))
                                     : tend > 0.5 ? QStringLiteral("↑ %1 °C por hora").arg(num(tend)) : QStringLiteral("→ estable")},
                         {"bajando", tend < -0.5}, {"estado", estado}, {"aviso", aviso},
                         {"algunoManual", algunoManual}, {"sectores", sectores}, {"actuadores", acts}};
    }
    return r;
}

// ------------------------------------------------------------------ sesión
bool ControladorInvernadero::iniciarSesion(const QString &nombre, const QString &pin)
{
    // Usuarios de prueba (PIN en el manual de usuario)
    static const QList<QStringList> usuarios{
        {QStringLiteral("Vicente"), QStringLiteral("Encargado"), QStringLiteral("1111")},
        {QStringLiteral("Laura"), QStringLiteral("Técnica"), QStringLiteral("2222")},
        {QStringLiteral("Operario"), QStringLiteral("Operario"), QStringLiteral("3333")},
        {QStringLiteral("Gerente"), QStringLiteral("Gerente"), QStringLiteral("4444")}};
    for (const QStringList &u : usuarios)
        if (u[0] == nombre && u[2] == pin) {
            m_usuario = u[0];
            m_rol = u[1];
            emit sesionCambiada();
            registrar(QStringLiteral("Sesión"), -1, m_usuario + QStringLiteral(" inicia sesión (") + m_rol + QStringLiteral(")"));
            return true;
        }
    return false;
}

void ControladorInvernadero::cerrarSesion()
{
    if (!m_usuario.isEmpty()) registrar(QStringLiteral("Sesión"), -1, m_usuario + QStringLiteral(" cierra sesión"));
    m_usuario.clear();
    m_rol.clear();
    emit sesionCambiada();
}

bool ControladorInvernadero::puede(const QString &accion) const
{
    const QString &r = m_rol;
    if (r.isEmpty()) return false;
    if (accion == QLatin1String("mandar") || accion == QLatin1String("reconocer")) return r != QLatin1String("Gerente");
    if (accion == QLatin1String("programar") || accion == QLatin1String("consignas"))
        return r == QLatin1String("Encargado") || r == QStringLiteral("Técnica");
    if (accion == QLatin1String("exportar")) return r == QStringLiteral("Técnica") || r == QLatin1String("Gerente");
    return false;
}

QVariantMap ControladorInvernadero::permisos() const
{
    return {{"mandar", puede(QStringLiteral("mandar"))}, {"reconocer", puede(QStringLiteral("reconocer"))},
            {"programar", puede(QStringLiteral("programar"))}, {"consignas", puede(QStringLiteral("consignas"))},
            {"exportar", puede(QStringLiteral("exportar"))}};
}

// ------------------------------------------------------------------ mando
void ControladorInvernadero::enviarAlSimulador(int inv)
{
    const QVector<Actuador> &a = m_act[inv];
    if (a[0].manual && m_sim->aguaDisponible() && !m_sim->bombaAveriada(inv)) m_sim->setBomba(inv, a[0].on);
    if (a[1].manual) for (int s = 0; s < NS; ++s) m_sim->setValvula(inv, s, a[1].on);
    if (a[2].manual) m_sim->setVentana(inv, a[2].valor);
    if (a[3].manual) m_sim->setCalefaccion(inv, a[3].on);
    if (a[4].manual) m_sim->setMalla(inv, a[4].valor);
}

bool ControladorInvernadero::cambiarModo(int inv, int act, bool manual)
{
    if (!puede(QStringLiteral("mandar"))) { emit mensaje(QStringLiteral("Tu rol no permite mandar equipos")); return false; }
    if (inv < 0 || inv >= NI || act < 0 || act >= m_act[inv].size()) return false;
    Actuador &a = m_act[inv][act];
    a.manual = manual;
    if (manual) {   // al pasar a manual, el equipo se queda como está
        a.on = act == 0 ? m_sim->bomba(inv) : act == 3 ? m_sim->calefaccion(inv) : a.on;
    }
    registrar(QStringLiteral("Acción"), inv, a.nombre + (manual ? QStringLiteral(" a manual") : QStringLiteral(" a automático")));
    controlAutomatico();
    emit datosCambiados();
    return true;
}

bool ControladorInvernadero::ordenar(int inv, int act, bool encender)
{
    if (!puede(QStringLiteral("mandar"))) { emit mensaje(QStringLiteral("Tu rol no permite mandar equipos")); return false; }
    if (inv < 0 || inv >= NI || act < 0 || act >= m_act[inv].size() || !m_act[inv][act].manual) return false;
    Actuador &a = m_act[inv][act];
    a.on = encender;
    a.valor = encender ? (act == 4 ? 50 : 100) : 0;
    enviarAlSimulador(inv);
    registrar(QStringLiteral("Acción"), inv, a.nombre + (encender ? QStringLiteral(": encender / abrir") : QStringLiteral(": apagar / cerrar")));
    emit datosCambiados();
    return true;
}

// ------------------------------------------------------------------ programación
QVariantList ControladorInvernadero::riegos(int inv, int sector) const
{
    QVariantList r;
    if (inv < 0 || inv >= NI || sector < 0 || sector >= NS) return r;
    for (const Riego &x : m_riegos[inv][sector])
        r << QVariantMap{{"texto", QStringLiteral("%1:%2 · %3 min").arg(x.hora, 2, 10, QLatin1Char('0'))
                                                   .arg(x.minuto, 2, 10, QLatin1Char('0')).arg(x.duracion)}};
    return r;
}

QVariantList ControladorInvernadero::consignas(int inv) const
{
    QVariantList r;
    if (inv < 0 || inv >= NI) return r;
    for (const Consigna &c : m_consignas[inv])
        r << QVariantMap{{"nombre", c.nombre}, {"unidad", c.unidad}, {"valor", c.valor}, {"min", c.min}, {"max", c.max}};
    return r;
}

void ControladorInvernadero::anadirRiego(int inv, int sector, int hora, int minuto, int duracion)
{
    if (!puede(QStringLiteral("programar"))) { emit mensaje(QStringLiteral("Tu rol no permite programar el riego")); return; }
    Cambio c{QStringLiteral("riego"), QStringLiteral("%1 · Sector %2: añadir riego a las %3:%4, %5 min")
             .arg(nombreInv(inv)).arg(sector + 1).arg(hora, 2, 10, QLatin1Char('0')).arg(minuto, 2, 10, QLatin1Char('0')).arg(duracion),
             inv, sector, -1, {hora, minuto, duracion}, 0};
    m_cambios.append(c);
    emit cambiosCambiados();
    emit mensaje(QStringLiteral("Riego añadido a los cambios pendientes"));
}

void ControladorInvernadero::quitarRiego(int inv, int sector, int indice)
{
    if (!puede(QStringLiteral("programar"))) { emit mensaje(QStringLiteral("Tu rol no permite programar el riego")); return; }
    if (indice < 0 || indice >= m_riegos[inv][sector].size()) return;
    // Si ya está marcado para quitar, no se repite (al aplicar se quitaría dos veces)
    for (const Cambio &x : m_cambios)
        if (x.tipo == QLatin1String("quitar") && x.inv == inv && x.sector == sector && x.indice == indice) return;
    const Riego &r = m_riegos[inv][sector][indice];
    m_cambios.append({QStringLiteral("quitar"), QStringLiteral("%1 · Sector %2: quitar el riego de las %3:%4")
                      .arg(nombreInv(inv)).arg(sector + 1).arg(r.hora, 2, 10, QLatin1Char('0')).arg(r.minuto, 2, 10, QLatin1Char('0')),
                      inv, sector, indice, r, 0});
    emit cambiosCambiados();
    emit mensaje(QStringLiteral("Riego marcado para quitar (pendiente)"));
}

QString ControladorInvernadero::cambiarConsigna(int inv, int indice, double valor)
{
    if (!puede(QStringLiteral("consignas"))) return QStringLiteral("Tu rol no permite cambiar consignas");
    if (inv < 0 || inv >= NI || indice < 0 || indice >= m_consignas[inv].size()) return QStringLiteral("Consigna no válida");
    const Consigna &c = m_consignas[inv][indice];
    if (qIsNaN(valor) || valor < c.min || valor > c.max)
        return QStringLiteral("%1 %2 está fuera de rango. Introduce un valor entre %3 y %4 %2.")
            .arg(num(valor, 0), c.unidad, num(c.min, 0), num(c.max, 0));
    m_cambios.append({QStringLiteral("consigna"), QStringLiteral("%1 · %2: %3 → %4 %5")
                      .arg(nombreInv(inv), c.nombre, num(c.valor, std::fmod(c.valor, 1.0) == 0 ? 0 : 1),
                           num(valor, std::fmod(valor, 1.0) == 0 ? 0 : 1), c.unidad),
                      inv, -1, indice, {0, 0, 0}, valor});
    emit cambiosCambiados();
    emit mensaje(QStringLiteral("Consigna añadida a los cambios pendientes"));
    return QString();
}

QVariantList ControladorInvernadero::cambiosPendientes() const
{
    // Cada cambio con sus datos, para mostrarlo también en su sector antes de aplicarlo
    QVariantList r;
    for (const Cambio &c : m_cambios)
        r << QVariantMap{{"texto", c.texto}, {"tipo", c.tipo}, {"inv", c.inv}, {"sector", c.sector},
                         {"indice", c.indice}, {"hora", c.riego.hora}, {"minuto", c.riego.minuto},
                         {"duracion", c.riego.duracion}, {"valor", c.valor}};
    return r;
}

void ControladorInvernadero::quitarCambio(int indice)
{
    if (indice < 0 || indice >= m_cambios.size()) return;
    m_cambios.removeAt(indice);
    emit cambiosCambiados();
}

void ControladorInvernadero::aplicarCambios()
{
    // Primero se quitan (de mayor a menor índice) y luego se añade lo demás
    QVector<Cambio> quitar, resto;
    for (const Cambio &c : m_cambios) (c.tipo == QLatin1String("quitar") ? quitar : resto).append(c);
    std::sort(quitar.begin(), quitar.end(), [](const Cambio &a, const Cambio &b) { return a.indice > b.indice; });
    for (const Cambio &c : quitar) { m_riegos[c.inv][c.sector].removeAt(c.indice); registrar(QStringLiteral("Cambio"), c.inv, c.texto); }
    for (const Cambio &c : resto) {
        if (c.tipo == QLatin1String("riego")) m_riegos[c.inv][c.sector].append(c.riego);
        else m_consignas[c.inv][c.indice].valor = c.valor;
        registrar(QStringLiteral("Cambio"), c.inv, c.texto);
    }
    m_cambios.clear();
    emit cambiosCambiados();
    emit datosCambiados();
    emit mensaje(QStringLiteral("Cambios aplicados y registrados"));
}

void ControladorInvernadero::descartarCambios()
{
    m_cambios.clear();
    emit cambiosCambiados();
}

// ------------------------------------------------------------------ tendencias
QVariantList ControladorInvernadero::serie(int inv, const QString &variable, int sector, int minutos) const
{
    QVariantList r;
    if (inv < 0 || inv >= NI) return r;
    const auto &m = m_muestras[inv];
    const int desde = qMax(0, m.size() - minutos);
    const int paso = qMax(1, (m.size() - desde) / 200);   // como mucho 200 puntos
    for (int k = desde; k < m.size(); k += paso) {
        const Muestra &x = m[k];
        r << (variable == QLatin1String("hum") ? x.hum : variable == QLatin1String("suelo") ? x.suelo[qBound(0, sector, NS - 1)] : x.temp);
    }
    return r;
}

QVariantList ControladorInvernadero::riegosEnSerie(int inv, int sector, int minutos) const
{
    // Posición relativa (0..1) de cada inicio de riego dentro del intervalo
    QVariantList r;
    if (inv < 0 || inv >= NI) return r;
    const auto &m = m_muestras[inv];
    const int desde = qMax(0, m.size() - minutos), n = m.size() - desde;
    const int s = qBound(0, sector, NS - 1);
    for (int k = desde + 1; k < m.size(); ++k)
        if (m[k].riego[s] && !m[k - 1].riego[s]) r << double(k - desde) / qMax(1, n - 1);
    return r;
}

QString ControladorInvernadero::exportarSerie(int inv, const QString &variable, int sector, int minutos)
{
    if (!puede(QStringLiteral("exportar"))) { emit mensaje(QStringLiteral("Solo la técnica y el gerente pueden exportar")); return QString(); }
    const QString ruta = QStandardPaths::writableLocation(QStandardPaths::DocumentsLocation)
                         + QStringLiteral("/tendencia_inv%1_%2.csv").arg(inv + 1).arg(variable);
    QFile f(ruta);
    if (!f.open(QIODevice::WriteOnly | QIODevice::Text)) return QString();
    QTextStream out(&f);
    out << "muestra;valor\n";
    const QVariantList s = serie(inv, variable, sector, minutos);
    for (int k = 0; k < s.size(); ++k) out << k << ';' << s[k].toDouble() << '\n';
    registrar(QStringLiteral("Acción"), inv, QStringLiteral("Exportada la tendencia a ") + ruta);
    emit mensaje(QStringLiteral("Exportado a ") + QDir::toNativeSeparators(ruta));
    return ruta;
}

void ControladorInvernadero::registrar(const QString &tipo, int inv, const QString &texto, bool sistema)
{
    // Lo que hace el sistema por sí solo (alarmas, riegos programados) se registra como "Sistema"
    m_historico.registrar(tipo, inv < 0 ? QStringLiteral("—") : QStringLiteral("Inv. %1").arg(inv + 1),
                          sistema || m_usuario.isEmpty() ? QStringLiteral("Sistema") : m_usuario, texto, m_sim->hora());
}
