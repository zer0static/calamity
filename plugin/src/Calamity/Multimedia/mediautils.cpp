#include "mediautils.hpp"

#include <caelestia/media/analysis.hpp>

#include "util/mediatypes.hpp"

namespace calamity::shell::multimedia {

bool MediaUtils::isSupported(const QString& path) {
    return caelestia::media::isSupported(path);
}

bool MediaUtils::isImage(const QString& path) {
    return util::media::isImage(path);
}

bool MediaUtils::isVideo(const QString& path) {
    return util::media::isVideo(path);
}

} // namespace calamity::shell::multimedia
