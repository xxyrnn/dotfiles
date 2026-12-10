/*************************/
/*** BluetoothMenu.qml ***/
/*************************/

import Quickshell
import Quickshell.Hyprland
import Quickshell.Bluetooth
import QtQuick
import QtQuick.Layouts

PopupWindow {
    id: root

    property Item anchorItem
    readonly property var adapter: Bluetooth.defaultAdapter

    anchor.item: anchorItem
    anchor.edges: Edges.Bottom | Edges.Right
    anchor.gravity: Edges.Bottom | Edges.Left

    implicitWidth: 300
    implicitHeight: content.implicitHeight + 24
    color: "transparent"

    onVisibleChanged: if (!visible && adapter) adapter.discovering = false

    HyprlandFocusGrab {
        windows: [root]
        active: root.visible
        onCleared: root.visible = false
    } // HyprlandFocusGrab

    Rectangle {
        anchors.fill: parent
        radius: Style.radius
        color: Colors.bg0
        border.width: Style.borderWidth
        border.color: Colors.accent

        ColumnLayout {
            id: content

            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 10
            spacing: Style.spacing

            RowLayout {
                Layout.fillWidth: true

                ThemedText {
                    text: "Bluetooth"
                    font.weight: Font.Bold
                    Layout.fillWidth: true
                } // ThemedText

                ThemedText {
                    visible: root.adapter?.enabled ?? false
                    text: root.adapter?.discovering ? "Searching..." : "Search"
                    color: Colors.accent

                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.adapter.discovering = !root.adapter.discovering
                    } // MouseArea
                } // ThemedText

                Rectangle {
                    implicitWidth: 40
                    implicitHeight: 20
                    radius: Style.radius
                    color: root.adapter?.enabled ? Colors.green : Colors.red

                    Rectangle {
                        width: 16
                        height: 16
                        radius: Style.radius
                        x: root.adapter?.enabled ? 22 : 2
                        y: 2
                        color: Colors.bg1
                        Behavior on x { NumberAnimation { duration: 120 } }
                    } // Rectangle

                    MouseArea {
                        anchors.fill: parent
                        onClicked: if (root.adapter) root.adapter.enabled = !root.adapter.enabled
                    } // MouseArea
                } // Rectangle
            } // RowLayout

            ListView {
                id: list

                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(contentHeight, 240)
                visible: root.adapter?.enabled ?? false
                clip: true
                spacing: 2

                model: ScriptModel {
                    values: root.adapter
                        ? [...root.adapter.devices.values].sort((a, b) =>
                            (b.connected - a.connected) || (b.paired - a.paired))
                        : []
                } // ScriptModel

                delegate: Rectangle {
                    id: row

                    required property var modelData

                    width: ListView.view.width
                    height: 32
                    radius: Style.radius
                    color: hover.containsMouse ? Colors.bg3 : "transparent"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Style.margin
                        anchors.rightMargin: Style.margin

                        ThemedText {
                            Layout.fillWidth: true
                            text: row.modelData.name
                            font.weight: row.modelData.connected ? Font.Bold : Style.fontWeight
                        } // ThemedText

                        ThemedText {
                            visible: row.modelData.batteryAvailable
                            text: Math.round(row.modelData.battery * 100) + "%"
                            opacity: 0.6
                        } // ThemedText

                        ThemedText {
                            text: row.modelData.pairing ? "..."
                                : row.modelData.connected ? "✓"
                                : row.modelData.paired ? "" : "new"
                            opacity: 0.6
                        } // ThemedText
                    } // RowLayout

                    MouseArea {
                        id: hover

                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            const d = row.modelData

                            if (d.connected) d.disconnect()
                            else if (d.paired) d.connect()
                            else d.pair()
                        }
                    } // MouseArea
                } // Rectangle
            } // ListView

            ThemedText {
                visible: !(root.adapter?.enabled ?? false) || list.count === 0
                text: (root.adapter?.enabled ?? false) ? "No Device" : "Bluetooth Off"
                opacity: 0.6
            } // ThemedText
        } // ColumnLayout
    } // Rectangle
} // PopupWindow
