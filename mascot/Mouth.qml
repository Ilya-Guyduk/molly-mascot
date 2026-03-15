// Mouth.qml
import QtQuick 2.15
import "qrc:/mascot"

Canvas {
    id: mouthComponent
    width: parent ? parent.width : 250
    height: parent ? parent.height : 250

    // Входные свойства
    property string emotion: "sleeping"        // Эмоция: sleeping, happy, surprised, angry, neutral
    property bool isAngry: false               // Флаг злости (переопределяет emotion)
    property real mouthProgress: 0              // Прогресс пробуждения (0-1)
    property real mouthOpenness: 0.5            // Открытость рта (0-1)
    property real sleepOffset: 15               // Смещение вниз во сне
    property real mouthInertiaX: 0              // Инерция по X (для попап-эффекта)
    property real mouthInertiaY: 0              // Инерция по Y (для попап-эффекта)
    property int appState: 0                     // Состояние приложения: 0-спит, 1-пробуждение, 2-бодрствует
    property real opacityLevel: 1.0              // Прозрачность

    // Сигнал для обновления
    signal mouthChanged()

    opacity: opacityLevel
    Behavior on opacity { NumberAnimation { duration: 1500 } }

    // Применяем инерцию для рта (эффект "желе" при движении)
    transform: Translate {
        x: mouthComponent.mouthInertiaX
        y: mouthComponent.mouthInertiaY
    }

    // ===== АДАПТИВНЫЕ РАЗМЕРЫ =====
    // Все размеры рассчитываются относительно ширины/высоты компонента
    // Это гарантирует одинаковый вид на любых разрешениях

    // Базовая позиция рта (центр по X, вертикальная позиция)
    readonly property real mouthCenterX: width / 2

    // Вертикальная позиция рта относительно высоты компонента
    // Значение 0.45 означает 45% от высоты (чуть ниже центра)
    readonly property real mouthBaseY: height * 0.55  // Увеличили с 0.5 до 0.55 для согласования с опущенными глазами

    // Размеры для разных типов рта
    readonly property real happyMouthRadius: Math.min(width, height) * 0.12      // Радиус улыбки (12% от мин. размера)
    readonly property real surprisedMouthRadius: Math.min(width, height) * 0.05  // Радиус удивленного рта (5% от мин. размера)
    readonly property real angryMouthRadius: Math.min(width, height) * 0.08      // Радиус злого рта (8% от мин. размера)
    readonly property real neutralMouthRadius: Math.min(width, height) * 0.1     // Радиус нейтрального рта (10% от мин. размера)

    // Толщина линии рта (адаптивная)
    readonly property real mouthLineWidth: Math.max(2, Math.min(width, height) * 0.015)

    // Размер точки для спящего состояния
    readonly property real sleepingDotSize: Math.max(2, Math.min(width, height) * 0.015)

    // Смещение улыбки вверх/вниз
    readonly property real smileYOffset: height * 0.02  // 2% от высоты

    onPaint: {
        var ctx = getContext("2d");
        ctx.clearRect(0, 0, width, height);

        // Настройка стилей в зависимости от состояния
        ctx.lineWidth = mouthLineWidth;
        ctx.strokeStyle = mouthComponent.appState === 0 ? "#CCCCCC" : "white";
        ctx.fillStyle = mouthComponent.appState === 0 ? "#CCCCCC" : "white";

        // Базовая позиция с учетом сна и прогресса пробуждения
        var baseY = mouthBaseY;
        var progress = mouthComponent.mouthProgress;
        var sleepOffset_current = mouthComponent.sleepOffset * (1 - progress);

        // Корректировка позиции для спящего режима
        var currentY = baseY + sleepOffset_current;

        // Отрисовка в зависимости от состояния
        if (mouthComponent.isAngry) {
            // ===== ЗЛОЙ РОТ =====
            // Рисуем перевернутую дугу (хмурый рот)
            ctx.beginPath();
            ctx.strokeStyle = "white";
            ctx.lineWidth = mouthLineWidth;

            // Адаптивный радиус и позиция
            var angryRadius = angryMouthRadius + mouthComponent.mouthOpenness * (angryMouthRadius * 0.3);
            var angryY = currentY - smileYOffset;

            // Дуга: startAngle=0.2*PI, endAngle=0.8*PI, anticlockwise=true (перевернутая)
            ctx.arc(mouthCenterX, angryY, angryRadius, 0.2 * Math.PI, 0.8 * Math.PI, true);
            ctx.stroke();

        } else if (progress < 0.3) {
            // ===== НАЧАЛЬНАЯ СТАДИЯ ПРОБУЖДЕНИЯ (0-0.3) =====
            // Просто точка (спящий режим)
            var pointSize = sleepingDotSize;
            ctx.beginPath();
            ctx.arc(mouthCenterX, currentY, pointSize, 0, 2 * Math.PI);
            ctx.fill();

        } else if (progress < 0.6) {
            // ===== ПРОМЕЖУТОЧНАЯ СТАДИЯ (0.3-0.6) =====
            // Точка растягивается в овал
            var midProgress = (progress - 0.3) / 0.3; // 0 -> 1 на этом этапе

            // Адаптивные размеры овала
            var ovalWidth = sleepingDotSize + midProgress * (neutralMouthRadius * 0.8);
            var ovalHeight = sleepingDotSize * (1 - midProgress * 0.5);

            // Позиция плавно поднимается
            var ovalY = currentY - (sleepOffset_current * midProgress * 0.5);

            ctx.save();
            ctx.translate(mouthCenterX, ovalY);
            ctx.scale(ovalWidth / sleepingDotSize, ovalHeight / sleepingDotSize);
            ctx.beginPath();
            ctx.arc(0, 0, sleepingDotSize, 0, 2 * Math.PI);
            ctx.restore();
            ctx.fill();

        } else if (progress < 1.0) {
            // ===== ФИНАЛЬНАЯ СТАДИЯ (0.6-1.0) =====
            // Превращение овала в улыбку
            var finalProgress = (progress - 0.6) / 0.4; // 0 -> 1 на этом этапе

            // Позиция рта (уже почти на месте)
            var smileY = baseY - smileYOffset * finalProgress;

            // Адаптивный радиус улыбки
            var smileRadius = neutralMouthRadius * (0.5 + finalProgress * 0.5) +
                              mouthComponent.mouthOpenness * (neutralMouthRadius * 0.2);

            // Настройка линии (становится тоньше к концу)
            ctx.beginPath();
            ctx.lineWidth = mouthLineWidth * (1 - finalProgress * 0.3);

            // Дуга улыбки
            ctx.arc(mouthCenterX, smileY, smileRadius, 0.1 * Math.PI, 0.9 * Math.PI, false);
            ctx.stroke();

            // Остаточная точка (исчезает к концу)
            if (finalProgress < 0.8) {
                var dotSize = sleepingDotSize * (1 - finalProgress);
                ctx.beginPath();
                ctx.arc(mouthCenterX, smileY - height * 0.01, dotSize, 0, 2 * Math.PI);
                ctx.fill();
            }

        } else {
            // ===== ФИНАЛЬНОЕ СОСТОЯНИЕ (progress >= 1.0) =====
            // Отрисовка в зависимости от выбранной эмоции
            var emotionY = baseY;  // Базовая позиция

            if (emotion === "happy" && !mouthComponent.isAngry) {
                // ===== СЧАСТЛИВАЯ УЛЫБКА =====
                ctx.beginPath();
                ctx.lineWidth = mouthLineWidth;

                // Адаптивный радиус с учетом открытости рта
                var happyRadius = happyMouthRadius + mouthComponent.mouthOpenness * (happyMouthRadius * 0.3);

                // Улыбка - дуга от 0.1*PI до 0.9*PI (широкая улыбка)
                ctx.arc(mouthCenterX, emotionY - smileYOffset, happyRadius, 0.1 * Math.PI, 0.9 * Math.PI, false);
                ctx.stroke();

            } else if (emotion === "surprised") {
                // ===== УДИВЛЕННЫЙ РОТ (круг) =====
                ctx.beginPath();
                ctx.fillStyle = "white";

                // Адаптивный размер круга
                var surprisedSize = surprisedMouthRadius + mouthComponent.mouthOpenness * (surprisedMouthRadius);

                // Круг (открытый рот)
                ctx.arc(mouthCenterX, emotionY, surprisedSize, 0, 2 * Math.PI);
                ctx.fill();

            } else if (emotion === "angry") {
                // ===== ЗЛОЙ РОТ =====
                ctx.beginPath();
                ctx.strokeStyle = "white";
                ctx.lineWidth = mouthLineWidth;

                // Перевернутая дуга
                var angryRadiusFinal = angryMouthRadius + mouthComponent.mouthOpenness * (angryMouthRadius * 0.3);
                ctx.arc(mouthCenterX, emotionY - smileYOffset, angryRadiusFinal, 0.2 * Math.PI, 0.8 * Math.PI, true);
                ctx.stroke();

            } else {
                // ===== НЕЙТРАЛЬНЫЙ РОТ =====
                ctx.beginPath();
                ctx.lineWidth = mouthLineWidth;

                // Нейтральная прямая линия (почти прямая дуга)
                ctx.arc(mouthCenterX, emotionY, neutralMouthRadius, 0.15 * Math.PI, 0.85 * Math.PI, false);
                ctx.stroke();
            }
        }
    }

    // Функция для принудительной перерисовки
    function updateMouth() {
        requestPaint();
    }

    // Автоматически перерисовываем при изменении свойств
    onIsAngryChanged: requestPaint()
    onMouthProgressChanged: requestPaint()
    onMouthOpennessChanged: requestPaint()
    onSleepOffsetChanged: requestPaint()
    onEmotionChanged: requestPaint()
    onAppStateChanged: requestPaint()

    // Также перерисовываем при изменении размеров компонента
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
}