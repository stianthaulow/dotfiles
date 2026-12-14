import QtQuick

// thaulow: the wordmark from the old Plymouth theme (themes/thaulow/unlock.png)
// in place of the Omarchy one. Same interface as the stock Logo.qml. Drawn at
// its own pixel size at the bottom of the box Splash.qml gives the logo, so it
// sits just above the unlock field as it did under Plymouth.
Item {
  id: logo

  property color color

  width: 810
  height: 190

  Image {
    source: "logo.png"
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom
    smooth: false
  }
}
