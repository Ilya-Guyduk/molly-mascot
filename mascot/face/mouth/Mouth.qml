// Mouth.qml
import QtQuick 2.15

Canvas {
    id: mouthComponent

    // ============== ПУБЛИЧНЫЙ ИНТЕРФЕЙС ==============

    // Все эмоции — плавные значения 0.0 … 1.0
    property real happyLevel:     0
    property real sadLevel:       0
    property real angryLevel:     0
    property real surprisedLevel: 0
    property real afraidLevel:    0
    property real disgustedLevel: 0
    property real excitedLevel:   0
    property real tiredLevel:     0

    // Дополнительные параметры
    property bool  talking:   false
    property real  intensity: 1.0
    property color color:     "#AAAAAA"

    // Прямое управление формой (переопределяет эмоции, как eyeState в Eyes.qml)
    // Допустимые значения: "" | "smile" | "frown" | "scowl" | "circle" | "line" | "curled"
    property string mouthState: ""

    // Прямая кастомизация (если mouthState = "custom")
    property var customShape: null

    property int animationDuration: 300

    signal emotionChanged(string emotion)
    signal mouthShapeEmitted(string newState)

    // ============== ВНУТРЕННИЕ КОНСТАНТЫ ==============

    readonly property real baseMouthWidth:  Math.max(10, width  * 0.50)
    readonly property real baseMouthHeight: Math.max(3,  height * 0.08)
    readonly property real baseMouthY:      height * 0.60

    // ──────────────────────────────────────────────────
    // ВЫЧИСЛЯЕМЫЕ ПАРАМЕТРЫ (плавные, 0→1)
    // ──────────────────────────────────────────────────

    // Доминирующая эмоция для определения типа рта
    readonly property string computedMouthEmotion: {
        if (mouthState !== "") return mouthState
        var max = 0.1
        var em  = "neutral"
        if (angryLevel     > max) { max = angryLevel;     em = "angry"     }
        if (surprisedLevel > max) { max = surprisedLevel; em = "surprised" }
        if (afraidLevel    > max) { max = afraidLevel;    em = "afraid"    }
        if (happyLevel     > max) { max = happyLevel;     em = "happy"     }
        if (sadLevel       > max) { max = sadLevel;       em = "sad"       }
        if (disgustedLevel > max) { max = disgustedLevel; em = "disgusted" }
        if (tiredLevel     > max) { max = tiredLevel;     em = "tired"     }
        if (excitedLevel   > max) { max = excitedLevel;   em = "excited"   }
        return em
    }

    // Тип фигуры рта
    readonly property string computedShapeType: {
        switch (computedMouthEmotion) {
            case "happy":    return "smile"
            case "excited":  return "smile"
            case "sad":      return "frown"
            case "angry":    return "scowl"
            case "surprised":return "circle"
            case "afraid":   return "circle"
            case "disgusted":return "curled"
            case "tired":    return "line"
            default:         return "line"
        }
    }

    // Ширина рта
    readonly property real computedWidth: {
        var w = baseMouthWidth
        w *= (1.0 + happyLevel     * 0.4)
        w *= (1.0 + excitedLevel   * 0.5)
        w *= (1.0 + surprisedLevel * 0.1)
        w *= (1.0 - tiredLevel     * 0.25)
        w *= (1.0 - angryLevel     * 0.1)
        w *= intensity
        return Math.max(6, w)
    }

    // Высота / раскрытость рта
    readonly property real computedHeight: {
        var h = baseMouthHeight
        h *= (1.0 + surprisedLevel * 4.0)
        h *= (1.0 + afraidLevel    * 3.0)
        h *= (1.0 + excitedLevel   * 2.0)
        h *= (1.0 + happyLevel     * 0.5)
        h *= (1.0 - tiredLevel     * 0.4)
        h *= intensity
        return Math.max(2, h)
    }

    // Кривизна (положительная = улыбка вверх, отрицательная = вниз)
    readonly property real computedCurvature: {
        var c = 0
        c += happyLevel     *  0.5
        c += excitedLevel   *  0.6
        c -= sadLevel       *  0.4
        c -= angryLevel     *  0.3
        c -= disgustedLevel *  0.2
        return Math.max(-0.7, Math.min(0.7, c))
    }

    // Смещение Y рта
    readonly property real computedYOffset: {
        var y = baseMouthY
        y += sadLevel    * height * 0.03
        y += tiredLevel  * height * 0.03
        y -= happyLevel  * height * 0.01
        return Math.max(height * 0.45, Math.min(height * 0.75, y))
    }

    // Толщина линии
    readonly property real computedLineWidth: {
        var lw = Math.max(2, Math.min(width, height) * 0.015)
        lw *= (1.0 + angryLevel   * 0.8)
        lw *= (1.0 + excitedLevel * 0.4)
        lw *= intensity
        return lw
    }

    // Радиус для circle-типа (удивление/страх)
    readonly property real computedCircleRadius: {
        var r = baseMouthWidth * 0.18
        r *= (1.0 + surprisedLevel * 0.6)
        r *= (1.0 + afraidLevel    * 0.4)
        r *= intensity
        return Math.max(3, r)
    }

    // Прозрачность ямочек (при сильном счастье)
    readonly property real computedDimplesOpacity: {
        return Math.max(0, (happyLevel - 0.7) / 0.3)
    }

    // Прозрачность слёз (при сильной грусти/страхе)
    readonly property real computedTearsOpacity: {
        var t = 0
        t += sadLevel    * 1.0
        t += afraidLevel * 0.5
        return Math.max(0, Math.min(1, t - 0.6) / 0.4)
    }

    // ──────────────────────────────────────────────────
    // АНИМАЦИЯ разговора
    // ──────────────────────────────────────────────────
    property real talkPhase: 0
    NumberAnimation on talkPhase {
        running: mouthComponent.talking
        from: 0; to: Math.PI * 2
        duration: 400
        loops: Animation.Infinite
    }

    // ──────────────────────────────────────────────────
    // ПЕРЕРИСОВКА при изменении любого параметра
    // ──────────────────────────────────────────────────

    onHappyLevelChanged:     requestPaint()
    onSadLevelChanged:       requestPaint()
    onAngryLevelChanged:     requestPaint()
    onSurprisedLevelChanged: requestPaint()
    onAfraidLevelChanged:    requestPaint()
    onDisgustedLevelChanged: requestPaint()
    onExcitedLevelChanged:   requestPaint()
    onTiredLevelChanged:     requestPaint()
    onTalkingChanged:        requestPaint()
    onIntensityChanged:      requestPaint()
    onColorChanged:          requestPaint()
    onTalkPhaseChanged:      requestPaint()
    onWidthChanged:          requestPaint()
    onHeightChanged:         requestPaint()

    onComputedMouthEmotionChanged: {
        emotionChanged(computedMouthEmotion)
    }

    onMouthStateChanged: {
        requestPaint()
        mouthShapeEmitted(mouthState)
    }

    // ──────────────────────────────────────────────────
    // ОТРИСОВКА
    // ──────────────────────────────────────────────────

    onPaint: {
        var ctx = getContext("2d")
        _draw(ctx)
    }

    function _draw(ctx) {
        var w  = width
        var h  = height
        if (w === 0 || h === 0) return

        ctx.clearRect(0, 0, w, h)

        ctx.strokeStyle = color
        ctx.fillStyle   = color
        ctx.lineWidth   = computedLineWidth
        ctx.lineCap     = "round"
        ctx.lineJoin    = "round"

        var cx = w / 2
        var cy = computedYOffset

        // Смещение при разговоре
        var talkOffset = talking ? Math.sin(talkPhase) * computedHeight * 0.3 : 0

        var shape = (customShape && customShape.type) ? customShape.type : computedShapeType

        switch (shape) {
            case "smile":  _drawSmile(ctx,  cx, cy + talkOffset); break
            case "frown":  _drawFrown(ctx,  cx, cy);              break
            case "scowl":  _drawScowl(ctx,  cx, cy);              break
            case "circle": _drawCircle(ctx, cx, cy + talkOffset); break
            case "curled": _drawCurled(ctx, cx, cy);              break
            default:       _drawLine(ctx,   cx, cy + talkOffset); break
        }

        // Дополнительные эффекты
        if (computedDimplesOpacity > 0.01)
            _drawDimples(ctx, cx, cy)
        if (computedTearsOpacity > 0.01)
            _drawTears(ctx, cx, cy)
    }

    function _drawSmile(ctx, cx, cy) {
        var r = computedWidth * 0.5
        var curvePull = computedHeight * computedCurvature * 2.0
        ctx.beginPath()
        ctx.arc(cx, cy - curvePull, r, Math.PI * 0.1, Math.PI * 0.9, false)
        ctx.stroke()
    }

    function _drawFrown(ctx, cx, cy) {
        var r = computedWidth * 0.5
        var curvePull = computedHeight * Math.abs(computedCurvature) * 2.0
        ctx.beginPath()
        ctx.arc(cx, cy + curvePull, r, Math.PI * 0.1, Math.PI * 0.9, true)
        ctx.stroke()
    }

    function _drawScowl(ctx, cx, cy) {
        ctx.save()
        ctx.lineWidth *= (1.0 + angryLevel * 0.8)
        var r = computedWidth * 0.18
        ctx.beginPath()
        ctx.arc(cx - computedWidth * 0.18, cy, r, 0, Math.PI, true)
        ctx.stroke()
        ctx.beginPath()
        ctx.arc(cx + computedWidth * 0.18, cy, r, 0, Math.PI, true)
        ctx.stroke()
        ctx.restore()
    }

    function _drawCircle(ctx, cx, cy) {
        // Открытый рот — заполненный эллипс
        var rx = computedCircleRadius
        var ry = computedCircleRadius * (1.0 + surprisedLevel * 0.3 + afraidLevel * 0.2)
        ctx.save()
        ctx.beginPath()
        ctx.ellipse(cx, cy, rx, ry, 0, 0, Math.PI * 2)
        ctx.globalAlpha = 0.85
        ctx.fill()
        ctx.globalAlpha = 1.0
        ctx.stroke()
        ctx.restore()
    }

    function _drawCurled(ctx, cx, cy) {
        var hw = computedWidth * 0.5
        ctx.beginPath()
        ctx.moveTo(cx - hw, cy - computedHeight * 0.3)
        ctx.quadraticCurveTo(cx, cy + computedHeight * 0.5, cx + hw, cy - computedHeight * 0.3)
        ctx.stroke()
    }

    function _drawLine(ctx, cx, cy) {
        var hw = computedWidth * 0.5
        // Небольшой изгиб даже у нейтрального рта (чуть приятнее)
        var bend = computedCurvature * computedHeight * 0.5
        ctx.beginPath()
        ctx.moveTo(cx - hw, cy)
        ctx.quadraticCurveTo(cx, cy + bend, cx + hw, cy)
        ctx.stroke()
    }

    function _drawDimples(ctx, cx, cy) {
        ctx.save()
        ctx.fillStyle   = Qt.rgba(1, 0.6, 0.6, 0.4 * computedDimplesOpacity)
        ctx.strokeStyle = "transparent"
        var r  = height * 0.012
        var dx = computedWidth * 0.55
        ctx.beginPath(); ctx.arc(cx - dx, cy + height * 0.02, r, 0, Math.PI * 2); ctx.fill()
        ctx.beginPath(); ctx.arc(cx + dx, cy + height * 0.02, r, 0, Math.PI * 2); ctx.fill()
        ctx.restore()
    }

    function _drawTears(ctx, cx, cy) {
        ctx.save()
        ctx.fillStyle   = Qt.rgba(0.5, 0.8, 1, 0.55 * computedTearsOpacity)
        ctx.strokeStyle = "transparent"
        var r  = height * 0.012
        var dx = computedWidth * 0.35
        ctx.beginPath(); ctx.arc(cx - dx, cy + height * 0.06, r, 0, Math.PI * 2); ctx.fill()
        ctx.beginPath(); ctx.arc(cx + dx, cy + height * 0.06, r, 0, Math.PI * 2); ctx.fill()
        ctx.restore()
    }

    // ============== ПУБЛИЧНЫЕ МЕТОДЫ ==============

    // Ручные пресеты (симметрично Eyes.qml)
    function setNeutral()    { mouthState = ""        }
    function setSmile()      { mouthState = "smile"   }
    function setFrown()      { mouthState = "frown"   }
    function setScowl()      { mouthState = "scowl"   }
    function setOpen()       { mouthState = "circle"  }
    function setLine()       { mouthState = "line"    }
    function setCurled()     { mouthState = "curled"  }

    Component.onCompleted: {
        requestPaint()
    }
}
