pragma ComponentBehavior: Bound

import QtQml
import qs.services

QtObject {
    id: root

    property bool active: false

    Component.onCompleted: WifiService.setScanningRequested(root, root.active)
    Component.onDestruction: WifiService.setScanningRequested(root, false)
    onActiveChanged: WifiService.setScanningRequested(root, root.active)
}
