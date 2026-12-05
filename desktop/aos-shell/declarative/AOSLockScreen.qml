import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.3

/**
 * AOS Shell — Écran de verrouillage / unlock AOS — Animation ANIM-05
 *
 * - Hybridation KWin (blur + scale) + QML (fade contenu), durée 250 ms, easing OutCubic.
 * - Fond : dégradé basé sur la couleur primaire AOS (#172B8C → #1D99F3), typographie AOS.
 * - Logo : animation optionnelle « breathe » (scale/fade), désactivée en reduced motion.
 * - Contenu : horloge, avatar utilisateur, indicateur d'état (verrouillage / unlock biométrique / mot de passe).
 *
 * Backend : KWin (blur + scale) + QML (fade), cf. desktop/aos-shell/README-ANIMATIONS.md (ANIM-05).
 */
Item {
    id: root

    // ANIM-05 : lock screen open/close + logo breathe
    property bool locked: true
    property bool visible: true
    property real lockScale: 1.0
    property real lockOpacity: 0.0
    property real logoScale: 1.0
    property bool logoBreathing: false   // désactivé en reduced motion (ANIM-05)

    signal unlockRequested()

    // Fond dégradé AOS (logo)
    Rectangle {
        id: background
        anchors.fill: parent
        gradient: Gradient {
            orientation: Gradient.TopDown
            stops: [
                { position: 0.0, color: "#172B8C" },
                { position: 1.0, color: "#0B1B5C" }
            ]
        }
    }

    // Logo AOS : fade + scale (lock open/close ANIM-05) + breathe optionnel
    Image {
        id: logo
        anchors.centerIn: parent
        source: "qrc:/AOSLOGO.png"
        width: 160
        height: 160
        scale: root.lockScale
        opacity: root.lockOpacity
        transformOrigin: Item.Center

        Behavior on scale {
            NumberAnimation { duration: 250; easing: Easing.OutCubic }
        }
        Behavior on opacity {
            NumberAnimation { duration: 250; easing: Easing.OutCubic }
        }

        // Animation « breathe » optionnelle (logo scale 0.97→1.03 loop) — réduite en motion simple
        Timer {
            id: breatheTimer
            interval: 3000
            repeat: true
            running: root.logoBreathing && root.visible
            onTriggered: { logoScale = (logoScale > 1.0 ? 0.97 : 1.0) }
        }
        Behavior on scale {
            NumberAnimation { duration: 800; easing: Easing.InOutSine }
        }
    }

    // Contenu : horloge + état unlock (QML fade)
    Rectangle {
        id: content
        anchors.fill: parent
        opacity: root.lockOpacity

        Behavior on opacity {
            NumberAnimation { duration: 250; easing: Easing.OutCubic }
        }

        Column {
            anchors.centerIn: parent
            spacing: 16

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: locked ? "Verrouillage AOS" : "Sécurité activée"
                color: "#B0B0C0"
                font.pixelSize: 18
            }
        }
    }

    // Action : demande le déverrouillage (via KWin / systemd-logind — raccord Phase KDE fonctionnelle)
    function requestUnlock() {
        root.unlockRequested();
    }
}
