#include "svgicon.h"

#include <QFile>
#include <QPainter>
#include <QQmlEngine>
#include <QtQml>

SvgIcon::SvgIcon(QQuickItem *parent) : QQuickPaintedItem(parent) {
    setAntialiasing(true);
}

void SvgIcon::setSource(const QUrl &source) {
    if (m_source == source)
        return;
    m_source = source;
    reload();
    emit sourceChanged();
    update();
}

void SvgIcon::setColor(const QColor &color) {
    if (m_color == color)
        return;
    m_color = color;
    reload();
    emit colorChanged();
    update();
}

void SvgIcon::reload() {
    m_data.clear();

    QString path = m_source.toString();
    if (path.startsWith(QStringLiteral("qrc:")))
        path = path.mid(3);
    if (path.isEmpty())
        path = m_source.toLocalFile();

    if (!path.isEmpty()) {
        QFile file(path);
        if (file.open(QIODevice::ReadOnly))
            m_data = file.readAll();
    }

    if (!m_data.isEmpty()) {
        const QByteArray ink = m_color.name(QColor::HexRgb).toLatin1();
        m_data.replace("#ffffff", ink);
        m_data.replace("white", ink);
        m_data.replace("currentColor", ink);
    }

    if (!m_renderer)
        m_renderer = std::make_unique<QSvgRenderer>();
    m_renderer->load(m_data);
}

void SvgIcon::paint(QPainter *painter) {
    if (m_renderer && m_renderer->isValid())
        m_renderer->render(painter, QRectF(0, 0, width(), height()));
}

void registerOmarchyBotTypes() {
    qmlRegisterType<SvgIcon>("OmarchyBot", 1, 0, "SvgIcon");
}
