// MascotConfig.qml
pragma Singleton
import QtQuick 2.15

QtObject {
    // ==================== СОСТОЯНИЯ ====================
    readonly property int stateSleeping: 0      // Спит
    readonly property int stateWaking: 1        // Просыпается
    readonly property int stateAwake: 2         // Бодрствует
    readonly property int stateThinking: 3      // Задумался
    readonly property int stateExcited: 4       // Взволнован
    readonly property int stateTired: 5         // Уставший
    readonly property int stateConfused: 6      // Смущен/озадачен
    readonly property int stateSad: 7           // Грустный
    readonly property int stateSick: 8          // Больной
    readonly property int stateCurious: 9       // Любопытный
    readonly property int stateMischievous: 10  // Озорной
    readonly property int stateShy: 11          // Застенчивый
    readonly property int stateProud: 12        // Гордый
    readonly property int stateBored: 13        // Скучающий

    // ==================== ЭМОЦИИ ====================
    readonly property string emotionNeutral: "neutral"
    readonly property string emotionHappy: "happy"
    readonly property string emotionSad: "sad"
    readonly property string emotionAngry: "angry"
    readonly property string emotionSurprised: "surprised"
    readonly property string emotionScared: "scared"
    readonly property string emotionSleepy: "sleepy"
    readonly property string emotionExcited: "excited"
    readonly property string emotionConfused: "confused"
    readonly property string emotionSick: "sick"
    readonly property string emotionCurious: "curious"
    readonly property string emotionMischievous: "mischievous"
    readonly property string emotionShy: "shy"
    readonly property string emotionProud: "proud"
    readonly property string emotionBored: "bored"
    readonly property string emotionLaughing: "laughing"
    readonly property string emotionCrying: "crying"
    readonly property string emotionLove: "love"
    readonly property string emotionDisgust: "disgust"
    readonly property string emotionTriumphant: "triumphant"

    // Размеры
    readonly property int defaultWidth: 250
    readonly property int defaultHeight: 250
    readonly property real defaultLookX: 0
    readonly property real defaultLookY: 0

    // Цвета
    readonly property real defaultHue: 0.6
    readonly property real happyHue: 0.12
    readonly property real sadHue: 0.6
    readonly property real angryHue: 0.02
    readonly property real surprisedHue: 0.08
    readonly property real scaredHue: 0.75
    readonly property real sleepyHue: 0.55
    readonly property real excitedHue: 0.1
    readonly property real confusedHue: 0.65
    readonly property real sickHue: 0.3
    readonly property real curiousHue: 0.58
    readonly property real mischievousHue: 0.05
    readonly property real shyHue: 0.9
    readonly property real proudHue: 0.15
    readonly property real boredHue: 0.5
    readonly property real laughingHue: 0.13
    readonly property real cryingHue: 0.6
    readonly property real loveHue: 0.95
    readonly property real disgustHue: 0.25
    readonly property real triumphantHue: 0.1



    // Параметры взгляда
    readonly property real maxLookOffset: 15
    readonly property real lookSpeed: 0.1
    readonly property real localLookSpeed: 0.5
    readonly property real globalLookSpeed: 0.1


    // Параметры инерции
    readonly property real eyeInertia: 0.1
    readonly property real mouthInertia: 0.15
    readonly property real inertiaReturnDuration: 100
    readonly property real mouthInertiaReturnDuration: 150

    // Параметры сна
    readonly property real sleepOffsetDefault: 15
    readonly property real sleepRockingAmplitude: 0.02
    readonly property real sleepRockingSpeed: 800
    readonly property real sleepRotationAmplitude: 2
    readonly property real sleepRotationSpeed: 500

    // Параметры молекулярной эфемерности
    readonly property real noiseIntensity: 0.04
    readonly property real pulseIntensity: 0.02
    readonly property real waveSpeed: 0.004
    readonly property real waveAmplitude: 0.025
    readonly property real waveCount: 4.5

    // Параметры анимаций
    readonly property int wakeUpDuration: 1200
    readonly property int mouthMoveInterval: 400
    readonly property int blinkInterval: 3000
    readonly property int quickBlinkDuration: 30

    // Параметры рта
    readonly property real mouthOpennessNeutral: 0.3
    readonly property real mouthOpennessHappy: 0.6
    readonly property real mouthOpennessExcited: 0.8
    readonly property real mouthOpennessSurprised: 0.9
    readonly property real mouthOpennessSad: 0.1
    readonly property real mouthOpennessAngry: 0.4
    readonly property real mouthOpennessSleepy: 0.1
    readonly property real mouthOpennessLaughing: 0.9
    readonly property real mouthOpennessBored: 0.2

    // Параметры глаз
    readonly property real eyeSquintNeutral: 0
    readonly property real eyeSquintHappy: 0.3
    readonly property real eyeSquintAngry: 0.7
    readonly property real eyeSquintSleepy: 0.5
    readonly property real eyeSquintThinking: 0.2
    readonly property real eyeSquintSuspicious: 0.4
    readonly property real eyeSquintLaughing: 0.6
    readonly property real eyeSquintSurprised: 0

    // Параметры частиц
    readonly property int auraParticleCount: 8
    readonly property int sleepParticleCount: 6

    // Получить эмоцию по состоянию
    function getEmotionForState(state) {
        switch(state) {
            case stateSleeping: return emotionSleepy
            case stateWaking: return emotionSleepy
            case stateAwake: return emotionNeutral
            case stateThinking: return emotionNeutral
            case stateExcited: return emotionExcited
            case stateTired: return emotionSleepy
            case stateConfused: return emotionConfused
            case stateSad: return emotionSad
            case stateSick: return emotionSick
            case stateCurious: return emotionCurious
            case stateMischievous: return emotionMischievous
            case stateShy: return emotionShy
            case stateProud: return emotionProud
            case stateBored: return emotionBored
            case stateAngry: return emotionAngry
            default: return emotionNeutral
        }
    }

    // Получить цвет по состоянию
    function getHueForState(state) {
        switch(state) {
            case stateSleeping: return sleepyHue
            case stateWaking: return sleepyHue
            case stateAwake: return defaultHue
            case stateThinking: return defaultHue
            case stateExcited: return excitedHue
            case stateTired: return sleepyHue
            case stateConfused: return confusedHue
            case stateSad: return sadHue
            case stateSick: return sickHue
            case stateCurious: return curiousHue
            case stateMischievous: return mischievousHue
            case stateShy: return shyHue
            case stateProud: return proudHue
            case stateBored: return boredHue
            case stateAngry: return angryHue
            default: return defaultHue
        }
    }

    // Получить открытость рта по состоянию
    function getMouthOpennessForState(state) {
        switch(state) {
            case stateSleeping: return mouthOpennessSleepy
            case stateWaking: return mouthOpennessSleepy
            case stateAwake: return mouthOpennessNeutral
            case stateThinking: return mouthOpennessNeutral
            case stateExcited: return mouthOpennessExcited
            case stateTired: return mouthOpennessSleepy
            case stateConfused: return mouthOpennessNeutral
            case stateSad: return mouthOpennessSad
            case stateSick: return mouthOpennessSad
            case stateCurious: return mouthOpennessNeutral
            case stateMischievous: return mouthOpennessHappy
            case stateShy: return mouthOpennessSad
            case stateProud: return mouthOpennessHappy
            case stateBored: return mouthOpennessBored
            case stateAngry: return mouthOpennessAngry
            default: return mouthOpennessNeutral
        }
    }

        // Получить прищур глаз по состоянию
    function getEyeSquintForState(state) {
        switch(state) {
            case stateSleeping: return eyeSquintSleepy
            case stateWaking: return eyeSquintSleepy
            case stateAwake: return eyeSquintNeutral
            case stateThinking: return eyeSquintThinking
            case stateExcited: return eyeSquintHappy
            case stateTired: return eyeSquintSleepy
            case stateConfused: return eyeSquintThinking
            case stateSad: return eyeSquintSleepy
            case stateSick: return eyeSquintSleepy
            case stateCurious: return eyeSquintThinking
            case stateMischievous: return eyeSquintSuspicious
            case stateShy: return eyeSquintNeutral
            case stateProud: return eyeSquintHappy
            case stateBored: return eyeSquintSleepy
            case stateAngry: return eyeSquintAngry
            default: return eyeSquintNeutral
        }
    }


        // ===== МЕТОДЫ ДЛЯ ЭМОЦИЙ =====

    // Получить цвет по эмоции
    function getHueForEmotion(emotion) {
        switch(emotion) {
            case emotionHappy: return happyHue
            case emotionSad: return sadHue
            case emotionAngry: return angryHue
            case emotionSurprised: return surprisedHue
            case emotionScared: return scaredHue
            case emotionSleepy: return sleepyHue
            case emotionExcited: return excitedHue
            case emotionConfused: return confusedHue
            case emotionSick: return sickHue
            case emotionCurious: return curiousHue
            case emotionMischievous: return mischievousHue
            case emotionShy: return shyHue
            case emotionProud: return proudHue
            case emotionBored: return boredHue
            case emotionLaughing: return laughingHue
            case emotionCrying: return cryingHue
            case emotionLove: return loveHue
            case emotionDisgust: return disgustHue
            case emotionTriumphant: return triumphantHue
            default: return defaultHue
        }
    }

    // Получить прищур глаз по эмоции
    function getEyeSquintForEmotion(emotion) {
        switch(emotion) {
            case emotionHappy: return eyeSquintHappy
            case emotionSad: return eyeSquintSleepy
            case emotionAngry: return eyeSquintAngry
            case emotionSurprised: return 0
            case emotionScared: return eyeSquintSurprised
            case emotionSleepy: return eyeSquintSleepy
            case emotionExcited: return eyeSquintHappy
            case emotionConfused: return eyeSquintThinking
            case emotionSick: return eyeSquintSleepy
            case emotionCurious: return eyeSquintThinking
            case emotionMischievous: return eyeSquintSuspicious
            case emotionShy: return eyeSquintNeutral
            case emotionProud: return eyeSquintHappy
            case emotionBored: return eyeSquintSleepy
            case emotionLaughing: return eyeSquintLaughing
            case emotionCrying: return eyeSquintSleepy
            case emotionLove: return eyeSquintHappy
            case emotionDisgust: return eyeSquintAngry
            case emotionTriumphant: return eyeSquintHappy
            default: return eyeSquintNeutral
        }
    }

        // Получить открытость рта по эмоции
    function getMouthOpennessForEmotion(emotion) {
        switch(emotion) {
            case emotionHappy: return mouthOpennessHappy
            case emotionSad: return mouthOpennessSad
            case emotionAngry: return mouthOpennessAngry
            case emotionSurprised: return mouthOpennessSurprised
            case emotionScared: return mouthOpennessSurprised
            case emotionSleepy: return mouthOpennessSleepy
            case emotionExcited: return mouthOpennessExcited
            case emotionConfused: return mouthOpennessNeutral
            case emotionSick: return mouthOpennessSad
            case emotionCurious: return mouthOpennessNeutral
            case emotionMischievous: return mouthOpennessHappy
            case emotionShy: return mouthOpennessSad
            case emotionProud: return mouthOpennessHappy
            case emotionBored: return mouthOpennessBored
            case emotionLaughing: return mouthOpennessLaughing
            case emotionCrying: return mouthOpennessSad
            case emotionLove: return mouthOpennessHappy
            case emotionDisgust: return mouthOpennessAngry
            case emotionTriumphant: return mouthOpennessHappy
            default: return mouthOpennessNeutral
        }
    }
}