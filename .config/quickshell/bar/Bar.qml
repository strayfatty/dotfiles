pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.bar.modules
import qs.config
import qs.power
import qs.services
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

        Row {
            id: rightModules

            spacing: 6

            anchors {
                bottom: parent.bottom
                right: parent.right
                rightMargin: 5
                top: parent.top
            }

            Wifi {
                height: rightModules.height

                onClicked: {
                    if (!PowerService.busy)
                        panel.toggleDrawer("wifi");
                }
            }

            Power {
                active: panel.activeDrawer === "power" || PowerService.busy
                height: rightModules.height

                onClicked: {
                    if (PowerService.busy)
                        panel.activeDrawer = "power";
                    else
                        panel.toggleDrawer("power");
                }
            }
        }

        WifiDrawer {
            open: panel.activeDrawer === "wifi"
            screen: panel.screen

            onCloseRequested: panel.activeDrawer = ""
        }

        PowerMenu {
            open: panel.activeDrawer === "power"
            parentWindow: panel
            screen: panel.screen

            onCloseRequested: panel.activeDrawer = ""
        }
    }
}
