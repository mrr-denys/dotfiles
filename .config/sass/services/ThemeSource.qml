import QtQuick
import Quickshell
import Quickshell.Io
import "../core/Themes.js" as Themes

// Appearance themes from ~/.config/theme. Applying one runs our own
// theme-set script; the list is refreshed whenever the view opens.
Item {
  id: source

  property var themes: []
  property string current: ""
  readonly property bool loading: rows.running
  signal loaded()

  function refresh() { if (!rows.running) rows.running = true }
  function apply(slug) { Quickshell.execDetached([Quickshell.env("HOME") + "/.config/theme/scripts/theme-set.sh", slug]) }

  Process {
    id: rows
    command: ["bash", "-lc", Quickshell.env("HOME") + "/.config/theme/scripts/theme-list.sh"]
    stdout: StdioCollector {
      onStreamFinished: {
        source.themes = Themes.parseNames(text)
        source.loaded()
      }
    }
  }

  FileView {
    path: Quickshell.env("HOME") + "/.config/theme/current"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: { source.current = text().trim(); source.loaded() }
  }
}
