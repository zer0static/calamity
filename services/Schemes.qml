pragma Singleton

import QtQuick
import Quickshell
import Calamity.I18n
import Calamity.Scheme

// NOTE(fork): colour scheme and M3 variant data, moved out of the launcher so the same
// options can be driven from the settings panel. Schemes come from Colours, which also
// tracks the current scheme, flavour and mode. A dynamic scheme (one worked out from the
// wallpaper) takes the M3 variant as its flavour, so picking a variant is picking a flavour
// of the current dynamic scheme.
Singleton {
    id: root

    // The variant a dynamic scheme is turned on with: the last one used, the M3 default before that
    property string lastVariant: "tonalspot"

    // The static (file) schemes, one entry per flavour
    readonly property list<var> schemes: {
        const list = [];
        for (const s of Colours.schemes) {
            if (Colours.dynamicSchemes.includes(s.name))
                continue;
            for (const f of s.flavours)
                list.push({
                    name: s.name,
                    flavour: f.flavour,
                    modes: f.modes
                });
        }
        return list.sort((a, b) => String(a.name + a.flavour).localeCompare(String(b.name + b.flavour)));
    }

    // The dynamic schemes, which differ in how they treat the surfaces
    readonly property list<var> dynamicStyles: Colours.dynamicSchemes.map(name => root.styleInfo.find(s => s.scheme === name) ?? {
            scheme: name,
            icon: "palette",
            name: name,
            description: ""
        })

    // The variants the dynamic schemes offer, described where they are known
    readonly property list<var> variants: {
        const dyn = Colours.schemes.find(s => s.name === (Colours.dynamic ? Colours.scheme : "dynamic"));
        const flavours = dyn ? dyn.flavours.map(f => f.flavour) : root.variantInfo.map(v => v.variant);
        const known = root.variantInfo.filter(v => flavours.includes(v.variant));
        const unknown = flavours.filter(f => !root.variantInfo.some(v => v.variant === f)).map(f => ({
                    variant: f,
                    icon: "palette",
                    name: f,
                    description: ""
                }));
        return known.concat(unknown);
    }

    readonly property list<var> styleInfo: [
        {
            scheme: "dynamic",
            icon: "wallpaper",
            name: Tr.trCtx("Standard", "dynamic colour scheme style"),
            description: Tr.tr("The surfaces as the variant makes them.")
        },
        {
            scheme: "dynamic-hard",
            icon: "contrast",
            name: Tr.trCtx("Hard", "dynamic colour scheme style"),
            description: Tr.tr("Darker surfaces in dark mode and lighter ones in light mode, for more contrast.")
        },
        {
            scheme: "dynamic-black",
            icon: "dark_mode",
            name: Tr.trCtx("Black", "dynamic colour scheme style"),
            description: Tr.tr("A black background on top of the hard surfaces. Dark mode only.")
        }
    ]

    readonly property list<var> variantInfo: [
        {
            variant: "vibrant",
            icon: "sentiment_very_dissatisfied",
            name: Tr.trCtx("Vibrant", "M3 scheme variant name"),
            description: Tr.tr("A high chroma palette. The primary palette's chroma is at maximum.")
        },
        {
            variant: "tonalspot",
            icon: "android",
            name: Tr.trCtx("Tonal Spot", "M3 scheme variant name"),
            description: Tr.tr("Default for Material theme colours. A pastel palette with a low chroma.")
        },
        {
            variant: "expressive",
            icon: "compare_arrows",
            name: Tr.trCtx("Expressive", "M3 scheme variant name"),
            description: Tr.tr("A medium chroma palette. The primary palette's hue is different from the seed colour, for variety.")
        },
        {
            variant: "fidelity",
            icon: "compare",
            name: Tr.trCtx("Fidelity", "M3 scheme variant name"),
            description: Tr.tr("Matches the seed colour, even if the seed colour is very bright (high chroma).")
        },
        {
            variant: "content",
            icon: "sentiment_calm",
            name: Tr.trCtx("Content", "M3 scheme variant name"),
            description: Tr.tr("Almost identical to fidelity.")
        },
        {
            variant: "fruitsalad",
            icon: "nutrition",
            name: Tr.trCtx("Fruit Salad", "M3 scheme variant name"),
            description: Tr.tr("A playful theme - the seed colour's hue does not appear in the theme.")
        },
        {
            variant: "rainbow",
            icon: "looks",
            name: Tr.trCtx("Rainbow", "M3 scheme variant name"),
            description: Tr.tr("A playful theme - the seed colour's hue does not appear in the theme.")
        },
        {
            variant: "neutral",
            icon: "contrast",
            name: Tr.trCtx("Neutral", "M3 scheme variant name"),
            description: Tr.tr("Close to greyscale, a hint of chroma.")
        },
        {
            variant: "monochrome",
            icon: "filter_b_and_w",
            name: Tr.trCtx("Monochrome", "M3 scheme variant name"),
            description: Tr.tr("All colours are greyscale, no chroma.")
        }
    ]

    function setScheme(name: string, flavour: string): void {
        Colours.setScheme(name, flavour);
    }

    // Picks a variant for the current dynamic scheme, turning the plain dynamic one on if a static scheme is in use
    function setVariant(variant: string): void {
        Colours.setScheme(Colours.dynamic ? Colours.scheme : "dynamic", variant);
    }

    // Switches between the dynamic schemes, keeping the variant
    function setDynamicStyle(scheme: string): void {
        Colours.setScheme(scheme, Colours.dynamic ? Colours.flavour : root.lastVariant);
    }

    // NOTE(fork): toggle the dynamic scheme, which derives the palette from the current
    // wallpaper. Turning it off returns to the static "calamity" scheme.
    function setDynamic(enabled: bool): void {
        if (enabled) {
            Colours.setScheme("dynamic", root.lastVariant);
        } else {
            const calamity = Colours.schemes.find(s => s.name === "calamity");
            Colours.setScheme("calamity", calamity?.flavours[0]?.flavour ?? "default");
        }
    }

    function rememberVariant(): void {
        if (Colours.dynamic && Colours.flavour)
            root.lastVariant = Colours.flavour;
    }

    Component.onCompleted: rememberVariant()

    Connections {
        function onSchemeChanged(): void {
            root.rememberVariant();
        }

        target: Colours
    }
}
