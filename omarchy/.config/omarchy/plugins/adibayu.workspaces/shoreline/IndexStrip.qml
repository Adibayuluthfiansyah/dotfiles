import QtQuick
import QtQuick.Effects

// First Light. The engraved shoreline is static. Only the solar plate moves.
Item {
  id: strip
  required property var stops
  required property int current
  required property color paper
  required property color ink
  required property color accent
  property int pitch: 42
  property bool vertical: false
  signal chosen(int number)
  readonly property int step: vertical ? pitch : pitch + 4
  readonly property int margin: vertical ? 0 : (stops.length > 7 ? 14 : 82)
  implicitWidth: vertical ? pitch : step * stops.length + 2 * margin
  implicitHeight: vertical ? pitch * stops.length : pitch
  readonly property bool isDarkPaper: luminance(paper) < 0.179
  function luminance(c) {
    function linear(v) { return v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4) }
    return 0.2126 * linear(c.r) + 0.7152 * linear(c.g) + 0.0722 * linear(c.b)
  }
  function contrast(c) {
    const a = luminance(c), b = luminance(paper)
    return (Math.max(a,b) + 0.05) / (Math.min(a,b) + 0.05)
  }
  readonly property color textColor: contrast(ink) >= 4.5 ? ink : luminance(paper) > 0.179 ? "black" : "white"
  readonly property color light: {
    if (contrast(accent) >= 4.5) return accent
    // Preserve hue when the original accent is too close to the paper.
    for (const amount of [.25, .5, .75]) {
      const tint = Qt.tint(accent, Qt.rgba(textColor.r, textColor.g, textColor.b, amount))
      if (contrast(tint) >= 4.5) return tint
    }
    return textColor
  }
  readonly property int labelOffset: -3
  readonly property int selected: stops.findIndex(s => s.number === current)

  // One continuous edge around the shoreline and all workspace targets.
  Rectangle {
    visible: !strip.vertical
    anchors.fill: parent
    anchors.topMargin: 4
    anchors.bottomMargin: 4
    radius: Math.round(height / 2)
    color: Qt.rgba(0, 0, 0, strip.isDarkPaper ? 0.075 : 0.028)
    border.width: 1
    border.color: Qt.rgba(strip.textColor.r, strip.textColor.g, strip.textColor.b, strip.isDarkPaper ? 0.29 : 0.34)
  }

  Canvas {
    id: tide
    anchors.fill: parent
    visible: !strip.vertical
    property color line: strip.light
    onLineChanged: requestPaint()
    onVisibleChanged: if (visible) requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onPaint: {
      const g = getContext("2d")
      g.clearRect(0,0,width,height)
      // Restrained engraved shoreline: soft shadow trough + gentle top catch-light.
      g.fillStyle = "black"
      g.globalAlpha = .24
      g.fillRect(strip.margin, height-13, width-2*strip.margin, 2)
      g.fillStyle = line
      g.globalAlpha = .16
      g.fillRect(strip.margin + 6, height-14, Math.max(0, width-2*strip.margin - 12), 1)
      // Calm dry-brush cliffs that support the solar orb without competing for salience.
      if (strip.margin > 20) {
        for (let side = 0; side < 2; side++) {
          for (let x = 7; x < strip.margin; ++x) {
            const u = x / strip.margin
            const crest = Math.sin(u*8+side)*3 + Math.sin(u*24+side)*1.6 + Math.sin(u*47)*.9
            const rise = (1-u) * (17+crest+side*2)
            for (let band = 0; band < 4; ++band) {
              const px = side ? width-x : x
              const py = height-12-Math.round(rise*(1-.23*band))
              if (band === 0 || (x+band)%5 !== 0) {
                if (band === 0) {
                  g.fillStyle = "black"
                  g.globalAlpha = Math.min(1,(x-6)/25) * 0.24
                  g.fillRect(px + (side ? -1 : 1), py + 1, 1, 1)
                }
                g.fillStyle = line
                g.globalAlpha = Math.min(1,(x-6)/25) * (.62-.15*band)
                g.fillRect(px, py, 1, 1)
              }
            }
          }
        }
      }
      g.fillStyle = line
      for (let j = 0; j < 4; ++j) {
        for (let x = 0; x < width; ++x) {
          const edge = Math.min(x, width - x)
          const swell = Math.max(0, 1 - edge / Math.max(1,strip.margin))
          const y = height - 11 + j*2 - Math.round(swell * (4 + 3*Math.sin(x/9+j*.6)) * (1-j/4))
          g.globalAlpha = Math.max(0, Math.min(1, (edge-7)/29)) * (.30 - j*.065)
          if (j === 0 || Math.sin(x*.21+j*4)+Math.cos(x*.08+j) > -.6+j*.21) g.fillRect(x,y,1,1)
        }
      }
    }
  }
  readonly property real targetX: vertical ? 0 : margin + selected * step
  readonly property real targetY: vertical ? selected * step : 0

  // Soft borderless diffused glass lens glow behind the active orb (zero nested-outline clutter).
  Rectangle {
    visible: sun.visible && !strip.vertical
    width: strip.step - 2
    height: strip.pitch - 10
    radius: Math.round(height / 2)
    x: sun.x + 1
    y: 5
    color: Qt.rgba(strip.light.r, strip.light.g, strip.light.b, strip.isDarkPaper ? 0.042 : 0.060)
  }

  // Refined traveling solar illumination across the horizon & bottom glass rim.
  Rectangle {
    visible: sun.visible && !strip.vertical
    width: strip.step * 2.15
    height: strip.pitch - 8
    x: strip.targetX + (strip.step - width) / 2
    y: 4
    opacity: sun.traveling ? 0.58 : 0.51
    Behavior on x { NumberAnimation { duration: 198; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1.0, 0.36, 1.0, 1.0, 1.0] } }
    Behavior on opacity { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
    gradient: Gradient {
      orientation: Gradient.Horizontal
      GradientStop { position: 0.0;  color: "transparent" }
      GradientStop { position: 0.28; color: Qt.rgba(strip.light.r, strip.light.g, strip.light.b, 0.04) }
      GradientStop { position: 0.50; color: Qt.rgba(strip.light.r, strip.light.g, strip.light.b, 0.14) }
      GradientStop { position: 0.72; color: Qt.rgba(strip.light.r, strip.light.g, strip.light.b, 0.04) }
      GradientStop { position: 1.0;  color: "transparent" }
    }
    // Restrained specular catch-light along the trough's bottom edge directly under the active orb.
    Rectangle {
      anchors.bottom: parent.bottom
      anchors.horizontalCenter: parent.horizontalCenter
      width: strip.step * 1.72
      height: 1
      gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0.0;  color: "transparent" }
        GradientStop { position: 0.30; color: Qt.rgba(strip.light.r, strip.light.g, strip.light.b, 0.26) }
        GradientStop { position: 0.50; color: Qt.rgba(strip.textColor.r, strip.textColor.g, strip.textColor.b, 0.56) }
        GradientStop { position: 0.70; color: Qt.rgba(strip.light.r, strip.light.g, strip.light.b, 0.26) }
        GradientStop { position: 1.0;  color: "transparent" }
      }
    }
  }

  Item {
    id: sun
    z: 2
    visible: strip.selected >= 0
    width: strip.step
    height: strip.pitch
    x: strip.targetX
    y: strip.targetY
    readonly property bool traveling: across.running || along.running
    transform: Translate {
      y: sun.traveling && !strip.vertical ? -0.9 : 0
      Behavior on y { NumberAnimation { duration: sun.traveling ? 68 : 115; easing.type: Easing.OutCubic } }
    }
    Behavior on x { NumberAnimation { id: across; duration: 182; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1.0, 0.36, 1.0, 1.0, 1.0] } }
    Behavior on y { NumberAnimation { id: along; duration: 182; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1.0, 0.36, 1.0, 1.0, 1.0] } }

    // Static cached sculptural orb plate with understated MultiEffect elevation shadow.
    Canvas {
      id: orbPlate
      anchors.fill: parent
      property color surface: strip.paper
      property color key: strip.light
      property color glint: strip.textColor
      onSurfaceChanged: requestPaint()
      onKeyChanged: requestPaint()
      onGlintChanged: requestPaint()
      onWidthChanged: requestPaint()
      onHeightChanged: requestPaint()
      layer.enabled: true
      layer.effect: MultiEffect {
        shadowEnabled: true
        shadowColor: Qt.rgba(0, 0, 0, strip.isDarkPaper ? 0.27 : 0.20)
        shadowBlur: 0.54
        shadowHorizontalOffset: 1.0
        shadowVerticalOffset: sun.traveling ? 1.6 : 1.0
        Behavior on shadowVerticalOffset { NumberAnimation { duration: 100; easing.type: Easing.OutCubic } }
      }
      onPaint: {
        const g = getContext("2d")
        g.clearRect(0,0,width,height)
        g.save()
        g.translate(width/2,height*.47)
        g.scale(height/42.5,height/42.5)
        g.beginPath()
        g.rect(-23,-19,46,30)
        g.clip()
        // Sculpted satin-metallic sphere: theme-harmonious glint -> luminous key -> soft shadowed underside.
        const shade = g.createRadialGradient(-7.2,-10.2,0.5,1.2,1.6,15.8)
        shade.addColorStop(0.0, glint)
        shade.addColorStop(0.50, key)
        shade.addColorStop(0.90, surface)
        shade.addColorStop(1.0, "rgba(0,0,0,0.72)")
        g.fillStyle = shade
        g.beginPath()
        g.arc(0,0,15.0,0,Math.PI*2)
        g.fill()
        // Soft upper-left directional specular crescent.
        g.strokeStyle = glint
        g.globalAlpha = 0.42
        g.lineWidth = 0.8
        g.beginPath()
        g.arc(0,0,13.9,3.48,4.90)
        g.stroke()
        // Subtle lower-right Fresnel bounce rim.
        g.globalAlpha = 0.20
        g.strokeStyle = glint
        g.lineWidth = 1.0
        g.beginPath()
        g.arc(0,0,14.2,0.32,1.50)
        g.stroke()
        g.globalAlpha = 1.0
        // Fine orbital stroke. The plate supplies the shared shadow.
        const band = g.createLinearGradient(-19,0,20,0)
        band.addColorStop(0.0, key)
        band.addColorStop(0.24, glint)
        band.addColorStop(0.56, key)
        band.addColorStop(0.90, surface)
        band.addColorStop(1.0, glint)
        g.rotate(-.13)
        for (let i=0; i<2; ++i) {
          g.beginPath()
          g.moveTo(-13,-4.0)
          g.bezierCurveTo(-38,12.0,36,12.0,14,-4.0)
          g.strokeStyle = i ? band : surface
          g.lineWidth = i ? 1.0 : 1.52
          g.stroke()
        }
        g.restore()
      }
    }

    Text {
      anchors.centerIn: parent
      anchors.verticalCenterOffset: strip.labelOffset
      font.family: "Inter Display"
      font.features: { "tnum": 1 }
      font.weight: Font.DemiBold
      font.pixelSize: 13
      font.letterSpacing: 0
      text: String(strip.current).padStart(2, "0")
      color: strip.paper
    }
  }

  // Grounded contact shadow on the horizon plane.
  Item {
    width: strip.step
    height: strip.pitch
    visible: sun.visible
    x: sun.x
    y: sun.y
    Rectangle {
      anchors.horizontalCenter: parent.horizontalCenter
      anchors.horizontalCenterOffset: 1.5
      y: parent.height - 12
      width: strip.pitch * (sun.traveling ? .66 : .86)
      height: 3
      radius: 1.5
      color: "black"
      opacity: sun.traveling ? .08 : .16
      Behavior on opacity { NumberAnimation { duration: 105; easing.type: Easing.OutCubic } }
      Behavior on width { NumberAnimation { duration: 105; easing.type: Easing.OutCubic } }
    }
  }

  // Calm depth-staggered water reflection ripples (short natural settlement).
  Repeater {
    model: [21,13,6]
    Item {
      required property int index
      required property int modelData
      visible: sun.visible
      width: strip.step
      height: strip.pitch
      x: strip.targetX
      y: strip.targetY
      Behavior on x { NumberAnimation { duration: 206 + index * 12; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1.0, 0.36, 1.0, 1.0, 1.0] } }
      Behavior on y { NumberAnimation { duration: 206 + index * 12; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1.0, 0.36, 1.0, 1.0, 1.0] } }
      Rectangle {
        opacity: (.70 - parent.index * .19) * (sun.traveling ? 0.76 : 1.0)
        width: parent.modelData * strip.pitch / 40
        height: 1
        radius: height / 2
        x: Math.round((sun.width - width)/2) + [0,1,1][parent.index]
        y: sun.height - 10 + [0,2,4][parent.index]
        color: strip.light
        Behavior on opacity { NumberAnimation { duration: 110; easing.type: Easing.OutCubic } }
      }
    }
  }
  Repeater {
    model: strip.stops
    delegate: Item {
      id: stop
      required property var modelData
      required property int index
      width: strip.step
      height: strip.pitch
      x: strip.vertical ? 0 : strip.margin + index * width
      y: strip.vertical ? index * height : 0
      readonly property bool underSun: strip.current === modelData.number
      Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.round((stop.height - height)/2) + strip.labelOffset + (hit.pressed ? 0.5 : (hit.containsMouse && !stop.underSun ? -1.5 : 0))
        visible: !stop.underSun
        text: String(modelData.number).padStart(2,"0")
        font.family: "Inter Display"
        font.features: { "tnum": 1 }
        font.pixelSize: 13
        font.weight: modelData.busy ? Font.DemiBold : Font.Medium
        color: hit.containsMouse ? strip.light : strip.textColor
        opacity: hit.containsMouse ? 1.0 : (modelData.busy ? 0.94 : (strip.isDarkPaper ? 0.71 : 0.82))
        scale: hit.pressed ? 0.96 : 1.0
        Behavior on y { NumberAnimation { duration: 95; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 110; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: 110; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: 75; easing.type: Easing.OutCubic } }
      }
      Rectangle {
        visible: !stop.underSun && (modelData.busy || hit.containsMouse)
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height - 9
        width: hit.containsMouse ? 15 : 9
        height: 1.5
        radius: 0.75
        color: strip.light
        opacity: hit.containsMouse ? 0.96 : 0.86
        Behavior on width { NumberAnimation { duration: 115; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 110; easing.type: Easing.OutCubic } }
      }
      MouseArea {
        id: hit
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: strip.chosen(modelData.number)
      }
    }
  }
}
