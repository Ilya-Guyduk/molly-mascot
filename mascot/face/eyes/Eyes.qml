// Eyes.qml
// Публичный компонент: пара глаз с бровями.
// Управляется через emotion levels или eyeState-пресеты.
//
// Пример:
//   Eyes { happyLevel: 1.0; sadLevel: 0 }
//   Eyes { eyeState: "wide" }

import QtQuick 2.15

Item {
    id: eyes

    width:  parent ? parent.width  : 250
    height: parent ? parent.height : 250

    // ─── АЛИАСЫ для прямого доступа ───────────────────────────────────────
    property alias leftEye:       leftEye
    property alias rightEye:      rightEye
    property alias leftEyebrow:   leftEyebrow
    property alias rightEyebrow:  rightEyebrow
    property alias leftEyeClose:  leftEyeClose
    property alias rightEyeClose: rightEyeClose

    // ─── ПУБЛИЧНЫЙ API: Эмоции (0.0 – 1.0) ───────────────────────────────
    property real happyLevel:     0
    property real sadLevel:       0
    property real angryLevel:     0
    property real surprisedLevel: 0
    property real afraidLevel:    0
    property real disgustedLevel: 0
    property real excitedLevel:   0
    property real tiredLevel:     0

    // ─── ПУБЛИЧНЫЙ API: Движение ──────────────────────────────────────────
    property real lookX:       0
    property real lookY:       0
    property real inertiaX:    0
    property real inertiaY:    0
    property real eyeSquint:   0
    property real sleepOffset: 0

    // ─── ПУБЛИЧНЫЙ API: Управление состоянием ─────────────────────────────
    // "" = автоматически по emotion levels
    // "closed" | "wide" | "sleepy" = принудительный пресет
    property string eyeState:     ""

    property real   opacityLevel: 1.0
    property bool   isBlinking:   false
    property real   appState:     0
    property real   maxYOffset:   1000

    // ─── Длительности анимаций ────────────────────────────────────────────
    property int animationDuration:         300
    property int positionAnimationDuration: 50
    property int easingType:                Easing.InOutQuad

    // ─── СИГНАЛЫ ──────────────────────────────────────────────────────────
    signal eyesStateChanged(string newState)
    signal blinked()

    // ─── ВНУТРЕННИЕ КОНСТАНТЫ ─────────────────────────────────────────────
    readonly property real eyeXOffset:       width  * 0.28
    readonly property real eyeYOffset:       height * 0.50
    readonly property real eyebrowYOffset:   height * 0.25

    readonly property real baseEyeWidth:     Math.max(8,  width  * 0.08)
    readonly property real baseEyeHeight:    Math.max(12, width  * 0.09)
    readonly property real baseEyebrowWidth: width  * 0.07
    readonly property real baseEyebrowHeight:height * 0.012
    readonly property real closeLineWidth:   width  * 0.08
    readonly property real closeLineHeight:  height * 0.012

    // ─── ВЫЧИСЛЯЕМЫЕ ПАРАМЕТРЫ ────────────────────────────────────────────

    readonly property real computedEyeHeight: {
        var b = baseEyeHeight
        b *= (1.0 - eyeSquint     * 0.8)
        b *= (1.0 - angryLevel    * 0.55)
        b *= (1.0 - tiredLevel    * 0.5)
        b *= (1.0 - sadLevel      * 0.2)
        b *= (1.0 - disgustedLevel* 0.25)
        b *= (1.0 + surprisedLevel* 0.45)
        b *= (1.0 + afraidLevel   * 0.3)
        b *= (1.0 + excitedLevel  * 0.15)
        return Math.max(3, b)
    }

    readonly property real computedCloseLineOpacity: {
        var op = 0
        op += tiredLevel  * 0.7
        op += sadLevel    * 0.3
        op += eyeSquint   * 0.5
        return Math.max(0, Math.min(1, op))
    }

    readonly property real computedLeftBrowRotation: {
        var r = 0
        r += angryLevel     * 22
        r += sadLevel       * 12
        r += disgustedLevel * 10
        r -= surprisedLevel * 8
        r -= afraidLevel    * 5
        r += excitedLevel   * 4
        return r
    }
    readonly property real computedRightBrowRotation: -computedLeftBrowRotation

    readonly property real computedBrowYOffset: {
        var dy = 0
        dy -= surprisedLevel * height * 0.08
        dy -= afraidLevel    * height * 0.05
        dy -= excitedLevel   * height * 0.04
        dy += angryLevel     * height * 0.02
        dy += sadLevel       * height * 0.03
        return dy
    }

    readonly property real computedBrowOpacity: {
        var op = angryLevel     * 1.0
                + sadLevel       * 0.8
                + surprisedLevel * 0.9
                + afraidLevel    * 0.7
                + disgustedLevel * 0.6
                + excitedLevel   * 0.5
                + tiredLevel     * 0.3
        return Math.max(0, Math.min(1, op))
    }

    // ─── СОСТОЯНИЯ (принудительные пресеты) ───────────────────────────────
    // "" — биндинги активны (emotion levels управляют всем)
    states: [
        State {
            name: "closed"
            PropertyChanges { explicit: true; target: leftEye;       height: 3 }
            PropertyChanges { explicit: true; target: rightEye;      height: 3 }
            PropertyChanges { explicit: true; target: leftEyeClose;  opacity: 1 }
            PropertyChanges { explicit: true; target: rightEyeClose; opacity: 1 }
        },
        State {
            name: "wide"
            PropertyChanges { explicit: true; target: leftEye;       height: baseEyeHeight * 1.5 }
            PropertyChanges { explicit: true; target: rightEye;      height: baseEyeHeight * 1.5 }
            PropertyChanges { explicit: true; target: leftEyeClose;  opacity: 0 }
            PropertyChanges { explicit: true; target: rightEyeClose; opacity: 0 }
        },
        State {
            name: "sleepy"
            PropertyChanges { explicit: true; target: leftEye;       height: baseEyeHeight * 0.35 }
            PropertyChanges { explicit: true; target: rightEye;      height: baseEyeHeight * 0.35 }
            PropertyChanges { explicit: true; target: leftEyeClose;  opacity: 0.4 }
            PropertyChanges { explicit: true; target: rightEyeClose; opacity: 0.4 }
        }
    ]

    transitions: Transition {
        from: "*"; to: "*"
        NumberAnimation {
            targets:    [leftEye, rightEye, leftEyeClose, rightEyeClose]
            properties: "height,width,opacity"
            duration:   animationDuration
            easing.type: easingType
        }
        ColorAnimation {
            targets:  [leftEye, rightEye]
            property: "color"
            duration: animationDuration * 0.7
        }
    }

    // ─── НЕПРОЗРАЧНОСТЬ ───────────────────────────────────────────────────
    opacity: opacityLevel
    Behavior on opacity { NumberAnimation { duration: 1500 } }

    // ─── ЛЕВЫЙ ГЛАЗ ───────────────────────────────────────────────────────
    Eye {
        id: leftEye
        eyeType: "left"
        width:  baseEyeWidth
        height: computedEyeHeight
        x: eyeXOffset - baseEyeWidth / 2 + lookX + inertiaX
           + (excitedLevel * Math.sin(Date.now() / 200) * 2)
           + leftEye.shakeOffset
        y: Math.min(maxYOffset,
               eyeYOffset - height / 2 + lookY + inertiaY + sleepOffset * 0.5)
        radius: width / 2

        lookX: eyes.lookX; lookY: eyes.lookY
        inertiaX: eyes.inertiaX; inertiaY: eyes.inertiaY
        sleepOffset: eyes.sleepOffset; eyeSquint: eyes.eyeSquint
        happyLevel: eyes.happyLevel; sadLevel: eyes.sadLevel
        angryLevel: eyes.angryLevel; surprisedLevel: eyes.surprisedLevel
        afraidLevel: eyes.afraidLevel; disgustedLevel: eyes.disgustedLevel
        tiredLevel: eyes.tiredLevel; excitedLevel: eyes.excitedLevel

        Behavior on x      { NumberAnimation { duration: positionAnimationDuration; easing.type: Easing.OutQuad } }
        Behavior on y      { NumberAnimation { duration: positionAnimationDuration; easing.type: Easing.OutQuad } }
        Behavior on height { NumberAnimation { duration: animationDuration; easing.type: easingType } }
    }

    EyeCloseLine {
        id: leftEyeClose
        x:      eyeXOffset - closeLineWidth / 2 + lookX + inertiaX
        y:      eyeYOffset + lookY + inertiaY + sleepOffset * 0.5 - closeLineHeight / 2
        width:  closeLineWidth; height: closeLineHeight; radius: closeLineHeight / 2
        opacity: computedCloseLineOpacity
        Behavior on opacity { NumberAnimation { duration: animationDuration } }
        Behavior on x       { NumberAnimation { duration: positionAnimationDuration; easing.type: Easing.OutQuad } }
        Behavior on y       { NumberAnimation { duration: positionAnimationDuration; easing.type: Easing.OutQuad } }
    }

    Eyebrow {
        id: leftEyebrow
        eyebrowType: "left"
        x:        eyes.eyeXOffset - eyes.baseEyebrowWidth * 0.2 + lookX + inertiaX
        y:        eyebrowYOffset - baseEyebrowHeight / 2 + lookY + inertiaY + computedBrowYOffset
        width:    baseEyebrowWidth; height: baseEyebrowHeight; radius: baseEyebrowHeight / 2
        rotation: computedLeftBrowRotation
        opacity:  computedBrowOpacity
        Behavior on rotation { NumberAnimation { duration: animationDuration * 0.7 } }
        Behavior on opacity  { NumberAnimation { duration: animationDuration * 0.5 } }
        Behavior on y        { NumberAnimation { duration: animationDuration * 0.7 } }
        Behavior on x        { NumberAnimation { duration: positionAnimationDuration; easing.type: Easing.OutQuad } }
    }

    // ─── ПРАВЫЙ ГЛАЗ ──────────────────────────────────────────────────────
    Eye {
        id: rightEye
        eyeType: "right"
        width:  baseEyeWidth
        height: computedEyeHeight
        x: parent.width - eyeXOffset - baseEyeWidth / 2 + lookX + inertiaX
           - (excitedLevel * Math.sin(Date.now() / 200) * 2)
           + rightEye.shakeOffset
        y: Math.min(maxYOffset,
               eyeYOffset - height / 2 + lookY + inertiaY + sleepOffset * 0.5)
        radius: width / 2

        lookX: eyes.lookX; lookY: eyes.lookY
        inertiaX: eyes.inertiaX; inertiaY: eyes.inertiaY
        sleepOffset: eyes.sleepOffset; eyeSquint: eyes.eyeSquint
        happyLevel: eyes.happyLevel; sadLevel: eyes.sadLevel
        angryLevel: eyes.angryLevel; surprisedLevel: eyes.surprisedLevel
        afraidLevel: eyes.afraidLevel; disgustedLevel: eyes.disgustedLevel
        tiredLevel: eyes.tiredLevel; excitedLevel: eyes.excitedLevel

        Behavior on x      { NumberAnimation { duration: positionAnimationDuration; easing.type: Easing.OutQuad } }
        Behavior on y      { NumberAnimation { duration: positionAnimationDuration; easing.type: Easing.OutQuad } }
        Behavior on height { NumberAnimation { duration: animationDuration; easing.type: easingType } }
    }

    EyeCloseLine {
        id: rightEyeClose
        x:      parent.width - eyeXOffset - closeLineWidth / 2 + lookX + inertiaX
        y:      eyeYOffset + lookY + inertiaY + sleepOffset * 0.5 - closeLineHeight / 2
        width:  closeLineWidth; height: closeLineHeight; radius: closeLineHeight / 2
        opacity: computedCloseLineOpacity
        Behavior on opacity { NumberAnimation { duration: animationDuration } }
        Behavior on x       { NumberAnimation { duration: positionAnimationDuration; easing.type: Easing.OutQuad } }
        Behavior on y       { NumberAnimation { duration: positionAnimationDuration; easing.type: Easing.OutQuad } }
    }

    Eyebrow {
        id: rightEyebrow
        eyebrowType: "right"
        x:        parent.width - eyeXOffset - baseEyebrowWidth * 0.8 + lookX + inertiaX
        y:        eyebrowYOffset - baseEyebrowHeight / 2 + lookY + inertiaY + computedBrowYOffset
        width:    baseEyebrowWidth; height: baseEyebrowHeight; radius: baseEyebrowHeight / 2
        rotation: computedRightBrowRotation
        opacity:  computedBrowOpacity
        Behavior on rotation { NumberAnimation { duration: animationDuration * 0.7 } }
        Behavior on opacity  { NumberAnimation { duration: animationDuration * 0.5 } }
        Behavior on y        { NumberAnimation { duration: animationDuration * 0.7 } }
        Behavior on x        { NumberAnimation { duration: positionAnimationDuration; easing.type: Easing.OutQuad } }
    }

    // ─── ЛОГИКА ───────────────────────────────────────────────────────────
    onEyeStateChanged: eyesStateChanged(eyeState)

    // Автоматическое моргание
    Timer {
        id: _blinkTimer
        interval: 3200
        running:  !isBlinking && eyeState !== "closed" && eyeState !== "sleepy" && appState >= 1
        repeat:   true
        onTriggered: _doQuickBlink()
    }

    function _doQuickBlink() {
        if (isBlinking || eyeState === "closed" || eyeState === "sleepy") return
        isBlinking = true
        var prev = eyeState
        eyeState = "closed"
        _blinkReturnTimer.prev = prev
        _blinkReturnTimer.start()
        blinked()
    }

    Timer {
        id: _blinkReturnTimer
        interval: 120; repeat: false
        property string prev: ""
        onTriggered: { eyeState = prev; isBlinking = false }
    }

    // ─── ПУБЛИЧНЫЕ МЕТОДЫ ─────────────────────────────────────────────────
    function quickBlink() { _doQuickBlink() }
    function slowBlink() {
        if (isBlinking || eyeState === "closed") return
        isBlinking = true
        var prev = eyeState
        eyeState = "closed"
        _blinkReturnTimer.prev = prev
        _blinkReturnTimer.interval = 350
        _blinkReturnTimer.start()
        blinked()
    }

    // Ручные пресеты
    function setNormal() { eyeState = ""       }
    function setClosed() { eyeState = "closed" }
    function setWide()   { eyeState = "wide"   }
    function setSleepy() { eyeState = "sleepy" }
}
