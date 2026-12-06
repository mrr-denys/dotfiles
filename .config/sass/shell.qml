import QtQuick
import Quickshell
import Quickshell.Io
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

  IpcHandler {
    target: "sass"
    function toggle(): void {
      if (root.shown) { root.shown = false; return }
      root.shown = true
      launcher.prepare({ query: "" })
    }
    function open(): void { root.shown = true; launcher.prepare({ query: "" }) }
    function close(): void { root.shown = false }
  }
}
