import QtQuick
import Quickshell
import Quickshell.Io
import "../core/Menu.js" as Menu

// Our menu: reads two JSONC files, merges them (extensions override the
// defaults), then evaluates the when/checked/disabled shell guards.
Item {
  id: source

  readonly property string defaultPath: Quickshell.env("HOME") + "/.config/sass/menu/default.jsonc"
  readonly property string userPath: Quickshell.env("HOME") + "/.config/sass/menu/extensions.jsonc"

  property var defaultItems: []
  property var userItems: []
  property var tree: Menu.buildTree([], [])
  property var guards: ({ when: {}, checked: {}, disabled: {} })
  property bool loading: guardProc.running
  property int revision: 0

  signal message(string level, string text, var metadata)

  function guardItems(tree) {
    var items = Object.create(null)
    for (var i = 0; i < tree.order.length; i++) {
      var id = tree.order[i]
      if (!Object.prototype.hasOwnProperty.call(tree.items, id)) continue
      var item = tree.items[id]
      if (item && /^[A-Za-z0-9._-]+$/.test(item.id)) items[item.id] = item
    }
    return items
  }

  function guardKeys(items) {
    var keys = []
    for (var id in items) {
      if (items[id].when) keys.push(id + ":w")
      if (items[id].checked) keys.push(id + ":c")
      if (items[id].disabled) keys.push(id + ":d")
    }
    return keys
  }

  function finishGuards(exitCode, exitStatus) {
    var tree = guardProc.requestTree
    var expected = guardProc.expectedGuards
    guardProc.requestTree = null
    guardProc.expectedGuards = []
    if (!tree) return
    if (tree !== source.tree) { source.refresh(); return }
    if (exitCode !== 0 || exitStatus !== 0) {
      source.message("warning", "Menu guard refresh failed; keeping previous results.", null)
      return
    }
    var received = Object.create(null)
    var lines = guardProc.collected.split("\n")
    for (var i = 0; i < lines.length; i++) {
      var match = /^([A-Za-z0-9._-]+:[wcd]):[01]$/.exec(lines[i].trim())
      if (match) received[match[1]] = true
    }
    for (var j = 0; j < expected.length; j++) {
      if (!received[expected[j]]) {
        source.message("warning", "Menu guard refresh was incomplete; keeping previous results.", null)
        return
      }
    }
    source.guards = Menu.parseGuardOutput(guardProc.collected)
    source.revision++
  }

  function rebuild() {
    source.tree = Menu.buildTree(source.defaultItems, source.userItems)
    source.revision++
    source.refresh()
  }

  function refresh() {
    if (guardProc.running) return
    var items = source.guardItems(source.tree)
    var script = Menu.guardScript(source.tree)
    if (!script) return
    guardProc.collected = ""
    guardProc.requestTree = source.tree
    guardProc.expectedGuards = source.guardKeys(items)
    guardProc.command = ["bash", "-lc", script]
    guardProc.running = true
  }

  function load(which, text) {
    var parsed = Menu.parse(text)
    if (parsed.error) source.message("warning", "ignoring unreadable " + (which === "user" ? source.userPath : source.defaultPath) + ": " + parsed.error, null)
    if (which === "user") source.userItems = parsed.items
    else source.defaultItems = parsed.items
    source.rebuild()
  }

  Process {
    id: guardProc
    property string collected: ""
    property var requestTree: null
    property var expectedGuards: []
    stdout: SplitParser { onRead: function(line) { guardProc.collected += line + "\n" } }
    onExited: function(exitCode, exitStatus) { source.finishGuards(exitCode, exitStatus) }
  }

  FileView {
    path: source.defaultPath
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: source.load("default", text())
    onLoadFailed: { source.message("warning", "Menu not found at " + source.defaultPath, null); source.load("default", "") }
  }

  FileView {
    path: source.userPath
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: source.load("user", text())
    onLoadFailed: source.load("user", "")
  }
}
