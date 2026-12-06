// Appearance themes from ~/.config/theme: one row per palette directory,
// applied through our own theme-set script.

// "tokyo-night" -> "Tokyo Night".
function displayName(slug) {
  return String(slug).replace(/(^|-)([a-z])/g, function(m, sep, c) { return sep + c.toUpperCase() }).replace(/-/g, " ")
}

function parseNames(text) {
  var out = [], seen = {}
  String(text || "").split("\n").forEach(function(line) {
    var name = line.replace(/\s*\*$/, "").trim()
    if (!name || seen[name]) return
    seen[name] = true
    out.push({ slug: name, name: displayName(name), image: "" })
  })
  return out.sort(function(a, b) { return a.name.localeCompare(b.name) })
}

function sections(themes, current, query) {
  var needle = String(query || "").trim().toLowerCase()
  var rows = (themes || []).filter(function(t) {
    return !needle || t.name.toLowerCase().indexOf(needle) >= 0 || t.slug.indexOf(needle) >= 0
  }).map(function(t) {
    return { candidate: {
      id: "theme:" + t.slug, type: "command", kind: "theme", title: t.name, subtitle: "",
      typeLabel: t.slug === current ? "Current" : "", checked: t.slug === current,
      glyph: "", rootSearch: { when: "always" }
    } }
  })
  return rows.length ? [{ id: "themes", title: "", rows: rows }] : []
}

function detail(theme, current) {
  return {
    category: "image", text: "", color: "", image: theme.image,
    info: [{ label: "Theme", value: theme.name }].concat(theme.slug === current ? [{ label: "Status", value: "Current theme" }] : [])
  }
}

function actionsFor(theme, current) {
  return [{ id: "open", title: theme.slug === current ? "Reapply Theme" : "Apply Theme", shortcut: "↵", section: "primary", icon: "" }]
}

if (typeof module !== "undefined") {
  module.exports = { displayName: displayName, parseNames: parseNames, sections: sections, detail: detail, actionsFor: actionsFor }
}
