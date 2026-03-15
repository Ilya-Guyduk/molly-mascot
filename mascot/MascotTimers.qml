// MascotTimers.qml
import QtQuick 2.15
import Mascot 1.0

Item {
    id: timers
    visible: false

    // Свойства для связи с родителем
    property var target: null
    property var visualContainer: null
    property var canvas: null
    property var face: null
    property var animations: null

    property bool globalMouseTracking: true
    property bool isAngry: false
    property int appState: Config.stateSleeping
    property real mouthProgress: 0

    // Сигналы - должны быть объявлены ДО их использования
    signal wakeUpCompleted()
    signal mouthPulseRequested(real targetValue)

    // Таймер глобального отслеживания мыши
    Timer {
        id: globalMouseTimer
        interval: 16
        running: timers.globalMouseTracking &&
                 timers.appState >= Config.stateAwake &&
                 !timers.isAngry
        repeat: true

        onTriggered: {
            if (typeof globalMouse !== 'undefined' && timers.target) {
                var cursorX = globalMouse.globalMouseX
                var cursorY = globalMouse.globalMouseY
                var windowObj = timers.target.Window.window

                if (windowObj) {
                    var windowX = windowObj.x
                    var windowY = windowObj.y
                    var windowWidth = windowObj.width
                    var windowHeight = windowObj.height

                    timers.target.windowCenter = Qt.point(
                        windowX + windowWidth / 2,
                        windowY + windowHeight / 2
                    )

                    var deltaX = cursorX - timers.target.windowCenter.x
                    var deltaY = cursorY - timers.target.windowCenter.y
                    var dist = Math.sqrt(deltaX*deltaX + deltaY*deltaY)

                    if (dist > 0) {
                        var targetX = (deltaX / dist) * Math.min(timers.target.maxGlobalLookOffset, dist * 0.1)
                        var targetY = (deltaY / dist) * Math.min(timers.target.maxGlobalLookOffset, dist * 0.1)

                        timers.target.lookX += (targetX - timers.target.lookX) * timers.target.globalLookSpeed
                        timers.target.lookY += (targetY - timers.target.lookY) * timers.target.globalLookSpeed
                        timers.target.mouthInertiaX = deltaX * 0.02
                        timers.target.mouthInertiaY = deltaY * 0.02
                    }
                }
            }
        }
    }

    // Таймер сна
    Timer {
        id: sleepTimer
        interval: 50
        running: timers.appState === Config.stateSleeping
        repeat: true

        onTriggered: {
            if (timers.visualContainer) {
                timers.visualContainer.scale = 0.98 + Math.sin(Date.now() / Config.sleepRockingSpeed) * Config.sleepRockingAmplitude
                timers.visualContainer.rotation = Math.sin(Date.now() / Config.sleepRotationSpeed) * Config.sleepRotationAmplitude
            }
        }
    }

    // Таймер пробуждения
    Timer {
        id: wakeTimer
        interval: Config.wakeUpDuration

        onTriggered: {
            if (timers.target) {
                timers.target.setEmotion(Config.emotionHappy)
                timers.wakeUpCompleted()
            }
        }
    }

    // Таймер движения рта
    Timer {
        id: mouthMoveTimer
        interval: Config.mouthMoveInterval
        running: false
        repeat: true

        onTriggered: {
            if (timers.target && timers.target.appState >= Config.stateAwake &&
                timers.mouthProgress >= 0.99 && !timers.isAngry) {
                var targetValue = 0.4 + Math.random() * 0.3
                timers.mouthPulseRequested(targetValue)  // Испускаем сигнал
            }
        }
    }

    // Таймер молекулярных флуктуаций
    Timer {
        id: molecularTimer
        interval: 16
        running: true
        repeat: true

        onTriggered: {
            if (timers.canvas) timers.canvas.requestPaint()
        }
    }

    // Функции управления таймерами
    function startSleepTimer() {
        sleepTimer.start()
    }

    function stopSleepTimer() {
        sleepTimer.stop()
    }

    function startWakeTimer() {
        wakeTimer.start()
    }

    function startMouthTimer() {
        mouthMoveTimer.start()
    }

    function stopMouthTimer() {
        mouthMoveTimer.stop()
    }

    function updateTrackingState(tracking, state, angry) {
        globalMouseTracking = tracking
        appState = state
        isAngry = angry
    }
}