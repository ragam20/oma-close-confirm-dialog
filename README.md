# Omarchy Close Confirmation Dialog

**Win+W** and **Win+Q** open a fixed-size floating confirmation on the focused monitor. The dialog hides Omarchy's titlebar controls and returns to its floating size if a window command maximizes it, makes it fullscreen, or tiles it. Drag the heading to move it. **Keep open** has initial keyboard focus. Use **Left**, **Right**, or **Tab** to move focus, **Enter** to activate the focused button, or **Esc** to cancel.

If you focus a different window and press either shortcut while the dialog is open, the confirmation switches to that window and returns focus to **Keep open**.

**Close window** sends the app its normal close request. Apps can still show their own save prompt.

## Screenshoot

![Omarchy close confirmation dialog](docs/ss1.png)

## Install

The plugin targets Omarchy 4.6 with Hyprland 0.57 or later. Run the commands below in an Omarchy terminal.

### 1. Get the repository files

Clone the repository and enter its directory.

```bash
git clone https://github.com/ragam20/oma-close-confirm-dialog.git
cd oma-close-confirm-dialog
```

You can also choose **Code → Download ZIP** on the repository’s GitHub page, extract the archive, and open a terminal in the extracted folder. Run the next step from the folder containing `dialog.close-confirm/` and `hypr/close-confirm.lua`.

### 2. Install and enable the plugin

Validate the plugin first. Continue once validation succeeds.

```bash
omarchy plugin validate ./dialog.close-confirm
```

```bash
config_dir="$HOME/.config"
mkdir -p "$config_dir/omarchy/plugins" "$config_dir/hypr"
cp -r ./dialog.close-confirm "$config_dir/omarchy/plugins/"
cp ./hypr/close-confirm.lua "$config_dir/hypr/close-confirm.lua"
omarchy-shell shell rescanPlugins
omarchy plugin enable dialog.close-confirm
```

### 3. Set up Win+W and Win+Q

Back up your Hyprland bindings before editing them.

```bash
config_dir="$HOME/.config"
cp -a "$config_dir/hypr/bindings.lua" "$config_dir/hypr/bindings.lua.bak.$(date +%Y%m%d-%H%M%S)"
```

Add this line once at the end of `~/.config/hypr/bindings.lua` and save the file.

```lua
require("hypr.close-confirm")
```

### 4. Reload Hyprland and check the shortcuts

Reload Hyprland and check for configuration errors.

```bash
hyprctl reload
hyprctl configerrors
```

Try both shortcuts on a disposable window. Check that the prompt starts centered, moves when you drag its heading, and keeps its size when you drag a border. Use the arrow keys to focus **Close window**, then press **Esc** to dismiss it. To check switching targets, open the prompt for one disposable window, focus a second window, and press either shortcut again. Confirm that **Keep open** is focused and selecting **Close window** closes only the second window.

## Update the window rules

If you already have the dialog with arrow-key navigation, run these commands from the updated repository to hide its titlebar controls and apply the maximize and tiling protection.

```bash
cp ./hypr/close-confirm.lua ~/.config/hypr/close-confirm.lua
hyprctl reload
hyprctl configerrors
```

## Roll back

Remove the `require("hypr.close-confirm")` line from `bindings.lua` and run `hyprctl reload` followed by `hyprctl configerrors`. The default immediate-close shortcuts take effect again. Then run `omarchy plugin disable dialog.close-confirm`.
