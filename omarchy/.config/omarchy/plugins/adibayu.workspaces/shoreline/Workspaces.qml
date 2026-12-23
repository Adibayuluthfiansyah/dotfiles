import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "adibayu.workspaces"

  function workspaceStops() {
    const stops = [1, 2, 3, 4, 5].map(number => ({ number, busy: false }))
    const values = Hyprland.workspaces.values
    for (let i = 0; i < values.length; ++i) {
      const w = values[i]
      const number = w.id
      if (number < 1 || number > 10) continue
      const busy = w.toplevels.values.length > 0
      if (number <= 5) stops[number - 1].busy = busy
      else stops.push({ number, busy })
    }
    return stops.sort((a, b) => a.number - b.number)
  }

  function focusWorkspace(id) {
    if (!root.bar) return
    Hyprland.dispatch('hl.dsp.focus({ workspace = "' + id + '" })')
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
    stops: root.workspaceStops()
    onChosen: number => root.focusWorkspace(number)
  }
}
