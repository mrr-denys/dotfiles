import QtQuick
import Quickshell
import sass.Commons

// One launcher row: section header, or a result with icon, title, subtitle.
Item {
  id: row

  property var look
  property var appLibrary: null
  property real zoom: 1
  property bool selected: false
  property bool isHovered: false

  required property int index
  required property string rowKind
  required property string itemId
  required property string title
  required property string subtitle
  required property string glyph
  required property string glyphFont
  required property string iconName
  required property string iconFile
  required property string thumbnail
  required property string typeLabel
  required property string alias
  required property bool checked

  signal hovered(int index, var item, var mouse)
  signal clicked(int index)

  readonly property bool isSection: row.rowKind === "section"
  readonly property string label: row.typeLabel !== "" ? row.typeLabel : row.alias
  readonly property string resolvedIcon: row.iconName !== "" ? Quickshell.iconPath(row.iconName, true) : ""
  readonly property bool hasThumb: row.thumbnail !== ""
  readonly property bool hasIconFile: row.iconFile !== ""
  readonly property bool showFallback: !row.isSection && row.glyph === "" && row.iconName !== "" && row.resolvedIcon === ""

  width: ListView.view ? ListView.view.width : implicitWidth
  implicitHeight: row.isSection ? Math.round(26 * row.zoom) : Math.round(44 * row.zoom)
  required property int count

  Rectangle {
    anchors.fill: parent
    anchors.leftMargin: Math.round(8 * row.zoom)
    anchors.rightMargin: Math.round(8 * row.zoom)
    anchors.topMargin: Math.round(1 * row.zoom)
    anchors.bottomMargin: Math.round(1 * row.zoom)
    visible: !row.isSection
    radius: Math.round(8 * row.zoom)
    color: row.selected ? row.look.selectedBackground : (row.isHovered ? Util.alpha(row.look.foreground, 0.05) : "transparent")
    border.width: row.selected ? 1 : 0
    border.color: Util.alpha(row.look.foreground, 0.14)
  }

  Text {
    id: sectionTitle
    visible: row.isSection
    anchors.left: parent.left
    anchors.leftMargin: Math.round(12 * row.zoom)
    anchors.verticalCenter: parent.verticalCenter
    text: row.title
    color: row.look.foreground
    opacity: 0.8
    font.family: row.look.fontFamily
    font.pixelSize: Math.round(11 * row.zoom)
    font.weight: Font.DemiBold
  }

  Text {
    visible: row.isSection && row.count > 0
    anchors.left: parent.left
    anchors.leftMargin: Math.round(12 * row.zoom) + sectionTitle.implicitWidth + Math.round(10 * row.zoom)
    anchors.verticalCenter: parent.verticalCenter
    text: row.count + (row.count === 1 ? " item" : " items")
    color: row.look.foreground
    opacity: 0.4
    font.family: row.look.fontFamily
    font.pixelSize: Math.round(11 * row.zoom)
  }

  Image {
    visible: !row.isSection && row.hasIconFile
    anchors.left: parent.left
    anchors.leftMargin: Math.round(14 * row.zoom)
    anchors.verticalCenter: parent.verticalCenter
    width: Math.round(20 * row.zoom)
    height: width
    source: row.iconFile
    sourceSize.width: width * 2
    sourceSize.height: height * 2
    fillMode: Image.PreserveAspectFit
    smooth: true
    asynchronous: true
  }

  Rectangle {
    visible: !row.isSection && row.hasThumb && !row.hasIconFile
    anchors.left: parent.left
    anchors.leftMargin: Math.round(14 * row.zoom)
    anchors.verticalCenter: parent.verticalCenter
    width: Math.round(22 * row.zoom)
    height: width
    radius: Math.round(4 * row.zoom)
    clip: true
    color: Util.alpha(row.look.foreground, 0.08)

    Image {
      anchors.fill: parent
      source: row.thumbnail
      fillMode: Image.PreserveAspectCrop
      sourceSize.width: parent.width * 2
      sourceSize.height: parent.height * 2
      smooth: true
      asynchronous: true
    }
  }

  Image {
    visible: !row.isSection && !row.hasIconFile && !row.hasThumb && row.glyph === "" && row.resolvedIcon !== ""
    anchors.left: parent.left
    anchors.leftMargin: Math.round(14 * row.zoom)
    anchors.verticalCenter: parent.verticalCenter
    width: Math.round(20 * row.zoom)
    height: width
    source: row.resolvedIcon
    sourceSize.width: width * 2
    sourceSize.height: height * 2
    fillMode: Image.PreserveAspectFit
    smooth: true
  }

  Rectangle {
    visible: row.showFallback && !row.hasIconFile && !row.hasThumb
    anchors.left: parent.left
    anchors.leftMargin: Math.round(14 * row.zoom)
    anchors.verticalCenter: parent.verticalCenter
    width: Math.round(20 * row.zoom)
    height: width
    radius: Math.round(5 * row.zoom)
    color: Util.alpha(row.look.foreground, 0.10)

    Text {
      anchors.centerIn: parent
      text: row.title ? row.title.charAt(0).toUpperCase() : "?"
      color: row.look.foreground
      opacity: 0.7
      font.family: row.look.fontFamily
      font.pixelSize: Math.round(10 * row.zoom)
      font.weight: Font.DemiBold
    }
  }

  Text {
    visible: !row.isSection && !row.hasIconFile && !row.hasThumb && row.glyph !== ""
    anchors.left: parent.left
    anchors.leftMargin: Math.round(13 * row.zoom)
    anchors.verticalCenter: parent.verticalCenter
    width: Math.round(26 * row.zoom)
    horizontalAlignment: Text.AlignHCenter
    text: row.glyph
    color: row.look.foreground
    opacity: 0.9
    font.family: row.glyphFont || "JetBrainsMono Nerd Font"
    font.pixelSize: Math.round(17 * row.zoom)
  }

  Row {
    id: textCol
    visible: !row.isSection
    anchors.left: parent.left
    anchors.leftMargin: Math.round(44 * row.zoom)
    anchors.right: rightSide.left
    anchors.rightMargin: Math.round(10 * row.zoom)
    anchors.verticalCenter: parent.verticalCenter
    spacing: Math.round(8 * row.zoom)

    Text {
      id: titleText
      text: row.title
      color: row.look.foreground
      elide: Text.ElideRight
      width: Math.min(implicitWidth, Math.max(0, textCol.width - (subtitleText.visible ? subtitleText.implicitWidth + textCol.spacing : 0)))
      font.family: row.look.fontFamily
      font.pixelSize: Math.round(13 * row.zoom)
      font.weight: row.selected ? Font.DemiBold : Font.Normal
    }
    Text {
      id: subtitleText
      visible: row.subtitle !== ""
      text: row.subtitle
      color: row.look.foreground
      opacity: 0.6
      elide: Text.ElideRight
      width: Math.min(implicitWidth, Math.max(0, textCol.width - titleText.width - textCol.spacing))
      font.family: row.look.fontFamily
      font.pixelSize: Math.round(13 * row.zoom)
    }
  }

  Row {
    id: rightSide
    anchors.right: parent.right
    anchors.rightMargin: Math.round(14 * row.zoom)
    anchors.verticalCenter: parent.verticalCenter
    spacing: Math.round(8 * row.zoom)

    Text {
      visible: row.checked
      text: "\uf00c"
      color: row.look.accent
      font.family: "JetBrainsMono Nerd Font"
      font.pixelSize: Math.round(12 * row.zoom)
    }
    Text {
      visible: row.label !== ""
      text: row.label
      color: row.look.foreground
      opacity: 0.5
      font.family: row.look.fontFamily
      font.pixelSize: Math.round(11 * row.zoom)
    }
  }

  MouseArea {
    id: hoverArea
    anchors.fill: parent
    hoverEnabled: true
    onPositionChanged: function(mouse) { row.hovered(row.index, null, mouse) }
    onClicked: row.clicked(row.index)
  }

  Binding { target: row; property: "isHovered"; value: hoverArea.containsMouse }
}
