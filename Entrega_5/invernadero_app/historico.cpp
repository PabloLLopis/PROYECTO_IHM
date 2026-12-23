#include "historico.h"
#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QStandardPaths>
#include <QTextStream>

static const int MaxEnMemoria = 500;

Historico::Historico(QObject *parent) : QObject(parent)
{
    const QString dir = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    QDir().mkpath(dir);
    m_ruta = dir + QStringLiteral("/historico.csv");

    // Carga lo registrado en sesiones anteriores
    QFile f(m_ruta);
    if (f.open(QIODevice::ReadOnly | QIODevice::Text)) {
        QTextStream in(&f);
        while (!in.atEnd()) {
            const QStringList c = in.readLine().split(QLatin1Char(';'));
            if (c.size() < 5) continue;
            QVariantMap r{{"fecha", c[0]}, {"tipo", c[1]}, {"inv", c[2]}, {"usuario", c[3]},
                          {"texto", c.mid(4).join(QLatin1Char(';'))}};
            m_registros.prepend(r);
        }
        while (m_registros.size() > MaxEnMemoria) m_registros.removeLast();
    }
}

void Historico::registrar(const QString &tipo, const QString &inv, const QString &usuario, const QString &texto,
                         const QString &hora)
{
    // Fecha del día y hora de la simulación (la misma que se ve en la cabecera y en las alarmas)
    const QString fecha = QDate::currentDate().toString(QStringLiteral("dd/MM/yyyy")) + QLatin1Char(' ')
                          + (hora.isEmpty() ? QTime::currentTime().toString(QStringLiteral("HH:mm")) : hora);
    QFile f(m_ruta);
    if (f.open(QIODevice::Append | QIODevice::Text)) {
        QTextStream out(&f);
        QString t = texto;
        out << fecha << ';' << tipo << ';' << inv << ';' << usuario << ';' << t.replace(QLatin1Char('\n'), QLatin1Char(' ')) << '\n';
    }
    m_registros.prepend(QVariantMap{{"fecha", fecha}, {"tipo", tipo}, {"inv", inv}, {"usuario", usuario}, {"texto", texto}});
    while (m_registros.size() > MaxEnMemoria) m_registros.removeLast();
    emit cambiado();
}
