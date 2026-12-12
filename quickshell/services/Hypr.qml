pragma Singleton
import QtQuick
import Quickshell

// Comandos para o Hyprland que funcionam com a config em Lua (HyDE novo, onde
// "hyprctl dispatch workspace N" da erro) e tambem com a config antiga (hyprlang).
Singleton {
    id: root

    function dispatch(lua, legacy) {
        Quickshell.execDetached(["sh", "-c", 'hyprctl dispatch "$1" >/dev/null 2>&1 || hyprctl dispatch $2', "sh", lua, legacy]);
    }

    function workspace(ws) {
        dispatch('hl.dsp.focus({workspace="' + ws + '"})', "workspace " + ws);
    }

    function focusClass(cls) {
        dispatch('hl.dsp.focus({window="class:' + cls + '"})', "focuswindow class:" + cls);
    }
}
