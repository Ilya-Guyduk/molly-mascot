// Eyebrow.qml
import QtQuick 2.15

// Компонент брови
Rectangle {
    id: eyebrow

    property string eyebrowType: "left"  // "left" или "right"
    property real browAngle: 0           // Угол наклона
    property real browIntensity: 1.0     // Интенсивность (для злости/удивления)

    // Основные эмоции (значения от 0 до 1)
    property real happyLevel: 0      // счастье
    property real sadLevel: 0        // грусть
    property real angryLevel: 0      // злость
    property real surprisedLevel: 0  // удивление
    property real afraidLevel: 0     // страх
    property real disgustedLevel: 0  // отвращение
    property real tiredLevel: 0      // усталость

    color: "black"
    radius: height / 2

    // Добавляем легкую анимацию
    Behavior on rotation { NumberAnimation { duration: 200 } }
    Behavior on y { NumberAnimation { duration: 150 } }
    Behavior on height { NumberAnimation { duration: 150 } }
}