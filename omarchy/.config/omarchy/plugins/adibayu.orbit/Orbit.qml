import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.Commons as Commons

Item {
  id: root
  property bool showing: false
  readonly property color paper: Commons.Color.background
  readonly property color ink: Commons.Color.foreground
  readonly property color accent: Commons.Color.accent
  readonly property color ground: mix(paper, Qt.rgba(0,0,0,1), Commons.Util.luminance(paper) > .4 ? .03 : .48)

  // The native surface keeps all input and owns dismissal on every output.
  Connections {
    target: Hyprland
    function onRawEvent(event) {
      if (event.name !== "openlayer" && event.name !== "closelayer") return
      if (event.data === "org.omarchy.screensaver") root.showing = event.name === "openlayer"
    }
  }
  IdleMonitor {
    enabled: root.showing
    timeout: 1
    onIsIdleChanged: if (!isIdle) root.showing = false
  }
  Timer {
    interval: 150000
    running: root.showing
    onTriggered: root.showing = false
  }
  FileView {
    id: artwork
    path: Quickshell.env("HOME") + "/.config/omarchy/branding/screensaver.txt"
    watchChanges: true
    onFileChanged: reload()
    onLoaded: root.rows = text().replace(/\s+$/, "").split("\n")
    onLoadFailed: root.rows = []
  }
  property var rows: []
  readonly property bool orbit: rows.length === 16 && rows[15].trim() === "M O R N 1 N G S T 4 R"
      && rows.every(line => line.length <= 80 && /^[ .:;i+oxXO8WM|*A-Z0-9-]*$/.test(line))

  function mix(a,b,t) { return Qt.tint(a, Commons.Util.alpha(b,t)) }
  function shade(c) {
    const y = Commons.Util.luminance(ground)
    for (const t of [0,.15,.30,.45,.60,.75,1]) {
      const tone = mix(c, ink, t)
      const l = Commons.Util.luminance(tone)
      if ((Math.max(l,y)+.05)/(Math.min(l,y)+.05) >= 3.5) return tone
    }
    return ink
  }
  function render() {
    const key = shade(accent)
    const ramp = [".:",";-","i","o+","x","X","O8","WM"]
    const colors = ramp.map((_,i) => i < 5 ? mix(ground,key,.46+i*.13) : mix(key,ink,(i-4)*.29))
    return "<pre style='margin:0; font-family:monospace'>" + rows.map((line,y) => {
      let html = "", previous = ""
      for (const c of line) {
        if (c === " ") { html += " "; continue }
        const i = ramp.findIndex(group => group.includes(c))
        const tone = String(y === 15 ? mix(key,ink,.68) : colors[i < 0 ? 4 : i])
        if (tone !== previous) {
          html += (previous ? "</font>" : "") + '<font color="' + tone + '">'
          previous = tone
        }
        html += c
      }
      return html + (previous ? "</font>" : "")
    }).join("\n") + "</pre>"
  }
  readonly property string caption: showing && orbit ? render() : ""
  Variants {
    model: Quickshell.screens
    PanelWindow {
      id: surface
      required property var modelData
      screen: modelData
      visible: root.caption.length > 0
      anchors { left: true; right: true; top: true; bottom: true }
      exclusionMode: ExclusionMode.Ignore
      WlrLayershell.namespace: "adibayu-orbit"
      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
      mask: Region {}
      color: root.ground
      Text {
        anchors.centerIn: parent
        textFormat: Text.RichText
        text: root.caption
        font.family: "monospace"
        font.pixelSize: Math.max(6,Math.min(32,Math.floor(surface.width/58),Math.floor(surface.height/32)))
        font.preferShaping: false
      }
    }
  }
}
