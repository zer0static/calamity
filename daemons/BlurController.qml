import QtQuick
import Quickshell
import Calamity.Config
import qs.services

Scope {
    id: root

    property bool cooldownPending
    property real lastBaseTransparency

    function reloadHyprRules(): void {
        const rule = `eval hl.layer_rule({ match = { namespace = "calamity-drawers" }, %1 = %2 })`;
        const blur = Tokens.transparency.enabled && Tokens.transparency.blurEnabled;
        Hypr.extras.batchMessage([rule.arg("blur").arg(blur), rule.arg("ignore_alpha").arg(Math.max(0, Tokens.transparency.base - 0.03))]);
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
            if (enabled)
                root.requestReloadHyprRules();
            else
                cAnimCompleteTimer.start();
        }

        function onBlurEnabledChanged(): void {
            root.requestReloadHyprRules();
        }

        function onBaseChanged(): void {
            if (root.lastBaseTransparency > Tokens.transparency.base)
                root.requestReloadHyprRules();
            else
                cAnimCompleteTimer.start();
            root.lastBaseTransparency = Tokens.transparency.base;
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
