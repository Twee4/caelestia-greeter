import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import qs.components
import qs.services

// Num Lock and Caps Lock as small symbols (instead of Caelestia's "Num lock is ON" text line
// above the password field). Each one only shows while it is on.
RowLayout {
    id: root

    spacing: Tokens.spacing.medium

    MaterialIcon {
        visible: Hypr.numLock
        text: "dialpad"
        color: Colours.palette.m3onSurfaceVariant
        fontStyle: Tokens.font.icon.size(20).build()
    }

    // Caps Lock is the one that spoils a password, so it stands out
    MaterialIcon {
        visible: Hypr.capsLock
        text: "keyboard_capslock"
        color: Colours.palette.m3primary
        fontStyle: Tokens.font.icon.size(20).build()
    }
}
