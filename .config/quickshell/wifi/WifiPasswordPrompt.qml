pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.components

RowLayout {
    id: root

    property bool busy: false
    property bool canSubmit: true

    signal cancelRequested
    signal invalidPassword(string message)
    signal passwordSubmitted(string password)

    function clear(): void {
        passwordField.clear();
        passwordField.unfocus();
    }
    function focusInput(): void {
        passwordField.focusInput();
    }
    function submit(): void {
        if (!root.canSubmit)
            return;

        if (passwordField.text.length < 8) {
            root.invalidPassword("Password must be at least 8 characters");
            return;
        }

        const password = passwordField.text;
        passwordField.clear();
        root.passwordSubmitted(password);
    }

    spacing: 8

    TextField {
        id: passwordField

        Layout.fillWidth: true
        echoMode: TextInput.Password
        maximumLength: 64
        placeholderText: "Password"
        readOnly: !root.canSubmit

        onAccepted: root.submit()
        onEscapePressed: root.cancelRequested()
    }

    Button {
        Layout.minimumWidth: 76
        enabled: root.canSubmit
        text: root.busy ? "Wait" : "Connect"

        onClicked: root.submit()
    }
}
