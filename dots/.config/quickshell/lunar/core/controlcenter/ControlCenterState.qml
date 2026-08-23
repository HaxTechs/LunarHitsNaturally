pragma Singleton

import QtQuick
import Quickshell

import "../.."

Singleton {
    id: root

    // One UI-facing facade over the dedicated services. This keeps the quick
    // settings section independent from their backend implementations.
    readonly property bool wifiEnabled: NetworkState.wifiEnabled
    readonly property bool wifiConnected: NetworkState.connected
    readonly property string wifiName: NetworkState.networkName
    readonly property real wifiStrength: NetworkState.signalStrength
    readonly property bool bluetoothEnabled: BluetoothState.enabled
    readonly property bool bluetoothConnected: BluetoothState.connected
    readonly property string bluetoothName: BluetoothState.deviceName
    readonly property int bluetoothDeviceCount: BluetoothState.connectedDeviceCount
    readonly property bool darkModeEnabled: AppearanceState.darkMode
    readonly property bool caffeineEnabled: CaffeineState.enabled
    readonly property bool nightLightEnabled: NightLightState.enabled
    readonly property bool nightLightAvailable: NightLightState.available
    readonly property real brightness: BrightnessState.value
    readonly property bool brightnessAvailable: BrightnessState.available
    readonly property real volume: AudioState.volume
    readonly property real microphone: AudioState.microphoneVolume
    readonly property bool muted: AudioState.muted
    readonly property bool microphoneMuted: AudioState.microphoneMuted

    function toggleWifi() {
        NetworkState.toggleWifi()
    }

    function toggleBluetooth() {
        BluetoothState.toggle()
    }

    function toggleDarkMode() {
        AppearanceState.toggleDarkMode()
    }

    function toggleCaffeine() {
        CaffeineState.toggle()
    }

    function toggleNightLight() {
        NightLightState.toggle()
    }

    function setBrightness(value) {
        BrightnessState.setBrightness(value)
    }

    function setVolume(value) {
        AudioState.setVolume(value)
    }

    function setMicrophone(value) {
        AudioState.setMicrophoneVolume(value)
    }
}
