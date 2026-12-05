pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.bar.modules
import qs.config
import qs.wifi

Variants {
    model: Quickshell.screens

    PanelWindow { // qmllint disable uncreatable-type
        id: panel

        property string activeDrawer: ""
        required property var modelData

        function toggleDrawer(name: string): void {
            activeDrawer = activeDrawer === name ? "" : name;
        }

        color: "transparent"
        implicitHeight: Theme.panelHeight
        screen: modelData

        anchors {
            left: true
            right: true
            top: true
        }

        // qmllint disable
        margins {
            top: 2
        }

        // qmllint enable

        Clock {
            id: clock

            anchors {
                bottom: parent.bottom
                left: parent.left
                leftMargin: 5
                top: parent.top
            }
        }

        SubmapIndicator {
            anchors {
                bottom: parent.bottom
                left: clock.right
                leftMargin: 10
                top: parent.top
            }
        }

        Workspaces {
            anchors.centerIn: parent
            height: parent.height
            screen: panel.screen
        }

        Wifi {
            onClicked: panel.toggleDrawer("wifi")

            anchors {
                bottom: parent.bottom
                right: parent.right
                rightMargin: 5
                top: parent.top
            }
        }

        WifiDrawer {
            open: panel.activeDrawer === "wifi"
            screen: panel.screen

            onCloseRequested: panel.activeDrawer = ""
        }
    }
}
