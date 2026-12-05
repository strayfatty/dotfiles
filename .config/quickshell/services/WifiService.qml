pragma Singleton
pragma ComponentBehavior: Bound

import QtQml
import Quickshell
import Quickshell.Networking

Singleton {
    id: root

    // The first connected network in device order represents Wi-Fi in the bar.
    readonly property var activeNetwork: networks.find(network => network.connected) ?? null
    readonly property bool available: devices.length > 0
    readonly property bool canToggle: available && hardwareEnabled
    readonly property bool connecting: devices.some(device => device.state === ConnectionState.Connecting)
    readonly property var devices: Networking.devices.values.filter(device => device.type === DeviceType.Wifi)
    readonly property bool enabled: Networking.wifiEnabled
    readonly property bool hardwareEnabled: Networking.wifiHardwareEnabled
    readonly property var networks: {
        const networks = [];
        for (const device of devices)
            networks.push(...device.networks.values);
        return networks;
    }
    readonly property bool ready: canToggle && enabled
    readonly property bool scanning: ready && scanningRequested
    readonly property bool scanningRequested: internal.scanRequesters.length > 0

    function canUsePsk(network): bool {
        if (network === null || network === undefined)
            return false;

        return network.security === WifiSecurityType.WpaPsk || network.security === WifiSecurityType.Wpa2Psk || network.security === WifiSecurityType.Sae;
    }
    function connectionErrorText(reason): string {
        switch (reason) {
        case ConnectionFailReason.WifiAuthTimeout:
            return "Authentication timed out";
        case ConnectionFailReason.WifiNetworkLost:
            return "Network disappeared";
        case ConnectionFailReason.WifiClientDisconnected:
            return "Connection cancelled";
        case ConnectionFailReason.WifiClientFailed:
            return "Connection failed";
        default:
            return "Could not connect";
        }
    }
    function isOpen(network): bool {
        if (network === null || network === undefined)
            return false;

        return network.security === WifiSecurityType.Open || network.security === WifiSecurityType.Owe;
    }
    function setEnabled(enabled: bool): void {
        if (!canToggle)
            return;

        Networking.wifiEnabled = enabled;
    }
    function setScanningRequested(requester, active: bool): void {
        if (!requester)
            return;

        const index = internal.scanRequesters.indexOf(requester);
        if (active && index === -1)
            internal.scanRequesters = [...internal.scanRequesters, requester];
        else if (!active && index !== -1)
            internal.scanRequesters = internal.scanRequesters.filter(item => item !== requester);
    }

    QtObject {
        id: internal

        property var scanRequesters: []
    }

    Instantiator {
        model: root.devices

        delegate: Binding {
            id: scanner

            required property var modelData

            property: "scannerEnabled"
            target: scanner.modelData
            value: root.scanning
        }
    }
}
