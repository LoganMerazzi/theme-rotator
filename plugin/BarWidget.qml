import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// Bar widget for theme-rotator (~/.local/bin/theme-rotator).
// Left click: card with the current theme, Next, Download new, Pin/Unpin.
// Right click: next theme right away.
BarWidget {
  id: root
  moduleName: "logan.theme-rotator"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  readonly property string home: Quickshell.env("HOME") || ""
  readonly property string tool: home + "/.local/bin/theme-rotator"

  // Last reading of `theme-rotator status --json`.
  property string current: ""
  property string origin: "installed"   // installed | temporary | pinned
  property string interval: ""
  property bool timerOn: false
  property string nextIn: ""
  property bool onBoot: false
  property bool missing: false

  property bool busy: actionProc.running
  property bool failed: false
  property bool popupOpen: false

  function close() { popupOpen = false }

  function refresh() {
    if (!statusProc.running) statusProc.running = true
  }

  function run(args) {
    if (actionProc.running) return
    root.failed = false
    actionProc.command = [root.tool].concat(args)
    actionProc.running = true
  }

  function parseStatus(text) {
    let data
    try { data = JSON.parse(text) } catch (e) { return }
    if (!data || typeof data !== "object") return
    root.current = String(data.current || "").slice(0, 80)
    const o = String(data.origin || "")
    root.origin = (o === "temporary" || o === "pinned") ? o : "installed"
    root.interval = String(data.interval || "").slice(0, 12)
    root.timerOn = data.timer === true
    root.nextIn = String(data.next_in || "").slice(0, 12)
    root.onBoot = data.on_boot === true
  }

  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  Process {
    id: statusProc
    command: [root.tool, "status", "--json"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.parseStatus(text)
    }
    onExited: function(exitCode) { root.missing = exitCode === 127 }
  }

  Process {
    id: actionProc
    onExited: function(exitCode) {
      root.failed = exitCode !== 0
      root.refresh()
    }
  }

  // Follow theme changes made anywhere (timer, boot, theme switcher, notification button).
  FileView {
    path: root.home + "/.local/state/omarchy/current/theme.name"
    watchChanges: true
    printErrors: false
    onFileChanged: { reload(); root.refresh() }
    onLoaded: root.refresh()
  }
  FileView {
    path: root.home + "/.local/state/theme-rotator/state.json"
    watchChanges: true
    printErrors: false
    onFileChanged: { reload(); root.refresh() }
  }

  // The "next switch in" countdown only needs to stay fresh while the card is open.
  Timer {
    interval: 30000
    repeat: true
    running: root.popupOpen
    onTriggered: root.refresh()
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: root.busy ? "󰇚" : "󰏘"
    tooltipText: root.current === "" ? ""
      : strings.t(root.origin === "temporary" ? "tooltip.temporary" : "tooltip").arg(root.current)
    onPressed: function(mouseButton) {
      if (mouseButton === Qt.RightButton) {
        root.run(["next"])
      } else {
        root.popupOpen = !root.popupOpen
        if (root.popupOpen) root.refresh()
      }
    }
  }

  PopupCard {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.popupOpen
    contentWidth: popup.fittedContentWidth(Style.space(320))
    contentHeight: popup.fittedContentHeight(column.implicitHeight)

    Column {
      id: column
      width: parent.width
      spacing: Style.space(6)

      Text {
        textFormat: Text.PlainText
        text: strings.t("current")
        color: Qt.darker(Commons.Color.popups.text, 1.5)
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
      }

      Text {
        textFormat: Text.PlainText
        width: parent.width
        elide: Text.ElideRight
        text: root.missing ? strings.t("missing") : root.current
        color: Commons.Color.popups.text
        font.family: Style.font.family
        font.pixelSize: Style.font.subtitle
        font.bold: true
      }

      Text {
        textFormat: Text.PlainText
        width: parent.width
        wrapMode: Text.WordWrap
        visible: !root.missing
        text: strings.t("origin." + root.origin)
        color: root.origin === "temporary" ? Commons.Color.accent : Qt.darker(Commons.Color.popups.text, 1.25)
        font.family: Style.font.family
        font.pixelSize: Style.font.bodySmall
      }

      Text {
        textFormat: Text.PlainText
        width: parent.width
        wrapMode: Text.WordWrap
        visible: !root.missing
        text: (root.timerOn && root.nextIn !== ""
                ? strings.t("schedule.next").arg(root.nextIn).arg(root.interval)
                : strings.t("schedule.off"))
              + (root.onBoot ? "\n" + strings.t("boot.on") : "")
        color: Qt.darker(Commons.Color.popups.text, 1.5)
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
      }

      Item { width: 1; height: Style.space(4) }

      Row {
        spacing: Style.space(6)
        enabled: !root.busy && !root.missing
        opacity: enabled ? 1 : 0.5

        Button {
          iconText: "󰒭"
          text: strings.t("next")
          bordered: true
          foreground: Commons.Color.popups.text
          onClicked: root.run(["next"])
        }

        Button {
          iconText: "󰇚"
          text: strings.t("download")
          bordered: true
          foreground: Commons.Color.popups.text
          onClicked: root.run(["next", "--online"])
        }

        Button {
          visible: root.origin !== "installed"
          iconText: root.origin === "pinned" ? "󰐄" : "󰐃"
          text: root.origin === "pinned" ? strings.t("unpin") : strings.t("pin")
          bordered: true
          selected: root.origin === "pinned"
          foreground: Commons.Color.popups.text
          onClicked: root.run([root.origin === "pinned" ? "unpin" : "pin", root.current])
        }
      }

      Text {
        textFormat: Text.PlainText
        width: parent.width
        visible: root.busy || root.failed
        text: root.busy ? strings.t("busy") : strings.t("failed")
        color: root.failed && !root.busy ? Commons.Color.urgent : Qt.darker(Commons.Color.popups.text, 1.5)
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
      }

      Text {
        textFormat: Text.PlainText
        width: parent.width
        text: strings.t("hint")
        color: Qt.darker(Commons.Color.popups.text, 1.8)
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
      }
    }
  }
}
