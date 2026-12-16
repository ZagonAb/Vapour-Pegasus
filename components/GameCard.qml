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
import QtGraphicalEffects 1.15
import "../utils.js" as Utils

Item {
    id: card

    readonly property string uiFont: themeRoot ? themeRoot.fontFamily : global.fonts.sans
    readonly property int uiWeight: themeRoot ? themeRoot.fontWeightValue : Font.Normal
    readonly property int uiWeightEmphasis: themeRoot ? themeRoot.fontWeightEmphasis : Font.Bold
    readonly property real uiScaleSmall: themeRoot ? themeRoot.fontScaleSmall : 1.0
    property var game: null
    property var themeRoot: null
    property string cardImageSource: "background"
    property bool logoOverlayVisible: true
    property bool active: false
    property bool compact: false
    property real cornerRadius: vpx(12)
    property int effectsDelay: 160

    property bool asyncImageLoading: true
    property string imageScaler: "Balanced"
    property color accentColor: "#4A9FD8"
    property bool showTitles: false

    property bool effectsActive: false
    property bool reflectionDone: false

    readonly property string imageSource: Utils.resolveCardImage(game, cardImageSource)
    readonly property real fitMode: themeRoot ? themeRoot.cardImageFitMode : 0

    readonly property string logoSource: (game && game.assets && game.assets.logo) ? game.assets.logo : ""
    readonly property bool wantLogo: !showTitles && logoOverlayVisible && logoSource !== ""
    readonly property bool noImage: imageSource === "" || cardImage.status === Image.Error
    readonly property bool titleVisible: showTitles
    || (logoOverlayVisible ? (logoSource === "" || logoOverlay.status === Image.Error)
    : noImage)

    readonly property real resolutionMultiplier: {
        if (imageScaler === "Fast") return 1.0
            if (imageScaler === "High Quality") return 2.0
                return 1.5
    }

    onActiveChanged: {
        if (active) effectsTimer.restart()
            else {
                effectsTimer.stop()
                effectsActive = false
            }
    }
    Component.onCompleted: if (active) effectsTimer.restart()

    Timer {
        id: effectsTimer
        interval: card.effectsDelay
        onTriggered: {
            card.reflectionDone = false
            card.effectsActive = true
        }
    }

    Rectangle {
        id: cardBackground
        anchors.fill: parent
        color: "#1A1A1A"
        radius: card.cornerRadius

        Image {
            id: cardImage
            anchors.fill: parent
            source: card.imageSource
            fillMode: Image.Stretch
            asynchronous: card.asyncImageLoading
            sourceSize.height: Math.ceil(card.height * card.resolutionMultiplier)
            visible: false
        }

        ShaderEffect {
            id: cardImageFx
            anchors.fill: parent
            visible: cardImage.status === Image.Ready

            property variant source: cardImage
            property vector2d sizePx: Qt.vector2d(width, height)
            property real radiusPx: card.cornerRadius
            property real cardAspect: height > 0 ? width / height : 1.0
            property real imgAspect: cardImage.implicitHeight > 0 ? cardImage.implicitWidth / cardImage.implicitHeight : 1.0
            property real fitMode: card.fitMode

            fragmentShader: "
            varying highp vec2 qt_TexCoord0;
            uniform lowp sampler2D source;
            uniform lowp float qt_Opacity;
            uniform highp vec2 sizePx;
            uniform highp float radiusPx;
            uniform highp float cardAspect;
            uniform highp float imgAspect;
            uniform highp float fitMode;
            void main() {
            highp vec2 uv = qt_TexCoord0;
            highp float inside = 1.0;
            if (fitMode < 0.5) {
                if (imgAspect > cardAspect)
                    uv.x = 0.5 + (qt_TexCoord0.x - 0.5) * cardAspect / imgAspect;
            else
                uv.y = 0.5 + (qt_TexCoord0.y - 0.5) * imgAspect / cardAspect;
        } else if (fitMode < 1.5) {
            if (imgAspect > cardAspect)
                uv.y = 0.5 + (qt_TexCoord0.y - 0.5) * imgAspect / cardAspect;
            else
                uv.x = 0.5 + (qt_TexCoord0.x - 0.5) * cardAspect / imgAspect;
            inside = step(0.0, uv.x) * step(uv.x, 1.0) * step(0.0, uv.y) * step(uv.y, 1.0);
        }
        highp vec2 p = (qt_TexCoord0 - 0.5) * sizePx;
        highp vec2 q = abs(p) - (0.5 * sizePx - vec2(radiusPx));
        highp float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radiusPx;
        highp float a = 1.0 - smoothstep(-0.75, 0.75, d);
        gl_FragColor = texture2D(source, uv) * (a * inside * qt_Opacity);
        }"
        }

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            visible: card.compact
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#00000000" }
                GradientStop { position: 0.7; color: "#00000000" }
                GradientStop { position: 1.0; color: "#CC000000" }
            }
        }

        Item {
            id: logoArea
            width: card.compact ? parent.width - vpx(20) : parent.width * 0.85
            height: card.compact ? (parent.height - vpx(20)) * 0.7 : parent.height * 0.5
            x: card.compact ? vpx(10) : (parent.width - width) / 2
            y: card.compact ? vpx(10) : (parent.height - height) / 2

            Image {
                id: logoOverlay
                anchors.centerIn: parent
                width: card.compact ? Math.min(implicitWidth, parent.width * 1.1) : parent.width * 1.1
                height: card.compact ? Math.min(implicitHeight, parent.height * 1.1) : parent.height * 0.8
                source: card.wantLogo ? card.logoSource : ""
                fillMode: Image.PreserveAspectFit
                asynchronous: card.asyncImageLoading
                mipmap: true
                visible: card.wantLogo && status === Image.Ready

                layer.enabled: card.compact && card.active && visible
                layer.effect: DropShadow {
                    horizontalOffset: 0
                    verticalOffset: vpx(2)
                    radius: vpx(8)
                    samples: 17
                    color: "#CC000000"
                }
            }

            Text {
                anchors.centerIn: parent
                text: card.game ? (card.game.title || "") : ""
                font.pixelSize: card.compact ? vpx(14 * card.uiScaleSmall) : vpx(20 * card.uiScaleSmall)
                font.family: card.uiFont
                font.weight: card.uiWeightEmphasis
                color: "#FFFFFF"
                style: Text.Outline
                styleColor: "#000000"
                visible: card.titleVisible
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                maximumLineCount: 3
                elide: Text.ElideRight
            }
        }
    }

    Loader {
        id: reflectionLoader
        anchors.fill: parent
        active: card.effectsActive && !card.reflectionDone
        sourceComponent: reflectionComponent
    }

    Component {
        id: reflectionComponent
        ShaderEffect {
            id: reflectionEffect
            property real reflectionProgress: 0.0
            property real reflectionWidth: 0.35
            property real intensity: 0.5
            property vector2d sizePx: Qt.vector2d(width, height)
            property real radiusPx: card.cornerRadius

            NumberAnimation on reflectionProgress {
                from: 0.0
                to: 1.5
                duration: 940
                running: true
                onFinished: card.reflectionDone = true
            }

            fragmentShader: "
            varying highp vec2 qt_TexCoord0;
            uniform lowp float qt_Opacity;
            uniform highp float reflectionProgress;
            uniform highp float reflectionWidth;
            uniform highp float intensity;
            uniform highp vec2 sizePx;
            uniform highp float radiusPx;
            void main() {
            highp float diagonalLine = qt_TexCoord0.x + qt_TexCoord0.y;
            highp float dist = abs(reflectionProgress - diagonalLine * 0.5);
            highp float g = 0.0;
            if (dist < reflectionWidth) {
                g = smoothstep(0.0, 1.0, 1.0 - dist / reflectionWidth);
        }
        highp vec2 p = (qt_TexCoord0 - 0.5) * sizePx;
        highp vec2 q = abs(p) - (0.5 * sizePx - vec2(radiusPx));
        highp float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radiusPx;
        highp float mask = 1.0 - smoothstep(-0.75, 0.75, d);
        highp float alpha = g * intensity * 0.8 * mask * qt_Opacity;
        gl_FragColor = vec4(vec3(alpha), alpha);
        }"
        }
    }

    Loader {
        id: borderLoader
        anchors.fill: parent
        anchors.margins: -vpx(1)
        active: card.effectsActive
        sourceComponent: borderComponent
    }

    Component {
        id: borderComponent
        ShaderEffect {
            id: gradientBorder

            property real progress: 0.0
            property vector2d sizePx: Qt.vector2d(width, height)
            property real radiusPx: card.cornerRadius
            property real borderPx: vpx(3)
            property real glowIntensity: 1.0
            property real glowWhiteness: 0.75
            property real glowPx: vpx(90)
            property real glowCore: 0.35

            property color accentCol: card.accentColor
            property color lightCol: Qt.tint(card.accentColor, Qt.rgba(1, 1, 1, glowWhiteness))

            opacity: 0
            Component.onCompleted: opacity = 1
            Behavior on opacity { NumberAnimation { duration: 200 } }

            NumberAnimation on progress {
                from: 0.0
                to: 1.0
                duration: 4000
                running: true
            }

            fragmentShader: "
            varying highp vec2 qt_TexCoord0;
            uniform lowp float qt_Opacity;
            uniform highp vec2 sizePx;
            uniform highp float radiusPx;
            uniform highp float borderPx;
            uniform highp float glowPx;
            uniform highp float glowIntensity;
            uniform highp float glowCore;
            uniform highp float progress;
            uniform lowp vec4 accentCol;
            uniform lowp vec4 lightCol;

            highp vec2 borderPoint(highp float d, highp float w, highp float h, highp float r,
            highp float off, highp float sw, highp float sh, highp float corner) {
            highp float a;
            if (d < sw) return vec2(r + off + d, off);
            d -= sw;
            if (d < corner) { a = d / corner * 1.5707963; return vec2(w - r - off + sin(a) * r, r + off - cos(a) * r); }
            d -= corner;
            if (d < sh) return vec2(w - off, r + off + d);
            d -= sh;
            if (d < corner) { a = d / corner * 1.5707963; return vec2(w - r - off + cos(a) * r, h - r - off + sin(a) * r); }
            d -= corner;
            if (d < sw) return vec2(w - r - off - d, h - off);
            d -= sw;
            if (d < corner) { a = d / corner * 1.5707963; return vec2(r + off - sin(a) * r, h - r - off + cos(a) * r); }
            d -= corner;
            if (d < sh) return vec2(off, h - r - off - d);
            d -= sh;
            a = d / corner * 1.5707963;
            return vec2(r + off - cos(a) * r, r + off - sin(a) * r);
        }

        void main() {
        highp vec2 pos = qt_TexCoord0 * sizePx;

        highp float ro = radiusPx + borderPx * 0.5;
        highp vec2 q = abs(pos - 0.5 * sizePx) - (0.5 * sizePx - vec2(ro));
        highp float sd = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - ro;
        highp float ring = (1.0 - smoothstep(-0.75, 0.75, sd))
        * smoothstep(-borderPx - 0.75, -borderPx + 0.75, sd);
        if (ring <= 0.0) { gl_FragColor = vec4(0.0); return; }

        highp float w = sizePx.x;
        highp float h = sizePx.y;
        highp float r = radiusPx;
        highp float off = borderPx * 0.5;
        highp float sw = w - 2.0 * r - borderPx;
        highp float sh = h - 2.0 * r - borderPx;
        highp float corner = 1.5707963 * r;
        highp float perimeter = 2.0 * sw + 2.0 * sh + 4.0 * corner;
        highp float startOffset = sw + corner + sh + corner + sw;
        highp float dist = mod(progress * perimeter + startOffset, perimeter);

        highp vec2 p = borderPoint(dist, w, h, r, off, sw, sh, corner);
        highp float t = clamp(distance(pos, p) / glowPx, 0.0, 1.0);
        highp float k = (t <= glowCore) ? 1.0 : 1.0 - (t - glowCore) / (1.0 - glowCore);
        lowp vec3 col = mix(accentCol.rgb, lightCol.rgb, k * glowIntensity);
        highp float a2 = ring * qt_Opacity;
        gl_FragColor = vec4(col * a2, a2);
        }"
        }
    }
}
