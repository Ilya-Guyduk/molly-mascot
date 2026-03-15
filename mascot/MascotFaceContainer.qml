// MascotFaceContainer.qml
import QtQuick 2.15
import QtQuick.Particles 2.15
import Mascot 1.0
import "qrc:/mascot/face"

Item {
    id: faceContainer
    anchors.fill: parent

    // Свойства для связи с родителем
    property int appState: Config.stateSleeping
    property real lookX: 0
    property real lookY: 0
    property real inertiaX: 0
    property real inertiaY: 0
    property real mouthInertiaX: 0
    property real mouthInertiaY: 0
    property real eyeSquint: 0
    property real sleepOffset: 0
    property bool isAngry: false
    property string mouthEmotion: Config.emotionNeutral
    property real mouthOpenness: 0
    property real mouthProgress: 0
    property color baseColor: Qt.hsla(Config.defaultHue, 0.7, 0.5, 0.8)

    // Свойство eyeState для передачи в Face
    property string eyeState: appState === Config.stateSleeping ? "sleepy" :
                              (isAngry ? "angry" :
                              (mouthEmotion === Config.emotionSurprised ? "surprised" : "normal"))

    // Сигналы - УНИКАЛЬНЫЕ ИМЕНА, не конфликтующие со свойствами
    signal faceEyesStateChanged(string newState)
    signal faceMouthEmotionChanged(string newEmotion)
    signal faceBlinked()

    // Лицо
    Face {
        id: face
        anchors.fill: parent
        z: 2

        appState: faceContainer.appState
        lookX: faceContainer.lookX
        lookY: faceContainer.lookY
        inertiaX: faceContainer.inertiaX
        inertiaY: faceContainer.inertiaY
        mouthInertiaX: faceContainer.mouthInertiaX
        mouthInertiaY: faceContainer.mouthInertiaY
        eyeSquint: faceContainer.eyeSquint
        sleepOffset: faceContainer.sleepOffset
        isAngry: faceContainer.isAngry
        mouthEmotion: faceContainer.mouthEmotion
        mouthOpenness: faceContainer.mouthOpenness
        mouthProgress: faceContainer.mouthProgress
        opacityLevel: faceContainer.appState >= Config.stateAwake ? 1 : 0.8
        eyeState: faceContainer.eyeState

        // Используем function для обработчиков сигналов
        onFaceEyesStateChanged: function(newState) {
            faceContainer.faceEyesStateChanged(newState)
        }

        onFaceMouthEmotionChanged: function(newEmotion) {
            faceContainer.faceMouthEmotionChanged(newEmotion)
        }

        onFaceBlinked: function() {
            faceContainer.faceBlinked()
        }
    }

    // Частицы ауры
    ParticleSystem { id: auraPs }
    Emitter {
        anchors.centerIn: parent
        system: auraPs
        emitRate: faceContainer.appState >= Config.stateAwake ? Config.auraParticleCount : 3
        lifeSpan: 2000
        size: 3
        sizeVariation: 1
        endSize: 0
        z: 3
        velocity: AngleDirection {
            magnitude: 4
            magnitudeVariation: 2
            angleVariation: 360
        }
        acceleration: AngleDirection {
            magnitude: 1
            angleVariation: 360
        }
    }
    ImageParticle {
        system: auraPs
        source: "qrc:///qt-project.org/imports/QtQuick/Particles/particle.png"
        color: Qt.lighter(faceContainer.baseColor, 1.2)
        alpha: 0.15
        alphaVariation: 0.05
    }

    // Частицы храпа
    ParticleSystem { id: snorePs }
    Emitter {
        anchors.centerIn: parent
        system: snorePs
        emitRate: faceContainer.appState === Config.stateSleeping ? Config.sleepParticleCount : 0
        lifeSpan: 2500
        size: 6
        endSize: 0
        z: 3
        velocity: AngleDirection {
            magnitude: 10
            angle: -90
            angleVariation: 15
        }
        acceleration: AngleDirection {
            magnitude: 3
            angle: -90
        }
    }
    ImageParticle {
        system: snorePs
        source: "qrc:///qt-project.org/imports/QtQuick/Particles/particle.png"
        color: Config.auraColorNeutral
        alpha: 0.2
    }

    // Функция для быстрого моргания
    function quickBlink() {
        face.quickBlink()
    }
}