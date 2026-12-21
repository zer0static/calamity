#include "imagecache.hpp"

#include <caelestia/media/video.hpp>

#include <algorithm>
#include <bit>
#include <cmath>

#include "ktxencoder.hpp"

namespace calamity::shell::multimedia {

using Qt::StringLiterals::operator""_s;

namespace {

constexpr unsigned k_minStep = 4;
constexpr unsigned k_stepsPerOctave = 16;
constexpr qint64 k_maxBytes = 512ll * 1024 * 1024;
constexpr int k_version = 3;

// Steps scale with the value so the excess stays within 1/k_stepsPerOctave of it
int roundUp(int value) {
    const auto v = static_cast<unsigned>(std::max(value, 1));
    const auto step = std::max(k_minStep, std::bit_floor(v / k_stepsPerOctave));
    return static_cast<int>((v + step - 1) / step * step);
}

QByteArray encode(const QImage& image) {
    return image.isNull() ? QByteArray() : ktx::encodeBc3(image);
}

} // namespace

ImageCache* ImageCache::instance() {
    static ImageCache s_instance;
    return &s_instance;
}

ImageCache::ImageCache()
    : FileCache(u"multimedia/image"_s, k_maxBytes, u".ktx"_s, k_version) {}

QSize ImageCache::bucketFor(const QSize& devicePixels) {
    if (devicePixels.isEmpty())
        return {};

    // Only the width is snapped to the bucket grid; the height is derived from the requested aspect ratio. Snapping
    // both edges rounds them up by different amounts, so the bucket ends up with a different shape to the source
    // size, and an image cropped to fit the bucket then has to be cropped again to fit the screen - a needless zoom
    // on top of the one the bucket already applied. Deriving the height from the aspect ratio keeps the two crops
    // aligned, so a wallpaper whose shape matches the screen is shown in full.
    const auto width = roundUp(devicePixels.width());
    const auto height = std::max(1,
        static_cast<int>(std::lround(static_cast<qreal>(width) * devicePixels.height() / devicePixels.width())));
    return { width, height };
}

QString ImageCache::keyFor(const QString& path, const QSize& bucket, Qt::AspectRatioMode mode) {
    return keyForPath(path,
        u"%1x%2|%3"_s.arg(QString::number(bucket.width()), QString::number(bucket.height()), QString::number(mode)));
}

QFuture<bool> ImageCache::store(
    const QString& key, const QString& path, const QSize& bucket, Qt::AspectRatioMode mode) {
    return FileCache::store(key, [path, bucket, mode] {
        return encode(ktx::readFitted(path, bucket, mode));
    });
}

QFuture<bool> ImageCache::storeVideo(
    const QString& key, const QString& path, const QSize& bucket, Qt::AspectRatioMode mode) {
    return FileCache::store(key, [path, bucket, mode] {
        return encode(ktx::fitted(caelestia::media::videoFrame(path, bucket, mode), bucket, mode));
    });
}

} // namespace calamity::shell::multimedia
