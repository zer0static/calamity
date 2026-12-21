import QtQuick
import Quickshell
import Calamity.Config
import Calamity.Scheme
import qs.services

Scope {
    id: root

    property bool cooldownPending
    property real lastBaseTransparency

    // NOTE(fork): follows the effective transparency on Colours rather than the config. With blur off for power
    // saving or game mode the panels are drawn solid, and in light mode the base opacity is raised, so the alpha
    // Hyprland ignores has to match what is actually drawn
    function reloadHyprRules(): void {
        const rule = `eval hl.layer_rule({ match = { namespace = "calamity-drawers" }, %1 = %2 })`;
        const blur = Colours.transparency.enabled && Tokens.transparency.blurEnabled;
        Hypr.extras.batchMessage([rule.arg("blur").arg(blur), rule.arg("ignore_alpha").arg(Math.max(0, Colours.transparency.base - 0.03))]);
    }

    function requestReloadHyprRules(): void {
        if (cooldownTimer.running) {
            cooldownPending = true;
        } else {
            reloadHyprRules();
            cooldownTimer.restart();
        }
    }

    function applyBlurTuning(): void {
        const blur = GlobalConfig.appearance.blur;
        Hypr.extras.applyOptions({
            "decoration:blur:size": Math.max(1, Math.round(blur.strength)),
            "decoration:blur:passes": Math.max(1, Math.round(blur.passes))
        });
    }

    Component.onCompleted: {
        root.requestReloadHyprRules();
        root.applyBlurTuning();
    }

    // NOTE(fork): the shell's own blur goes with the power settings and game mode, and with it the panels'
    // transparency (see ColourTransparency)
    Binding {
        target: Colours
        property: "blurAvailable"
        value: PowerSaving.blur
    }

    Connections {
        function onConfigReloaded(): void {
            root.reloadHyprRules();
            root.applyBlurTuning();
        }

        target: Hypr
    }

    Connections {
        function onStrengthChanged(): void {
            root.applyBlurTuning();
        }

        function onPassesChanged(): void {
            root.applyBlurTuning();
        }

        target: GlobalConfig.appearance.blur
    }

    Connections {
        function onEnabledChanged(): void {
            // NOTE(fork): `enabled` alone is the Connections' own property, which is always true
            if (Colours.transparency.enabled)
                root.requestReloadHyprRules();
            else
                cAnimCompleteTimer.start();
        }

        function onBaseChanged(): void {
            if (root.lastBaseTransparency > Colours.transparency.base)
                root.requestReloadHyprRules();
            else
                cAnimCompleteTimer.start();
            root.lastBaseTransparency = Colours.transparency.base;
        }

        target: Colours.transparency
    }

    Connections {
        function onBlurEnabledChanged(): void {
            root.requestReloadHyprRules();
        }

        target: Tokens.transparency
    }

    Timer {
        id: cooldownTimer

        interval: 30
        onTriggered: {
            if (root.cooldownPending) {
                root.cooldownPending = false;
                root.reloadHyprRules();
                restart();
            }
        }
    }

    Timer {
        id: cAnimCompleteTimer

        interval: Tokens.anim.durations.expressiveSlowEffects
        onTriggered: root.requestReloadHyprRules()
    }
    InternalIpc.Handler {
        function strength(): string {
            return String(GlobalConfig.appearance.blur.strength);
        }

        function passes(): string {
            return String(GlobalConfig.appearance.blur.passes);
        }

        function setStrength(value: string): string {
            const parsed = parseInt(value);
            if (isNaN(parsed))
                return "Invalid strength";
            GlobalConfig.appearance.blur.strength = Math.max(1, Math.min(30, parsed));
            return strength();
        }

        function setPasses(value: string): string {
            const parsed = parseInt(value);
            if (isNaN(parsed))
                return "Invalid passes";
            GlobalConfig.appearance.blur.passes = Math.max(1, Math.min(6, parsed));
            return passes();
        }

        target: "blur"
    }

}
