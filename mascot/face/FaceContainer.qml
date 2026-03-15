// FaceContainer.qml
// Внутренний компонент. Обёртка вокруг Face.qml с добавлением
// частиц ауры/сна. Не использовать напрямую.

import QtQuick 2.15
import QtQuick.Particles 2.15
import "qrc:/mascot/config"
import "qrc:/mascot/face"

Item {
    id: faceContainer
    anchors.fill: parent

    // ─── Состояние и движение ──────────────────────────────────────────────
    property int    appState:      Config.stateSleeping
    property real   lookX:         0
    property real   lookY:         0
    property real   inertiaX:      0
    property real   inertiaY:      0
    property real   mouthInertiaX: 0
    property real   mouthInertiaY: 0
    property real   eyeSquint:     0
    property real   sleepOffset:   0
    property real   mouthProgress: 0

    // ─── Эмоции (0.0 – 1.0) ───────────────────────────────────────────────
    property real happyLevel:     0
    property real sadLevel:       0
    property real angryLevel:     0
    property real surprisedLevel: 0
    property real afraidLevel:    0
    property real disgustedLevel: 0
    property real excitedLevel:   0
    property real tiredLevel:     0

    // ─── Внешний вид ──────────────────────────────────────────────────────
    property color  baseColor:   Qt.hsla(Config.defaultHue, 0.7, 0.5, 0.8)
    property color  mouthColor:  "#AAAAAA"
    property bool   mouthTalking: false

    // ─── Публичный метод ──────────────────────────────────────────────────
    function quickBlink() { _face.quickBlink() }

    // ─── Лицо ─────────────────────────────────────────────────────────────
    Face {
        id: _face
        anchors.fill: parent
        z: 2

        appState:      faceContainer.appState
        lookX:         faceContainer.lookX
        lookY:         faceContainer.lookY
        inertiaX:      faceContainer.inertiaX
        inertiaY:      faceContainer.inertiaY
        mouthInertiaX: faceContainer.mouthInertiaX
        mouthInertiaY: faceContainer.mouthInertiaY
        eyeSquint:     faceContainer.eyeSquint
        sleepOffset:   faceContainer.sleepOffset
        mouthProgress: faceContainer.mouthProgress

        happyLevel:     faceContainer.happyLevel
        sadLevel:       faceContainer.sadLevel
        angryLevel:     faceContainer.angryLevel
        surprisedLevel: faceContainer.surprisedLevel
        afraidLevel:    faceContainer.afraidLevel
        disgustedLevel: faceContainer.disgustedLevel
        excitedLevel:   faceContainer.excitedLevel
        tiredLevel:     faceContainer.tiredLevel

        mouthColor:   faceContainer.mouthColor
        mouthTalking: faceContainer.mouthTalking

        // eyeState управляется только состоянием сна — не передаём снаружи
        eyeState: faceContainer.appState === Config.stateSleeping ? "sleepy" : ""
        opacityLevel: faceContainer.appState >= Config.stateAwake ? 1.0 : 0.8
    }

    // ─── Частицы ауры (активное состояние) ────────────────────────────────
    ParticleSystem { id: _auraPs }
    Emitter {
        anchors.centerIn: parent
        system:       _auraPs
        emitRate:     faceContainer.appState >= Config.stateAwake ? Config.auraParticleCount : 3
        lifeSpan:     2000
        size:         3
        sizeVariation: 1
        endSize:      0
        z: 3
        velocity:     AngleDirection { magnitude: 4; magnitudeVariation: 2; angleVariation: 360 }
        acceleration: AngleDirection { magnitude: 1; angleVariation: 360 }
    }

    // ─── Частицы сна (Zzz) ────────────────────────────────────────────────
    ParticleSystem { id: _snorePs }
    Emitter {
        anchors.centerIn: parent
        system:   _snorePs
        emitRate: faceContainer.appState === Config.stateSleeping ? Config.sleepParticleCount : 0
        lifeSpan:     2500
        size:         6
        endSize:      0
        z: 3
        velocity:     AngleDirection { magnitude: 10; angle: -90; angleVariation: 15 }
        acceleration: AngleDirection { magnitude: 3;  angle: -90 }
    }
}
