pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services

ColumnLayout {
    id: root

    readonly property string actionIcon: {
        switch (PowerService.activeAction) {
        case "logout":
            return "󰍃";
        case "reboot":
            return "󰜉";
        case "shutdown":
            return "󰐥";
        default:
            return "";
        }
    }
    readonly property string actionVerb: {
        switch (PowerService.activeAction) {
        case "logout":
            return "Logging out";
        case "reboot":
            return "Rebooting";
        case "shutdown":
            return "Shutting down";
        default:
            return "";
        }
    }

    signal cancelled

    spacing: 8

    RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 4
        Layout.rightMargin: 4
        Layout.topMargin: 2
        spacing: 8

        Text {
            color: Theme.danger
            font.family: Theme.fontFamily
            font.pixelSize: 15
            text: root.actionIcon
        }

        Text {
            Layout.fillWidth: true
            color: Theme.danger
            elide: Text.ElideRight
            font.family: Theme.fontFamily
            font.pixelSize: 13
            font.weight: Font.DemiBold
            text: root.actionVerb
        }

        Rectangle {
            color: Theme.inactive
            implicitHeight: countLabel.implicitHeight + 4
            implicitWidth: countLabel.implicitWidth + 12
            radius: height / 2

            Text {
                id: countLabel

                anchors.centerIn: parent
                color: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: 10
                font.weight: Font.DemiBold
                text: `${PowerService.openWindowCount} open`
            }
        }
    }

    Text {
        Layout.fillWidth: true
        Layout.leftMargin: 4
        Layout.rightMargin: 4
        color: Theme.muted
        font.family: Theme.fontFamily
        font.pixelSize: 11
        text: "Waiting for apps to close. Click one to focus it."
        visible: PowerService.phase === "closing"
        wrapMode: Text.WordWrap
    }

    ListView {
        id: windowList

        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(contentHeight, 220)
        boundsBehavior: Flickable.StopAtBounds
        clip: true
        model: PowerService.openWindows
        spacing: 4
        visible: PowerService.phase === "closing" && PowerService.openWindowCount > 0

        delegate: Item {
            id: windowDelegate

            readonly property string displayName: modelData !== null && modelData.appId !== "" ? modelData.appId : "Window"
            readonly property string displayTitle: modelData !== null && modelData.title !== "" && modelData.title !== displayName ? modelData.title : ""
            readonly property bool isActivated: modelData !== null ? modelData.activated : false
            required property var modelData

            implicitHeight: rowContent.implicitHeight + 14
            width: windowList.width

            HoverHandler {
                id: windowHover
            }

            Rectangle {
                anchors.fill: parent
                border.color: windowDelegate.isActivated || windowHover.hovered ? Theme.foreground : "transparent"
                border.width: 1
                color: windowDelegate.isActivated || windowHover.hovered ? Qt.rgba(Theme.inactive.r, Theme.inactive.g, Theme.inactive.b, 0.65) : Qt.rgba(Theme.inactive.r, Theme.inactive.g, Theme.inactive.b, 0.3)
                radius: 10

                Behavior on border.color {
                    ColorAnimation {
                        duration: Theme.animationDuration
                    }
                }
                Behavior on color {
                    ColorAnimation {
                        duration: Theme.animationDuration
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor

                onClicked: PowerService.focusWindow(windowDelegate.modelData)
            }

            RowLayout {
                id: rowContent

                anchors.left: parent.left
                anchors.leftMargin: 10
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1

                    Text {
                        Layout.fillWidth: true
                        color: Theme.foreground
                        elide: Text.ElideRight
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        text: windowDelegate.displayName
                    }

                    Text {
                        Layout.fillWidth: true
                        color: Theme.muted
                        elide: Text.ElideRight
                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                        text: windowDelegate.displayTitle
                        visible: windowDelegate.displayTitle !== ""
                    }
                }

                Text {
                    color: windowDelegate.isActivated || windowHover.hovered ? Theme.foreground : Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: 13
                    text: "󰏌"
                }
            }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        border.color: Theme.inactive
        border.width: 1
        color: Qt.rgba(Theme.inactive.r, Theme.inactive.g, Theme.inactive.b, 0.35)
        implicitHeight: flushColumn.implicitHeight + 20
        radius: 10
        visible: PowerService.phase === "flushing"

        ColumnLayout {
            id: flushColumn

            anchors.left: parent.left
            anchors.margins: 10
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    color: Theme.foreground
                    font.family: Theme.fontFamily
                    font.pixelSize: 14
                    text: "󰄬"
                }

                Text {
                    Layout.fillWidth: true
                    color: Theme.foreground
                    font.family: Theme.fontFamily
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    text: "All windows closed"
                }
            }

            Text {
                Layout.fillWidth: true
                color: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: 10
                text: "Waiting for browser to finish saving session..."
                wrapMode: Text.WordWrap
            }

            Rectangle {
                Layout.fillWidth: true
                color: Theme.inactive
                implicitHeight: 4
                radius: 2

                Rectangle {
                    anchors.bottom: parent.bottom
                    anchors.left: parent.left
                    anchors.top: parent.top
                    color: Theme.foreground
                    radius: 2
                    width: Math.max(parent.width * 0.2, parent.width * PowerService.flushProgress)

                    Behavior on width {
                        NumberAnimation {
                            duration: Theme.animationDuration
                            easing.type: Easing.OutCubic
                        }
                    }
                }
            }
        }
    }

    Rectangle {
        Layout.bottomMargin: 2
        Layout.fillWidth: true
        Layout.leftMargin: 4
        Layout.rightMargin: 4
        Layout.topMargin: 2
        color: Theme.inactive
        implicitHeight: 1
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 6

        Button {
            Layout.fillWidth: true
            fontPixelSize: 11
            horizontalPadding: 10
            radius: 8
            text: "Cancel"
            verticalPadding: 7

            onClicked: {
                PowerService.cancel();
                root.cancelled();
            }
        }

        Button {
            Layout.fillWidth: true
            backgroundColor: Theme.danger
            fontPixelSize: 11
            horizontalPadding: 10
            hoverBackgroundColor: Theme.hovered
            hoverTextColor: Theme.background
            radius: 8
            text: "Force now"
            textColor: Theme.background
            verticalPadding: 7
            visible: PowerService.phase === "closing"

            onClicked: PowerService.forceNow()
        }
    }
}
