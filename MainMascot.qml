import QtQuick 2.15
import Qt5Compat.GraphicalEffects
import QtQuick.Particles 2.15

Item {
    id: mainMascot
    width: 250
    height: 250

    property int appState: 0
    property color glowColor: Qt.hsla(hueValue, 0.7, 0.5, 0.8)
    property real lookX: 0
    property real lookY: 0
    property real hueValue: 0.6
    property real sleepOffset: 15 // Смещение глаз и рта вниз во сне
    property real mouthOpenness: 0.5 // Степень открытия рта (0-1)
    property real mouthTarget: 0.5 // Целевое значение для плавности
    property real mouthProgress: 0.0 // Прогресс трансформации от сна к бодрствованию (0-1)

    function animateWakeUp() {
        // Останавливаем анимацию сна
        sleepTimer.stop()

        // Плавно поднимаем глаза и рот в нормальное положение
        sleepOffsetAnim.to = 0
        sleepOffsetAnim.start()

        // Плавно открываем глаза (скрываем линии, показываем глазные яблоки)
        leftEyeCloseAnim.to = 0
        leftEyeCloseAnim.start()
        rightEyeCloseAnim.to = 0
        rightEyeCloseAnim.start()

        // Плавно показываем глазные яблоки
        leftEyeAnim.to = 1
        leftEyeAnim.start()
        rightEyeAnim.to = 1
        rightEyeAnim.start()

        // Плавная трансформация рта
        mouthProgressAnim.to = 1
        mouthProgressAnim.start()
    }

    Timer {
        id: wakeTimer
        interval: 1200
        onTriggered: {
            mouthCanvas.emotion = "happy"
            // Запускаем естественное движение рта
            mouthMoveTimer.start()
        }
    }

    // Таймер для естественного движения рта
    Timer {
        id: mouthMoveTimer
        interval: 400
        running: false
        repeat: true
        onTriggered: {
            if (mainMascot.appState >= 2 && mouthProgress >= 0.99) {
                // Случайное изменение целевого значения (ограниченное)
                mouthTarget = 0.4 + Math.random() * 0.3
                mouthOpennessAnim.to = mouthTarget
                mouthOpennessAnim.start()
            }
        }
    }

    // Анимация прогресса пробуждения
    PropertyAnimation {
        id: mouthProgressAnim
        target: mainMascot
        property: "mouthProgress"
        from: 0
        to: 1
        duration: 1200
        easing.type: Easing.OutCubic
        onStopped: {
            // Устанавливаем emotion сразу после завершения анимации
            mouthCanvas.emotion = "happy"
            wakeTimer.start()
        }
    }

    // Анимация для плавного изменения открытости рта
    PropertyAnimation {
        id: mouthOpennessAnim
        target: mainMascot
        property: "mouthOpenness"
        duration: 600
        easing.type: Easing.InOutSine
        onStopped: {
            mouthCanvas.requestPaint()
        }
    }

    // Анимации для плавных переходов
    PropertyAnimation {
        id: sleepOffsetAnim
        target: mainMascot
        property: "sleepOffset"
        duration: 800
        easing.type: Easing.OutBack
    }

    PropertyAnimation {
        id: leftEyeCloseAnim
        target: leftEyeClose
        property: "opacity"
        duration: 600
        easing.type: Easing.OutQuad
    }

    PropertyAnimation {
        id: rightEyeCloseAnim
        target: rightEyeClose
        property: "opacity"
        duration: 600
        easing.type: Easing.OutQuad
    }

    PropertyAnimation {
        id: leftEyeAnim
        target: leftEye
        property: "opacity"
        duration: 600
        easing.type: Easing.OutQuad
    }

    PropertyAnimation {
        id: rightEyeAnim
        target: rightEye
        property: "opacity"
        duration: 600
        easing.type: Easing.OutQuad
    }

    Rectangle {
        id: glowCore
        width: parent.width
        height: parent.height
        anchors.centerIn: parent
        radius: width / 2
        color: mainMascot.appState === 0 ? Qt.hsla(0.6, 0.5, 0.3, 0.8) : mainMascot.glowColor
        opacity: mainMascot.appState === 0 ? 0.5 : 0.9
        scale: 1.0

        Behavior on color { ColorAnimation { duration: 2000 } }
        Behavior on opacity { NumberAnimation { duration: 2000 } }

        SequentialAnimation on color {
            loops: Animation.Infinite
            running: mainMascot.appState >= 2
            ColorAnimation { from: Qt.hsla(0.5, 0.7, 0.5, 0.9); to: Qt.hsla(0.7, 0.7, 0.5, 0.9); duration: 8000; easing.type: Easing.InOutQuad }
            ColorAnimation { from: Qt.hsla(0.7, 0.7, 0.5, 0.9); to: Qt.hsla(0.5, 0.7, 0.5, 0.9); duration: 8000; easing.type: Easing.InOutQuad }
        }

        SequentialAnimation on scale {
            loops: Animation.Infinite
            running: mainMascot.appState >= 1
            NumberAnimation { from: 0.97; to: 1.03; duration: 5000; easing.type: Easing.InOutQuad }
            NumberAnimation { from: 1.03; to: 0.97; duration: 5000; easing.type: Easing.InOutQuad }
        }

        // Искры
        ParticleSystem { id: mainPs }
        Emitter {
            anchors.centerIn: parent
            system: mainPs
            emitRate: mainMascot.appState === 0 ? 15 : (mainMascot.appState === 2 ? 10 : 5)
            lifeSpan: 1000
            size: mainMascot.appState === 0 ? 2 : 4
            endSize: 0
            velocity: AngleDirection { magnitude: mainMascot.appState === 0 ? 20 : 40; angleVariation: 360 }
        }
        ImageParticle {
            system: mainPs
            source: "qrc:///qt-project.org/imports/QtQuick/Particles/particle.png"
            color: mainMascot.appState === 0 ? "#606060" : "#FFE4B5"
            alpha: mainMascot.appState === 0 ? 0.3 : 0.7
        }

        // Глаза
        Item {
            id: eyes
            anchors.fill: parent
            opacity: mainMascot.appState >= 1 ? 1 : 0.8
            Behavior on opacity { NumberAnimation { duration: 1500 } }

            // Левый глаз
            Rectangle {
                id: leftEye
                width: 12
                height: 18
                radius: 6
                color: "white"
                x: 70 + mainMascot.lookX
                y: (parent.height / 2) - (height / 2) - 5 + mainMascot.lookY + (mainMascot.sleepOffset * 0.5)
                opacity: 0
            }

            // Линия закрытого левого глаза
            Rectangle {
                id: leftEyeClose
                width: 18
                height: 3
                radius: 1.5
                color: "#5A4A3A"
                x: 64 + mainMascot.lookX
                y: (parent.height / 2) - 1 + mainMascot.lookY + (mainMascot.sleepOffset * 0.5)
                opacity: 1
            }

            // Правый глаз
            Rectangle {
                id: rightEye
                width: 12
                height: 18
                radius: 6
                color: "white"
                x: parent.width - 70 - width + mainMascot.lookX
                y: (parent.height / 2) - (height / 2) - 5 + mainMascot.lookY + (mainMascot.sleepOffset * 0.5)
                opacity: 0
            }

            // Линия закрытого правого глаза
            Rectangle {
                id: rightEyeClose
                width: 18
                height: 3
                radius: 1.5
                color: "#5A4A3A"
                x: parent.width - 70 - 6 + mainMascot.lookX
                y: (parent.height / 2) - 1 + mainMascot.lookY + (mainMascot.sleepOffset * 0.5)
                opacity: 1
            }
        }

        // Рот с плавной трансформацией - ЕДИНЫЙ ОБЪЕКТ
        Canvas {
            id: mouthCanvas
            anchors.fill: parent
            opacity: mainMascot.appState >= 1 ? 1 : 0.5
            Behavior on opacity { NumberAnimation { duration: 1500 } }

            property string emotion: "sleeping"

            onPaint: {
                var ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                ctx.beginPath();
                ctx.lineWidth = 4;
                ctx.strokeStyle = mainMascot.appState === 0 ? "#CCCCCC" : "white";
                ctx.fillStyle = mainMascot.appState === 0 ? "#CCCCCC" : "white";

                var centerX = width / 2;
                var baseY = height / 2 + 40; // Опустил рот ниже
                var progress = mainMascot.mouthProgress;
                var sleepOffset_current = mainMascot.sleepOffset * (1 - progress);

                // ИСПРАВЛЕНО: всегда рисуем рот, даже при progress >= 1
                if (progress < 0.3) {
                    // Начальная стадия: точка
                    var currentY = baseY + sleepOffset_current;
                    var pointSize = 4;
                    ctx.arc(centerX, currentY, pointSize, 0, 2 * Math.PI);
                    ctx.fill();
                } else if (progress < 0.6) {
                    // Промежуточная стадия: точка начинает растягиваться в улыбку
                    var currentY = baseY + sleepOffset_current * (1 - (progress - 0.3) / 0.3);
                    var midProgress = (progress - 0.3) / 0.3;

                    // Рисуем растянутую точку (овал)
                    var ovalWidth = 4 + midProgress * 20;
                    var ovalHeight = 4 * (1 - midProgress * 0.5);

                    ctx.save();
                    ctx.translate(centerX, currentY);
                    ctx.scale(ovalWidth / 4, ovalHeight / 4);
                    ctx.beginPath();
                    ctx.arc(0, 0, 4, 0, 2 * Math.PI);
                    ctx.restore();
                    ctx.fill();
                } else if (progress < 1.0) {
                    // Финальная стадия: превращение в улыбку
                    var currentY = baseY;
                    var finalProgress = (progress - 0.6) / 0.4;

                    // Рисуем улыбку с толщиной линии, увеличивающейся от точки
                    ctx.beginPath();
                    ctx.lineWidth = 4 * (1 - finalProgress * 0.5);

                    var smileY = currentY - 5 * finalProgress;
                    var smileRadius = 20 + finalProgress * 10;
                    var smileStart = 0.1 * Math.PI;
                    var smileEnd = 0.9 * Math.PI;

                    ctx.arc(centerX, smileY, smileRadius, smileStart, smileEnd, false);
                    ctx.stroke();

                    // Добавляем небольшую точку в центре для плавности перехода
                    if (finalProgress < 0.8) {
                        var dotSize = 2 * (1 - finalProgress);
                        ctx.beginPath();
                        ctx.arc(centerX, currentY - 2, dotSize, 0, 2 * Math.PI);
                        ctx.fill();
                    }
                } else {
                    // progress >= 1.0 - финальное состояние
                    if (emotion === "happy") {
                        // Финальная улыбка
                        var smileY = baseY;
                        var smileRadius = 25 + mainMascot.mouthOpenness * 5;
                        var smileStart = 0.1 * Math.PI;
                        var smileEnd = 0.9 * Math.PI;

                        ctx.beginPath();
                        ctx.arc(centerX, smileY, smileRadius, smileStart, smileEnd, false);
                        ctx.stroke();
                    } else {
                        // Если emotion еще не "happy", рисуем простую улыбку
                        ctx.beginPath();
                        ctx.arc(centerX, baseY, 25, 0.1 * Math.PI, 0.9 * Math.PI, false);
                        ctx.stroke();
                    }
                }
            }

            // Перерисовываем при изменениях
            Connections {
                target: mainMascot
                function onMouthOpennessChanged() {
                    mouthCanvas.requestPaint();
                }
                function onMouthProgressChanged() {
                    mouthCanvas.requestPaint();
                }
                function onSleepOffsetChanged() {
                    mouthCanvas.requestPaint();
                }
            }
        }

        // Храп (пузырьки для спящего состояния)
        ParticleSystem { id: snorePs }
        Emitter {
            anchors.centerIn: parent
            system: snorePs
            emitRate: mainMascot.appState === 0 ? 8 : 0
            lifeSpan: 2000
            size: 8
            endSize: 0
            velocity: AngleDirection { magnitude: 15; angle: -90; angleVariation: 20 }
            acceleration: AngleDirection { magnitude: 5; angle: -90 }
        }
        ImageParticle {
            system: snorePs
            source: "qrc:///qt-project.org/imports/QtQuick/Particles/particle.png"
            color: "#88CCFF"
            alpha: 0.3
        }
    }

    // Эффект размытия
    FastBlur {
        anchors.fill: glowCore
        source: glowCore
        radius: 48
        transparentBorder: true
        opacity: mainMascot.appState === 0 ? 0.3 : 0.5
        Behavior on opacity { NumberAnimation { duration: 2000 } }
    }

    // Таймер для имитации сна
    Timer {
        id: sleepTimer
        interval: 50
        running: true
        repeat: true
        onTriggered: {
            if (mainMascot.appState === 0) {
                // Легкое покачивание во сне
                glowCore.rotation = Math.sin(Date.now() / 500) * 2
                // Легкое движение "вздоха"
                glowCore.scale = 0.98 + Math.sin(Date.now() / 800) * 0.02
            } else {
                // Когда не спит, возвращаем в исходное положение
                glowCore.rotation = 0
                glowCore.scale = 1.0
            }
        }
    }

    // Убеждаемся, что начальное состояние - спящее
    Component.onCompleted: {
        // Начальное состояние - спит
        sleepOffset = 15
        leftEye.opacity = 0
        rightEye.opacity = 0
        leftEyeClose.opacity = 1
        rightEyeClose.opacity = 1
        mouthProgress = 0
        mouthCanvas.emotion = "sleeping"
        mouthCanvas.requestPaint()
    }

    // Отслеживаем изменение appState для анимации пробуждения
    onAppStateChanged: {
        if (appState === 2) {
            animateWakeUp()
        }
    }
}