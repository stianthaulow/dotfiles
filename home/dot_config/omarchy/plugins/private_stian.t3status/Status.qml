import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

// Counts runs in T3 Code's local state database that are still in flight.
// Only this machine's threads: linked environments keep their own database.
BarWidget {
  id: root
  moduleName: "stian.t3status"

  readonly property string dbPath: Quickshell.env("HOME") + "/.t3/userdata/statev2.sqlite"
  readonly property string query:
    "select count(*) from orchestration_v2_projection_runs r " +
    "join orchestration_v2_projection_threads t using(thread_id) " +
    "where r.status in ('queued','preparing','starting','running') " +
    "and t.deleted_at is null and t.archived_at is null"

  property int working: -1 // -1 = unknown (no database or query failed)

  readonly property color orange: "#ff8c1a"
  readonly property color gray: "#7f7f7f"

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  Process {
    id: poll
    command: ["sqlite3", "-readonly", root.dbPath, root.query]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        var n = parseInt(text.trim(), 10)
        root.working = isFinite(n) ? n : -1
      }
    }
    onExited: function(code) { if (code !== 0) root.working = -1 }
  }

  Timer {
    interval: Math.max(1000, Number(root.setting("pollIntervalMs", 3000)))
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: if (!poll.running) poll.running = true
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: ""
    slotSize: Style.bar.statusSlot
    foreground: root.working === 0 ? root.orange : root.gray
    dimmed: root.working < 0
    tooltipText: root.working < 0 ? "T3 Code: state unavailable"
      : root.working === 0 ? "T3 Code: idle"
      : "T3 Code: " + root.working + " working"
    onPressed: Quickshell.execDetached(["hyprctl", "dispatch", "focuswindow", "class:com.t3tools.T3Code"])
  }
}
