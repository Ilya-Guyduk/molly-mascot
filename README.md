# MoLL-E 🧬

> An animated molecule mascot library for Qt/QML applications.

MoLL-E is a live, expressive blob-shaped mascot that reacts to emotions, follows the cursor, yawns when bored, and falls asleep when left alone. Drop it into any Qt application as a single component.

![MoLL-E mascot preview](docs/preview.gif)
<!-- Replace with an actual screenshot or GIF once available -->

---

## Features

- **8 blendable emotions** — happy, sad, angry, surprised, afraid, disgusted, excited, tired — all as smooth `0.0–1.0` properties, mixable simultaneously
- **Organic blob body** — multi-layer sine-wave animation that reacts to mood and app state
- **Synchronized face** — eyes, brows and mouth move together as a single unit when looking around
- **Idle behavior** — autonomously glances around, yawns, shows micro-smiles, bops, and falls asleep when inactive
- **Popup mode** — floats above all windows, tracks the cursor, gets angry when shaken
- **Fatigue system** — gradually tires out, nods off, recovers after sleep
- **Simple API** — one component, a handful of properties and convenience methods

---

## Quick start

Copy the `mascot/` folder into your project and register the QML module, then:

```qml
import "qrc:/mascot"

Mascot {
    width: 250
    height: 250
    happyLevel: 0.9
}
```

That's it. The mascot wakes up, smiles, and starts living.

---

## Emotion API

### Properties (0.0 – 1.0, freely blendable)

```qml
Mascot {
    happyLevel:     0
    sadLevel:       0
    angryLevel:     0
    surprisedLevel: 0
    afraidLevel:    0
    disgustedLevel: 0
    excitedLevel:   0
    tiredLevel:     0
}
```

Multiple emotions can be active at once — the mascot shows a blended expression:

```qml
// Nervously excited
mascot.surprisedLevel = 0.6
mascot.excitedLevel   = 0.8
mascot.afraidLevel    = 0.3
```

### Convenience methods

```qml
mascot.setHappy()           // happy + hint of excitement
mascot.setSad()             // sad + slight tiredness
mascot.setAngry()           // full anger
mascot.setSurprised()       // surprised + mild excitement
mascot.setScared()          // afraid + surprise
mascot.setExcited()         // excited + happy
mascot.setTired()           // tired + sad
mascot.setDisgusted()
mascot.setNeutral()         // reset all emotions

// Custom blend — only listed emotions are set, rest reset to 0
mascot.setEmotion({ happy: 0.7, excited: 0.4 })
```

All methods accept an optional `intensity` argument (default `1.0`):

```qml
mascot.setHappy(0.5)   // subtle smile
```

---

## State API

```qml
mascot.setState(Config.stateSleeping)  // sleeping
mascot.setState(Config.stateWaking)    // waking up (animated)
mascot.setState(Config.stateAwake)     // fully active
```

The transition from `sleeping → awake` plays a wake-up animation automatically.

---

## Visual properties

```qml
Mascot {
    mouthColor:   "#FF6B6B"   // mouth stroke color
    mouthTalking: true         // talking animation
    showGlow:     false        // disable bloom effect
    lookX:        8            // manual gaze offset X (–15…+15)
    lookY:        -4           // manual gaze offset Y (–15…+15)
}
```

---

## Face-only variant

Use `Face` directly if you only need the face without the blob body:

```qml
import "qrc:/mascot/face"

Face {
    width: 250
    height: 250
    happyLevel:   0.8
    mouthTalking: true
    mouthColor:   "#6BFF6B"
}
```

`Face` exposes the same emotion properties and methods as `Mascot`.

---

## Popup mascot

`PopupMascot` is a frameless always-on-top window that appears when your main window is minimized or inactive. The mascot has autonomous behavior — it watches the cursor, gets distracted, dozes off, and wakes up on its own.

```qml
// main.qml
PopupMascot {
    id: popupMascot
    onRestoreMainWindow: {
        mainWindow.visibility = Window.Windowed
        mainWindow.raise()
    }
}

// Show when minimized
onVisibilityChanged: function(v) {
    if (v === Window.Minimized) popupMascot.show()
    else                        popupMascot.hide()
}
```

The popup mascot gets **angry** if you shake it too fast. It calms down after ~3.5 seconds.

---

## File structure

```
mascot/
├── Mascot.qml              ← main public component
├── VisualContainer.qml     ← internal: body + face assembly
├── FaceContainer.qml       ← internal: face + particles
├── PopupMascot.qml         ← floating popup window
│
├── body/
│   └── BodyCanvas.qml      ← animated blob body (Canvas)
│
├── face/
│   ├── Face.qml            ← public: face without body
│   ├── IdleBehavior.qml    ← autonomous idle animations
│   │
│   ├── eyes/
│   │   ├── Eyes.qml        ← public: eyes + brows pair
│   │   ├── Eye.qml         ← single eye with pupils, tears, glow
│   │   ├── Eyebrow.qml
│   │   └── EyeCloseLine.qml
│   │
│   └── mouth/
│       └── Mouth.qml       ← public: mouth (Canvas)
│
└── config/
    └── Config.qml          ← constants: states, emotions, timings
```

---

## Requirements

- Qt 6.x (tested on Qt 6.5+)
- Qt Quick 2.15
- Qt5Compat.GraphicalEffects (for `FastBlur` / `RectangularGlow`)
- Qt Quick Particles

---

## License

MoLL-E source code is released under the **MIT License** — see [`LICENSE`](LICENSE).

This project uses [Qt](https://www.qt.io/) which is available under the [LGPL v3](https://www.gnu.org/licenses/lgpl-3.0.html). You can freely use and distribute this project as long as you comply with Qt's LGPL terms (dynamic linking, ability to relink against a modified Qt).
