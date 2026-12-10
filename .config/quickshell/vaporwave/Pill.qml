/****************/
/*** Pill.qml ***/
/****************/

import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root

    property alias text: label.text

    signal clicked()
    signal scrolled(int delta)

    implicitWidth: label.implicitWidth + Style.padding
    Layout.preferredHeight: parent.height
    radius: 0
    color: "transparent"

    Text {
        id: label

        anchors.centerIn: parent
        color: Colors.fg
        font.family: Style.fontFamily
        font.pixelSize: Style.fontSize
        font.weight: Style.fontWeight
    } // Text

    MouseArea {
        anchors.fill: parent
        onClicked: root.clicked()
        onWheel: wheel => root.scrolled(wheel.angleDelta.y)
    } // MouseArea
} // Rectangle
