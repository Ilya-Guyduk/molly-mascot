// Eyes.qml
// Пара глаз с бровями. Мультяшная система:
//   — высота глаз плавно меняется по emotion levels с OutBack easing
//   — брови — Canvas-дуги с параметрами furrow/raise/thickness
//   — восторг: глаза прыгают по Y через отдельный таймер
//   — моргание встроено

import QtQuick 2.15

Item {
    id: eyes

    width:  parent ? parent.width  : 250
    height: parent ? parent.height : 250

    property alias leftEye:       leftEye
    property alias rightEye:      rightEye
    property alias leftEyebrow:   leftEyebrow
    property alias rightEyebrow:  rightEyebrow
    property alias leftEyeClose:  leftEyeClose
    property alias rightEyeClose: rightEyeClose

    property real happyLevel:     0
    property real sadLevel:       0
    property real angryLevel:     0
    property real surprisedLevel: 0
    property real afraidLevel:    0
    property real disgustedLevel: 0
    property real excitedLevel:   0
    property real tiredLevel:     0

    property real lookX:       0
    property real lookY:       0
    property real inertiaX:    0
    property real inertiaY:    0
    property real eyeSquint:   0
    property real sleepOffset: 0

    property string eyeState:     ""
    property real   opacityLevel: 1.0
    property bool   isBlinking:   false
    property real   appState:     0
    property real   maxYOffset:   1000

    property int animationDuration:         280
    property int positionAnimationDuration: 55
    property int easingType:                Easing.OutQuad

    signal eyesStateChanged(string newState)
    signal blinked()

    readonly property real eyeXOffset:     width  * 0.28
    readonly property real eyeYOffset:     height * 0.50
    readonly property real eyebrowYOffset: height * 0.26
    readonly property real baseEyeWidth:   Math.max(8,  width  * 0.08)
    readonly property real baseEyeHeight:  Math.max(12, width  * 0.09)
    readonly property real browCanvasW:    width  * 0.12
    readonly property real browCanvasH:    height * 0.06
    readonly property real closeLineWidth: width  * 0.08
    readonly property real closeLineHeight:height * 0.012

    readonly property real computedEyeHeight: {
        var b = baseEyeHeight
        b *= (1.0 - eyeSquint      * 0.82)
        b *= (1.0 - angryLevel     * 0.58)
        b *= (1.0 - tiredLevel     * 0.52)
        b *= (1.0 - sadLevel       * 0.22)
        b *= (1.0 - disgustedLevel * 0.28)
        b *= (1.0 + surprisedLevel * 0.50)
        b *= (1.0 + afraidLevel    * 0.35)
        b *= (1.0 + excitedLevel   * 0.18)
        return Math.max(3, b)
    }

    readonly property real computedCloseLineOpacity: {
        return Math.max(0, Math.min(1,
            tiredLevel * 0.75 + sadLevel * 0.30 + eyeSquint * 0.52))
    }

    readonly property real computedBrowFurrow: {
        return Math.max(0, Math.min(1,
            angryLevel * 0.90 + disgustedLevel * 0.55 + sadLevel * 0.25))
    }
    readonly property real computedBrowRaise: {
        return Math.max(0, Math.min(1,
            surprisedLevel * 0.95 + afraidLevel * 0.70
            + excitedLevel * 0.50 - angryLevel  * 0.20))
    }
    readonly property real computedLeftBrowRotation: {
        return angryLevel * 18 + sadLevel * 10 + disgustedLevel * 8
             - surprisedLevel * 7 - afraidLevel * 4
    }
    readonly property real computedRightBrowRotation: -computedLeftBrowRotation
    readonly property real computedBrowThickness: 1.0 + angryLevel * 0.5
    readonly property real computedBrowYShift: {
        return -computedBrowRaise * height * 0.07 + angryLevel * height * 0.015
    }
    readonly property real computedBrowOpacity: {
        return Math.max(0, Math.min(1,
            angryLevel * 1.0 + sadLevel * 0.85 + surprisedLevel * 0.95
            + afraidLevel * 0.75 + disgustedLevel * 0.65
            + excitedLevel * 0.55 + tiredLevel * 0.35))
    }

    property real _excitedBounceY: 0
    Timer {
        id: _bounceTimer
        interval: 35; running: eyes.excitedLevel > 0.4; repeat: true
        property real _phase: 0
        onTriggered: {
            _phase += 0.22
            eyes._excitedBounceY = Math.sin(_phase) * eyes.excitedLevel * 3.5
        }
        onRunningChanged: if (!running) { _phase = 0; eyes._excitedBounceY = 0 }
    }

    states: [
        State {
            name: "closed"
            PropertyChanges { explicit: true; target: leftEye;       height: 2 }
            PropertyChanges { explicit: true; target: rightEye;      height: 2 }
            PropertyChanges { explicit: true; target: leftEyeClose;  opacity: 1 }
            PropertyChanges { explicit: true; target: rightEyeClose; opacity: 1 }
        },
        State {
            name: "wide"
            PropertyChanges { explicit: true; target: leftEye;       height: baseEyeHeight * 1.55 }
            PropertyChanges { explicit: true; target: rightEye;      height: baseEyeHeight * 1.55 }
            PropertyChanges { explicit: true; target: leftEyeClose;  opacity: 0 }
            PropertyChanges { explicit: true; target: rightEyeClose; opacity: 0 }
        },
        State {
            name: "sleepy"
            PropertyChanges { explicit: true; target: leftEye;       height: baseEyeHeight * 0.32 }
            PropertyChanges { explicit: true; target: rightEye;      height: baseEyeHeight * 0.32 }
            PropertyChanges { explicit: true; target: leftEyeClose;  opacity: 0.45 }
            PropertyChanges { explicit: true; target: rightEyeClose; opacity: 0.45 }
        }
    ]

    transitions: Transition {
        from: "*"; to: "*"
        NumberAnimation {
            targets: [leftEye, rightEye, leftEyeClose, rightEyeClose]
            properties: "height,opacity"
            duration: animationDuration
            easing.type: Easing.OutBack
        }
    }

    opacity: opacityLevel
    Behavior on opacity { NumberAnimation { duration: 1500 } }

    Eye {
        id: leftEye
        eyeType: "left"
        width: baseEyeWidth; height: computedEyeHeight
        x: eyeXOffset - baseEyeWidth / 2 + lookX + inertiaX
        y: Math.min(maxYOffset, eyeYOffset - height / 2 + lookY + inertiaY + sleepOffset * 0.5 + _excitedBounceY)
        // radius removed: Eye is now Item, not Rectangle
        lookX: eyes.lookX; lookY: eyes.lookY
        inertiaX: eyes.inertiaX; inertiaY: eyes.inertiaY
        sleepOffset: eyes.sleepOffset; eyeSquint: eyes.eyeSquint
        happyLevel: eyes.happyLevel; sadLevel: eyes.sadLevel; angryLevel: eyes.angryLevel
        surprisedLevel: eyes.surprisedLevel; afraidLevel: eyes.afraidLevel
        disgustedLevel: eyes.disgustedLevel; tiredLevel: eyes.tiredLevel; excitedLevel: eyes.excitedLevel
        Behavior on x      { NumberAnimation { duration: positionAnimationDuration; easing.type: easingType } }
        Behavior on y      { NumberAnimation { duration: positionAnimationDuration; easing.type: easingType } }
        Behavior on height { NumberAnimation { duration: animationDuration; easing.type: Easing.OutBack } }
    }

    EyeCloseLine {
        id: leftEyeClose
        x: eyeXOffset - closeLineWidth / 2 + lookX + inertiaX
        y: eyeYOffset + lookY + inertiaY + sleepOffset * 0.5 - closeLineHeight / 2
        width: closeLineWidth; height: closeLineHeight; radius: closeLineHeight / 2
        opacity: computedCloseLineOpacity
        Behavior on opacity { NumberAnimation { duration: animationDuration } }
        Behavior on x { NumberAnimation { duration: positionAnimationDuration; easing.type: easingType } }
        Behavior on y { NumberAnimation { duration: positionAnimationDuration; easing.type: easingType } }
    }

    Eyebrow {
        id: leftEyebrow
        eyebrowType: "left"
        width: browCanvasW; height: browCanvasH
        x: eyeXOffset - browCanvasW * 0.5 + lookX + inertiaX
        y: eyebrowYOffset - browCanvasH / 2 + lookY + inertiaY + computedBrowYShift
        rotation: computedLeftBrowRotation
        browFurrow: computedBrowFurrow; browRaise: computedBrowRaise
        browThickness: computedBrowThickness
        opacity: computedBrowOpacity
        Behavior on opacity { NumberAnimation { duration: 200 } }
        Behavior on x       { NumberAnimation { duration: positionAnimationDuration; easing.type: easingType } }
        Behavior on y       { NumberAnimation { duration: 220; easing.type: Easing.OutBack } }
    }

    Eye {
        id: rightEye
        eyeType: "right"
        width: baseEyeWidth; height: computedEyeHeight
        x: parent.width - eyeXOffset - baseEyeWidth / 2 + lookX + inertiaX
        y: Math.min(maxYOffset, eyeYOffset - height / 2 + lookY + inertiaY + sleepOffset * 0.5 + _excitedBounceY)
        // radius removed: Eye is now Item, not Rectangle
        lookX: eyes.lookX; lookY: eyes.lookY
        inertiaX: eyes.inertiaX; inertiaY: eyes.inertiaY
        sleepOffset: eyes.sleepOffset; eyeSquint: eyes.eyeSquint
        happyLevel: eyes.happyLevel; sadLevel: eyes.sadLevel; angryLevel: eyes.angryLevel
        surprisedLevel: eyes.surprisedLevel; afraidLevel: eyes.afraidLevel
        disgustedLevel: eyes.disgustedLevel; tiredLevel: eyes.tiredLevel; excitedLevel: eyes.excitedLevel
        Behavior on x      { NumberAnimation { duration: positionAnimationDuration; easing.type: easingType } }
        Behavior on y      { NumberAnimation { duration: positionAnimationDuration; easing.type: easingType } }
        Behavior on height { NumberAnimation { duration: animationDuration; easing.type: Easing.OutBack } }
    }

    EyeCloseLine {
        id: rightEyeClose
        x: parent.width - eyeXOffset - closeLineWidth / 2 + lookX + inertiaX
        y: eyeYOffset + lookY + inertiaY + sleepOffset * 0.5 - closeLineHeight / 2
        width: closeLineWidth; height: closeLineHeight; radius: closeLineHeight / 2
        opacity: computedCloseLineOpacity
        Behavior on opacity { NumberAnimation { duration: animationDuration } }
        Behavior on x { NumberAnimation { duration: positionAnimationDuration; easing.type: easingType } }
        Behavior on y { NumberAnimation { duration: positionAnimationDuration; easing.type: easingType } }
    }

    Eyebrow {
        id: rightEyebrow
        eyebrowType: "right"
        width: browCanvasW; height: browCanvasH
        x: parent.width - eyeXOffset - browCanvasW * 0.5 + lookX + inertiaX
        y: eyebrowYOffset - browCanvasH / 2 + lookY + inertiaY + computedBrowYShift
        rotation: computedRightBrowRotation
        browFurrow: computedBrowFurrow; browRaise: computedBrowRaise
        browThickness: computedBrowThickness
        opacity: computedBrowOpacity
        Behavior on opacity { NumberAnimation { duration: 200 } }
        Behavior on x       { NumberAnimation { duration: positionAnimationDuration; easing.type: easingType } }
        Behavior on y       { NumberAnimation { duration: 220; easing.type: Easing.OutBack } }
    }

    onEyeStateChanged: eyesStateChanged(eyeState)

    Timer {
        interval: 3400
        running:  !isBlinking && eyeState !== "closed" && eyeState !== "sleepy" && appState >= 1
        repeat:   true
        onTriggered: _doQuickBlink()
    }

    function _doQuickBlink() {
        if (isBlinking || eyeState === "closed" || eyeState === "sleepy") return
        isBlinking = true
        var prev = eyeState; eyeState = "closed"
        _blinkReturn.prev = prev; _blinkReturn.interval = 110; _blinkReturn.start()
        blinked()
    }

    Timer {
        id: _blinkReturn; repeat: false
        property string prev: ""
        onTriggered: { eyeState = prev; isBlinking = false }
    }

    function quickBlink() { _doQuickBlink() }
    function slowBlink() {
        if (isBlinking || eyeState === "closed") return
        isBlinking = true
        var prev = eyeState; eyeState = "closed"
        _blinkReturn.prev = prev; _blinkReturn.interval = 320; _blinkReturn.start()
        blinked()
    }
    function setNormal() { eyeState = ""       }
    function setClosed() { eyeState = "closed" }
    function setWide()   { eyeState = "wide"   }
    function setSleepy() { eyeState = "sleepy" }
}
