import QtQuick
import sass.Commons

// Right-hand preview + metadata pane, the shape Raycast uses for Clipboard
// History and other commands that expose a detail model.
Item {
  id: pane

  property var look
  property real zoom: 1
  property var detail: null

  readonly property bool hasDetail: pane.detail !== null

  Rectangle {
    anchors.fill: parent
    anchors.leftMargin: Math.round(8 * pane.zoom)
    anchors.rightMargin: Math.round(4 * pane.zoom)
    radius: Math.round(8 * pane.zoom)
    color: Util.alpha(pane.look.foreground, 0.04)
    visible: pane.hasDetail
  }

  Flickable {
    visible: pane.hasDetail
    anchors.fill: parent
    anchors.leftMargin: Math.round(8 * pane.zoom)
    anchors.rightMargin: Math.round(4 * pane.zoom)
    anchors.topMargin: Math.round(8 * pane.zoom)
    anchors.bottomMargin: Math.round(8 * pane.zoom)
    contentHeight: content.height
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    Column {
      id: content
      width: parent.width - Math.round(20 * pane.zoom)
      x: Math.round(10 * pane.zoom)
      spacing: Math.round(10 * pane.zoom)

      // Text preview: Raycast shows the copied text itself, wrapped and
      // clipped rather than truncated with an ellipsis.
      Text {
        width: parent.width
        visible: pane.detail && pane.detail.text !== ""
        text: pane.detail ? pane.detail.text : ""
        color: pane.look.foreground
        opacity: 0.9
        wrapMode: Text.WrapAtWordBoundaryOrAnywhere
        maximumLineCount: 9
        elide: Text.ElideRight
        clip: true
        font.family: pane.look.fontFamily
        font.pixelSize: Math.round(12 * pane.zoom)
        lineHeight: 1.15
      }

      Image {
        width: parent.width
        height: Math.min(Math.round(150 * pane.zoom), width / Math.max(0.01, implicitWidth / implicitHeight))
        visible: pane.detail && pane.detail.image !== ""
        source: pane.detail && pane.detail.image !== "" ? "file://" + pane.detail.image : ""
        fillMode: Image.PreserveAspectFit
        smooth: true
        asynchronous: true
      }

      Row {
        spacing: Math.round(8 * pane.zoom)
        visible: pane.detail && pane.detail.color !== ""

        Rectangle {
          width: Math.round(22 * pane.zoom)
          height: width
          radius: Math.round(5 * pane.zoom)
          color: pane.detail ? pane.detail.color : "transparent"
          border.width: 1
          border.color: Util.alpha(pane.look.foreground, 0.2)
        }
        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: pane.detail ? pane.detail.color : ""
          color: pane.look.foreground
          opacity: 0.8
          font.family: pane.look.fontFamily
          font.pixelSize: Math.round(12 * pane.zoom)
        }
      }

      Rectangle {
        width: parent.width
        height: Style.spacing.hairline
        color: Util.alpha(pane.look.foreground, 0.10)
        visible: pane.detail !== null && infoColumn.count > 0 && (pane.detail.text !== "" || pane.detail.image !== "" || pane.detail.color !== "")
      }

      Column {
        id: infoColumn
        width: parent.width
        spacing: Math.round(2 * pane.zoom)

        Repeater {
          model: pane.detail ? pane.detail.info : []

          Item {
            required property var modelData
            width: infoColumn.width
            height: Math.round(26 * pane.zoom)

            Text {
              anchors.left: parent.left
              anchors.verticalCenter: parent.verticalCenter
              text: modelData.label
              color: pane.look.foreground
              opacity: 0.5
              font.family: pane.look.fontFamily
              font.pixelSize: Math.round(12 * pane.zoom)
            }
            Text {
              anchors.right: parent.right
              anchors.verticalCenter: parent.verticalCenter
              width: Math.round(parent.width * 0.55)
              horizontalAlignment: Text.AlignRight
              text: modelData.value
              color: pane.look.foreground
              opacity: 0.9
              elide: Text.ElideRight
              font.family: pane.look.fontFamily
              font.pixelSize: Math.round(12 * pane.zoom)
            }
          }
        }
      }
    }
  }
}
