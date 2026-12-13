import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "adibayu.workspaces"

  function workspaceById(id) {
    var values = Hyprland.workspaces.values
    for (var i = 0; i < values.length; i++) {
      if (values[i].id === id) return values[i]
    }
    return null
  }

  function workspaceIds() {
    var ids = [1, 2, 3, 4, 5]
    var values = Hyprland.workspaces.values
    for (var i = 0; i < values.length; i++) {
      var id = values[i].id
      if (id > 0 && id <= 10 && ids.indexOf(id) === -1) ids.push(id)
    }
    ids.sort(function(left, right) { return left - right })
    return ids
  }

  function focusedIndex() {
    var ids = workspaceIds()
    var fid = Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 1
    var idx = ids.indexOf(fid)
    return idx >= 0 ? idx : 0
  }

  function focusWorkspace(id) {
    if (!root.bar) return
    root.bar.run("hyprctl dispatch " + Util.shellQuote("hl.dsp.focus({ workspace = \"" + id + "\" })"))
  }

  readonly property real trailingGap: root.vertical ? 0 : Style.spaceReal(1.5)
  readonly property int cellW: root.vertical ? root.barSize : Style.space(22)
  readonly property int colGap: root.vertical ? 0 : Style.space(2)
  readonly property int activeIdx: focusedIndex()

  implicitWidth: grid.implicitWidth + trailingGap + (6)
  implicitHeight: grid.implicitHeight

  Rectangle {
    anchors.fill: grid
    anchors.leftMargin: -3
    anchors.rightMargin: -3
    anchors.topMargin: 2
    anchors.bottomMargin: 2
    radius: height / 2
    color: Qt.rgba(0.03, 0.08, 0.10, 0.65)
    border.width: 1
    border.color: Qt.rgba(0.50, 0.79, 0.77, 0.22)
  }

  // TRUE SLIDING ACTIVE WORKSPACE INDICATOR (glides fluidly from previous to new workspace!)
  Item {
    id: sliderTrack
    visible: !root.vertical
    x: grid.x + root.activeIdx * (root.cellW + root.colGap)
    y: 0
    width: root.cellW
    height: root.barSize

    Behavior on x { NumberAnimation { duration: 230; easing.type: Easing.OutBack; easing.overshoot: 0.55 } }

    // Outer luminous glacier-teal aura
    Rectangle {
      anchors.centerIn: parent
      width: root.cellW + 2
      height: root.barSize - 2
      radius: height / 2
      color: Qt.rgba(0.50, 0.85, 0.82, 0.34)
    }

    // Metallic active pill
    Rectangle {
      anchors.centerIn: parent
      width: root.cellW - 2
      height: root.barSize - 6
      radius: height / 2
      gradient: Gradient {
          orientation: Gradient.Horizontal
          GradientStop { position: 0.0; color: "#A2F0EA" }
          GradientStop { position: 0.55; color: "#7FC9C4" }
          GradientStop { position: 1.0; color: "#58A6A1" }
        }
      border.width: 1
      border.color: "#E4FCF9"
    }
  }

  Row {
    id: grid
    x: 3
    anchors.verticalCenter: parent.verticalCenter
    spacing: root.colGap

    Repeater {
      model: root.workspaceIds()

      Item {
        required property int modelData

        readonly property var workspace: root.workspaceById(modelData)
        readonly property bool occupied: workspace !== null && workspace.toplevels.values.length > 0
        readonly property bool focused: Hyprland.focusedWorkspace !== null && Hyprland.focusedWorkspace.id === modelData

        width: root.cellW
        height: root.barSize

        // Crisp occupied indicator bar underneath non-focused occupied workspaces (+1px clearance above track border)
        Rectangle {
          anchors.horizontalCenter: parent.horizontalCenter
          anchors.bottom: parent.bottom
          anchors.bottomMargin: 4
          width: parent.occupied ? 8 : 0
          height: 2
          radius: 1
          color: "#A9DC76"
          opacity: (!parent.focused && parent.occupied) ? 0.85 : 0.0
          Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
          Behavior on width { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        }

        WidgetButton {
          id: wsButton
          anchors.centerIn: parent
          bar: root.bar
          text: modelData === 10 ? "0" : String(modelData)
          opacity: parent.focused ? 1.0 : (parent.occupied ? 0.95 : 0.40)
          Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
          horizontalMargin: 4
          verticalPadding: 4
          fixedWidth: root.cellW
          fixedHeight: root.barSize
          active: parent.focused
          activeColor: "#040A0C"
          onPressed: function() { root.focusWorkspace(modelData) }
        }
      }
    }
  }
}
