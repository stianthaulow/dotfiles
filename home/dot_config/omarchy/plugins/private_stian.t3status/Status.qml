import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

// Orange when no T3 Code thread is working, gray while any is: Working,
// Connecting or Waiting in T3's sidebar, on this machine or the others in
// ~/.config/t3status/servers.json. ~/.local/bin/t3status-watch follows each
// server's live shell stream and prints a JSON line on every change.
BarWidget {
  id: root
  moduleName: "stian.t3status"

  readonly property string bin: Quickshell.env("HOME") + "/.local/bin/"

  property int working: -1 // -1 = unknown
  property var servers: ({})
  property string problem: "starting"

  readonly property color orange: "#ff8c1a"
  readonly property color gray: "#7f7f7f"

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  // Issue missing tokens, then watch. Restarts if the watcher ever exits.
  Process {
    id: setup
    command: [root.bin + "t3status-auth"]
    running: true
    onExited: watcher.running = true
  }

  Process {
    id: watcher
    command: [root.bin + "t3status-watch"]
    stdout: SplitParser {
      onRead: function(line) {
        try {
          var s = JSON.parse(line)
          root.working = Number(s.working)
          root.servers = s.servers || {}
          root.problem = root.working < 0 ? "T3 Code not answering here" : ""
        } catch (e) {}
      }
    }
    onExited: {
      root.working = -1
      root.problem = "watcher stopped; restarting"
      restart.start()
    }
  }

  Timer {
    id: restart
    interval: 10000
    onTriggered: setup.running = true
  }

  function tooltip() {
    if (root.working < 0) return "T3 Code: " + root.problem
    var parts = []
    for (var k in root.servers) parts.push(k + " " + root.servers[k])
    return (root.working === 0 ? "T3 Code: idle" : "T3 Code: " + root.working + " working")
      + (parts.length > 1 ? " (" + parts.join(", ") + ")" : "")
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: ""
    slotSize: Style.bar.statusSlot
    foreground: root.working === 0 ? root.orange : root.gray
    dimmed: root.working < 0
    tooltipText: root.tooltip()
    onPressed: Quickshell.execDetached(["hyprctl", "dispatch", "focuswindow", "class:com.t3tools.T3Code"])
  }
}
