// Face.qml
// Публичный компонент: лицо без тела.
//
// ИСПОЛЬЗОВАНИЕ:
//   Face { width: 250; height: 250; happyLevel: 0.9; mouthTalking: true }
//
// СИНХРОНИЗАЦИЯ ЛИЦА:
//   Глаза, рот и брови движутся вместе — рот чуть отстаёт от взгляда,
//   имитируя поворот сферической головы.
//
// IDLE-АНИМАЦИИ (автоматически при appState >= 1):
//   distract, yawn, glance, microsmile, bop

import QtQuick 2.15
import "qrc:/mascot/config"
import "qrc:/mascot/face/eyes"
import "qrc:/mascot/face/mouth"

Item {
    id: face

    width:  parent ? parent.width  : 250
    height: parent ? parent.height : 250

    // ─── ПУБЛИЧНЫЙ API: Состояние ──────────────────────────────────────────
    property int  appState:      0
    property real mouthProgress: 1.0
    property real opacityLevel:  1.0

    // ─── ПУБЛИЧНЫЙ API: Эмоции (0.0 – 1.0) ───────────────────────────────
    property real happyLevel:     0
    property real sadLevel:       0
    property real angryLevel:     0
    property real surprisedLevel: 0
    property real afraidLevel:    0
    property real disgustedLevel: 0
    property real excitedLevel:   0
    property real tiredLevel:     0

    // ─── ПУБЛИЧНЫЙ API: Параметры лица ────────────────────────────────────
    property real   lookX:         0
    property real   lookY:         0
    property real   inertiaX:      0
    property real   inertiaY:      0
    property real   mouthInertiaX: 0
    property real   mouthInertiaY: 0
    property real   eyeSquint:     0
    property real   sleepOffset:   0
    property color  mouthColor:    "#AAAAAA"
    property bool   mouthTalking:  false

    // "" | "closed" | "wide" | "sleepy"
    property string eyeState:   ""
    // "" | "smile" | "frown" | "scowl" | "circle" | "line" | "curled"
    property string mouthState: ""

    // ─── АЛИАСЫ ───────────────────────────────────────────────────────────
    property alias eyes:              _eyes
    property alias mouth:             _mouth
    property alias mouthCurrentState: _mouth.mouthState

    // ─── СИГНАЛЫ ──────────────────────────────────────────────────────────
    signal faceEyesStateChanged(string newState)
    signal faceMouthEmotionChanged(string newEmotion)
    signal faceBlinked()

    // ══════════════════════════════════════════════════════════════════════
    // ВНУТРЕННИЕ СВОЙСТВА
    // ══════════════════════════════════════════════════════════════════════

    // ── Idle-смещения (пишет IdleBehavior) ────────────────────────────────
    property real _idleLookX:      0
    property real _idleLookY:      0
    property real _idleBopY:       0
    property real _idleSquint:     0
    property real _idleYawn:       0
    property real _idleMicroHappy: 0

    // ── Плавные текущие значения idle ─────────────────────────────────────
    property real _smoothIdleLookX:      0
    property real _smoothIdleLookY:      0
    property real _smoothIdleSquint:     0
    property real _smoothIdleYawn:       0
    property real _smoothIdleMicroHappy: 0

    // ── Смещение рта (синхронизация с взглядом) ───────────────────────────
    property real _mouthShiftX: 0
    property real _mouthShiftY: 0

    // ── Суммарный взгляд ──────────────────────────────────────────────────
    readonly property real _totalLookX: lookX + _smoothIdleLookX
    readonly property real _totalLookY: lookY + _smoothIdleLookY

    // ── Итоговый прищур ────────────────────────────────────────────────────
    readonly property real _computedEyeSquint: {
        var q = eyeSquint + _smoothIdleSquint
        q += angryLevel * 0.3
        q += tiredLevel * 0.2
        return Math.max(0, Math.min(1, q))
    }

    // ── Базовая улыбка в нейтральном состоянии ────────────────────────────
    // Когда нет выраженных эмоций — маскот по умолчанию чуть улыбается.
    // Подавляется пропорционально силе любой другой эмоции.
    readonly property real _dominantOther: Math.max(
        sadLevel, angryLevel, surprisedLevel,
        afraidLevel, disgustedLevel, tiredLevel
    )
    readonly property real _baseHappy: 0.35 * Math.max(0, 1.0 - _dominantOther * 2.5)

    // ── Итоговые эмоции с idle-поправками ─────────────────────────────────
    readonly property real _effectiveHappy: Math.min(1,
        Math.max(happyLevel, _baseHappy) + _smoothIdleMicroHappy
    )
    readonly property real _effectiveSurprised: surprisedLevel

    // ── Наклон головы ─────────────────────────────────────────────────────
    property real _headTilt: 0

    // ── Моргание ──────────────────────────────────────────────────────────
    property bool _isBlinking: false

    // ══════════════════════════════════════════════════════════════════════
    // ГЛАВНЫЙ ТАЙМЕР ОБНОВЛЕНИЯ (16 мс)
    // ══════════════════════════════════════════════════════════════════════
    Timer {
        interval: 16; running: true; repeat: true
        onTriggered: {
            var spd = 0.10

            // Плавное следование idle-целям
            face._smoothIdleLookX      += (face._idleLookX      - face._smoothIdleLookX)      * spd * 1.4
            face._smoothIdleLookY      += (face._idleLookY      - face._smoothIdleLookY)      * spd * 1.4
            face._smoothIdleSquint     += (face._idleSquint     - face._smoothIdleSquint)     * spd * 0.9
            face._smoothIdleYawn       += (face._idleYawn       - face._smoothIdleYawn)       * spd * 0.7
            face._smoothIdleMicroHappy += (face._idleMicroHappy - face._smoothIdleMicroHappy) * spd * 0.8

            // Наклон головы зависит от состояния
            var targetTilt = 0
            if (face.appState === 0)      targetTilt = 15 + Math.sin(Date.now() / 1000) * 3
            else if (face.appState === 1) targetTilt = 15 * (1.0 - face.mouthProgress)
            face._headTilt += (targetTilt - face._headTilt) * 0.08

            // Рот следует за взглядом на 30% — имитация поворота головы
            face._mouthShiftX = face._totalLookX * 0.30
            face._mouthShiftY = face._totalLookY * 0.18
        }
    }

    // ══════════════════════════════════════════════════════════════════════
    // IDLE-ПОВЕДЕНИЕ
    // ══════════════════════════════════════════════════════════════════════
    IdleBehavior {
        id: _idle
        face:   face
        active: face.appState >= 1
    }

    // Вызывается из IdleBehavior для быстрого моргания
    function _triggerBlink() { _blinkAnim.start() }

    // Публичный метод
    function quickBlink() { _blinkAnim.start() }

    // ══════════════════════════════════════════════════════════════════════
    // МОРГАНИЕ
    // ══════════════════════════════════════════════════════════════════════
    Timer {
        interval: 3800
        running:  face.appState >= 1 && !face._isBlinking &&
                  face.surprisedLevel < 0.5 && face.eyeState !== "closed"
        repeat:   true
        onTriggered: _blinkAnim.start()
    }

    SequentialAnimation {
        id: _blinkAnim
        running: false
        PropertyAction    { target: face; property: "_isBlinking"; value: true  }
        PropertyAnimation { target: face; property: "eyeState"; to: "closed"; duration: 55; easing.type: Easing.OutQuad }
        PauseAnimation    { duration: 75 }
        PropertyAnimation { target: face; property: "eyeState"; to: "";       duration: 55; easing.type: Easing.InQuad  }
        PropertyAction    { target: face; property: "_isBlinking"; value: false }
        ScriptAction      { script: face.faceBlinked() }
    }

    // ══════════════════════════════════════════════════════════════════════
    // ГЕОМЕТРИЯ
    // ══════════════════════════════════════════════════════════════════════
    opacity: opacityLevel
    Behavior on opacity { NumberAnimation { duration: 1500 } }

    Item {
        id: _faceGeometry
        anchors.fill: parent

        transform: [
            Translate {
                // Bop-анимация двигает лицо вертикально
                x: face._headTilt * 2
                y: face._headTilt * 1.5 + face._idleBopY
            },
            Rotation {
                origin.x: width  / 2
                origin.y: height / 2
                angle:    face._headTilt * 0.5
            }
        ]

        // ── ГЛАЗА ────────────────────────────────────────────────────────
        Eyes {
            id: _eyes
            anchors.fill: parent

            lookX:        face._totalLookX
            lookY:        face._totalLookY
            inertiaX:     face.inertiaX
            inertiaY:     face.inertiaY
            eyeSquint:    face._computedEyeSquint
            sleepOffset:  face.sleepOffset + face._headTilt * 0.5
            appState:     face.appState
            isBlinking:   face._isBlinking
            eyeState:     face.eyeState

            happyLevel:     face._effectiveHappy
            sadLevel:       face.sadLevel
            angryLevel:     face.angryLevel
            surprisedLevel: Math.min(1, face._effectiveSurprised + face._smoothIdleYawn * 0.3)
            afraidLevel:    face.afraidLevel
            disgustedLevel: face.disgustedLevel
            tiredLevel:     face.tiredLevel
            excitedLevel:   face.excitedLevel

            onEyesStateChanged: function(s) { face.faceEyesStateChanged(s) }
        }

        // ── РОТ ─────────────────────────────────────────────────────────
        // Рот смещается вслед за взглядом — эффект единого лица
        Item {
            anchors.fill: parent
            transform: Translate {
                x: face._mouthShiftX
                y: face._mouthShiftY
            }

            Mouth {
                id: _mouth
                anchors.fill: parent

                happyLevel:     face._effectiveHappy
                sadLevel:       face.sadLevel
                angryLevel:     face.angryLevel
                surprisedLevel: Math.min(1, face._effectiveSurprised + face._smoothIdleYawn * 0.85)
                afraidLevel:    face.afraidLevel
                disgustedLevel: face.disgustedLevel
                tiredLevel:     face.tiredLevel
                excitedLevel:   face.excitedLevel

                talking:    face.mouthTalking
                intensity:  face.mouthProgress
                color:      face.mouthColor
                mouthState: face.mouthState

                onEmotionChanged: function(e) { face.faceMouthEmotionChanged(e) }
            }
        }
    }

    // ── Локальное слежение за мышью ───────────────────────────────────────
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        enabled: face.appState >= 1

        onPositionChanged: {
            var cx   = width  / 2
            var cy   = height / 2
            var dx   = mouseX - cx
            var dy   = mouseY - cy
            var dist = Math.sqrt(dx*dx + dy*dy)
            if (dist > 0) {
                var maxOff = 8
                face.lookX = (dx / dist) * Math.min(maxOff, dist * 0.3)
                face.lookY = (dy / dist) * Math.min(maxOff, dist * 0.3)
            }
        }
        onExited: {
            face.lookX = 0
            face.lookY = 0
        }
    }
}
