pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Networking
import qs.components
import qs.config
import qs.services

Item {
    id: root

    readonly property bool canConnect: visible && network !== null && !network.connected && !network.stateChanging
    readonly property bool canUsePsk: WifiService.canUsePsk(network)
    property string errorText: ""
    readonly property bool isOpen: WifiService.isOpen(network)
    required property var network
    property bool passwordOpen: false
    readonly property string secondaryText: {
        if (network === null)
            return "";
        if (network.connected)
            return "Connected";
        if (network.state === ConnectionState.Connecting)
            return "Connecting";
        if (network.state === ConnectionState.Disconnecting)
            return "Disconnecting";
        if (network.known)
            return "Saved";
        if (isOpen)
            return "Open network";
        return "Secured";
    }

    signal passwordCloseRequested
    signal passwordOpenRequested

    function activate(): void {
        if (!canConnect)
            return;

        errorText = "";
        if (network.known || isOpen) {
            network.connect();
        } else if (canUsePsk) {
            passwordOpenRequested();
        } else {
            errorText = "Configure this network in NetworkManager";
        }
    }
    function focusPasswordPrompt(): void {
        Qt.callLater(() => {
            if (root.visible && root.passwordOpen)
                passwordPrompt.focusInput();
        });
    }
    function resetInteraction(): void {
        errorText = "";
        if (passwordPrompt)
            passwordPrompt.clear();
        if (passwordOpen)
            passwordCloseRequested();
    }

    clip: true
    height: implicitHeight
    implicitHeight: content.implicitHeight + 16

    Behavior on height {
        NumberAnimation {
            duration: Theme.animationDuration
            easing.type: Easing.OutCubic
        }
    }

    onNetworkChanged: {
        errorText = "";
        if (passwordPrompt)
            passwordPrompt.clear();
    }
    onPasswordOpenChanged: {
        if (passwordOpen) {
            focusPasswordPrompt();
        } else {
            errorText = "";
            if (passwordPrompt)
                passwordPrompt.clear();
        }
    }
    onVisibleChanged: {
        if (!visible)
            resetInteraction();
    }

    HoverHandler {
        id: rowHover
    }

    Rectangle {
        anchors.fill: parent
        border.color: root.passwordOpen || (rowHover.hovered && root.canConnect) ? Theme.inactive : "transparent"
        border.width: 1
        color: "transparent"
        radius: Theme.cornerRadius

        Behavior on border.color {
            ColorAnimation {
                duration: Theme.animationDuration
            }
        }
    }

    Column {
        id: content

        spacing: 8
        width: parent.width - 24

        anchors {
            left: parent.left
            leftMargin: 12
            top: parent.top
            topMargin: 8
        }

        Item {
            height: Math.max(38, header.implicitHeight)
            width: parent.width

            MouseArea {
                anchors.fill: parent
                cursorShape: root.canConnect && !root.passwordOpen ? Qt.PointingHandCursor : Qt.ArrowCursor

                onClicked: root.activate()
            }

            RowLayout {
                id: header

                anchors.fill: parent
                spacing: 12

                WifiSignal {
                    signalStrength: root.network?.signalStrength ?? null
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1

                    Text {
                        Layout.fillWidth: true
                        color: Theme.foreground
                        elide: Text.ElideRight
                        font.family: Theme.fontFamily
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                        text: root.network?.name ?? ""
                    }

                    Text {
                        Layout.fillWidth: true
                        color: Theme.muted
                        elide: Text.ElideRight
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        text: root.secondaryText
                    }
                }

                Text {
                    color: Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: 14
                    text: "󰌾"
                    visible: root.network !== null && !root.isOpen && !disconnectButton.visible
                }

                Button {
                    id: disconnectButton

                    enabled: root.network !== null && !root.network.stateChanging
                    fontPixelSize: 11
                    radius: height / 2
                    text: "Disconnect"
                    visible: root.network?.connected ?? false

                    onClicked: {
                        root.resetInteraction();
                        root.network.disconnect();
                    }
                }
            }
        }

        WifiPasswordPrompt {
            id: passwordPrompt

            busy: root.network?.stateChanging ?? false
            canSubmit: root.canConnect && root.canUsePsk && root.passwordOpen
            visible: root.passwordOpen
            width: parent.width

            onCancelRequested: root.resetInteraction()
            onInvalidPassword: message => root.errorText = message
            onPasswordSubmitted: password => {
                root.errorText = "";
                root.network.connectWithPsk(password);
            }
        }

        Text {
            color: Theme.danger
            font.family: Theme.fontFamily
            font.pixelSize: 11
            text: root.errorText
            visible: text !== ""
            width: parent.width
            wrapMode: Text.WordWrap
        }
    }

    Connections {
        function onConnectedChanged(): void {
            if (root.network !== null && root.network.connected)
                root.resetInteraction();
        }
        function onConnectionFailed(reason): void {
            if (!root.visible)
                return;

            if (reason === ConnectionFailReason.NoSecrets && root.canUsePsk) {
                root.errorText = "Password required or incorrect";
                if (root.passwordOpen)
                    root.focusPasswordPrompt();
                else
                    root.passwordOpenRequested();
            } else {
                root.errorText = WifiService.connectionErrorText(reason);
            }
        }

        target: root.network
    }
}
