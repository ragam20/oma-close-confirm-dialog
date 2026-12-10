import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.Commons as Commons
import qs.Ui as Ui

Item {
  id: root

  readonly property string pluginId: "dialog.close-confirm"
  readonly property string windowTitle: "Omarchy Close Confirmation"
  property var shell: null
  property Toplevel pendingWindow: null
  property bool opened: false

  function open(payloadJson: string): void {
    let address
    try {
      address = JSON.parse(payloadJson)?.address
    } catch (error) {
      if (!root.opened) root.dismiss()
      return
    }

    if (typeof address !== "string" || !/^0x[0-9a-f]{1,16}$/.test(address)) {
      if (!root.opened) root.dismiss()
      return
    }

    const toplevel = Hyprland.toplevels.values.find(window =>
      window.address.toLowerCase().replace(/^0x/, "") === address.slice(2))
    const target = toplevel?.wayland
    if (!target || (target.appId === "org.quickshell" && target.title === root.windowTitle)) {
      if (!root.opened) root.dismiss()
      return
    }

    // Remap the dialog so Hyprland focuses it again after a repeat summon.
    root.opened = false
    root.pendingWindow = target
    root.opened = true
    keepButton.forceActiveFocus()
  }

  function close(): void {
    root.opened = false
    root.pendingWindow = null
  }

  function dismiss(): void {
    if (root.shell) root.shell.hide(root.pluginId)
    else root.close()
  }

  function confirm(): void {
    if (!root.opened) return
    const target = root.pendingWindow
    if (target) target.close()
    root.dismiss()
  }

  Connections {
    target: root.pendingWindow
    function onClosed() { root.dismiss() }
  }

  Commons.Translations {
    id: strings
    directory: Qt.resolvedUrl("i18n")
  }

  FloatingWindow {
    id: dialog

    readonly property int padding: Commons.Style.space(20)

    title: root.windowTitle
    visible: root.opened
    color: Commons.Color.background
    implicitWidth: Math.max(Commons.Style.space(380), actions.implicitWidth + 2 * padding)
    implicitHeight: content.implicitHeight + 2 * padding
    minimumSize: Qt.size(implicitWidth, implicitHeight)
    maximumSize: minimumSize
    onClosed: if (root.opened) root.dismiss()

    FocusScope {
      anchors.fill: parent
      focus: true

      LayoutMirroring.enabled: Commons.I18n.rightToLeft
      LayoutMirroring.childrenInherit: true
      Keys.onEscapePressed: root.dismiss()

      Column {
        id: content
        anchors.fill: parent
        anchors.margins: dialog.padding
        spacing: Commons.Style.space(12)

        Text {
          width: dialog.implicitWidth - 2 * dialog.padding
          text: strings.t("question")
          textFormat: Text.PlainText
          wrapMode: Text.WordWrap
          color: Commons.Color.foreground
          font.family: Commons.Style.font.family
          font.pixelSize: Commons.Style.font.title
          font.bold: true

          MouseArea {
            anchors.fill: parent
            cursorShape: Qt.SizeAllCursor
            onPressed: dialog.startSystemMove()
          }
        }

        Text {
          id: windowTitleLabel
          width: parent.width
          height: Math.ceil(titleMetrics.height)
          text: root.pendingWindow ? root.pendingWindow.title.slice(0, 256).replace(/\s+/g, " ").trim() : ""
          textFormat: Text.PlainText
          elide: Text.ElideRight
          color: Commons.Color.foreground
          font.family: Commons.Style.font.family
          font.pixelSize: Commons.Style.font.body

          FontMetrics {
            id: titleMetrics
            font: windowTitleLabel.font
          }
        }

        Row {
          id: actions
          anchors.right: parent.right
          spacing: Commons.Style.space(8)

          Ui.Button {
            id: keepButton
            text: strings.t("keepOpen")
            bordered: true
            focusable: true
            focus: true
            KeyNavigation.right: closeButton
            KeyNavigation.tab: closeButton
            Accessible.role: Accessible.Button
            Accessible.name: text
            Accessible.onPressAction: root.dismiss()
            onClicked: root.dismiss()
          }

          Ui.Button {
            id: closeButton
            text: strings.t("closeWindow")
            bordered: true
            focusable: true
            foreground: Commons.Color.urgent
            accent: Commons.Color.urgent
            KeyNavigation.left: keepButton
            KeyNavigation.tab: keepButton
            Accessible.role: Accessible.Button
            Accessible.name: text
            Accessible.onPressAction: root.confirm()
            onClicked: root.confirm()
          }
        }
      }
    }
  }
}
