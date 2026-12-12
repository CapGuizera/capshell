pragma Singleton
import QtQuick
import Quickshell

// Hyprland commands that work with the Lua config (new HyDE, where
// "hyprctl dispatch workspace N" fails) and with the older hyprlang config.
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
