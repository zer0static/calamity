#pragma once

#include "settings/objectnode.hpp"
#include "common.hpp"
#include "enums.hpp"

#include "panelplacement.hpp"

namespace calamity::shell::config {

class OsdConfig : public settings::ObjectNode {
    CONFIG_NODE(OsdConfig, settings::ObjectNode)

    CONFIG_PROPERTY(bool, enabled, true)
    CONFIG_ENUM_PROPERTY(PanelSide, side, PanelSide::Right)
    CONFIG_PROPERTY(int, hideDelay, 2000)
    CONFIG_PROPERTY(bool, enableBrightness, true)
    CONFIG_PROPERTY(bool, enableMicrophone, false)
    CONFIG_PROPERTY(bool, showOnHover, true)
    CONFIG_SUBOBJECT(PanelPlacement, placement)
};

} // namespace calamity::shell::config
