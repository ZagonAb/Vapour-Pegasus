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

Item {
    id: root

    property color bgColor: "#101010"
    property color accentColor: "#00A8C6"
    property real gradientStrength: 0.30

    readonly property real k: gradientStrength
    readonly property color endColor: Qt.rgba(
        bgColor.r + (accentColor.r - bgColor.r) * k,
        bgColor.g + (accentColor.g - bgColor.g) * k,
        bgColor.b + (accentColor.b - bgColor.b) * k,
        1.0)

    readonly property bool useShader: fx.status !== ShaderEffect.Error

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
        visible: !root.useShader
        gradient: Gradient {
            GradientStop { position: 0.0; color: root.bgColor }
            GradientStop { position: 1.0; color: root.endColor }
        }
    }

    ShaderEffect {
        id: fx
        anchors.fill: parent
        visible: root.useShader

        property color colorA: root.bgColor
        property color colorB: root.endColor

        fragmentShader: "
        #ifdef GL_ES
        #ifdef GL_FRAGMENT_PRECISION_HIGH
        precision highp float;
        #else
        precision mediump float;
        #endif
        #endif
        varying vec2 qt_TexCoord0;
        uniform lowp float qt_Opacity;
        uniform vec4 colorA;
        uniform vec4 colorB;
        void main() {
        float t = clamp((qt_TexCoord0.x * 0.25 + qt_TexCoord0.y) / 1.25, 0.0, 1.0);
        t = mix(t, t * t * (3.0 - 2.0 * t), 0.5);
        vec3 c = mix(colorA.rgb, colorB.rgb, t);
        float n = fract(52.9829189 * fract(dot(gl_FragCoord.xy, vec2(0.06711056, 0.00583715))));
        c += (n - 0.5) / 255.0;
        gl_FragColor = vec4(c, 1.0) * qt_Opacity;
    }
    "
    }
}
