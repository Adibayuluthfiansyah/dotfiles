import QtQuick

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

  // Recessed optical glass trough machined into the floating bar.
  Rectangle {
    visible: !strip.vertical
    anchors.fill: parent
    anchors.topMargin: 4
    anchors.bottomMargin: 4
    radius: Math.round(height / 2)
    gradient: Gradient {
      GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, strip.isDarkPaper ? .24 : .08) }
      GradientStop { position: 0.35; color: Qt.rgba(0, 0, 0, strip.isDarkPaper ? .10 : .025) }
      GradientStop { position: 1.0; color: Qt.rgba(strip.paper.r, strip.paper.g, strip.paper.b, strip.isDarkPaper ? .10 : .18) }
    }
    border.width: 1
    border.color: Qt.rgba(strip.textColor.r, strip.textColor.g, strip.textColor.b, strip.isDarkPaper ? .22 : .28)
    Rectangle {
      x: parent.radius
      y: 1
      width: parent.width - 2 * x
      height: 1
      gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: "transparent" }
        GradientStop { position: .28; color: Qt.rgba(1, 1, 1, strip.isDarkPaper ? .24 : .65) }
        GradientStop { position: 1; color: "transparent" }
      }
    }
    Rectangle {
      x: parent.radius
      y: parent.height - 2
      width: parent.width - 2 * x
      height: 1
      gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: "transparent" }
        GradientStop { position: .5; color: Qt.rgba(strip.light.r, strip.light.g, strip.light.b, strip.isDarkPaper ? .22 : .16) }
        GradientStop { position: 1; color: "transparent" }
      }
    }
  }

  Canvas {
    id: tide
    anchors.fill: parent
    visible: !strip.vertical
    property color line: strip.light
    property color base: strip.paper
    onBaseChanged: requestPaint()
    onLineChanged: requestPaint()
    onVisibleChanged: if (visible) requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onPaint: {
      const g = getContext("2d")
      g.clearRect(0,0,width,height)
      g.save()
      g.translate(0,height-12)
      // Two overlapping ridgelines meet a single waterline.
      if (strip.margin > 20) {
        const ridges = [
          [[6,7],[12,9],[16,8],[23,12],[26,11],[30,14],[37,9],[42,9],[48,6],[52,5],[58,7],[64,4],[72,2],[88,0]],
          [[6,10],[11,12],[14,11],[18,12],[23,8],[29,7],[34,5],[39,6],[43,4],[54,2],[60,2],[75,0]]
        ]
        for (let side=0; side<2; ++side) {
          g.save()
          if (side) { g.translate(width,0); g.scale(-1,1) }
          g.lineJoin = "round"
          const crest = g.createLinearGradient(6,0,27,0)
          crest.addColorStop(0,"transparent")
          crest.addColorStop(1,line)
          for (let i=0; i<2; ++i) {
            const ridge = ridges[i]
            const points = () => {
              for (const p of ridge) g.lineTo(p[0],-p[1]*(side ? .9 : 1))
            }
            g.beginPath()
            g.moveTo(6,0)
            points()
            g.fillStyle = i ? base : line
            g.globalAlpha = i ? .38 : .10
            g.fill()
            g.beginPath()
            g.moveTo(6,-ridge[0][1]*(side ? .9 : 1))
            points()
            g.lineWidth = .9
            g.strokeStyle = crest
            g.globalAlpha = i ? .76 : .44
            g.stroke()
          }
          g.restore()
        }
      }
      const water = g.createLinearGradient(6,0,width-6,0)
      water.addColorStop(0,"transparent")
      water.addColorStop(.18,line)
      water.addColorStop(.82,line)
      water.addColorStop(1,"transparent")
      g.fillStyle = water
      g.globalAlpha = .38
      g.fillRect(6,0,width-12,1)
      g.restore()
    }
  }
  readonly property real targetX: vertical ? 0 : margin + selected * step
  readonly property real targetY: vertical ? selected * step : 0

  // Refined traveling solar illumination across the horizon & bottom glass rim.
  Rectangle {
    visible: sun.visible && !strip.vertical
    width: strip.step * 2.15
    height: strip.pitch - 8
    x: sun.x + (strip.step - width) / 2
    y: 4
    opacity: sun.traveling ? 0.48 : 0.43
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
        GradientStop { position: 0.50; color: Qt.rgba(strip.textColor.r, strip.textColor.g, strip.textColor.b, 0.22) }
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
    Behavior on x { SpringAnimation { id: across; spring: 5.4; damping: 0.44; epsilon: 0.08 } }
    Behavior on y { SpringAnimation { id: along; spring: 5.4; damping: 0.44; epsilon: 0.08 } }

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
      onPaint: {
        const g = getContext("2d")
        g.clearRect(0,0,width,height)
        g.save()
        g.translate(width/2,height/2-2)
        g.scale(height/42,height/42)
        const lit = amount => Qt.tint(key, Qt.rgba(glint.r,glint.g,glint.b,amount))
        const dim = amount => Qt.tint(key, Qt.rgba(surface.r,surface.g,surface.b,amount))
        const band = g.createLinearGradient(-19,0,19,0)
        band.addColorStop(0,lit(.32))
        band.addColorStop(.26,lit(.55))
        band.addColorStop(.61,lit(.34))
        band.addColorStop(1,lit(.26))

        function orbit(side) {
          g.save()
          g.translate(0,3.4)
          g.rotate(-.125)
          g.lineWidth = side < 0 ? .95 : 1.1
          g.globalAlpha = side < 0 ? .5 : .83
          g.strokeStyle = band
          g.beginPath()
          g.moveTo(-19,0)
          g.bezierCurveTo(-19,side*3.15,-10.5,side*5.7,0,side*5.7)
          g.bezierCurveTo(10.5,side*5.7,19,side*3.15,19,0)
          g.stroke()
          g.restore()
        }

        orbit(-1)
        const halo = g.createRadialGradient(0,0,11,0,0,15)
        halo.addColorStop(0,Qt.rgba(key.r,key.g,key.b,.15))
        halo.addColorStop(1,Qt.rgba(key.r,key.g,key.b,0))
        g.fillStyle = halo
        g.beginPath()
        g.arc(0,0,15,0,2*Math.PI)
        g.fill()

        const shade = g.createRadialGradient(-4.6,-5.8,0,0,0,13)
        shade.addColorStop(0,lit(.35))
        shade.addColorStop(.48,lit(.09))
        shade.addColorStop(.72,key)
        shade.addColorStop(.82,dim(.22))
        shade.addColorStop(.95,dim(.62))
        shade.addColorStop(1,dim(.32))
        g.fillStyle = shade
        g.beginPath()
        g.arc(0,0,13,0,2*Math.PI)
        g.fill()

        const dusk = g.createLinearGradient(-6,-8,8,10)
        dusk.addColorStop(0,Qt.rgba(glint.r,glint.g,glint.b,.13))
        dusk.addColorStop(.46,"transparent")
        dusk.addColorStop(.69,Qt.rgba(surface.r,surface.g,surface.b,0))
        dusk.addColorStop(1,Qt.rgba(surface.r,surface.g,surface.b,.58))
        g.fillStyle = dusk
        g.fill()

        const rim = g.createLinearGradient(-10,10,8,-10)
        rim.addColorStop(0,dim(.22))
        rim.addColorStop(.6,lit(.49))
        rim.addColorStop(1,key)
        g.globalAlpha = .78
        g.strokeStyle = rim
        g.lineWidth = 1
        g.stroke()
        orbit(1)
        g.restore()
      }
    }

    Text {
      z: 3
      anchors.centerIn: parent
      anchors.verticalCenterOffset: strip.labelOffset
      font.family: "Inter Display"
      font.features: { "tnum": 1 }
      font.weight: Font.Medium
      font.pixelSize: 12
      font.letterSpacing: 0
      text: String(strip.current).padStart(2, "0")
      color: {
        const key = strip.light
        const tone = Qt.tint(strip.paper, Qt.rgba(key.r,key.g,key.b,.12))
        const a = strip.luminance(tone), b = strip.luminance(key)
        return (Math.max(a,b)+.05)/(Math.min(a,b)+.05) >= 4.5 ? tone : strip.paper
      }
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
      opacity: sun.traveling ? .06 : .12
      Behavior on opacity { NumberAnimation { duration: 105; easing.type: Easing.OutCubic } }
      Behavior on width { NumberAnimation { duration: 105; easing.type: Easing.OutCubic } }
    }
  }

  // Calm depth-staggered water reflection ripples (short natural settlement).
  Repeater {
    model: [23,12]
    Item {
      required property int index
      required property int modelData
      visible: sun.visible
      width: strip.step
      height: strip.pitch
      x: strip.targetX
      y: strip.targetY
      Behavior on x { NumberAnimation { duration: 228 + index * 22; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1.0, 0.36, 1.0, 1.0, 1.0] } }
      Behavior on y { NumberAnimation { duration: 228 + index * 22; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1.0, 0.36, 1.0, 1.0, 1.0] } }
      Rectangle {
        opacity: (.62 - parent.index * .24) * (sun.traveling ? 0.69 : 1.0)
        width: parent.modelData * strip.pitch / 40
        height: 1
        radius: height / 2
        x: Math.round((sun.width - width)/2) - parent.index
        y: sun.height - 8 + parent.index * 2.5
        gradient: Gradient {
          orientation: Gradient.Horizontal
          GradientStop { position: 0; color: "transparent" }
          GradientStop { position: .28; color: strip.light }
          GradientStop { position: .46; color: strip.textColor }
          GradientStop { position: .72; color: strip.light }
          GradientStop { position: 1; color: "transparent" }
        }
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
        font.pixelSize: 12
        font.weight: modelData.busy ? 550 : Font.Medium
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
        y: parent.height - 8
        width: hit.containsMouse ? 12 : 6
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
