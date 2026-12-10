# Omarchy Close Confirmation Dialog

**Win+W** and **Win+Q** open a floating confirmation on the focused monitor. Drag the heading to move it. **Keep open** has initial keyboard focus. Press **Esc** to cancel, **Tab** to switch buttons, or **Enter** to activate the focused button.

**Close window** sends the app its normal close request. Apps can still show their own save prompt.

## Screenshoot

![Omarchy close confirmation dialog](docs/ss.png)

## Install

The plugin targets Omarchy 4.6 with Hyprland’s Lua configuration. Run the commands below in an Omarchy terminal.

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

Try both shortcuts on a disposable window. Check that the prompt starts centered, drags by its heading, and can be dismissed with **Keep open** or **Esc**. To verify which window closes, open the prompt on one disposable window, focus a second window, then click **Close window** on the prompt.

## Roll back

Remove the `require("hypr.close-confirm")` line from `bindings.lua` and run `hyprctl reload` followed by `hyprctl configerrors`. The default immediate-close shortcuts take effect again. Then run `omarchy plugin disable dialog.close-confirm`.
