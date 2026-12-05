pragma ComponentBehavior: Bound

import QtQuick
import qs.config

Rectangle {
    id: root

    property alias echoMode: input.echoMode
    property alias maximumLength: input.maximumLength
    property string placeholderText: ""
    property alias readOnly: input.readOnly
    property alias text: input.text
    readonly property alias textInputFocused: input.activeFocus

    signal accepted
    signal escapePressed

    function clear(): void {
        input.text = "";
    }
    function focusInput(): void {
        input.forceActiveFocus();
    }
    function unfocus(): void {
        input.focus = false;
    }

    border.color: input.activeFocus ? Theme.foreground : Theme.inactive
    border.width: 1
    color: Theme.background
    implicitHeight: input.implicitHeight + 12
    radius: 8

    Behavior on border.color {
        ColorAnimation {
            duration: Theme.animationDuration
        }
    }

    Text {
        color: Theme.muted
        font.family: Theme.fontFamily
        font.pixelSize: 12
        text: root.placeholderText
        visible: input.text.length === 0 && !input.activeFocus

        anchors {
            left: parent.left
            leftMargin: 10
            verticalCenter: parent.verticalCenter
        }
    }

    TextInput {
        id: input

        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        clip: true
        color: Theme.foreground
        font.family: Theme.fontFamily
        font.pixelSize: 12
        selectedTextColor: Theme.background
        selectionColor: Theme.foreground
        verticalAlignment: TextInput.AlignVCenter

        Keys.onEscapePressed: event => {
            event.accepted = true;
            root.escapePressed();
        }
        onAccepted: root.accepted()
    }
}
