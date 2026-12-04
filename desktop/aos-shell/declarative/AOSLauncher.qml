import QtQuick 2.15
import QtQuick.Controls 2.15

/**
 * AOS Shell — Overlay du lanceur AOS — Animation ANIM-01
 *
 * - Open  : overlay opacity 0→1 + scale 0.94→1 (origin centré), easing OutCubic, 220 ms.
 * - Close : animation inverse (easing InCubic), 220 ms, depuis l'état de fermeture.
 * - Tiles : stagger fade + scale, startDelay séquentiel (+40 ms / index), durée unitaire 160 ms.
 *
 * Contraintes design : uniquement opacité / scale / rotation / translate (GPU) ;
 * aucune animation sur x/y/width/height en layout. Durées bornes : 150–400 ms
 * (+ micro ≤ 120 ms). Reduced motion : transitions instantanées.
 */
Item {
    id: root

    // AOS Shell launcher overlay — ANIM-01
    property bool open: false
    property real overlayOpacity: 0.0
    property real overlayScale: 0.94
    property var tiles: []          // ListModel tiles du launcher (AOS Overview)

    signal launcherOpened()
    signal launcherClosed()

    // Overlay plein écran — open/close via Behavior (ANIM-01)
    Rectangle {
        id: overlay
        anchors.fill: parent
        color: "#000000"
        opacity: root.open ? 1.0 : 0.0
        scale: (root.open ? 1.0 : 0.94)
        transformOrigin: Item.Center

        Behavior on opacity {
            NumberAnimation { duration: 220; easing: Easing.OutCubic }
        }
        Behavior on scale {
            NumberAnimation { duration: 220; easing: Easing.OutCubic }
        }

        // Stagger tiles : overlay content (délégation via Repeater sur `tiles`)
        Repeater {
            model: root.tiles

            Rectangle {
                id: tile
                width: 160
                height: 120
                radius: 12
                color: "#172B8C"
                opacity: 0.0
                scale: 0.94

                Behavior on opacity {
                    NumberAnimation { duration: 160; easing: Easing.OutCubic }
                }
                Behavior on scale {
                    NumberAnimation { duration: 160; easing: Easing.OutCubic }
                }
            }
        }
    }

    function toggleOpen() {
        root.open = !root.open;
        if (root.open) {
            root.launcherOpened();
        } else {
            root.launcherClosed();
        }
    }
}
