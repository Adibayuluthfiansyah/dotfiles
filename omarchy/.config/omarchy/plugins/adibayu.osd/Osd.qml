import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "OsdModel.js" as OsdModel

Item {
  id: root

  property bool opened: false
  property string icon: ""
  property string message: ""
  property string iconKey: ""
  property int value: 0
  property int maxValue: 100
  property bool hasProgress: true
  property int duration: 1200

  readonly property bool mediaOsd: iconKey.indexOf("media") === 0 || iconKey.indexOf("player") === 0
  readonly property bool mutedOsd: iconKey.indexOf("mute") !== -1 || iconKey.indexOf("off") !== -1 || (hasProgress && value <= 0 && iconKey.indexOf("volume") === 0)
  readonly property bool isDarkSurface: Util.luminance(Commons.Color.background) < 0.179

  // The card is built out of measured columns instead of fixed widths, so it
  // keeps exactly `pad` between border and content on every side whatever
  // glyph or message it carries. Messages grow with their text up to
  // `maxMessageWidth` and elide beyond it.
  readonly property int pad: Style.space(16)
  readonly property int gap: Style.space(16)
  // A glyph next to a message reads airier than it measures: the icon outline
  // and the letterforms both fall away from their ink extremes, so the space
  // between them opens up well past the nominal gap. Text takes two thirds of
  // it; the progress bar's hard edge keeps the full gap.
  readonly property int messageGap: Math.round(root.gap * 2 / 3)
  readonly property int barWidth: Style.space(142)
  readonly property int maxMessageWidth: root.mediaOsd ? Style.space(325) : Style.space(190)

  // Nerd Font glyphs draw well outside their monospace cell, so the icon
  // column is measured by ink rather than by advance width. Progress OSDs pin
  // it to the widest glyph the model can return, so the bar doesn't shift when
  // volume crosses an icon threshold.
  readonly property int iconInkWidth: Math.ceil(iconMetrics.tightBoundingRect.width)
  readonly property int iconWidth: root.hasProgress
    ? Math.max(root.iconInkWidth, Math.ceil(widestIconMetrics.tightBoundingRect.width))
    : root.iconInkWidth
  // Same idea for the readout: it is as wide as the longest percentage so the
  // digits don't jitter between 9% and 100%.
  readonly property int valueWidth: Math.ceil(Math.max(valueMetrics.advanceWidth, messageMetrics.advanceWidth))
  readonly property int messageWidth: Math.min(Math.ceil(messageMetrics.advanceWidth), root.maxMessageWidth)
  readonly property int contentWidth: root.hasProgress
    ? root.iconWidth + root.gap + root.barWidth + root.gap + root.valueWidth
    : (root.message === "" ? root.iconWidth : root.iconWidth + root.messageGap + root.messageWidth)

  function iconFor(name, percent) {
    return OsdModel.iconFor(name, percent)
  }

  function show(iconName, rawMessage, rawValue, rawMax, rawProgressText, rawDuration) {
    var next = OsdModel.stateForShow(iconName, rawMessage, rawValue, rawMax, rawProgressText, rawDuration, Commons.I18n.formatNumber)
    // Update before opening so a fresh OSD starts at its new value; only
    // subsequent updates while it remains open animate the progress bar.
    iconKey = next.iconKey
    maxValue = next.maxValue
    hasProgress = next.hasProgress
    value = next.value
    message = next.message
    icon = next.icon
    duration = next.duration
    opened = true
    if (duration > 0) hideTimer.restart()
    else hideTimer.stop()
  }

  function open(payloadJson) {
    try {
      var p = JSON.parse(payloadJson || "{}")
      show(p.icon || "", p.message || "", p.value === undefined ? "" : String(p.value), p.max === undefined ? "100" : String(p.max), p.progressText || "", p.duration === undefined ? "1200" : String(p.duration))
    } catch (e) {}
  }

  function close() { opened = false }

  Timer {
    id: hideTimer
    interval: root.duration
    onTriggered: root.opened = false
  }

  TextMetrics {
    id: messageMetrics
    font.family: Style.font.family
    font.bold: true
    font.pixelSize: Style.font.title
    text: root.message
  }

  TextMetrics {
    id: valueMetrics
    font: messageMetrics.font
    text: Commons.I18n.formatNumber(100) + "%"
  }

  TextMetrics {
    id: iconMetrics
    font.family: Style.font.family
    font.pixelSize: Style.font.displayLarge
    text: root.icon
  }

  TextMetrics {
    id: widestIconMetrics
    font: iconMetrics.font
    text: OsdModel.widestIcon
  }

  ShellIpc {
    target: "osd"
    function show(payloadJson: string): string {
      root.open(payloadJson)
      return "ok"
    }
    function close(): string { root.close(); return "ok" }
    function state(): string { return root.opened ? "open" : "closed" }
    function ping(): string { return "ok" }
  }

  OverlayWindow {
    id: panel
    shown: root.opened
    shownKeyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: "omarchy-osd"
    // Visual-only surface: keep the layer-shell input region empty so the OSD
    // never blocks clicks to the desktop below it.
    mask: Region {}

    BorderSurface {
      id: card
      readonly property real capsuleRadius: Math.round(height / 2)
      width: card.borderLeft + root.pad + root.contentWidth + root.pad + card.borderRight
      height: card.borderTop + root.pad + Style.font.displayLarge + root.pad + card.borderBottom
      anchors.horizontalCenter: parent.horizontalCenter
      anchors.bottom: parent.bottom
      anchors.bottomMargin: Style.space(90) + (root.opened ? 0 : (Style.reduceMotion ? 0 : Style.space(10)))
      color: Util.alpha(Commons.Color.background, root.isDarkSurface ? 0.72 : 0.84)
      borderSpec: Border.flat(Util.alpha(Commons.Color.popups.text, root.isDarkSurface ? 0.15 : 0.22), 1)
      radius: capsuleRadius
      opacity: root.opened ? 1 : 0
      scale: root.opened ? 1.0 : (Style.reduceMotion ? 1.0 : 0.94)

      Behavior on opacity { NumberAnimation { duration: Style.duration(root.opened ? 120 : 140); easing.type: Easing.OutCubic } }
      Behavior on scale {
        enabled: !Style.reduceMotion
        SpringAnimation { spring: 6.4; damping: 0.48; epsilon: 0.004 }
      }
      Behavior on anchors.bottomMargin {
        enabled: !Style.reduceMotion
        SpringAnimation { spring: 6.0; damping: 0.48; epsilon: 0.1 }
      }

      layer.enabled: GraphicsInfo.api !== GraphicsInfo.Software
      layer.effect: MultiEffect {
        shadowEnabled: true
        shadowBlur: 0.72
        shadowColor: Qt.rgba(0, 0, 0, root.isDarkSurface ? 0.62 : 0.26)
        shadowVerticalOffset: 4.5
      }

      // Tahoe Liquid Glass convex sheen + dual-bevel rim + directional specular crown & caustic edge.
      Rectangle {
        anchors.fill: parent
        radius: card.capsuleRadius
        gradient: Gradient {
          GradientStop { position: 0.0;  color: Qt.rgba(1, 1, 1, root.isDarkSurface ? 0.105 : 0.40) }
          GradientStop { position: 0.16; color: Util.alpha(Commons.Color.popups.text, root.isDarkSurface ? 0.05 : 0.16) }
          GradientStop { position: 0.48; color: "transparent" }
          GradientStop { position: 0.84; color: Qt.rgba(0, 0, 0, root.isDarkSurface ? 0.075 : 0.025) }
          GradientStop { position: 1.0;  color: Qt.rgba(0, 0, 0, root.isDarkSurface ? 0.19 : 0.065) }
        }
      }
      Rectangle {
        anchors.fill: parent
        radius: card.capsuleRadius
        color: "transparent"
        border.width: 1
        border.color: root.mutedOsd
          ? Util.alpha(Commons.Color.urgent, root.isDarkSurface ? 0.48 : 0.42)
          : (root.isDarkSurface ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(1, 1, 1, 0.70))
        Behavior on border.color { ColorAnimation { duration: Style.duration(130); easing.type: Easing.OutCubic } }
      }
      Rectangle {
        anchors.fill: parent
        anchors.margins: 1
        radius: Math.max(0, card.capsuleRadius - 1)
        color: "transparent"
        border.width: 1
        border.color: root.isDarkSurface ? Qt.rgba(0, 0, 0, 0.26) : Qt.rgba(0, 0, 0, 0.06)
      }
      Rectangle {
        x: card.capsuleRadius
        y: 1
        width: Math.max(0, card.width - card.capsuleRadius * 2)
        height: 1
        gradient: Gradient {
          orientation: Gradient.Horizontal
          GradientStop { position: 0.0;  color: "transparent" }
          GradientStop { position: 0.22; color: root.isDarkSurface ? Qt.rgba(1, 1, 1, 0.26) : Qt.rgba(1, 1, 1, 0.78) }
          GradientStop { position: 0.50; color: root.isDarkSurface ? Qt.rgba(1, 1, 1, 0.30) : Qt.rgba(1, 1, 1, 0.76) }
          GradientStop { position: 0.78; color: root.isDarkSurface ? Qt.rgba(1, 1, 1, 0.20) : Qt.rgba(1, 1, 1, 0.62) }
          GradientStop { position: 1.0;  color: "transparent" }
        }
      }
      Rectangle {
        x: card.capsuleRadius
        y: card.height - 2
        width: Math.max(0, card.width - card.capsuleRadius * 2)
        height: 1
        gradient: Gradient {
          orientation: Gradient.Horizontal
          GradientStop { position: 0.0; color: "transparent" }
          GradientStop { position: 0.5; color: Util.alpha(root.mutedOsd ? Commons.Color.urgent : Commons.Color.accent, root.isDarkSurface ? 0.20 : 0.14) }
          GradientStop { position: 1.0; color: "transparent" }
        }
      }

      Row {
        anchors.fill: parent
        anchors.topMargin: card.borderTop + root.pad
        anchors.rightMargin: card.borderRight + root.pad
        anchors.bottomMargin: card.borderBottom + root.pad
        anchors.leftMargin: card.borderLeft + root.pad
        spacing: root.hasProgress ? root.gap : root.messageGap
        Item {
          width: root.iconWidth
          height: parent.height
          Text {
            textFormat: Text.PlainText
            // Sit the glyph's ink flush in the column, centered when the
            // column is wider than this particular glyph.
            x: Math.round((root.iconWidth - root.iconInkWidth) / 2 - iconMetrics.tightBoundingRect.x)
            anchors.verticalCenter: parent.verticalCenter
            text: root.icon
            font: iconMetrics.font
            color: root.mutedOsd ? Commons.Color.urgent : Commons.Color.popups.text
            Behavior on color { ColorAnimation { duration: Style.duration(130); easing.type: Easing.OutCubic } }
          }
        }
        // Recessed 3D glass progress track with convex illuminated accent fill.
        Rectangle {
          id: track
          visible: root.hasProgress
          width: root.barWidth
          height: Math.max(Style.space(8), Style.spacing.sm + 2)
          radius: height / 2
          anchors.verticalCenter: parent.verticalCenter
          color: root.isDarkSurface ? Qt.rgba(0, 0, 0, 0.36) : Qt.rgba(0, 0, 0, 0.12)
          border.width: 1
          border.color: root.isDarkSurface ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.12)
          clip: true
          Rectangle {
            id: fillBar
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            height: parent.height - 2
            radius: height / 2
            width: Math.max(0, (parent.width - 2) * (root.hasProgress ? root.value / root.maxValue : 0))
            x: 1
            gradient: Gradient {
              GradientStop { position: 0.0; color: Qt.tint(root.mutedOsd ? Commons.Color.urgent : Commons.Color.accent, Qt.rgba(1, 1, 1, 0.34)) }
              GradientStop { position: 0.55; color: root.mutedOsd ? Commons.Color.urgent : Commons.Color.accent }
              GradientStop { position: 1.0; color: Qt.darker(root.mutedOsd ? Commons.Color.urgent : Commons.Color.accent, 1.18) }
            }
            Rectangle {
              anchors.left: parent.left
              anchors.right: parent.right
              anchors.leftMargin: parent.radius
              anchors.rightMargin: parent.radius
              y: 0.5
              height: 1
              color: Qt.rgba(1, 1, 1, 0.45)
            }

            Behavior on width {
              enabled: root.opened && !Style.reduceMotion
              SpringAnimation { spring: 6.8; damping: 0.54; epsilon: 0.25 }
            }
          }
        }
        Text {
          textFormat: Text.PlainText
          visible: root.message !== ""
          width: root.hasProgress ? root.valueWidth : root.messageWidth
          // The readout hugs the card edge so a short percentage doesn't leave
          // a hole in the padding; the slack lands in the gap after the bar.
          horizontalAlignment: root.hasProgress ? Text.AlignRight : Text.AlignLeft
          anchors.verticalCenter: parent.verticalCenter
          text: root.message
          font: messageMetrics.font
          color: Commons.Color.popups.text
          elide: Text.ElideRight
          maximumLineCount: 1
        }
      }
    }
  }
}
