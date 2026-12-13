import QtQuick
import qs.Commons

Item {
  property var bar
  property string moduleName
  property var settings

  id: root
  implicitWidth: 34
  implicitHeight: root.bar ? root.bar.barSize : 26

  function launch(args) {
    if (root.bar) root.bar.run(args)
  }

  // Metallic Obsidian Emblem Badge (always subtly framed, illuminates glacier-teal on hover)
  Rectangle {
    anchors.centerIn: parent
    width: 26
    height: 20
    radius: 10
    gradient: Gradient {
      GradientStop { position: 0.0; color: iconMouse.containsMouse ? Qt.rgba(0.50, 0.80, 0.78, 0.28) : Qt.rgba(0.14, 0.28, 0.32, 0.55) }
      GradientStop { position: 1.0; color: iconMouse.containsMouse ? Qt.rgba(0.18, 0.42, 0.46, 0.35) : Qt.rgba(0.05, 0.12, 0.15, 0.65) }
    }
    border.width: 1
    border.color: iconMouse.containsMouse ? Qt.rgba(0.55, 0.90, 0.87, 0.78) : Qt.rgba(0.50, 0.79, 0.77, 0.30)
    Behavior on border.color { ColorAnimation { duration: 180; easing.type: Easing.OutCubic } }
  }

  Text {
    anchors.centerIn: parent
    text: "\uf303"
    color: iconMouse.containsMouse ? "#ECFFFD" : "#7FC9C4"
    scale: iconMouse.containsMouse ? 1.10 : 1.0
    font.pixelSize: 15
    font.family: "CaskaydiaMono Nerd Font"
    Behavior on color { ColorAnimation { duration: 160; easing.type: Easing.OutCubic } }
    Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.OutBack; easing.overshoot: 1.1 } }

    MouseArea {
      id: iconMouse
      anchors.fill: parent
      anchors.margins: -6
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      acceptedButtons: Qt.LeftButton | Qt.RightButton
      onClicked: function(mouse) {
        if (mouse.button === Qt.RightButton) root.launch("xdg-terminal-exec")
        else root.launch("omarchy-shell shell toggle omarchy.menu '{\"menu\":\"root\"}'")
      }
    }
  }
}
