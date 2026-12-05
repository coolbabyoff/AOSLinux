import QtQuick 2.15
import QtQuick.Controls 2.15

/**
 * AOS Shell — Overlay de notifications / toast — Animation ANIM-04
 *
 * - Entrée : slide vertical (y +20 → 0) + fade, 250 ms, easing OutExpo.
 * - Sortie auto (dismiss) : fade, 200 ms, easing OutCubic.
 * - Empilement : slide coordonnée selon la pile (offset vertical cumulé).
 * - Style AOS : fond sombre (#1D1D1D), bordure #172B8C, typographie sans-serif.
 */
Item {
    id: root

    // ANIM-04 : toast slide from top + fade
    property bool visible: false
    property real toastY: 20      // slide start offset (y +20 -> 0)
    property real toastOpacity: 0.0
    property int toastDurationIn: 250
    property int toastDurationOut: 200

    signal toastDismissed()

    // Toast container (pile : positionné par Shell via y/scale, piloté ici)
    Rectangle {
        id: toast
        y: root.toastY
        width: Math.min(parent ? parent.width : 320, 320)
        height: 64
        radius: 12
        color: "#1D1D1D"
        border.width: 1
        border.color: "#172B8C"

        // Entrée : slide y +20 -> 0 + fade, OutExpo, 250 ms
        // Exit : fade seul, 200 ms, OutCubic (dismiss via `visible=false` + Behavior)
        opacity: root.visible ? 1.0 : 0.0
        Behavior on opacity {
            NumberAnimation { duration: root.toastDurationOut; easing: Easing.OutCubic }
        }
        Behavior on y {
            // InExpo sur entrée via NumberAnimation pilotée ; ici Behavior simplifié
            NumberAnimation { duration: root.toastDurationIn; easing: Easing.OutExpo }
        }

        // Contenu : titre + message (labels texte simple — icônes via QML Image/SvgImage)
        Column {
            width: parent.width - 24
            anchors.centerIn: parent
            spacing: 4

            Text {
                text: "AOS"
                color: "#172B8C"
                font.pixelSize: 11
                font.bold: true
                anchors.bottomMargin: 0
            }
            Text {
                text: "Notification AOS"
                color: "#E6E6FA"
                font.pixelSize: 13
                font.bold: true
            }
            Text {
                text: "Contenu de la notification"
                color: "#B0B0C0"
                font.pixelSize: 12
                width: parent.width
                wrapMode: Text.WordWrap
            }
        }
    }

    function show() {
        root.visible = true;
        root.toastY = 0;
    }

    function hide() {
        root.visible = false;
    }
}
