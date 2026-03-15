// MouthConfig.qml
pragma Singleton
import QtQuick 2.15

QtObject {
    // Типы рта
    readonly property string typeNeutral: "neutral"
    readonly property string typeHappy: "happy"
    readonly property string typeSad: "sad"
    readonly property string typeAngry: "angry"
    readonly property string typeSurprised: "surprised"
    readonly property string typeSleepy: "sleepy"
    readonly property string typeExcited: "excited"
    readonly property string typeLaughing: "laughing"
    readonly property string typeCrying: "crying"
    readonly property string typeThinking: "thinking"
    readonly property string typeDisgusted: "disgusted"

    // Параметры рта для разных эмоций
    property var mouthParams: ({
        "neutral": {
            shape: "line",          // форма: line, smile, frown, circle, dot, etc.
            width: 0.3,              // относительная ширина (0-1)
            height: 0.02,            // относительная высота (0-1)
            yOffset: 0.55,            // вертикальное смещение (0-1)
            curvature: 0,             // кривизна (-1 до 1)
            openness: 0.1              // степень открытости (0-1)
        },
        "happy": {
            shape: "smile",
            width: 0.4,
            height: 0.03,
            yOffset: 0.55,
            curvature: 0.3,
            openness: 0.1
        },
        "excited": {
            shape: "wideSmile",
            width: 0.6,
            height: 0.04,
            yOffset: 0.55,
            curvature: 0.4,
            openness: 0.2
        },
        "sad": {
            shape: "frown",
            width: 0.35,
            height: 0.03,
            yOffset: 0.55,
            curvature: -0.2,
            openness: 0.1
        },
        "crying": {
            shape: "sadOpen",
            width: 0.4,
            height: 0.05,
            yOffset: 0.55,
            curvature: -0.3,
            openness: 0.3
        },
        "angry": {
            shape: "scowl",
            width: 0.3,
            height: 0.03,
            yOffset: 0.55,
            curvature: -0.1,
            openness: 0.1
        },
        "surprised": {
            shape: "circle",
            width: 0.15,
            height: 0.15,
            yOffset: 0.55,
            curvature: 0,
            openness: 0.8
        },
        "fear": {
            shape: "circle",
            width: 0.2,
            height: 0.2,
            yOffset: 0.55,
            curvature: 0,
            openness: 0.6
        },
        "disgusted": {
            shape: "curled",
            width: 0.3,
            height: 0.04,
            yOffset: 0.55,
            curvature: 0.1,
            openness: 0.2
        },
        "sleepy": {
            shape: "line",
            width: 0.2,
            height: 0.01,
            yOffset: 0.58,
            curvature: 0,
            openness: 0.05
        }
    })

    // Значение по умолчанию
    readonly property string defaultType: typeNeutral

    // Время перехода между эмоциями (мс)
    readonly property int transitionDuration: 300
}