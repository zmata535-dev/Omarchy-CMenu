import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Io
import "."

Item {
  id: root

  property bool opened: false
  property bool screenDimmed: false
  property bool barGrayActive: false
  property string targetAddress: ""
  property int cornerSize: 8
  readonly property bool tiledTarget: {
    var target = currentTarget()
    var workspace = Hyprland.focusedWorkspace
    if (!target || !target.address || !workspace || !target.workspace
        || String(target.workspace.id) !== String(workspace.id)) return false
    var ipc = target.lastIpcObject
    var floating = ipc ? ipc.floating : target.floating
    return floating === false || floating === 0 || floating === "0" || floating === "false"
  }

  function currentTarget() {
    var waylandActive = ToplevelManager.activeToplevel
    var toplevels = Hyprland.toplevels.values
    if (waylandActive) {
      for (var i = 0; i < toplevels.length; i++)
        if (toplevels[i].wayland === waylandActive) return toplevels[i]
      return null
    }
    return Hyprland.activeToplevel
  }

  function open() {
    if (screenDimmed || barGrayActive) return
    var target = currentTarget()
    if (!target || !target.address) return
    targetAddress = String(target.address)
    opened = true
  }

  function close() {
    opened = false
    targetAddress = ""
  }

  function toggle() {
    if (opened) close()
    else open()
  }

  function applyWidth(percent) {
    if (!tiledTarget) return
    Quickshell.execDetached([
      "hyprctl", "dispatch", "hl.dsp.layout(\"colresize " + (percent / 100).toFixed(2) + "\")"
    ])
  }

  function fullscreen() {
    if (!tiledTarget) return
    Quickshell.execDetached([
      "hyprctl", "dispatch", "hl.dsp.window.fullscreen({ mode = \"fullscreen\", action = \"set\" })"
    ])
  }

  function center() {
    if (!tiledTarget) return
    Quickshell.execDetached(["hyprctl", "dispatch", "hl.dsp.layout(\"center\")"])
  }

  function closeFocused() {
    var target = null
    var toplevels = Hyprland.toplevels.values
    for (var i = 0; i < toplevels.length; i++) {
      if (String(toplevels[i].address) === targetAddress) {
        target = toplevels[i]
        break
      }
    }
    if (!target || !target.wayland || typeof target.wayland.close !== "function") return
    target.wayland.close()
    close()
  }

  onScreenDimmedChanged: if (screenDimmed) close()
  onBarGrayActiveChanged: if (barGrayActive) close()

  FileView {
    path: Quickshell.env("HOME") + "/.config/omarchy/hot-corners.json"
    watchChanges: true
    printErrors: false
    onLoaded: {
      try {
        var data = JSON.parse(String(text() || "{}"))
        if (Number.isFinite(Number(data.size)) && Number(data.size) > 0)
          root.cornerSize = Math.round(Number(data.size))
      } catch (e) {}
    }
  }

  Component { id: cMenuComponent; CMenu { service: root } }
  Loader {
    active: !root.screenDimmed && !root.barGrayActive
    sourceComponent: cMenuComponent
  }

  IpcHandler {
    target: "io.github.zmata535-dev.cmenu"
    function open(): void { root.open() }
    function close(): void { root.close() }
    function toggle(): void { root.toggle() }
    function setScreenDimmed(value: string): void { root.screenDimmed = value === "true" }
    function setBarGrayActive(value: string): void { root.barGrayActive = value === "true" }
  }
}
