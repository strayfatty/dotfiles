pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

ListView {
    id: root

    property var expandedNetwork: null
    property var frozenOrder: []
    required property var networks

    function clearExpanded(): void {
        expandedNetwork = null;
    }

    boundsBehavior: Flickable.StopAtBounds
    clip: true
    spacing: 4

    delegate: WifiNetworkRow {
        required property var modelData

        network: modelData
        passwordOpen: root.expandedNetwork === modelData
        width: root.width

        onPasswordCloseRequested: {
            if (root.expandedNetwork === modelData)
                root.expandedNetwork = null;
        }
        onPasswordOpenRequested: root.expandedNetwork = modelData
    }
    model: ScriptModel {
        id: networkModel

        comparisonMode: ObjectComparison.Identity
        values: {
            if (root.expandedNetwork !== null && root.frozenOrder.length > 0) {
                const current = root.networks;
                const kept = root.frozenOrder.filter(network => current.includes(network));
                const added = current.filter(network => !kept.includes(network));
                return kept.concat(added);
            }

            return root.networks.slice().sort((left, right) => {
                if (left.connected !== right.connected)
                    return left.connected ? -1 : 1;

                if (left.known !== right.known)
                    return left.known ? -1 : 1;

                if (left.signalStrength !== right.signalStrength)
                    return right.signalStrength - left.signalStrength;

                return left.name.localeCompare(right.name);
            });
        }
    }

    onExpandedNetworkChanged: {
        if (expandedNetwork !== null)
            frozenOrder = networkModel.values.slice();
        else
            frozenOrder = [];
    }
    onNetworksChanged: {
        if (expandedNetwork !== null && !networks.includes(expandedNetwork))
            expandedNetwork = null;
    }
    onVisibleChanged: {
        if (!visible)
            clearExpanded();
    }
}
