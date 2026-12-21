import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import Quickshell.Services.Mpris
import qs.Ui
import qs.Commons

Panel {
  id: root
  moduleName: "adibayu.controls"
  ipcTarget: moduleName
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi)
  readonly property string wifiStatus: !wifi ? "Unavailable" : !Networking.wifiEnabled ? "Off" : wifi.connected ? "Connected" : "On"
  readonly property var adapter: Bluetooth.defaultAdapter
  readonly property string btStatus: !adapter ? "Unavailable" : adapter.enabled ? "On" : "Off"
  readonly property var battery: UPower.displayDevice
  readonly property string powerIcon: UPower.onBattery ? "󰁹" : "󰚥"
  readonly property string power: battery && battery.isPresent ? Math.round(battery.percentage * 100) + "%" : "Power"
  readonly property var players: opened ? Mpris.players.values : []
  readonly property var player: players.find(p => p.isPlaying) || players[0] || null
  readonly property var sink: opened ? Pipewire.defaultAudioSink : null
  readonly property var audio: sink ? sink.audio : null
  PwObjectTracker { objects: root.sink ? [root.sink] : [] }

  property int brightness: -1
  property int pending: -1
  function setLight(n) {
    brightness = pending = Math.max(1, Math.min(100, Math.round(n)))
    flushLight()
  }
  function flushLight() {
    if (writeLight.running || pending < 0) return
    writeLight.command = ["omarchy-brightness-display", "--no-osd", pending + "%"]
    pending = -1
    writeLight.running = true
  }
  Process {
    id: writeLight
    onExited: {
      if (root.pending >= 0) Qt.callLater(root.flushLight)
      else if (root.opened) readLight.running = true
    }
  }
  Process {
    id: readLight
    command: ["omarchy-brightness-display", "--no-osd"]
    stdout: StdioCollector {
      onStreamFinished: {
        if (!writeLight.running && root.pending < 0)
          root.brightness = /^\d{1,3}$/.test(text.trim()) ? Math.min(100, Number(text)) : -1
      }
    }
  }
  onOpenedChanged: if (opened) {
    if (!writeLight.running) readLight.running = true
    if (panel.loadedContent) panel.loadedContent.cursor = -1
  }
  function details(name) {
    close()
    Quickshell.execDetached(["omarchy-shell", "shell", "summon", "omarchy." + name, ""])
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: ""
    onPressed: root.toggle()
  }
  KeyboardPanel {
    id: panel
    anchorItem: button
    owner: root
    bar: root.bar
    open: root.opened
    focusTarget: panel.loadedContent
    contentWidth: panel.fittedContentWidth(Style.space(354))
    contentHeight: panel.fittedContentHeight(panel.loadedContentHeight)
    content: Dashboard {
      anchors.fill: parent
      host: root
      onCloseRequested: root.close()
      onTabRequested: direction => root.switchPanel(direction)
    }
  }
}
