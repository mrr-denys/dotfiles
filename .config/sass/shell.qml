import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import "ui"

ShellRoot {
  id: root
  property bool shown: false

  Backend { id: backend }

  LauncherWindow {
    id: launcher
    backend: backend
    shown: root.shown
    onDismissRequested: root.shown = false
  }

  // SUPER+Space is dispatched by Hyprland straight into this process, so
  // toggling costs no process spawn and no IPC round-trip.
  GlobalShortcut {
    appid: "sass"
    name: "toggle"
    description: "Toggle the Sass launcher"
    onPressed: root.toggleLauncher()
  }

  function toggleLauncher() {
    if (root.shown) { root.shown = false; return }
    root.shown = true
    launcher.prepare({ query: "" })
  }

  IpcHandler {
    target: "sass"
    function toggle(): void { root.toggleLauncher() }
    function open(): void { root.shown = true; launcher.prepare({ query: "" }) }
    function close(): void { root.shown = false }
  }
}
