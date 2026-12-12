import QtQuick
import qs.services

Text {
    property bool mono: false
    color: Theme.text
    font.family: mono ? Theme.mono : Theme.sans
    font.pixelSize: Theme.fontSize
    renderType: Text.NativeRendering
    elide: Text.ElideRight
    verticalAlignment: Text.AlignVCenter
}
