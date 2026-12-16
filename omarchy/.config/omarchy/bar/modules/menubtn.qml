import QtQuick
import qs.Commons
import qs.Commons as Commons

Item {
  property var bar
  property string moduleName
  property var settings

  id: root
  implicitWidth: bar && bar.vertical ? bar.barSize : 150
  implicitHeight: root.bar ? root.bar.barSize : 26

  function launch(args) {
    if (root.bar) root.bar.run(args)
  }

  Item {
    anchors.fill: parent
    scale: iconMouse.pressed ? 0.97 : 1.0
    Behavior on scale { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }

    // Subtle ambient sunrise glow behind the mark on hover.
    Rectangle {
      visible: !root.bar || !root.bar.vertical
      x: 0
      anchors.verticalCenter: parent.verticalCenter
      width: 30
      height: 24
      radius: 12
      color: Commons.Color.accent
      opacity: iconMouse.containsMouse ? 0.14 : 0.04
      Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
    }

    Item {
      id: mark
      width: 28
      height: 24
      anchors.verticalCenter: parent.verticalCenter
      Item {
        width: 28
        height: 15
        clip: true
        Rectangle {
          width: 24
          height: 24
          radius: 12
          x: 2
          y: iconMouse.containsMouse ? 0.5 : 3
          gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.lighter(Commons.Color.accent, 1.22) }
            GradientStop { position: 0.52; color: Commons.Color.accent }
            GradientStop { position: 1.0; color: Qt.darker(Commons.Color.accent, 1.22) }
          }
          Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 2
            width: 11
            height: 1
            radius: 0.5
            color: Commons.Color.foreground
            opacity: .56
          }
          Behavior on y { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
        }
      }
      Repeater {
        model: [26,16,8]
        Rectangle {
          required property int modelData
          required property int index
          opacity: (0.94 - index * .20) * (iconMouse.containsMouse ? 1.0 : 0.90)
          x: Math.round((28-width)/2) + index
          y: 16+index*3
          width: modelData + (iconMouse.containsMouse && index < 2 ? 2 : 0)
          height: index === 0 ? 2 : 1
          radius: 0.5
          color: Commons.Color.accent
          Behavior on width { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
          Behavior on opacity { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
        }
      }
    }
    Text {
      visible: !root.bar || !root.bar.vertical
      x: 34
      anchors.verticalCenter: parent.verticalCenter
      text: "MORN1NGST4R"
      font.family: "Inter Display"
      font.weight: Font.Black
      font.italic: true
      font.pixelSize: 12
      font.letterSpacing: 0.6
      color: iconMouse.containsMouse ? Commons.Color.accent : Commons.Color.foreground
      Behavior on color { ColorAnimation { duration: 130; easing.type: Easing.OutCubic } }
    }
    // Quiet laser-etched glass divider separating brand identity from temporal telemetry.
    Rectangle {
      visible: !root.bar || !root.bar.vertical
      x: parent.width - 5
      anchors.verticalCenter: parent.verticalCenter
      width: 1
      height: 15
      gradient: Gradient {
        GradientStop { position: 0.0; color: "transparent" }
        GradientStop { position: 0.5; color: Qt.rgba(Commons.Color.foreground.r, Commons.Color.foreground.g, Commons.Color.foreground.b, 0.22) }
        GradientStop { position: 1.0; color: "transparent" }
      }
      Rectangle {
        x: 1
        width: 1
        height: parent.height
        gradient: Gradient {
          GradientStop { position: 0.0; color: "transparent" }
          GradientStop { position: 0.5; color: Qt.rgba(0, 0, 0, 0.30) }
          GradientStop { position: 1.0; color: "transparent" }
        }
      }
    }
    MouseArea {
      id: iconMouse
      anchors.fill: parent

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
