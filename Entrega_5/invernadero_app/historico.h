#ifndef HISTORICO_H
#define HISTORICO_H

// Histórico de alarmas y eventos guardado en fichero (requisito técnico del enunciado).
// Un registro por línea: fecha;tipo;invernadero;usuario;texto

#include <QObject>
#include <QVariantList>

class Historico : public QObject
{
    Q_OBJECT
public:
    explicit Historico(QObject *parent = nullptr);

    void registrar(const QString &tipo, const QString &inv, const QString &usuario, const QString &texto,
                   const QString &hora = QString());
    QVariantList registros() const { return m_registros; }
    QString ruta() const { return m_ruta; }

signals:
    void cambiado();

private:
    QString m_ruta;
    QVariantList m_registros;   // el más reciente primero
};

#endif
