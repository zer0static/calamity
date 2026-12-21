pragma Singleton

import QtQuick
import Calamity
import Calamity.Scheme

ColoursImpl {
    enum Mode {
        Light,
        Dark
    }

    function layer(colour: color, layer: int): color {
        CUtils.dependency(__layerNeedsUpdate);
        return _layer(colour, layer);
    }

    // NOTE(fork): a near-white or near-black of the same hue for text over an arbitrary colour,
    // for things like swatches and badges whose colour is not one of the palette's own pairs
    function on(c: color): color {
        if (c.hslLightness < 0.5)
            return Qt.hsla(c.hslHue, c.hslSaturation, 0.9, 1);
        return Qt.hsla(c.hslHue, c.hslSaturation, 0.1, 1);
    }
}
