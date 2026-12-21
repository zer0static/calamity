#pragma once

#include <qstring.h>

#include "settings/objectnode.hpp"
#include "common.hpp"

namespace calamity::shell::config {

using Qt::StringLiterals::operator""_s;

class PanelPlacement : public settings::ObjectNode {
    CONFIG_NODE(PanelPlacement, settings::ObjectNode)

    CONFIG_PROPERTY(QString, anchor, u"auto"_s)
    CONFIG_PROPERTY(int, offsetX, 0)
    CONFIG_PROPERTY(int, offsetY, 0)
};

} // namespace calamity::shell::config
