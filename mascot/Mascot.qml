// Mascot.qml
// Главный компонент маскота. Единственная точка входа для пользователя.
//
// МИНИМАЛЬНЫЙ ПРИМЕР ИСПОЛЬЗОВАНИЯ:
//   Mascot {
//       width: 250; height: 250
//       happyLevel: 1.0
//   }
//
// УПРАВЛЕНИЕ СОСТОЯНИЕМ:
//   mascot.setState(Config.stateSleeping)   // спит
//   mascot.setState(Config.stateWaking)     // просыпается
//   mascot.setState(Config.stateAwake)      // активен
//
// УПРАВЛЕНИЕ ЭМОЦИЯМИ (плавные значения 0.0–1.0):
//   mascot.happyLevel = 0.8
//   mascot.angryLevel = 1.0
//
// ПРЕСЕТЫ ЭМОЦИЙ (удобные методы):
//   mascot.setHappy()
//   mascot.setSad()
//   mascot.setAngry()
//   mascot.setSurprised()
//   mascot.setScared()
//   mascot.setExcited()
//   mascot.setTired()
//   mascot.setNeutral()
//   mascot.setEmotion({ happy: 0.8, excited: 0.4 })  // произвольный микс

import QtQuick 2.15
import Qt5Compat.GraphicalEffects
import "qrc:/mascot"
import "qrc:/mascot/config"

Item {
    id: root

    // ─── Размеры по умолчанию ──────────────────────────────────────────────
    width:  Config.defaultWidth
    height: Config.defaultHeight

    // ─── ПУБЛИЧНЫЙ API: Состояние ──────────────────────────────────────────
    // Текущее состояние маскота (sleeping / waking / awake)
    property int appState: Config.stateSleeping

    // ─── ПУБЛИЧНЫЙ API: Эмоции (0.0 – 1.0) ───────────────────────────────
    // Все эмоции плавно влияют на глаза и рот одновременно.
    // Можно задавать несколько сразу — маскот отобразит смешанное выражение.
    property real happyLevel:     0
    property real sadLevel:       0
    property real angryLevel:     0
    property real surprisedLevel: 0
    property real afraidLevel:    0
    property real disgustedLevel: 0
    property real excitedLevel:   0
    property real tiredLevel:     0

    // ─── ПУБЛИЧНЫЙ API: Визуальные параметры ──────────────────────────────
    property color mouthColor:    "#AAAAAA"   // цвет рта
    property bool  mouthTalking:  false        // анимация разговора
    property bool  showGlow:      true         // свечение вокруг тела
    property real  lookX:         0            // направление взгляда X (−15…+15)
    property real  lookY:         0            // направление взгляда Y (−15…+15)
    property bool  globalMouseTracking: true   // следить за курсором глобально

    // ─── ПУБЛИЧНЫЕ СИГНАЛЫ ────────────────────────────────────────────────
    signal mascotClicked()
    signal mascotPressed()
    signal mascotReleased()
    signal mascotStateChanged(int newState)

    // ─── ВНУТРЕННИЕ СВОЙСТВА ──────────────────────────────────────────────
    property real _hueValue:      Config.getHueForState(appState)
    property real _eyeSquint:     0
    property real _sleepOffset:   Config.sleepOffsetDefault
    property real _inertiaX:      0
    property real _inertiaY:      0
    property real _mouthInertiaX: 0
    property real _mouthInertiaY: 0
    property real _mouthProgress: 0

    readonly property color _baseColor: Qt.hsla(_hueValue, 0.7, 0.5, 0.8)

    // ─── ПУБЛИЧНЫЕ МЕТОДЫ: Управление состоянием ─────────────────────────

    // Устанавливает глобальное состояние маскота.
    // Используй константы Config.stateSleeping / stateWaking / stateAwake.
    function setState(newState) {
        if (typeof newState !== 'number' || appState === newState) return

        var prevState = appState
        appState = newState

        switch (newState) {
            case Config.stateSleeping:
                _mouthProgress = 0
                globalMouseTracking = false
                _sleepOffset = Config.sleepOffsetDefault
                break

            case Config.stateWaking:
                if (prevState === Config.stateSleeping) {
                    _startWakeUp()
                }
                break

            case Config.stateAwake:
                if (prevState === Config.stateSleeping) {
                    setState(Config.stateWaking)
                    return
                }
                _mouthProgress = 1.0
                globalMouseTracking = true
                break

            default:
                _mouthProgress = 1.0
                break
        }

        mascotStateChanged(newState)
    }

    // ─── ПУБЛИЧНЫЕ МЕТОДЫ: Пресеты эмоций ────────────────────────────────

    // Нейтральное выражение — сброс всех эмоций
    function setNeutral() {
        setEmotion({})
    }

    function setHappy(intensity) {
        var i = (intensity !== undefined) ? intensity : 1.0
        setEmotion({ happy: i, excited: i * 0.2 })
    }

    function setSad(intensity) {
        var i = (intensity !== undefined) ? intensity : 1.0
        setEmotion({ sad: i, tired: i * 0.3 })
    }

    function setAngry(intensity) {
        var i = (intensity !== undefined) ? intensity : 1.0
        setEmotion({ angry: i })
    }

    function setSurprised(intensity) {
        var i = (intensity !== undefined) ? intensity : 1.0
        setEmotion({ surprised: i, excited: i * 0.2 })
    }

    function setScared(intensity) {
        var i = (intensity !== undefined) ? intensity : 1.0
        setEmotion({ afraid: i, surprised: i * 0.4 })
    }

    function setExcited(intensity) {
        var i = (intensity !== undefined) ? intensity : 1.0
        setEmotion({ excited: i, happy: i * 0.5 })
    }

    function setTired(intensity) {
        var i = (intensity !== undefined) ? intensity : 1.0
        setEmotion({ tired: i, sad: i * 0.2 })
    }

    function setDisgusted(intensity) {
        var i = (intensity !== undefined) ? intensity : 1.0
        setEmotion({ disgusted: i })
    }

    // Произвольный микс эмоций.
    // Пример: setEmotion({ happy: 0.8, excited: 0.4 })
    // Незаданные эмоции сбрасываются в 0.
    function setEmotion(emotions) {
        happyLevel     = _clamp(emotions.happy     || 0)
        sadLevel       = _clamp(emotions.sad       || 0)
        angryLevel     = _clamp(emotions.angry     || 0)
        surprisedLevel = _clamp(emotions.surprised || 0)
        afraidLevel    = _clamp(emotions.afraid    || 0)
        disgustedLevel = _clamp(emotions.disgusted || 0)
        excitedLevel   = _clamp(emotions.excited   || 0)
        tiredLevel     = _clamp(emotions.tired     || 0)
    }

    // ─── ПУБЛИЧНЫЕ МЕТОДЫ: Эффекты ────────────────────────────────────────

    // Быстрое моргание
    function quickBlink() {
        _visualContainer.faceContainer.quickBlink()
    }

    // ─── ВНУТРЕННИЕ МЕТОДЫ ────────────────────────────────────────────────

    function _clamp(v) { return Math.max(0, Math.min(1, v)) }

    function _startWakeUp() {
        _sleepTimer.stop()
        _wakeProgressAnim.start()
        _sleepOffsetAnim.start()
        globalMouseTracking = true
        _wakeCompleteTimer.start()
    }

    // ─── ВИЗУАЛЬНЫЙ КОНТЕЙНЕР ─────────────────────────────────────────────
    VisualContainer {
        id: _visualContainer
        anchors.centerIn: parent
        width:  parent.width
        height: parent.height

        appState:      root.appState
        lookX:         root.lookX
        lookY:         root.lookY
        inertiaX:      root._inertiaX
        inertiaY:      root._inertiaY
        mouthInertiaX: root._mouthInertiaX
        mouthInertiaY: root._mouthInertiaY
        eyeSquint:     root._eyeSquint
        sleepOffset:   root._sleepOffset
        mouthProgress: root._mouthProgress
        baseColor:     root._baseColor
        hueValue:      root._hueValue

        // Эмоции пробрасываем напрямую
        happyLevel:     root.happyLevel
        sadLevel:       root.sadLevel
        angryLevel:     root.angryLevel
        surprisedLevel: root.surprisedLevel
        afraidLevel:    root.afraidLevel
        disgustedLevel: root.disgustedLevel
        excitedLevel:   root.excitedLevel
        tiredLevel:     root.tiredLevel

        mouthColor:   root.mouthColor
        mouthTalking: root.mouthTalking

        Behavior on scale    { NumberAnimation { duration: 500; easing.type: Easing.InOutQuad } }
        Behavior on rotation { NumberAnimation { duration: 500; easing.type: Easing.InOutQuad } }
    }

    // ─── СВЕЧЕНИЕ ─────────────────────────────────────────────────────────
    FastBlur {
        anchors.fill: _visualContainer
        source:       _visualContainer
        radius:       24
        transparentBorder: true
        z: 0
        opacity: root.showGlow
                 ? (root.appState === Config.stateSleeping ? 0.2 : 0.4)
                 : 0
        visible: root.showGlow
        Behavior on opacity { NumberAnimation { duration: 1000; easing.type: Easing.InOutQuad } }
    }

    // ─── МЫШЬ (локальная) ─────────────────────────────────────────────────
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true

        onClicked:  { root.mascotClicked();  _visualContainer.faceContainer.quickBlink() }
        onPressed:  { root.mascotPressed();  _visualContainer.faceContainer.quickBlink(); root.globalMouseTracking = false }
        onReleased: { root.mascotReleased(); root.globalMouseTracking = true }

        onPositionChanged: {
            if (pressed) {
                var dx = mouseX - width / 2
                var dy = mouseY - height / 2
                root._inertiaX      = dx * Config.eyeInertia
                root._inertiaY      = dy * Config.eyeInertia
                root._mouthInertiaX = dx * Config.mouthInertia
                root._mouthInertiaY = dy * Config.mouthInertia
            }
        }

        onExited: {
            root.lookX = 0
            root.lookY = 0
        }
    }

    // ─── ГЛОБАЛЬНОЕ СЛЕЖЕНИЕ ЗА МЫШЬЮ ────────────────────────────────────
    Timer {
        id: _globalMouseTimer
        interval: 16
        running:  root.globalMouseTracking &&
                  root.appState >= Config.stateAwake
        repeat:   true
        onTriggered: {
            if (typeof globalMouse === 'undefined') return
            var win = root.Window.window
            if (!win) return
            var cx = win.x + win.width  / 2
            var cy = win.y + win.height / 2
            var dx = globalMouse.globalMouseX - cx
            var dy = globalMouse.globalMouseY - cy
            var dist = Math.sqrt(dx*dx + dy*dy)
            if (dist > 0) {
                var maxOff = Config.maxLookOffset
                var tx = (dx / dist) * Math.min(maxOff, dist * 0.1)
                var ty = (dy / dist) * Math.min(maxOff, dist * 0.1)
                root.lookX += (tx - root.lookX) * Config.globalLookSpeed
                root.lookY += (ty - root.lookY) * Config.globalLookSpeed
            }
        }
    }

    // ─── АНИМАЦИЯ СНА (покачивание) ───────────────────────────────────────
    Timer {
        id: _sleepTimer
        interval: 50
        running:  root.appState === Config.stateSleeping
        repeat:   true
        onTriggered: {
            _visualContainer.scale    = 0.98 + Math.sin(Date.now() / Config.sleepRockingSpeed)  * Config.sleepRockingAmplitude
            _visualContainer.rotation = Math.sin(Date.now() / Config.sleepRotationSpeed) * Config.sleepRotationAmplitude
        }
    }

    // ─── АНИМАЦИЯ ПРОБУЖДЕНИЯ ─────────────────────────────────────────────
    PropertyAnimation {
        id: _wakeProgressAnim
        target:   root
        property: "_mouthProgress"
        from: 0; to: 1
        duration: Config.wakeUpDuration
        easing.type: Easing.OutCubic
    }

    PropertyAnimation {
        id: _sleepOffsetAnim
        target:   root
        property: "_sleepOffset"
        to: 0
        duration: Config.wakeUpDuration
        easing.type: Easing.OutBack
    }

    // Завершение пробуждения → переключаем в awake
    Timer {
        id: _wakeCompleteTimer
        interval: Config.wakeUpDuration
        onTriggered: {
            if (root.appState === Config.stateWaking) {
                root.appState = Config.stateAwake
                root.mascotStateChanged(Config.stateAwake)
            }
        }
    }

    // ─── ИНИЦИАЛИЗАЦИЯ ────────────────────────────────────────────────────
    Component.onCompleted: {
        setState(Config.stateSleeping)
    }
}
