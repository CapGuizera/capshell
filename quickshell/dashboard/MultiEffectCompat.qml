import QtQuick
import QtQuick.Effects

// Imagem recortada por uma mascara (avatar redondo).
MultiEffect {
    maskEnabled: true
    maskThresholdMin: 0.5
    maskSpreadAtMin: 1.0
}
