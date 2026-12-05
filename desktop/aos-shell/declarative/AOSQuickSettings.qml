import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.3

/**
 * AOS Shell — Quick Settings / Panel popup — Animation ANIM-02
 *
 * - Popup : scale 0.95→1 + fade (origin top-right), easing OutCubic, durée 200 ms.
 * - Fermeture : inverse (InCubic), durée 200 ms.
 * - Contenu : tuiles de bascule (Wi-Fi, Bluetooth, Audio, …) + curseurs (luminosité, volume).
 * - Style AOS : couleur primaire #172B8C, coins arrondis, fond sombre.
 *
 * Backend : KWin / Plasma applets via D-Bus (org.kde…), raccord panel Plasma AOS
 * (cf. desktop/aos-shell/README-AOS-SHELL.md §3.2) et backend backlight/Wayland.
 */
Item {
    id: root

    // ANIM-02 : popup scale 0.95->1 + fade, origin top-right, 200 ms
    property bool visible: false
    property int panelWidth: 360
    property int panelHeight: 420
    property real brightness: 0.8

    property var togglesModel: []   // [{ id, label, icon, checked }]

    signal quickSettingsClosed()

    // Popup top-right (ancrage panel AOS)
    Rectangle {
        id: panel
        x: root.width - panelWidth - 12
        y: 12
        width: panelWidth
        height: panelHeight
        radius: 16
        color: "#1D1D1D"
        border.width: 1
        border.color: "#172B8C"

        // Open/close via Behavior (ANIM-02 : scale 0.95->1 + fade OutCubic, 200 ms)
        scale: root.visible ? 1.0 : 0.95
        opacity: root.visible ? 1.0 : 0.0
        transformOrigin: Item.TopRight

        Behavior on scale {
            NumberAnimation { duration: 200; easing: Easing.OutCubic }
        }
        Behavior on opacity {
            NumberAnimation { duration: 200; easing: Easing.OutCubic }
        }

        ColumnLayout {
            id: content
            anchors.fill: parent
            anchors.topMargin: 16
            anchors bottomMargin: 16
            anchors.rightMargin: 12
            spacing: 12

            // En-tête : titre « Quick Settings » + heure/date simplifiée
            Text {
                text: "Quick Settings"
                color: "#E6E6FA"
                font.pixelSize: 14
                font.bold: true
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignRight
            }

            // Tuiles de bascule : Wi-Fi, Bluetooth, Audio, … (délégation via Repeater)
            Repeater {
                model: root.togglesModel

                Switch {
                    Layout.fillWidth: true
                    checked: modelData.checked
                    onToggled: {
                        // Propagation backend AOS (D-Bus / applets KDE) — raccord Phase KDE fonctionnelle
                    }
                }
            }
        }

        // Curseur de luminosité (raccord UI ↔ backend backlight/Wayland)
        Slider {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.rightMargin: 12
            anchors.bottomMargin: 12
            width: 200
            height: 40
            value: brightness
            onValueChanged: brightness = value
        }
    }

    function toggleOpen() {
        root.visible = !root.visible;
        if (root.visible) {
            // Ouverture : scale 0.95->1 + fade OutCubic, 200 ms (ANIM-02)
        } else {
            root.quickSettingsClosed();
        }
    }
}
