#pragma once

#include "settings/objectnode.hpp"
#include "common.hpp"

#include "panelplacement.hpp"

namespace calamity::shell::config {

class SidebarConfig : public settings::ObjectNode {
    CONFIG_NODE(SidebarConfig, settings::ObjectNode)

    CONFIG_PROPERTY(bool, enabled, true)
    CONFIG_PROPERTY(bool, showOnHover, false)
    CONFIG_PROPERTY(int, minHoverThreshold, 200)
    CONFIG_PROPERTY(int, dragThreshold, 80)
    CONFIG_SUBOBJECT(PanelPlacement, placement)
};

} // namespace calamity::shell::config
