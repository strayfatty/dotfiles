pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import qs.components
import qs.config
import qs.services

PanelWindow { // qmllint disable uncreatable-type
    id: root

    property bool open: false
    property var parentWindow: null
    property string pendingActionId: ""
    property real reveal: open ? 1 : 0

    signal closeRequested

    function executeAction(actionId: string): void {
        pendingActionId = "";
        if (actionId === "lock" || actionId === "suspend")
            closeRequested();
        PowerService.runAction(actionId);
    }

    color: "transparent"
    exclusiveZone: 0
    focusable: open && !PowerService.busy
    implicitHeight: popoverSurface.implicitHeight + 10
    implicitWidth: 236
    visible: open || reveal > 0

    Behavior on reveal {
        NumberAnimation {
            duration: Theme.animationDuration
            easing.bezierCurve: [0.5, 0.5, 0.75, 1, 1, 1]
            easing.type: Easing.BezierSpline
        }
    }

    onOpenChanged: {
        if (!open)
            pendingActionId = "";
    }

    anchors {
        right: true
        top: true
    }

    // qmllint disable
    margins {
        right: 5
        top: 6
    }

    // qmllint enable

    HyprlandFocusGrab {
        active: root.open && !PowerService.busy
        windows: root.parentWindow !== null ? [root, root.parentWindow] : [root]

        onCleared: root.closeRequested()
    }

    Connections {
        function onBusyChanged(): void {
            if (!PowerService.busy && root.open)
                root.closeRequested();
        }

        target: PowerService
    }

    Surface {
        id: popoverSurface

        border.color: Theme.inactive
        border.width: 1
        implicitHeight: (PowerService.busy ? closingView.implicitHeight : actionList.implicitHeight) + 16
        opacity: root.reveal
        radius: 16
        width: parent.width
        y: (1 - root.reveal) * -8

        ColumnLayout {
            id: actionList

            anchors.left: parent.left
            anchors.margins: 8
            anchors.right: parent.right
            anchors.top: parent.top
            spacing: 4
            visible: !PowerService.busy

            PowerActionRow {
                Layout.fillWidth: true
                actionId: "lock"
                icon: "󰌾"
                label: "Lock"
                shortcutKey: "L"

                onTriggered: root.executeAction(actionId)
            }

            PowerActionRow {
                Layout.fillWidth: true
                actionId: "suspend"
                confirming: root.pendingActionId === actionId
                icon: "󰤄"
                label: "Suspend"
                requiresConfirmation: true
                shortcutKey: "S"

                onCancelRequested: root.pendingActionId = ""
                onConfirmRequested: root.pendingActionId = actionId
                onTriggered: root.executeAction(actionId)
            }

            PowerActionRow {
                Layout.fillWidth: true
                actionId: "logout"
                confirming: root.pendingActionId === actionId
                icon: "󰍃"
                label: "Log out"
                requiresConfirmation: true
                shortcutKey: "E"

                onCancelRequested: root.pendingActionId = ""
                onConfirmRequested: root.pendingActionId = actionId
                onTriggered: root.executeAction(actionId)
            }

            Rectangle {
                Layout.bottomMargin: 2
                Layout.fillWidth: true
                Layout.leftMargin: 6
                Layout.rightMargin: 6
                Layout.topMargin: 2
                color: Theme.inactive
                implicitHeight: 1
            }

            PowerActionRow {
                Layout.fillWidth: true
                actionId: "reboot"
                confirming: root.pendingActionId === actionId
                icon: "󰜉"
                label: "Reboot"
                requiresConfirmation: true
                shortcutKey: "R"

                onCancelRequested: root.pendingActionId = ""
                onConfirmRequested: root.pendingActionId = actionId
                onTriggered: root.executeAction(actionId)
            }

            PowerActionRow {
                Layout.fillWidth: true
                actionId: "shutdown"
                confirming: root.pendingActionId === actionId
                danger: true
                icon: "󰐥"
                label: "Shut down"
                requiresConfirmation: true
                shortcutKey: "P"

                onCancelRequested: root.pendingActionId = ""
                onConfirmRequested: root.pendingActionId = actionId
                onTriggered: root.executeAction(actionId)
            }
        }

        PowerClosingView {
            id: closingView

            anchors.left: parent.left
            anchors.margins: 8
            anchors.right: parent.right
            anchors.top: parent.top
            visible: PowerService.busy

            onCancelled: root.closeRequested()
        }
    }

    Shortcut {
        enabled: root.open && !PowerService.busy
        sequence: "Escape"

        onActivated: {
            if (root.pendingActionId !== "")
                root.pendingActionId = "";
            else
                root.closeRequested();
        }
    }

    Shortcut {
        enabled: root.open && !PowerService.busy && root.pendingActionId !== ""
        sequence: "Return"

        onActivated: root.executeAction(root.pendingActionId)
    }

    Shortcut {
        enabled: root.open && !PowerService.busy && root.pendingActionId !== ""
        sequence: "Enter"

        onActivated: root.executeAction(root.pendingActionId)
    }

    Shortcut {
        enabled: root.open && !PowerService.busy
        sequence: "L"

        onActivated: root.executeAction("lock")
    }

    Shortcut {
        enabled: root.open && !PowerService.busy
        sequence: "S"

        onActivated: root.pendingActionId = "suspend"
    }

    Shortcut {
        enabled: root.open && !PowerService.busy
        sequence: "E"

        onActivated: root.pendingActionId = "logout"
    }

    Shortcut {
        enabled: root.open && !PowerService.busy
        sequence: "R"

        onActivated: root.pendingActionId = "reboot"
    }

    Shortcut {
        enabled: root.open && !PowerService.busy
        sequence: "P"

        onActivated: root.pendingActionId = "shutdown"
    }
}
