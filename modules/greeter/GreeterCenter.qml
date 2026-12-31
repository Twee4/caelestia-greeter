import "../lock/center"
import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import qs.components
import qs.services

// modules/lock/Center.qml with the profile picture replaced by a user selector, plus a session selector
ColumnLayout {
    id: root

    required property var lock
    // Height of the card's inside; when the column is taller than that (small or short screens,
    // an extra row like the session picker) the whole column is scaled down to fit
    property real availableHeight
    readonly property real naturalHeight: implicitHeight - stateMessage.implicitHeight + Math.max(stateMessage.implicitHeight, Math.round(40 * centerScale))
    // Space kept free at the top and bottom of the card, so the last row does not sit on its edge
    readonly property real breathingRoom: Tokens.padding.extraLargeIncreased * 2
    readonly property real fit: availableHeight > 0 && naturalHeight > availableHeight - breathingRoom ? Math.max(0.5, (availableHeight - breathingRoom) / naturalHeight) : 1
    readonly property real centerScale: Math.min(1, (lock.screen?.height ?? 1440) / 1440)
    readonly property int centerWidth: Tokens.sizes.lock.centerWidth * centerScale

    Layout.preferredWidth: centerWidth
    Layout.fillWidth: false
    // Fills the card while it fits; otherwise it keeps its own height and is centred and scaled
    Layout.fillHeight: fit >= 1
    Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
    scale: fit
    transformOrigin: Item.Center

    spacing: Tokens.spacing.largeIncreased

    Clock {
        Layout.alignment: Qt.AlignHCenter
        Layout.topMargin: Tokens.padding.large
        centerScale: root.centerScale
    }

    StyledText {
        Layout.alignment: Qt.AlignHCenter

        text: Time.format("dddd • d MMM").toUpperCase()
        color: Colours.palette.m3onSurface
        font: Tokens.font.title.builders.medium.weight(Font.DemiBold).build()
    }

    UserSelector {
        Layout.alignment: Qt.AlignHCenter
        Layout.topMargin: Tokens.spacing.extraExtraLarge * root.centerScale
        Layout.bottomMargin: Tokens.spacing.large * root.centerScale
        centerWidth: root.centerWidth
        centerScale: root.centerScale
        auth: root.lock.pam
    }

    PasswordInput {
        Layout.alignment: Qt.AlignHCenter
        centerScale: Math.max(0.8, root.centerScale)
        centerWidth: root.centerWidth
        lock: root.lock
    }

    StateMessage {
        id: stateMessage

        Layout.fillWidth: true
        pam: root.lock.pam
    }

    SessionSelector {
        id: sessionSelector

        Layout.alignment: Qt.AlignHCenter
        // Closer to the password field: removes one of the two column gaps around the (mostly
        // empty) message line between them; error messages still fit in the line
        Layout.topMargin: -Tokens.spacing.largeIncreased
        // The column is taller than its box on small screens; without a minimum the layout
        // squeezes this to zero height and it disappears
        Layout.minimumWidth: implicitWidth
        Layout.minimumHeight: implicitHeight
        Layout.preferredWidth: implicitWidth
        Layout.preferredHeight: implicitHeight
        centerScale: root.centerScale
        auth: root.lock.pam
    }
}
