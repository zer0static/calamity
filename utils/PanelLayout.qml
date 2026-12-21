pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    readonly property var defaultAnchors: ({
        bar: "middle-start",
        dashboard: "top-center",
        launcher: "bottom-center",
        notifs: "top-end",
        osd: "middle-end",
        session: "middle-end",
        sidebar: "top-end",
        utilities: "bottom-end"
    })

    readonly property var anchorValues: [
        "auto",
        "top-start",
        "top-center",
        "top-end",
        "middle-start",
        "middle-center",
        "middle-end",
        "bottom-start",
        "bottom-center",
        "bottom-end"
    ]

    function resolveAnchor(panel: string, placement: var): string {
        if (placement && placement.anchor && placement.anchor !== "auto")
            return placement.anchor;
        return defaultAnchors[panel] ?? "middle-center";
    }

    function horizontalAlign(panel: string, placement: var): string {
        const parts = resolveAnchor(panel, placement).split("-");
        return parts[1] ?? "center";
    }

    function verticalAlign(panel: string, placement: var): string {
        const parts = resolveAnchor(panel, placement).split("-");
        return parts[0] ?? "middle";
    }

    function isStart(panel: string, placement: var): bool {
        return horizontalAlign(panel, placement) === "start";
    }

    function isEnd(panel: string, placement: var): bool {
        return horizontalAlign(panel, placement) === "end";
    }

    function isCenter(panel: string, placement: var): bool {
        return horizontalAlign(panel, placement) === "center";
    }

    function isTop(panel: string, placement: var): bool {
        return verticalAlign(panel, placement) === "top";
    }

    function isBottom(panel: string, placement: var): bool {
        return verticalAlign(panel, placement) === "bottom";
    }

    function x(panel: string, placement: var, parentWidth: real, width: real): real {
        const offset = placement?.offsetX ?? 0;
        const align = horizontalAlign(panel, placement);
        if (align === "start")
            return offset;
        if (align === "end")
            return parentWidth - width + offset;
        return (parentWidth - width) / 2 + offset;
    }

    function y(panel: string, placement: var, parentHeight: real, height: real): real {
        const offset = placement?.offsetY ?? 0;
        const align = verticalAlign(panel, placement);
        if (align === "top")
            return offset;
        if (align === "bottom")
            return parentHeight - height + offset;
        return (parentHeight - height) / 2 + offset;
    }

    function hiddenX(panel: string, placement: var, width: real): real {
        if (isStart(panel, placement))
            return -(width + 5);
        return width + 5;
    }

    function hiddenY(panel: string, placement: var, height: real): real {
        if (isTop(panel, placement))
            return -(height + 5);
        return height + 5;
    }
}
