import QtQuick
import QtQuick.Layouts
import qs.Ui
import qs.Commons
import qs.Commons as Commons

PanelKeyCatcher {
  id: view
  required property var host
  property int cursor: -1
  implicitHeight: stack.implicitHeight
  readonly property var player: host.player
  readonly property var audio: host.audio
  readonly property color paper: Commons.Color.popups.background
  readonly property color ink: Commons.Color.popups.text
  readonly property color surface: Qt.tint(paper, Util.alpha(ink, 0.043))
  readonly property color secondary: Qt.tint(surface, Util.alpha(ink, 0.76))
  readonly property color accent: {
    const base = Commons.Color.accent
    const bg = Util.luminance(surface)
    for (const amount of [0, .18, .36, .54, .72, 1]) {
      const tone = Qt.tint(base, Util.alpha(ink, amount))
      const y = Util.luminance(tone)
      if ((Math.max(y, bg) + .05) / (Math.min(y, bg) + .05) >= 4.5) return tone
    }
    return ink
  }
  readonly property var actions: [power, wifi, bluetooth, sound.icon, light.icon, previous, play, next]
  onMoveRequested: function(dx, dy) {
    if (!(dx || dy)) return
    if (dx && cursor === 3 && audio) {
      audio.volume = Math.max(0, Math.min(1, audio.volume + dx * .05))
      return
    }
    if (dx && cursor === 4 && host.brightness >= 0) {
      host.setLight(host.brightness + dx * 5)
      return
    }
    const delta = dy || dx
    let i = cursor < 0 ? (delta > 0 ? -1 : 0) : cursor
    do { i = (i + delta + actions.length) % actions.length } while (!actions[i].enabled)
    cursor = i
  }
  onActivateRequested: if (cursor >= 0 && actions[cursor].enabled) actions[cursor].trigger()

  component Label: Text {
    color: view.ink
    font.family: Style.font.family
    font.pixelSize: Style.font.body
    textFormat: Text.PlainText
    elide: Text.ElideRight
    maximumLineCount: 1
    verticalAlignment: Text.AlignVCenter
  }
  component Plate: Rectangle {
    radius: Style.space(15)
    color: view.surface
    border.width: 1
    border.color: Util.alpha(view.ink, .075)
    Rectangle {
      anchors.fill: parent
      radius: parent.radius
      gradient: Gradient {
        GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, Util.luminance(view.paper) < 0.179 ? 0.05 : 0.26) }
        GradientStop { position: 0.35; color: "transparent" }
        GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, Util.luminance(view.paper) < 0.179 ? 0.12 : 0.03) }
      }
    }
    Rectangle {
      x: parent.radius
      y: 1
      width: Math.max(0, parent.width - parent.radius * 2)
      height: 1
      gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: "transparent" }
        GradientStop { position: 0.5; color: Qt.rgba(1, 1, 1, Util.luminance(view.paper) < 0.179 ? 0.16 : 0.56) }
        GradientStop { position: 1; color: "transparent" }
      }
    }
  }
  component Action: Rectangle {
    id: action
    required property string name
    property string glyph: ""
    property bool tile: false
    property bool emphasized: false
    readonly property bool selected: view.cursor >= 0 && view.actions[view.cursor] === action
    signal trigger()
    implicitHeight: Style.space(34)
    implicitWidth: implicitHeight
    radius: tile ? Style.space(15) : height / 2
    scale: mouse.pressed ? 0.975 : 1.0
    color: Qt.tint(tile ? view.surface : "transparent", Util.alpha(view.accent,
      mouse.pressed ? .24 : selected ? .16 : mouse.containsMouse ? .09 : emphasized ? .1 : 0))
    border.color: selected ? view.accent : Util.alpha(view.ink, tile ? .08 : 0)
    opacity: enabled ? 1 : .38
    Behavior on color { ColorAnimation { duration: Style.duration(110); easing.type: Easing.OutCubic } }
    Behavior on scale { NumberAnimation { duration: Style.duration(85); easing.type: Easing.OutCubic } }
    Accessible.role: Accessible.Button
    Accessible.name: name
    Accessible.onPressAction: if (enabled) trigger()
    Label {
      anchors.centerIn: parent
      text: action.glyph
      font.pixelSize: Style.font.body + 5
      color: view.accent
    }
    MouseArea {
      id: mouse
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: { view.cursor = -1; action.trigger() }
    }
  }
  component RadioTile: Action {
    id: radio
    required property string status
    required property string symbol
    tile: true
    Layout.fillWidth: true
    Layout.preferredWidth: 1
    implicitHeight: Style.space(68)
    RowLayout {
      anchors.fill: parent
      anchors.leftMargin: Style.space(12)
      anchors.rightMargin: Style.space(12)
      spacing: Style.space(10)
      Rectangle {
        readonly property bool active: radio.status === "On" || radio.status === "Connected"
        implicitWidth: Style.space(34)
        implicitHeight: implicitWidth
        radius: width / 2
        color: Util.alpha(active ? view.accent : view.ink, active ? .15 : .05)
        Label { anchors.centerIn: parent; text: radio.symbol; color: parent.active ? view.accent : view.secondary; font.pixelSize: Style.font.body + 6 }
      }
      ColumnLayout {
        spacing: Style.space(3)
        Layout.fillWidth: true
        Label { Layout.fillWidth: true; text: radio.name; font.weight: Font.DemiBold }
        Label { Layout.fillWidth: true; text: radio.status; color: view.secondary; font.pixelSize: Style.font.bodySmall }
      }
      Label { text: ""; color: view.secondary }
    }
  }
  component Level: RowLayout {
    id: level
    property Item icon: control
    property bool display: false
    property string title
    property string symbol
    signal clicked()
    property alias slider: slider
    spacing: Style.space(9)
    Action { id: control; name: level.title; glyph: level.symbol; enabled: slider.enabled || level.display; onTrigger: level.clicked() }
    PanelSlider {
      id: slider
      Layout.fillWidth: true
      minimum: 0
      maximum: 100
      step: 5
      trackHeight: Style.space(7)
      knobSize: Style.space(15)
      trackColor: Util.alpha(view.ink, .17)
      fillColor: view.accent
      knobColor: view.ink
    }
    Label {
      Layout.preferredWidth: Style.space(41)
      font.features: { "tnum": 1 }
      horizontalAlignment: Text.AlignRight
      text: slider.enabled ? Math.round(slider.liveValue) + "%" : "—"
      color: slider.enabled ? view.ink : view.secondary
    }
  }

  ColumnLayout {
    id: stack
    width: parent.width
    spacing: Style.space(10)
    RowLayout {
      Layout.fillWidth: true
      Label { text: "Control Center"; font.weight: Font.DemiBold; font.pixelSize: Style.font.body + 3; Layout.fillWidth: true }
      Action {
        id: power
        name: "Power"
        implicitWidth: powerText.implicitWidth + Style.space(20)
        Label { id: powerText; anchors.centerIn: parent; text: view.host.powerIcon + "  " + view.host.power + "  "; color: view.secondary }
        onTrigger: view.host.details("power")
      }
    }
    RowLayout {
      spacing: stack.spacing
      RadioTile { id: wifi; name: "Wi-Fi"; status: view.host.wifiStatus; symbol: "󰖩"; onTrigger: view.host.details("network") }
      RadioTile { id: bluetooth; name: "Bluetooth"; status: view.host.btStatus; symbol: "󰂯"; onTrigger: view.host.details("bluetooth") }
    }
    Plate {
      Layout.fillWidth: true
      implicitHeight: levels.implicitHeight + Style.space(18)
      ColumnLayout {
        id: levels
        anchors.fill: parent
        anchors.margins: Style.space(9)
        anchors.rightMargin: Style.space(16)
        spacing: Style.space(6)
        Level {
          id: sound
          Layout.fillWidth: true
          title: "Mute / unmute"
          symbol: view.audio && !view.audio.muted ? "󰕾" : "󰖁"
          onClicked: if (view.audio) view.audio.muted = !view.audio.muted
          slider.enabled: !!view.audio
          slider.value: view.audio ? view.audio.volume * 100 : 0
          slider.opacity: view.audio && !view.audio.muted ? 1 : .45
          slider.onMoved: value => { if (view.audio) view.audio.volume = value / 100 }
        }
        Level {
          id: light
          display: true
          Layout.fillWidth: true
          title: "Displays"
          symbol: "󰃠"
          onClicked: view.host.details("monitor")
          slider.minimum: 1
          slider.enabled: view.host.brightness >= 0
          slider.value: Math.max(1, view.host.brightness)
          slider.opacity: slider.enabled ? 1 : .45
          slider.onReleased: value => view.host.setLight(value)
        }
      }
    }
    Plate {
      Layout.fillWidth: true
      implicitHeight: Style.space(68)
      RowLayout {
        anchors.fill: parent
        anchors.margins: Style.space(10)
        spacing: Style.space(3)
        Rectangle {
          implicitWidth: Style.space(46)
          implicitHeight: implicitWidth
          radius: Style.space(10)
          color: Util.alpha(view.player ? view.accent : view.ink, view.player ? .1 : .045)
          Layout.rightMargin: Style.space(8)
          Label { anchors.centerIn: parent; text: "󰝚"; font.pixelSize: Style.font.body + 10; color: view.player ? view.accent : view.secondary }
          SizedImage {
            anchors.fill: parent
            crop: true
            cache: false
            url: view.player && String(view.player.trackArtUrl).startsWith("file:///") ? view.player.trackArtUrl : ""
          }
        }
        ColumnLayout {
          Layout.fillWidth: true
          spacing: Style.space(2)
          Label { Layout.fillWidth: true; text: view.player ? view.player.trackTitle || view.player.identity : "Not playing"; font.weight: Font.DemiBold }
          Label { Layout.fillWidth: true; visible: text.length > 0; text: view.player ? view.player.trackArtist || "" : ""; font.pixelSize: Style.font.bodySmall; color: view.secondary }
        }
        Action { id: previous; name: "Previous"; glyph: "󰒮"; enabled: !!view.player && view.player.canGoPrevious; onTrigger: view.player.previous() }
        Action {
          id: play
          name: "Play / pause"
          glyph: view.player && view.player.isPlaying ? "󰏤" : "󰐊"
          enabled: !!view.player && view.player.canTogglePlaying
          emphasized: true
          onTrigger: view.player.togglePlaying()
        }
        Action { id: next; name: "Next"; glyph: "󰒭"; enabled: !!view.player && view.player.canGoNext; onTrigger: view.player.next() }
      }
    }
  }
}
