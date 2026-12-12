import QtQuick
import QtQuick.Layouts
import qs.services

// Password input: key icon, masked text, show/hide eye and an accent action button.
// Emits submitted(text) on Enter or on the button; the text is cleared right after.
RowLayout {
    id: root
    property string placeholder: Lang.tr("Password")
    property string buttonText: Lang.tr("Connect")
    property bool busy: false
    property bool failed: false
    signal submitted(string text)
    signal cancelled

    spacing: 6

    function focusField() {
        input.forceActiveFocus();
    }
    function submit() {
        if (input.text === "" || busy)
            return;
        const t = input.text;
        input.text = "";        // do not keep the password around
        reveal = false;
        root.submitted(t);
    }
    property bool reveal: false

    Rectangle {
        id: box
        Layout.fillWidth: true
        implicitHeight: 34
        radius: 10
        color: Theme.alpha(Theme.base, 0.55)
        border.width: 1
        border.color: root.failed ? Theme.alpha(Theme.bad, 0.8) : input.activeFocus ? Theme.alpha(Theme.accent, 0.75) : Theme.cardBorder
        Behavior on border.color {
            ColorAnimation {
                duration: 140
            }
        }
        // soft glow while focused
        Rectangle {
            anchors.fill: parent
            anchors.margins: -3
            radius: parent.radius + 3
            color: "transparent"
            border.width: 3
            border.color: root.failed ? Theme.alpha(Theme.bad, 0.15) : Theme.alpha(Theme.accent, 0.14)
            visible: input.activeFocus || root.failed
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 4
            spacing: 8
            Icon {
                name: "key-round"
                size: 14
                color: input.activeFocus ? Theme.accent : Theme.textDim
            }
            TextInput {
                id: input
                Layout.fillWidth: true
                Layout.fillHeight: true
                verticalAlignment: TextInput.AlignVCenter
                echoMode: root.reveal ? TextInput.Normal : TextInput.Password
                passwordCharacter: "•"
                color: Theme.text
                selectionColor: Theme.alpha(Theme.accent, 0.4)
                font.family: root.reveal ? Theme.mono : Theme.sans
                font.pixelSize: root.reveal ? 12 : 14
                font.letterSpacing: root.reveal ? 0 : 1.5
                clip: true
                enabled: !root.busy
                onTextChanged: if (text !== "")
                    root.failed = false
                onAccepted: root.submit()
                Keys.onEscapePressed: event => {
                    text = "";
                    root.cancelled();
                    event.accepted = true;
                }
                Txt {
                    visible: input.text === ""
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.placeholder
                    color: Theme.textFaint
                    font.pixelSize: 12
                }
            }
            // show / hide
            Rectangle {
                implicitWidth: 26
                implicitHeight: 26
                radius: 7
                color: em.containsMouse ? Theme.hover : "transparent"
                visible: input.text !== ""
                Icon {
                    anchors.centerIn: parent
                    name: root.reveal ? "eye-off" : "eye"
                    size: 14
                    color: Theme.textDim
                }
                MouseArea {
                    id: em
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.reveal = !root.reveal
                }
            }
        }
    }

    Rectangle {
        id: btn
        readonly property bool ready: input.text !== "" && !root.busy
        implicitWidth: Math.max(78, bt.implicitWidth + 24)
        implicitHeight: 34
        radius: 10
        color: ready ? (bm.containsMouse ? Theme.mix(Theme.accent, Theme.text, 0.18) : Theme.accent) : Theme.track
        Behavior on color {
            ColorAnimation {
                duration: 140
            }
        }
        RowLayout {
            anchors.centerIn: parent
            spacing: 6
            Icon {
                visible: root.busy
                name: "loader-circle"
                size: 13
                color: Theme.textDim
                RotationAnimation on rotation {
                    running: root.busy
                    from: 0
                    to: 360
                    duration: 900
                    loops: Animation.Infinite
                }
            }
            Txt {
                id: bt
                text: root.buttonText
                font.pixelSize: 12
                font.weight: Font.DemiBold
                color: btn.ready ? Theme.onAccent : Theme.textFaint
            }
        }
        MouseArea {
            id: bm
            anchors.fill: parent
            hoverEnabled: true
            enabled: btn.ready
            cursorShape: Qt.PointingHandCursor
            onClicked: root.submit()
        }
    }
}
