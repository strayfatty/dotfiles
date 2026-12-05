pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services

Drawer {
    id: root

    closeOnEscape: networkList.expandedNetwork === null
    title: "Wi-Fi"

    headerActions: [
        ToggleSwitch {
            checked: WifiService.ready
            enabled: WifiService.canToggle

            onToggled: checked => WifiService.setEnabled(checked)
        }
    ]

    WifiScanRequest {
        active: root.open
    }

    Shortcut {
        enabled: root.open && networkList.expandedNetwork !== null
        sequence: "Escape"

        onActivated: networkList.clearExpanded()
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 16

        Text {
            Layout.fillWidth: true
            color: Theme.foreground
            elide: Text.ElideRight
            font.family: Theme.fontFamily
            font.pixelSize: 13
            text: {
                if (WifiService.activeNetwork !== null)
                    return `Connected to ${WifiService.activeNetwork.name}`;
                if (WifiService.connecting)
                    return "Connecting";
                return "Not connected";
            }
            visible: WifiService.ready
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            visible: WifiService.ready

            Text {
                Layout.fillWidth: true
                color: Theme.foreground
                font.family: Theme.fontFamily
                font.pixelSize: 13
                font.weight: Font.DemiBold
                text: "Available networks"
            }

            Text {
                color: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: 11
                text: "Scanning"
                visible: WifiService.scanning
            }
        }

        Item {
            Layout.fillHeight: true
            Layout.fillWidth: true

            WifiNetworkList {
                id: networkList

                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.leftMargin: -10
                anchors.right: parent.right
                anchors.rightMargin: -10
                anchors.top: parent.top
                networks: root.visible && WifiService.ready ? WifiService.networks : []
                visible: root.visible && WifiService.ready
            }

            Text {
                anchors.centerIn: parent
                color: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: 13
                horizontalAlignment: Text.AlignHCenter
                text: {
                    if (!WifiService.available)
                        return "No Wi-Fi adapter found";
                    if (!WifiService.hardwareEnabled)
                        return "Wi-Fi is blocked by hardware";
                    if (!WifiService.enabled)
                        return "Turn on Wi-Fi to find networks";
                    return "Searching for networks";
                }
                visible: !networkList.visible || networkList.count === 0
                width: parent.width
                wrapMode: Text.WordWrap
            }
        }
    }
}
