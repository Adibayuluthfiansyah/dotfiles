import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "adibayu.workspaces"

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

  function focusWorkspace(id) {
    if (!root.bar) return
    root.bar.run("hyprctl dispatch " + Util.shellQuote("hl.dsp.focus({ workspace = \"" + id + "\" })"))
  }

  implicitWidth: strip.implicitWidth
  implicitHeight: strip.implicitHeight
  IndexStrip {
    id: strip
    pitch: root.barSize
    vertical: root.vertical
    paper: Commons.Color.background
    ink: Commons.Color.foreground
    accent: Commons.Color.accent
    current: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : -1
    stops: root.workspaceIds().map(n => {
      const w = Array.from(Hyprland.workspaces.values).find(ws => ws.id === n)
      return { number: n, busy: !!w && w.toplevels.values.length > 0 }
    })
    onChosen: number => root.focusWorkspace(number)
  }
}
