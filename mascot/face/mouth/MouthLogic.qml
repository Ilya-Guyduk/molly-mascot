// mouth/MouthLogic.qml
import QtQuick 2.15

QtObject {
    id: logic

    // Входные параметры
    property real happy: 0
    property real sad: 0
    property real angry: 0
    property real surprised: 0
    property real afraid: 0
    property real disgusted: 0
    property real tired: 0
    property var customShape: null
    property real intensity: 1.0
    property real width: 100
    property real height: 100

    // Параметры анимации
    property real transitionSpeed: 0.15

    // Целевые параметры
    property var targetParams: ({type: "line", width: 0.3, height: 0.02, yOffset: 0.55, curvature: 0, openness: 0.1})

    // Текущие анимированные параметры
    property var currentParams: ({
        type: "line",
        width: 0.3,
        height: 0.02,
        yOffset: 0.55,
        curvature: 0,
        openness: 0.1,
        animWidth: 30,
        animHeight: 2,
        animYOffset: 0.55,
        animCurvature: 0,
        animOpenness: 0.1
    })

    property string currentEmotion: "neutral"
    property string targetEmotion: "neutral"

    // Сигналы
    signal emotionChanged(string emotion)
    signal paramsChanged()

    // Таймер для плавной интерполяции
    property Timer animationTimer: Timer {
        interval: 16
        running: true
        repeat: true
        onTriggered: logic.interpolateParams()
    }

    // Нормализованные значения эмоций с учетом интенсивности
    function normalized(value) {
        return Math.min(1, Math.max(0, value * intensity))
    }

    // Определяем целевую эмоцию на основе значений
    function updateTargetEmotion() {
        if (customShape) {
            if (targetEmotion !== "custom") {
                targetEmotion = "custom"
                emotionChanged(targetEmotion)
            }
            return
        }

        var emotions = [
            {name: "angry", value: angry},
            {name: "surprised", value: surprised},
            {name: "afraid", value: afraid},
            {name: "happy", value: happy},
            {name: "sad", value: sad},
            {name: "disgusted", value: disgusted},
            {name: "tired", value: tired}
        ]

        var maxEmotion = {value: 0}
        for (var i = 0; i < emotions.length; i++) {
            if (emotions[i].value > maxEmotion.value) {
                maxEmotion = emotions[i]
            }
        }

        var newEmotion = maxEmotion.value > 0.1 ? maxEmotion.name : "neutral"

        if (newEmotion !== targetEmotion) {
            targetEmotion = newEmotion
            emotionChanged(targetEmotion)
        }
    }

    // Параметры рта для разных эмоций
    function getShapeParams(emotion) {
        var params = {
            type: "line",
            width: 0.3,
            height: 0.02,
            yOffset: 0.55,
            curvature: 0,
            openness: 0.1
        }

        switch(emotion) {
            case "happy":
                params.type = "smile"
                params.width = 0.4 + normalized(happy) * 0.2
                params.curvature = 0.3 + normalized(happy) * 0.2
                params.openness = 0.1 + normalized(happy) * 0.1
                break

            case "sad":
                params.type = "frown"
                params.width = 0.35
                params.curvature = -0.2 - normalized(sad) * 0.2
                params.yOffset = 0.55 + normalized(sad) * 0.02
                break

            case "angry":
                params.type = "scowl"
                params.width = 0.3
                params.curvature = -0.1 - normalized(angry) * 0.2
                params.height = 0.03
                break

            case "surprised":
                params.type = "circle"
                params.width = 0.15 + normalized(surprised) * 0.1
                params.height = params.width
                params.openness = 0.8
                break

            case "afraid":
                params.type = "circle"
                params.width = 0.2
                params.height = 0.2
                params.openness = 0.6
                break

            case "disgusted":
                params.type = "curled"
                params.width = 0.3
                params.curvature = 0.1
                params.yOffset = 0.56
                break

            case "tired":
                params.type = "line"
                params.width = 0.2
                params.height = 0.01
                params.yOffset = 0.58
                break

            case "neutral":
                params.type = "line"
                params.width = 0.3
                params.height = 0.02
                params.curvature = 0
                params.yOffset = 0.55
                break
        }

        return params
    }

    // Обновление целевых параметров
    function updateTargetParams() {
        updateTargetEmotion()

        if (customShape) {
            targetParams = customShape
        } else {
            targetParams = getShapeParams(targetEmotion)
        }

        // Конвертируем относительные размеры в абсолютные для целевых параметров
        targetParams.animWidth = targetParams.width * width
        targetParams.animHeight = targetParams.height * height
        targetParams.animYOffset = targetParams.yOffset
        targetParams.animCurvature = targetParams.curvature
        targetParams.animOpenness = targetParams.openness
    }

    // Плавная интерполяция между текущими и целевыми параметрами
    function interpolateParams() {
        var changed = false

        // Интерполяция числовых параметров
        var properties = ["width", "height", "yOffset", "curvature", "openness",
                         "animWidth", "animHeight", "animYOffset", "animCurvature", "animOpenness"]

        for (var i = 0; i < properties.length; i++) {
            var prop = properties[i]
            if (Math.abs(currentParams[prop] - targetParams[prop]) > 0.001) {
                currentParams[prop] += (targetParams[prop] - currentParams[prop]) * transitionSpeed
                changed = true
            } else {
                currentParams[prop] = targetParams[prop]
            }
        }

        // Интерполяция типа
        if (currentParams.type !== targetParams.type) {
            var numericDiff = 0
            numericDiff += Math.abs(currentParams.width - targetParams.width)
            numericDiff += Math.abs(currentParams.height - targetParams.height)
            numericDiff += Math.abs(currentParams.yOffset - targetParams.yOffset)

            if (numericDiff < 0.1) {
                currentParams.type = targetParams.type
                changed = true
            }
        }

        if (changed) {
            paramsChanged()
        }
    }

    function updateDimensions(w, h) {
        width = w
        height = h
        updateTargetParams()
    }

    // Следим за изменениями через свойства (не функции)
    onHappyChanged: updateTargetParams()
    onSadChanged: updateTargetParams()
    onAngryChanged: updateTargetParams()
    onSurprisedChanged: updateTargetParams()
    onAfraidChanged: updateTargetParams()
    onDisgustedChanged: updateTargetParams()
    onTiredChanged: updateTargetParams()
    onCustomShapeChanged: updateTargetParams()
    onIntensityChanged: updateTargetParams()

    Component.onCompleted: {
        updateTargetParams()
        // Инициализируем текущие параметры как целевые
        for (var prop in targetParams) {
            if (currentParams.hasOwnProperty(prop)) {
                currentParams[prop] = targetParams[prop]
            }
        }
    }
}