// VisualContainer.qml
// Внутренний компонент. Содержит тело (BodyCanvas) и лицо (FaceContainer).

import QtQuick 2.15
import "qrc:/mascot/body"
import "qrc:/mascot/face"
import "qrc:/mascot/config"

Item {
    id: visualContainer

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
    property color  baseColor:    Qt.hsla(Config.defaultHue, 0.7, 0.5, 0.8)
    property real   hueValue:     Config.defaultHue
    property color  mouthColor:   "#AAAAAA"
    property bool   mouthTalking: false

    // ─── Прямой доступ к FaceContainer (для quickBlink из Mascot) ─────────
    property alias faceContainer: faceContainer

    // ─── Тело ─────────────────────────────────────────────────────────────
    BodyCanvas {
        id: canvas
        anchors.fill: parent
        z: 1

        baseColor:    visualContainer.baseColor
        appState:     visualContainer.appState
        angryLevel:   visualContainer.angryLevel
        excitedLevel: visualContainer.excitedLevel
        tiredLevel:   visualContainer.tiredLevel
        happyLevel:   visualContainer.happyLevel
    }

    // ─── Лицо ─────────────────────────────────────────────────────────────
    FaceContainer {
        id: faceContainer
        anchors.fill: parent
        z: 2

        appState:      visualContainer.appState
        lookX:         visualContainer.lookX
        lookY:         visualContainer.lookY
        inertiaX:      visualContainer.inertiaX
        inertiaY:      visualContainer.inertiaY
        mouthInertiaX: visualContainer.mouthInertiaX
        mouthInertiaY: visualContainer.mouthInertiaY
        eyeSquint:     visualContainer.eyeSquint
        sleepOffset:   visualContainer.sleepOffset
        mouthProgress: visualContainer.mouthProgress

        happyLevel:     visualContainer.happyLevel
        sadLevel:       visualContainer.sadLevel
        angryLevel:     visualContainer.angryLevel
        surprisedLevel: visualContainer.surprisedLevel
        afraidLevel:    visualContainer.afraidLevel
        disgustedLevel: visualContainer.disgustedLevel
        excitedLevel:   visualContainer.excitedLevel
        tiredLevel:     visualContainer.tiredLevel

        mouthColor:   visualContainer.mouthColor
        mouthTalking: visualContainer.mouthTalking
        baseColor:    visualContainer.baseColor
    }
}
