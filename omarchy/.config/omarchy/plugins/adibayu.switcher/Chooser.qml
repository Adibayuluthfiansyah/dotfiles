import QtQuick
import Quickshell.Hyprland
import Quickshell
import Quickshell.Wayland
import qs.Ui
import qs.Commons
import qs.Commons as Commons

Item {
  id: root
  property var shell: null
  property var manifest: null
  property bool opened: false
  property var windows: []
  property int index: 0
  readonly property var selected: windows[index] || null
  readonly property string workspace: {
    if (!selected) return ""
    const window = Hyprland.toplevels.values.find(w => w.wayland === selected)
    return window?.workspace?.name || ""
  }
  function dismiss() {
    close()
    if (shell && manifest) shell.hide(manifest.id)
  }
  property bool cycling: false
  property var origin: null
  Connections {
    target: Hyprland
    function onRawEvent(event) {
      if (event.name !== "custom") return
      const data = String(event.data)
      if (data === "adibayu:released" && root.cycling) root.commit()
      if (!data.startsWith("adibayu:cycle:") || root.opened) return
      const address = data.slice("adibayu:cycle:".length).replace(/^0x/, "")
      const prior = Hyprland.toplevels.values.find(w => String(w.address).replace(/^0x/, "") === address)
      root.begin(true, prior?.wayland || null)
    }
  }
  function cancel() {
    const prior = origin
    dismiss()
    if (prior && ToplevelManager.toplevels.values.includes(prior)) prior.activate()
  }
  function open(payload) { begin(false, null) }
  function begin(held, prior) {
    const active = ToplevelManager.activeToplevel
    const list = ToplevelManager.toplevels.values.slice()
    const i = list.indexOf(active)
    windows = i > 0 ? list.slice(i).concat(list.slice(0,i)) : list
    cycling = held && windows.length > 0
    origin = prior
    index = !held && active && windows.length > 1 ? 1 : 0
    opened = windows.length > 0
    if (!opened) Qt.callLater(function() { if (!root.opened) root.dismiss() })
  }
  function close() { cycling = false; origin = null; opened = false; windows = [] }
  function toggle() { if (opened) dismiss(); else open("") }
  function step(delta) {
    if (windows.length) index = (index + delta + windows.length) % windows.length
  }
  function commit() {
    const target = selected
    dismiss()
    if (target && ToplevelManager.toplevels.values.includes(target)) target.activate()
  }
  Connections {
    target: ToplevelManager.toplevels
    enabled: root.opened
    function onValuesChanged() {
      const current = root.selected
      root.windows = root.windows.filter(w => w && ToplevelManager.toplevels.values.includes(w))
      if (!root.windows.length) root.dismiss()
      else root.index = Math.max(0, root.windows.indexOf(current))
    }
  }
  PanelWindow {
    id: panel
    visible: root.opened
    color: "transparent"
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "adibayu-switcher"
    Rectangle { anchors.fill: parent; color: Commons.Color.menu.scrim }
    MouseArea { anchors.fill: parent; onClicked: root.cancel() }
    Rectangle {
      id: card
      anchors.centerIn: parent
      readonly property int pitch: Style.space(86)
      width: Math.min(parent.width - Style.space(32), Math.max(Style.space(300), Math.min(7,root.windows.length)*pitch + Style.space(40)))
      height: pitch + Style.space(70)
      radius: Style.space(24)
      color: Commons.Color.menu.background
      border.color: Util.alpha(Commons.Color.menu.text,.22)
      focus: true
      Keys.priority: Keys.BeforeItem
      Keys.onReleased: event => {
        if (root.cycling && event.key === Qt.Key_Alt && !event.isAutoRepeat) {
          event.accepted = true
          root.commit()
        }
      }
      Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) root.cancel()
        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) root.commit()
        else if (event.key === Qt.Key_Left || event.key === Qt.Key_Backtab || (event.key === Qt.Key_Tab && (event.modifiers & Qt.ShiftModifier))) root.step(-1)
        else if (event.key === Qt.Key_Right || event.key === Qt.Key_Tab) root.step(1)
        else return
        event.accepted = true
      }
      ListView {
        anchors.horizontalCenter: parent.horizontalCenter
        y: Style.space(16)
        width: Math.min(parent.width - Style.space(28), count * card.pitch)
        height: card.pitch
        orientation: ListView.Horizontal
        clip: true
        interactive: false
        highlightMoveDuration: 0
        currentIndex: root.index
        model: root.windows
        delegate: Item {
          required property var modelData
          required property int index
          readonly property var entry: modelData ? DesktopEntries.heuristicLookup(modelData.appId) : null
          width: card.pitch
          height: width
          Rectangle {
            anchors.fill: parent
            anchors.margins: Style.space(4)
            radius: Style.space(17)
            color: index === root.index ? Commons.Color.menu.selectedBackground : "transparent"
            border.color: index === root.index ? Commons.Color.accent : "transparent"
            Text {
              anchors.centerIn: parent
              visible: !appIcon.source.toString() || appIcon.status === Image.Error
              textFormat: Text.PlainText
              text: (modelData?.appId || "?").slice(0,1).toUpperCase()
              font.pixelSize: Style.font.heading
              color: index === root.index ? Commons.Color.menu.selectedText : Commons.Color.menu.text
            }
            Image {
              id: appIcon
              anchors.centerIn: parent
              width: Style.space(48)
              height: width
              source: Quickshell.iconPath(modelData?.appId === "orca" ? "stably-orca" : (entry?.icon || modelData?.appId || ""), true)
              sourceSize: Qt.size(width*2,height*2)
              mipmap: true
            }
          }
          MouseArea {
            anchors.fill: parent
            onClicked: { root.index = index; root.commit() }
            onWheel: event => root.step(event.angleDelta.y < 0 ? 1 : -1)
          }
        }
      }
      Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Style.space(20)
        width: parent.width - Style.space(36)
        horizontalAlignment: Text.AlignHCenter
        textFormat: Text.PlainText
        text: root.selected ? (root.selected.title || root.selected.appId) + (root.workspace ? "   /   " + root.workspace : "") : ""
        elide: Text.ElideMiddle
        color: Commons.Color.menu.text
        font.family: Style.font.family
        font.pixelSize: Style.font.body
        font.weight: Font.DemiBold
      }
    }
  }
}
