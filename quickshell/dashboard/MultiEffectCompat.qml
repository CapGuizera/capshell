import QtQuick
import QtQuick.Effects

// Image clipped by a mask (round avatar).
MultiEffect {
    maskEnabled: true
    maskThresholdMin: 0.5
    maskSpreadAtMin: 1.0
}
