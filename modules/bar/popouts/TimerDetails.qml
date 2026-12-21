import QtQuick
import QtQuick.Layouts
import Calamity.Config
import Calamity.I18n
import Calamity.Scheme
import qs.components
import qs.components.controls
import qs.services

// What the bar has no room for: how much is left, when it ends, and the controls to pause or clear it
ColumnLayout {
    id: root

    readonly property string statusText: {
        if (CountdownTimer.finished)
            return Tr.tr("Timer finished");
        if (CountdownTimer.running)
            return Tr.tr("Ends at %1").arg(Qt.formatTime(new Date(CountdownTimer.endAt), Units.twelveHourClock ? "h:mm A" : "HH:mm"));
        return Tr.tr("Paused with %1 left").arg(CountdownTimer.display);
    }

    spacing: Tokens.spacing.small

    StyledText {
        text: CountdownTimer.finished ? Tr.tr("Time's up") : Tr.tr("Timer")
        color: CountdownTimer.finished ? Colours.palette.tertiary : Colours.palette.onSurfaceVariant
        font: Tokens.font.label.medium
    }

    StyledText {
        text: CountdownTimer.display
        color: Colours.palette.onSurface
        font: Tokens.font.clock.size(Tokens.font.headline.medium.pointSize).weight(Font.Bold).build()
    }

    StyledProgressBar {
        Layout.fillWidth: true
        Layout.preferredWidth: 180
        Layout.topMargin: Tokens.spacing.extraSmall
        value: CountdownTimer.progress
        fgColour: CountdownTimer.finished ? Colours.palette.tertiary : CountdownTimer.progress > 0 && !CountdownTimer.running ? Colours.palette.outline : Colours.palette.primary
    }

    StyledText {
        text: root.statusText
        color: Colours.palette.onSurfaceVariant
        font: Tokens.font.label.small
    }

    StyledText {
        text: Tr.tr("%1 in all").arg(CountdownTimer.durationDisplay)
        color: Colours.palette.outline
        font: Tokens.font.label.small
    }

    RowLayout {
        Layout.topMargin: Tokens.spacing.small
        spacing: Tokens.spacing.small

        IconButton {
            visible: !CountdownTimer.finished
            icon: CountdownTimer.running ? "pause" : "play_arrow"
            type: IconButton.Tonal
            onClicked: CountdownTimer.toggle()
        }

        TextButton {
            text: CountdownTimer.finished ? Tr.tr("Dismiss") : Tr.tr("Cancel")
            type: TextButton.Text
            onClicked: CountdownTimer.finished ? CountdownTimer.dismiss() : CountdownTimer.reset()
        }
    }
}
