#pragma once

#include <QColor>
#include <QSvgRenderer>
#include <QQuickPaintedItem>
#include <QUrl>

#include <memory>

// Draws a monochrome SVG (the stroke is #ffffff or currentColor) in a palette
// colour. Qt's Image item cannot recolour an SVG, and the colour has to follow
// the Omarchy theme live, so the markup is rewritten and re-rendered instead.
class SvgIcon : public QQuickPaintedItem {
    Q_OBJECT
    Q_PROPERTY(QUrl source READ source WRITE setSource NOTIFY sourceChanged)
    Q_PROPERTY(QColor color READ color WRITE setColor NOTIFY colorChanged)

public:
    explicit SvgIcon(QQuickItem *parent = nullptr);

    QUrl source() const { return m_source; }
    void setSource(const QUrl &source);

    QColor color() const { return m_color; }
    void setColor(const QColor &color);

    void paint(QPainter *painter) override;

signals:
    void sourceChanged();
    void colorChanged();

private:
    void reload();

    QUrl m_source;
    QColor m_color = QColor(QStringLiteral("#ffffff"));
    QByteArray m_data;
    std::unique_ptr<QSvgRenderer> m_renderer;
};

// Registered as OmarchyBot 1.0 — call before loading Main.qml.
void registerOmarchyBotTypes();
