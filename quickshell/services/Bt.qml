pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Bluetooth

// Bluetooth (BlueZ). If the radio is blocked by rfkill the adapter does not even
// show up: turning it on unblocks it first.
Singleton {
    id: root

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool enabled: Config.demo || (adapter?.enabled ?? false)
    readonly property var devices: Config.demo ? demoDevices : (Bluetooth.devices.values.filter(d => d.paired || d.connected).sort((a, b) => (b.connected - a.connected) || a.name.localeCompare(b.name)))
    readonly property int connectedCount: Config.demo ? 2 : devices.filter(d => d.connected).length
    readonly property string firstConnected: Config.demo ? "Headphones" : (devices.find(d => d.connected)?.name ?? "")

    function setEnabled(on) {
        if (Config.demo)
            return;
        if (on) {
            Quickshell.execDetached(["sh", "-c", "rfkill unblock bluetooth; sleep 0.6; bluetoothctl power on"]);
        } else if (adapter) {
            adapter.enabled = false;
        }
    }

    function toggleDevice(d) {
        if (Config.demo || !d)
            return;
        if (d.connected)
            d.disconnect();
        else
            d.connect();
    }

    function icon(d) {
        const i = (d?.icon ?? "");
        if (i.indexOf("headset") >= 0 || i.indexOf("headphone") >= 0 || i.indexOf("audio") >= 0)
            return "headphones";
        if (i.indexOf("keyboard") >= 0)
            return "keyboard";
        if (i.indexOf("mouse") >= 0)
            return "mouse";
        if (i.indexOf("gaming") >= 0 || i.indexOf("joystick") >= 0)
            return "gamepad-2";
        if (i.indexOf("phone") >= 0)
            return "smartphone";
        return "bluetooth";
    }

    readonly property var demoDevices: [
        { name: "Headphones", icon: "audio-headphones", connected: true, batteryAvailable: true, battery: 0.72 },
        { name: "Keyboard", icon: "input-keyboard", connected: true, batteryAvailable: true, battery: 0.45 },
        { name: "Controller", icon: "input-gaming", connected: false, batteryAvailable: false, battery: 0 }
    ]
}
