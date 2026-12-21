#pragma once

#include <qfuture.h>
#include <qhash.h>
#include <qimage.h>
#include <qobject.h>
#include <qqmlintegration.h>
#include <qquickpainteditem.h>
#include <qrect.h>

#include "annotationdocument.hpp"
#include "imageexporter.hpp"

class QScreen;

namespace calamity::shell::components {

class CaptureSession : public QObject {
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(calamity::shell::components::AnnotationDocument* document READ document CONSTANT FINAL)
    // NOTE(fork): a window is captured with transparent rounded corners rather than the bits of
    // whatever was behind them, so the next save or copy is cut to this radius (in logical pixels)
    Q_PROPERTY(qreal cornerRadius READ cornerRadius WRITE setCornerRadius NOTIFY cornerRadiusChanged FINAL)

public:
    explicit CaptureSession(QObject* parent = nullptr);

    [[nodiscard]] QFuture<QImage> capture(const QScreen* screen);

    Q_INVOKABLE void save(const QRect& region);
    Q_INVOKABLE void copy(const QRect& region);

    [[nodiscard]] AnnotationDocument* document() const;

    [[nodiscard]] qreal cornerRadius() const;
    void setCornerRadius(qreal radius);

signals:
    void cornerRadiusChanged();
    void unsupported();
    void saved(const QString& path);
    void saveFailed();
    void copied(const QString& path);
    void copyFailed();

private:
    [[nodiscard]] QImage compose(const QRect& region) const;

    QHash<const QScreen*, QImage> m_images;
    AnnotationDocument* m_document;
    ImageExporter* m_exporter;
    bool m_unsupportedEmitted = false;
    qreal m_cornerRadius = 0.0;
};

class ScreenCapture : public QQuickPaintedItem {
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(calamity::shell::components::CaptureSession* session READ session WRITE setSession NOTIFY sessionChanged
            REQUIRED)
    Q_PROPERTY(QImage image READ image NOTIFY imageChanged FINAL)

public:
    explicit ScreenCapture(QQuickItem* parent = nullptr);

    void paint(QPainter* painter) override;

    [[nodiscard]] CaptureSession* session() const;
    void setSession(CaptureSession* session);

    [[nodiscard]] QImage image() const;

signals:
    void sessionChanged();
    void imageChanged();

protected:
    void componentComplete() override;

private:
    CaptureSession* m_session = nullptr;
    QImage m_image;
    bool m_captureDone = false;

    void tryCapture();
};

} // namespace calamity::shell::components
