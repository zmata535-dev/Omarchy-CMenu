import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons
import qs.Ui as Ui

Item {
  id: root
  required property var service

  Variants {
    model: Quickshell.screens

    Scope {
      id: screenScope
      required property var modelData

      PanelWindow {
        id: menuWindow
        screen: screenScope.modelData
        visible: root.service.opened && Hyprland.monitorFor(screenScope.modelData) === Hyprland.focusedMonitor
        color: "transparent"
        implicitWidth: Style.space(72)
        implicitHeight: root.service.tiledTarget ? Style.space(410) : Style.space(66)
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.aboveWindows: true
        WlrLayershell.namespace: "io.github.zmata535-dev.cmenu"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        anchors { top: true; left: true }
        margins { top: root.service.cornerSize + Style.space(10); left: Style.space(10) }

        Ui.BorderSurface {
          anchors.fill: parent
          radius: Style.cornerRadius
          color: Commons.Color.popups.background
          borderSpec: Border.surfaceSpec("popups", "border", Commons.Color.popups.border, Style.normalBorderWidth)

          Column {
            anchors.fill: parent
            anchors.margins: Style.space(8)
            spacing: Style.space(6)

            Repeater {
              model: root.service.tiledTarget ? [
                { glyph: "×", action: "close" },
                { action: "width", value: 30 },
                { action: "width", value: 50 },
                { action: "width", value: 69 },
                { action: "width", value: 92 },
                { action: "width", value: 100 },
                { glyph: "󰊓", action: "fullscreen" },
                { glyph: "󰁌", action: "center" }
              ] : [ { glyph: "×", action: "close" } ]

              delegate: Ui.Button {
                required property var modelData
                width: parent.width
                height: Style.space(44)
                scale: 0.7
                bordered: true
                iconText: modelData.action === "width" || modelData.action === "center" ? "" : modelData.glyph
                iconSize: Style.space(modelData.action === "fullscreen" ? 30 : 24)
                foreground: Commons.Color.popups.text
                fontFamily: Style.font.family
                onClicked: {
                  if (modelData.action === "close") root.service.closeFocused()
                  else if (modelData.action === "width") root.service.applyWidth(modelData.value)
                  else if (modelData.action === "fullscreen") root.service.fullscreen()
                  else if (modelData.action === "center") root.service.center()
                }
                Canvas {
                  anchors.centerIn: parent
                  width: Style.space(26)
                  height: Style.space(26)
                  visible: modelData.action === "width" || modelData.action === "center"
                  onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    ctx.save()
                    ctx.scale(width / 26, height / 26)
                    ctx.strokeStyle = Commons.Color.popups.text.toString()
                    ctx.lineWidth = 1.7
                    ctx.lineJoin = "round"
                    ctx.lineCap = "round"

                    if (modelData.action === "center") {
                      // The arrows point inward toward the centered column.
                      ctx.strokeRect(2.5, 3.5, 21, 19)
                      ctx.strokeRect(9, 6.5, 8, 13)
                      ctx.beginPath()
                      ctx.moveTo(4, 13); ctx.lineTo(8, 13)
                      ctx.lineTo(6.5, 11.5); ctx.moveTo(8, 13); ctx.lineTo(6.5, 14.5)
                      ctx.moveTo(22, 13); ctx.lineTo(18, 13)
                      ctx.lineTo(19.5, 11.5); ctx.moveTo(18, 13); ctx.lineTo(19.5, 14.5)
                      ctx.stroke()
                    } else if (Number(modelData.value) === 100) {
                      // Full width uses outward arrows, separating it visually
                      // from the nearly full-width 92% pane glyph.
                      ctx.strokeRect(4, 5, 18, 16)
                      ctx.beginPath()
                      ctx.moveTo(4, 13); ctx.lineTo(1.5, 13)
                      ctx.lineTo(4, 10.5); ctx.moveTo(1.5, 13); ctx.lineTo(4, 15.5)
                      ctx.moveTo(22, 13); ctx.lineTo(24.5, 13)
                      ctx.lineTo(22, 10.5); ctx.moveTo(24.5, 13); ctx.lineTo(22, 15.5)
                      ctx.stroke()
                    } else {
                      // Width presets show an outlined column inside the frame.
                      ctx.strokeRect(2.5, 3.5, 21, 19)
                      var fraction = Math.max(0, Math.min(1, Number(modelData.value) / 100))
                      var paneWidth = 18 * fraction
                      ctx.strokeRect(4 + (18 - paneWidth) / 2, 6.5, paneWidth, 13)
                    }
                    ctx.restore()
                  }
                  onWidthChanged: requestPaint()
                  onHeightChanged: requestPaint()
                }
              }
            }
          }
        }
      }

      HyprlandFocusGrab {
        active: root.service.opened && Hyprland.monitorFor(screenScope.modelData) === Hyprland.focusedMonitor
        windows: [menuWindow]
        onCleared: root.service.close()
      }
    }
  }
}
