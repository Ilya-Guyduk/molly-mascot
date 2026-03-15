// Eye.qml
// Один глаз маскота. Мультяшная анимация:
//   — зрачок плавно следует за lookX/lookY с инерцией
//   — блик "прыгает" при смене эмоции
//   — при злости пульсирует и вибрирует
//   — при страхе/восторге зрачок расширяется с bounce

import QtQuick 2.15

Item {
    id: eye

    property string eyeType: "left"

    property real lookX:      0
    property real lookY:      0
    property real inertiaX:   0
    property real inertiaY:   0
    property real sleepOffset:0
    property real eyeSquint:  0

    property real happyLevel:     0
    property real sadLevel:       0
    property real angryLevel:     0
    property real surprisedLevel: 0
    property real afraidLevel:    0
    property real disgustedLevel: 0
    property real excitedLevel:   0
    property real tiredLevel:     0

    // Дрожание (управляется снаружи из Eyes.qml)
    property real shakeOffset: 0

    // ─── Вычисляемые параметры ────────────────────────────────────────────

    readonly property color computedScleraColor: {
        var r = 1.0, g = 1.0, b = 1.0
        g -= angryLevel * 0.55
        b -= angryLevel * 0.55
        r -= sadLevel   * 0.15
        g -= sadLevel   * 0.08
        b -= afraidLevel * 0.08
        return Qt.rgba(
            Math.max(0, Math.min(1, r)),
            Math.max(0, Math.min(1, g)),
            Math.max(0, Math.min(1, b)), 1)
    }

    readonly property real computedPupilFraction: {
        var s = 0.32
        s += surprisedLevel * 0.22
        s += afraidLevel    * 0.28
        s += excitedLevel   * 0.14
        s -= angryLevel     * 0.10
        s -= tiredLevel     * 0.06
        return Math.max(0.15, Math.min(0.68, s))
    }

    readonly property real computedGlowOpacity: {
        return Math.min(0.9,
            excitedLevel * 0.65 +
            angryLevel   * 0.55 +
            afraidLevel  * 0.30)
    }

    readonly property real computedGlowBorder: {
        return excitedLevel * 2.5 + surprisedLevel * 1.5
             + angryLevel   * 2.2 + afraidLevel    * 1.0
    }

    readonly property color computedGlowColor: {
        if (angryLevel > 0.05)
            return Qt.rgba(1, 0, 0, Math.min(0.8, angryLevel * 0.75))
        if (excitedLevel > 0.05 || happyLevel > 0.05)
            return Qt.rgba(1, 1, 0.4, Math.max(excitedLevel, happyLevel) * 0.5)
        if (afraidLevel > 0.05)
            return Qt.rgba(0.7, 0.9, 1, afraidLevel * 0.5)
        return Qt.rgba(0, 0, 0, 0)
    }

    readonly property real computedTearOpacity: {
        var t = sadLevel * 1.2 + afraidLevel * 0.7
        return Math.max(0, Math.min(1, t - 0.5) / 0.5)
    }

    // ─── Белок глаза ──────────────────────────────────────────────────────
    Rectangle {
        id: _sclera
        anchors.fill: parent
        radius: height / 2
        color: eye.computedScleraColor

        Behavior on color { ColorAnimation { duration: 180; easing.type: Easing.OutQuad } }

        // ─── Блик (highlight) ─────────────────────────────────────────────
        Rectangle {
            id: _highlight
            width:   parent.width  * 0.18
            height:  parent.height * 0.18
            radius:  Math.min(width, height) / 2
            color:   "white"
            x: parent.width  * 0.18
            y: parent.height * 0.15

            opacity: {
                var op = 0.75
                op += excitedLevel * 0.25
                op -= angryLevel   * 0.40
                op -= tiredLevel   * 0.30
                return Math.max(0.05, Math.min(1.0, op))
            }

            // Блик "прыгает" при сильных эмоциях
            SequentialAnimation on scale {
                running: excitedLevel > 0.5 || surprisedLevel > 0.5
                loops: Animation.Infinite
                NumberAnimation { to: 1.3; duration: 200; easing.type: Easing.OutBack }
                NumberAnimation { to: 1.0; duration: 200; easing.type: Easing.InQuad  }
            }

            Behavior on opacity { NumberAnimation { duration: 200 } }
        }

        // ─── Зрачок ───────────────────────────────────────────────────────
        Rectangle {
            id: _pupil
            width:  parent.width  * eye.computedPupilFraction
            height: parent.height * eye.computedPupilFraction
            radius: Math.min(width, height) / 2

            // Плавное следование за взглядом — зрачок не прыгает
            x: parent.width  * 0.5 - width  / 2 + eye.lookX * 0.22
            y: parent.height * 0.5 - height / 2 + eye.lookY * 0.22

            Behavior on x { NumberAnimation { duration: 80; easing.type: Easing.OutQuad } }
            Behavior on y { NumberAnimation { duration: 80; easing.type: Easing.OutQuad } }

            // Зрачок темнеет при злости
            color: Qt.rgba(
                Math.min(0.15, angryLevel * 0.15),
                0, 0, 1)

            Behavior on color  { ColorAnimation  { duration: 220 } }

            // Размер с bounce при удивлении/страхе
            Behavior on width  { NumberAnimation { duration: 200; easing.type: Easing.OutBack } }
            Behavior on height { NumberAnimation { duration: 200; easing.type: Easing.OutBack } }

            // Маленький блик внутри зрачка
            Rectangle {
                width:   parent.width  * 0.30
                height:  parent.height * 0.30
                radius:  Math.min(width, height) / 2
                color:   "white"
                opacity: 0.5
                x: parent.width  * 0.55
                y: parent.height * 0.12
            }
        }

        // ─── Свечение вокруг белка ────────────────────────────────────────
        Rectangle {
            anchors.fill:  parent
            radius:        parent.radius
            color:         "transparent"
            border.width:  eye.computedGlowBorder
            border.color:  eye.computedGlowColor
            opacity:       eye.computedGlowOpacity
            Behavior on border.width { NumberAnimation { duration: 150 } }
            Behavior on border.color { ColorAnimation  { duration: 150 } }
            Behavior on opacity      { NumberAnimation { duration: 150 } }
        }

        // ─── Вены при злости ──────────────────────────────────────────────
        Repeater {
            model: 3
            Rectangle {
                visible:  eye.angryLevel > 0.2
                x:        parent.width  * (0.22 + index * 0.24)
                y:        parent.height * 0.22
                width:    parent.width  * 0.022
                height:   parent.height * 0.42 * eye.angryLevel
                color:    Qt.rgba(0.9, 0, 0,
                              Math.max(0, (eye.angryLevel - 0.2) * 0.85))
                rotation: [-14, 0, 14][index]
                radius:   width / 2
                Behavior on height { NumberAnimation { duration: 180 } }
                Behavior on color  { ColorAnimation  { duration: 180 } }
            }
        }
    }

    // ─── Слеза ───────────────────────────────────────────────────────────
    Rectangle {
        visible: eye.computedTearOpacity > 0.05
        width:   parent.width  * 0.12
        height:  parent.height * 0.28 * eye.computedTearOpacity
        radius:  width * 0.4
        color:   Qt.rgba(0.45, 0.75, 1, 0.65)
        opacity: eye.computedTearOpacity
        x: parent.width  * 0.78
        y: parent.height * 0.95
        Behavior on height  { NumberAnimation { duration: 350; easing.type: Easing.OutQuad } }
        Behavior on opacity { NumberAnimation { duration: 350 } }
    }

    // ─── Анимации ─────────────────────────────────────────────────────────

    // Дрожание при страхе/злости/восторге
    SequentialAnimation on shakeOffset {
        running: eye.afraidLevel > 0.25 || eye.excitedLevel > 0.55 || eye.angryLevel > 0.45
        loops:   Animation.Infinite
        NumberAnimation {
            from:     -(1.5 + eye.angryLevel * 2.0 + eye.afraidLevel * 2.0 + eye.excitedLevel)
            to:        (1.5 + eye.angryLevel * 2.0 + eye.afraidLevel * 2.0 + eye.excitedLevel)
            duration:  Math.max(25, 70 - eye.angryLevel * 35)
            easing.type: Easing.InOutSine
        }
        NumberAnimation {
            from:      (1.5 + eye.angryLevel * 2.0 + eye.afraidLevel * 2.0 + eye.excitedLevel)
            to:       -(1.5 + eye.angryLevel * 2.0 + eye.afraidLevel * 2.0 + eye.excitedLevel)
            duration:  Math.max(25, 70 - eye.angryLevel * 35)
            easing.type: Easing.InOutSine
        }
    }

    onAngryLevelChanged:   { if (angryLevel   <= 0.45 && afraidLevel <= 0.25 && excitedLevel <= 0.55) shakeOffset = 0 }
    onAfraidLevelChanged:  { if (afraidLevel  <= 0.25 && angryLevel  <= 0.45 && excitedLevel <= 0.55) shakeOffset = 0 }
    onExcitedLevelChanged: { if (excitedLevel <= 0.55 && angryLevel  <= 0.45 && afraidLevel  <= 0.25) shakeOffset = 0 }

    // Пульсирующее покраснение при сильной злости
    SequentialAnimation {
        running: eye.angryLevel > 0.65
        loops:   Animation.Infinite
        ColorAnimation {
            target:   _sclera
            property: "color"
            to: Qt.rgba(1,
                Math.max(0, 0.25 - eye.angryLevel * 0.15),
                Math.max(0, 0.25 - eye.angryLevel * 0.15), 1)
            duration: Math.max(70, 280 - eye.angryLevel * 200)
            easing.type: Easing.InOutSine
        }
        ColorAnimation {
            target:   _sclera
            property: "color"
            to: Qt.rgba(1,
                Math.max(0, 0.45 - eye.angryLevel * 0.10),
                Math.max(0, 0.45 - eye.angryLevel * 0.10), 1)
            duration: Math.max(70, 280 - eye.angryLevel * 200)
            easing.type: Easing.InOutSine
        }
    }
}
