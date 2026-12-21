import QtQuick
import QtQuick.Layouts
import Calamity.Config
import Calamity.I18n
import Calamity.Scheme
import qs.components
import qs.services
import qs.modules.nexus.common

// NOTE(fork): the system-wide equalizer plugin's details, moved here from the Audio page. The bands
// themselves are tuned in the dashboard's media tab; all this has to say is whether PipeWire is
// actually running the filter chain, since installing it before that does nothing audible
ColumnLayout {
    spacing: Tokens.spacing.extraSmall / 2

    SectionHeader {
        text: Tr.tr("Status")
    }

    PluginStatus {
        first: true
        last: true
        icon: Equalizer.available ? "check_circle" : "error"
        colour: Equalizer.available ? Colours.palette.tertiary : Colours.palette.error
        headline: Equalizer.available ? Tr.tr("Running") : Tr.tr("Not loaded by PipeWire")
        text: Equalizer.available ? Tr.tr("Tune the bands and pick a preset in the dashboard's media tab.") : Tr.tr("Copy assets/pipewire/calamity-eq.conf to ~/.config/pipewire/pipewire.conf.d and restart PipeWire.")
    }
}
