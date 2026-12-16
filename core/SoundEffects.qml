// Vapour Pegasus
// Copyright (C) 2026 Gonzalo Abbate
//
// Inspired by Vapour (Playnite) by davidkgriggs, MIT License.
// https://github.com/davidkgriggs/Vapour
//
// Licensed under Creative Commons
// Attribution-NonCommercial-ShareAlike 4.0 International.
//
// https://creativecommons.org/licenses/by-nc-sa/4.0/
import QtQuick 2.15
import QtMultimedia 5.15

Item {
    id: soundManager

    property bool soundsEnabled: true
    property real interfaceVolume: 0.7
    property real backgroundVolume: 0.5
    property bool musicDucked: false

    readonly property bool appActive: Qt.application.state === Qt.ApplicationActive
    readonly property bool shouldPlayMusic: soundsEnabled && backgroundVolume > 0 && !musicDucked && appActive

    property SoundEffect navigationSound: SoundEffect {
        source: "../assets/sound/navigation.wav"
        volume: soundManager.interfaceVolume
    }

    property Audio backgroundMusic: Audio {
        source: "../assets/sound/background.wav"
        loops: Audio.Infinite
        volume: soundManager.backgroundVolume
    }

    onShouldPlayMusicChanged: updateMusic()
    Component.onCompleted: updateMusic()

    function updateMusic() {
        if (shouldPlayMusic) backgroundMusic.play()
            else backgroundMusic.pause()
    }

    function play(soundEffect) {
        if (!soundsEnabled || interfaceVolume <= 0) return
            if (soundEffect && soundEffect.source !== "") {
                soundEffect.play()
            }
    }

    function playNavigation() { play(navigationSound) }
}
