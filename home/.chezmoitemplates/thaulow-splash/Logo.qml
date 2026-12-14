import QtQuick

// thaulow: the wordmark from the old Plymouth theme (themes/thaulow/unlock.png)
// in place of the Omarchy one. Same interface as the stock Logo.qml. Drawn at
// the bottom of the box the logo is given, so it sits just above the unlock
// field as it did under Plymouth, at its own pixel size in the boot splash
// (810 wide) and scaled with the box in the desktop's startup cover, so it
// doesn't jump in size at the handoff.
Item {
  id: logo

  property color color

  width: 810
  height: 190

  Image {
    id: image
    source: "logo.png"
    width: image.implicitWidth * logo.width / 810
    height: image.implicitHeight * logo.width / 810
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom
    smooth: false
  }
}
