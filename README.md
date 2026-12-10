# Omarchy Close Confirmation Dialog

**Win+W** and **Win+Q** open a floating confirmation on the focused monitor. Drag the heading to move it. **Keep open** has initial keyboard focus. Press **Esc** to cancel, **Tab** to switch buttons, or **Enter** to activate the focused button.

**Close window** sends the app its normal close request. Apps can still show their own save prompt.

## Screenshoot

![Omarchy close confirmation dialog](docs/ss.png)

## Install

Run these commands from this directory in an Omarchy terminal. The plugin targets Omarchy 4.6 with Hyprland’s Lua configuration.

```bash
config_dir="$HOME/.config"
omarchy plugin validate ./dialog.close-confirm
mkdir -p "$config_dir/omarchy/plugins" "$config_dir/hypr"
cp -r ./dialog.close-confirm "$config_dir/omarchy/plugins/"
cp ./hypr/close-confirm.lua "$config_dir/hypr/close-confirm.lua"
omarchy-shell shell rescanPlugins
omarchy plugin enable dialog.close-confirm
cp -a "$config_dir/hypr/bindings.lua" "$config_dir/hypr/bindings.lua.bak.$(date +%Y%m%d-%H%M%S)"
```

Once the plugin is enabled, add this line at the end of your Hyprland `bindings.lua`.

```lua
require("hypr.close-confirm")
```

Apply the shortcuts and check for configuration errors.

```bash
hyprctl reload
hyprctl configerrors
```

Try both shortcuts on a disposable window. Check that the prompt starts centered, drags by its heading, and can be dismissed with **Keep open** or **Esc**. To verify which window closes, open the prompt on one disposable window, focus a second window, then click **Close window** on the prompt.

## Roll back

Remove the `require("hypr.close-confirm")` line from `bindings.lua` and run `hyprctl reload` followed by `hyprctl configerrors`. The default immediate-close shortcuts take effect again. Then run `omarchy plugin disable dialog.close-confirm`.
