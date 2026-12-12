import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components

// Discord e Telegram: abre o popup de mensagens; bolinha = notificacao nova.
Pill {
    id: root
    property var bar
    padding: 4
    spacing: 2

    PillButton {
        id: dc
        icon: "discord"
        iconSize: 16
        iconColor: Theme.accent
        active: root.bar.isOpen("messages", "discord")
        onClicked: root.bar.pop("messages", dc, "discord")
        onRightClicked: Messages.openDiscord()
        Component.onCompleted: Popups.registerAnchor(root.bar.modelData, "messages", dc)
        Rectangle {
            parent: dc
            visible: Messages.discordUnread > 0
            width: 7
            height: 7
            radius: 4
            x: dc.width - 10
            y: 3
            color: Theme.accent
            border.width: 1.5
            border.color: Theme.base
        }
    }
    PillButton {
        id: tg
        visible: Messages.telegramInstalled
        icon: "telegram"
        iconSize: 15
        iconColor: Theme.accent
        active: root.bar.isOpen("messages", "telegram")
        onClicked: root.bar.pop("messages", tg, "telegram")
        onRightClicked: Messages.openTelegram()
        Rectangle {
            parent: tg
            visible: Messages.telegramUnread > 0
            width: 7
            height: 7
            radius: 4
            x: tg.width - 10
            y: 3
            color: Theme.accent
            border.width: 1.5
            border.color: Theme.base
        }
    }
}
