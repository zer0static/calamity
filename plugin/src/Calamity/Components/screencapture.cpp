#include "screencapture.hpp"

#include <qpainter.h>
#include <qquickwindow.h>
#include <qscreen.h>

#include <caelestia/screenshot/screenshot.hpp>

#include <algorithm>

namespace calamity::shell::components {

CaptureSession::CaptureSession(QObject* parent)
    : QObject(parent)
    , m_document(new AnnotationDocument(this))
    , m_exporter(new ImageExporter(this)) {
    QObject::connect(m_exporter, &ImageExporter::saved, this, &CaptureSession::saved);
    QObject::connect(m_exporter, &ImageExporter::saveFailed, this, &CaptureSession::saveFailed);
    QObject::connect(m_exporter, &ImageExporter::copied, this, &CaptureSession::copied);
    QObject::connect(m_exporter, &ImageExporter::copyFailed, this, &CaptureSession::copyFailed);
}

QFuture<QImage> CaptureSession::capture(const QScreen* screen) {
    if (!caelestia::screenshot::isSupported()) {
        if (!m_unsupportedEmitted) {
            m_unsupportedEmitted = true;
            emit unsupported();
        }
        return {};
    }

    return caelestia::screenshot::capture(screen).then(this, [this, screen](QImage image) {
        m_images.insert(screen, image);
        return image;
    });
}

void CaptureSession::save(const QRect& region) {
    m_exporter->save(compose(region));
}

void CaptureSession::copy(const QRect& region) {
    m_exporter->copy(compose(region));
}

AnnotationDocument* CaptureSession::document() const {
    return m_document;
}

qreal CaptureSession::cornerRadius() const {
    return m_cornerRadius;
}

void CaptureSession::setCornerRadius(qreal radius) {
    radius = std::max(radius, 0.0);
    if (qFuzzyCompare(m_cornerRadius, radius))
        return;

    m_cornerRadius = radius;
    emit cornerRadiusChanged();
}

QImage CaptureSession::compose(const QRect& region) const {
    qreal scale = 0.0;
    for (auto it = m_images.cbegin(); it != m_images.cend(); ++it) {
        if (!it.key()->geometry().intersects(region))
            continue;

        if (it.value().isNull())
            return {};

        scale = std::max(scale, it.key()->devicePixelRatio());
    }
    if (scale <= 0.0)
        return {};

    QImage result(region.size() * scale, QImage::Format_ARGB32_Premultiplied);
    result.fill(Qt::transparent);

    QPainter painter(&result);
    for (auto it = m_images.cbegin(); it != m_images.cend(); ++it) {
        const auto geometry = it.key()->geometry();
        const auto part = geometry.intersected(region);
        if (part.isEmpty())
            continue;

        const auto srcScale = static_cast<qreal>(it.value().width()) / geometry.width();
        const QRectF source(
            QRectF(part.translated(-geometry.topLeft())).topLeft() * srcScale, QSizeF(part.size()) * srcScale);
        const QRectF target(QRectF(part.translated(-region.topLeft())).topLeft() * scale, QSizeF(part.size()) * scale);
        painter.drawImage(target, it.value(), source);
    }

    painter.scale(scale, scale);
    painter.translate(-region.topLeft());
    m_document->render(painter);

    // NOTE(fork): keeps only what falls inside the rounded rect, so the corners come out
    // transparent. Drawn as a mask rather than clipped, so the edge stays antialiased
    if (m_cornerRadius > 0.0) {
        QImage mask(result.size(), QImage::Format_ARGB32_Premultiplied);
        mask.fill(Qt::transparent);

        QPainter maskPainter(&mask);
        maskPainter.setRenderHint(QPainter::Antialiasing);
        maskPainter.setPen(Qt::NoPen);
        maskPainter.setBrush(Qt::black);
        const auto radius = m_cornerRadius * scale;
        maskPainter.drawRoundedRect(QRectF(QPointF(), QSizeF(result.size())), radius, radius);
        maskPainter.end();

        painter.resetTransform();
        painter.setCompositionMode(QPainter::CompositionMode_DestinationIn);
        painter.drawImage(0, 0, mask);
    }

    return result;
}

ScreenCapture::ScreenCapture(QQuickItem* parent)
    : QQuickPaintedItem(parent) {
    QObject::connect(this, &ScreenCapture::windowChanged, this, &ScreenCapture::tryCapture);
}

void ScreenCapture::paint(QPainter* painter) {
    if (!m_image.isNull())
        painter->drawImage(boundingRect(), m_image);
}

CaptureSession* ScreenCapture::session() const {
    return m_session;
}

void ScreenCapture::setSession(CaptureSession* session) {
    if (m_session == session)
        return;

    m_session = session;
    emit sessionChanged();
}

QImage ScreenCapture::image() const {
    return m_image;
}

void ScreenCapture::componentComplete() {
    QQuickPaintedItem::componentComplete();
    tryCapture();
}

void ScreenCapture::tryCapture() {
    if (!m_session || m_captureDone)
        return;

    const auto* w = window();
    if (!w)
        return;

    m_captureDone = true;
    m_session->capture(w->screen()).then(this, [this](QImage image) {
        m_image = std::move(image);
        update();
        emit imageChanged();
    });
}

} // namespace calamity::shell::components
