pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.config

PanelWindow { // qmllint disable uncreatable-type
    id: root

    property bool closeOnEscape: true
    default property alias content: body.data
    property alias headerActions: headerActionsContainer.data
    property bool open: false
    property real reveal: open ? 1 : 0
    property string title: ""

    signal closeRequested

    color: "transparent"
    exclusiveZone: 0
    focusable: open
    implicitWidth: 360
    visible: open || reveal > 0

    Behavior on reveal {
        NumberAnimation {
            duration: Theme.animationDuration
            easing.bezierCurve: [0.5, 0.5, 0.75, 1, 1, 1]
            easing.type: Easing.BezierSpline
        }
    }

    anchors {
        bottom: true
        right: true
        top: true
    }

    // qmllint disable
    margins {
        bottom: 4
        right: 4
        top: 4
    }

    // qmllint enable

    Surface {
        id: drawerSurface

        clip: true
        radius: 16
        width: parent.width
        x: (1 - root.reveal) * width

        anchors {
            bottom: parent.bottom
            top: parent.top
        }

        ColumnLayout {
            anchors.bottomMargin: 12
            anchors.fill: parent
            anchors.leftMargin: 18
            anchors.rightMargin: 18
            anchors.topMargin: 18
            spacing: 16

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Text {
                    Layout.fillWidth: true
                    color: Theme.foreground
                    elide: Text.ElideRight
                    font.family: Theme.fontFamily
                    font.pixelSize: 20
                    font.weight: Font.DemiBold
                    text: root.title
                }

                RowLayout {
                    id: headerActionsContainer

                    spacing: 12
                    visible: children.length > 0
                }

                Button {
                    backgroundColor: "transparent"
                    fontPixelSize: 16
                    fontWeight: Font.Normal
                    hoverBackgroundColor: Theme.inactive
                    hoverTextColor: Theme.foreground
                    implicitHeight: 28
                    implicitWidth: 28
                    radius: height / 2
                    text: "󰅖"

                    onClicked: root.closeRequested()
                }
            }

            Item {
                id: body

                Layout.fillHeight: true
                Layout.fillWidth: true
            }
        }
    }

    Shortcut {
        enabled: root.open && root.closeOnEscape
        sequence: "Escape"

        onActivated: root.closeRequested()
    }
}
