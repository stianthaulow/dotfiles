import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

// Asks the local T3 Code server (its MCP endpoint, read-only) how many threads
// are in flight, here and on every environment linked to it. Orange when none
// are, gray while any is.
//
// Token: ~/.config/t3status/mcp.json, kept fresh by ~/.local/bin/t3status-auth.
BarWidget {
  id: root
  moduleName: "stian.t3status"

  readonly property string configPath: Quickshell.env("HOME") + "/.config/t3status/mcp.json"
  readonly property var busyStatuses: ["queued", "preparing", "starting", "running", "waiting"]

  property string url: ""
  property string token: ""
  property double expiresAt: 0
  property string sessionId: ""
  property var linked: []          // linked environment ids, refreshed every minute
  property int working: -1         // -1 = unknown
  property var perEnv: ({})        // env key -> count, for the tooltip
  property string problem: ""
  property bool polling: false
  property int pollsSinceLinks: 1000

  readonly property color orange: "#ff8c1a"
  readonly property color gray: "#7f7f7f"

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  function rpc(method, params, done) {
    var xhr = new XMLHttpRequest()
    xhr.onreadystatechange = function() {
      if (xhr.readyState !== XMLHttpRequest.DONE) return
      var sid = xhr.getResponseHeader("mcp-session-id")
      if (sid) root.sessionId = sid
      var body = null
      try { body = JSON.parse(xhr.responseText) } catch (e) {}
      done(xhr.status, body)
    }
    xhr.open("POST", root.url)
    xhr.setRequestHeader("Authorization", "Bearer " + root.token)
    xhr.setRequestHeader("Content-Type", "application/json")
    xhr.setRequestHeader("Accept", "application/json, text/event-stream")
    if (root.sessionId !== "") xhr.setRequestHeader("mcp-session-id", root.sessionId)
    xhr.send(JSON.stringify({ jsonrpc: "2.0", id: Date.now(), method: method, params: params || {} }))
  }

  // Calls a tool and hands back its parsed JSON result, or null on any error.
  function tool(name, args, done) {
    rpc("tools/call", { name: name, arguments: args }, function(status, body) {
      if (status === 401) { root.renew(); return done(null, "auth") }
      if (status === 404 || status === 400) root.sessionId = ""
      var text = body && body.result && !body.result.isError && body.result.content && body.result.content[0]
        ? body.result.content[0].text : null
      var parsed = null
      try { parsed = text ? JSON.parse(text) : null } catch (e) {}
      done(parsed, parsed ? "" : "error")
    })
  }

  function ensureSession(next) {
    if (root.sessionId !== "") return next()
    rpc("initialize", {
      protocolVersion: "2025-06-18",
      capabilities: {},
      clientInfo: { name: "omarchy-t3status", version: "1" }
    }, function(status) {
      if (status === 401) { root.renew(); return root.finish(-1, "T3 Code token rejected; renewing") }
      if (status !== 200 || root.sessionId === "") return root.finish(-1, "T3 Code not answering")
      rpc("notifications/initialized", {}, function() { next() })
    })
  }

  function poll() {
    if (root.polling) return
    if (root.token === "" || root.url === "") return root.finish(-1, "No T3 Code token yet")
    if (root.expiresAt > 0 && root.expiresAt * 1000 - Date.now() < 7 * 86400000) root.renew()
    root.polling = true
    ensureSession(function() {
      if (root.pollsSinceLinks++ >= 15) {
        root.pollsSinceLinks = 0
        tool("t3_environment_links", {}, function(r) {
          if (r && r.links) root.linked = r.links
            .filter(function(l) { return l.status !== "expired" })
            .map(function(l) { return { id: l.environmentId, label: l.label } })
          root.countAll()
        })
      } else root.countAll()
    })
  }

  // Local environment plus each linked one. A linked machine that is asleep
  // errors out and counts as 0; only the local answer decides "unknown".
  function countAll() {
    var targets = [{ id: "", label: "here" }].concat(root.linked)
    var pending = targets.length
    var total = 0
    var localOk = false
    var counts = {}
    targets.forEach(function(t) {
      var args = { allProjects: true, statuses: root.busyStatuses, limit: 100 }
      if (t.id !== "") args.environmentId = t.id
      tool("t3_thread_list", args, function(r) {
        if (r) {
          var n = Number(r.total !== undefined ? r.total : (r.threads || []).length)
          counts[t.label] = n
          total += n
          if (t.id === "") localOk = true
        } else if (t.id !== "") counts[t.label] = "unreachable"
        if (--pending === 0) {
          root.perEnv = counts
          root.finish(localOk ? total : -1, localOk ? "" : "T3 Code query failed")
        }
      })
    })
  }

  function finish(n, problem) {
    root.working = n
    root.problem = problem
    root.polling = false
  }

  function renew() {
    if (!renewProc.running) renewProc.running = true
  }

  property FileView config: FileView {
    path: root.configPath
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: {
      try {
        var c = JSON.parse(text())
        root.url = String(c.url || "")
        root.token = String(c.token || "")
        root.expiresAt = Number(c.expiresAt || 0)
      } catch (e) {
        root.token = ""
      }
      root.sessionId = ""
      root.poll()
    }
    onLoadFailed: root.renew()
  }

  Process {
    id: renewProc
    command: [Quickshell.env("HOME") + "/.local/bin/t3status-auth"]
    onExited: root.config.reload()
  }

  Timer {
    interval: Math.max(1000, Number(root.setting("pollIntervalMs", 4000)))
    running: true
    repeat: true
    onTriggered: root.poll()
  }

  function tooltip() {
    if (root.working < 0) return "T3 Code: " + (root.problem || "state unavailable")
    var parts = []
    for (var k in root.perEnv) parts.push(k + " " + root.perEnv[k])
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
