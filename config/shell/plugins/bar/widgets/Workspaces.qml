import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "omarchy.workspaces"

  function workspaceById(id) {
    var values = Hyprland.workspaces.values
    for (var i = 0; i < values.length; i++) {
      if (values[i].id === id) return values[i]
    }

    return null
  }

  function workspaceIds() {
    var ids = [1, 2, 3, 4, 5]
    var values = Hyprland.workspaces.values

    for (var i = 0; i < values.length; i++) {
      var id = values[i].id
      if (id > 0 && id <= 10 && ids.indexOf(id) === -1) ids.push(id)
    }

    ids.sort(function(left, right) { return left - right })
    return ids
  }

  function focusWorkspace(id) {
    if (!root.bar) return
    root.bar.run("hyprctl dispatch " + Util.shellQuote("hl.dsp.focus({ workspace = \"" + id + "\" })"))
  }

  // Per-workspace glyph overrides (Nerd Font). Workspaces not listed fall
  // back to their number. Matches the icon set used in the previous waybar
  // config: 1 firefox, 2 terminal, 3 chat, 4 music, 6 database, 10 gamepad.
  readonly property var icons: ({
    1: "\uDB80\uDE39", // nf-md-firefox
    2: "\uF120",       // nf-fa-terminal
    3: "\uF075",       // nf-fa-comment
    4: "\uF1BC",       // nf-fa-spotify
    6: "\uDB80\uDDBC", // nf-md-database
    10: "\uF11B"       // nf-fa-gamepad
  })

  readonly property real trailingGap: root.vertical ? 0 : Style.spaceReal(1.5)

  implicitWidth: grid.implicitWidth + trailingGap
  implicitHeight: grid.implicitHeight

  GridLayout {
    id: grid
    anchors.fill: parent
    anchors.rightMargin: root.trailingGap
    columns: root.vertical ? 1 : root.workspaceIds().length
    columnSpacing: root.vertical ? 0 : Style.space(1)
    rowSpacing: root.vertical ? Style.space(2) : 0

    Repeater {
      model: root.workspaceIds()

      WidgetButton {
        required property int modelData

        readonly property var workspace: root.workspaceById(modelData)
        readonly property bool occupied: workspace !== null && workspace.toplevels.values.length > 0
        readonly property bool focused: Hyprland.focusedWorkspace !== null && Hyprland.focusedWorkspace.id === modelData

        bar: root.bar
        // Icons come from Symbols Nerd Font, which reserves each glyph's real
        // width. In the monospace Nerd Font every icon reserves one cell and
        // overflows to the right, so wide icons sit off-centre in their slot.
        fontFamily: root.icons[modelData] !== undefined
          ? "Symbols Nerd Font"
          : (root.bar ? root.bar.fontFamily : Style.font.family)
        text: root.icons[modelData] !== undefined ? root.icons[modelData] : (modelData === 10 ? "0" : String(modelData))
        active: focused
        opacity: occupied || focused ? 1 : 0.5
        fontSize: root.icons[modelData] !== undefined
          ? Style.bar.iconFont
          : Math.round(Style.bar.iconFont * 0.8)
        horizontalMargin: 6
        verticalPadding: 6
        fixedWidth: root.vertical ? root.barSize : Style.bar.iconSlot
        fixedHeight: root.barSize
        onPressed: function() { root.focusWorkspace(modelData) }
        // Parity with the old waybar config: scroll switches to the previous
        // (up) / next (down) workspace from the focused one.
        onWheelMoved: function(delta) {
          var ids = root.workspaceIds()
          var idx = ids.indexOf(Hyprland.focusedWorkspace !== null ? Hyprland.focusedWorkspace.id : -1)
          if (idx === -1) return
          var nextId = ids[idx + (delta > 0 ? -1 : 1)]
          if (nextId === undefined) return
          root.focusWorkspace(nextId)
        }
      }
    }
  }
}
