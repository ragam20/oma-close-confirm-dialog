local dialog_title = "Omarchy Close Confirmation"
local dialog_match = { class = "^org\\.quickshell$", title = "^" .. dialog_title .. "$" }

local function is_dialog(window)
  return window and window.class == "org.quickshell" and window.title == dialog_title
end

local function confirm_window_close()
  local window = hl.get_active_window()
  if not window or is_dialog(window) then
    return
  end

  local address = window.address:lower():gsub("^0x", "")
  if #address > 16 or not address:match("^%x+$") then
    return
  end

  hl.exec_cmd("omarchy-shell shell summon dialog.close-confirm '{\"address\":\"0x" .. address .. "\"}'")
end

o.window(dialog_match, {
  float = true,
  center = true,
  no_anim = true,
  suppress_event = "fullscreen maximize",
})

-- Omarchy loads its titlebar plugin after the user bindings.
hl.on("config.reloaded", function()
  if hl.plugin and hl.plugin.hyprbars then
    hl.window_rule({ match = dialog_match, ["hyprbars:no_bar"] = true })
  end
end)

local function restore_dialog_mode(window)
  if not is_dialog(window) then return end

  local selector = "address:" .. window.address
  -- Let Hyprland finish changing the window mode before restoring it.
  hl.timer(function()
    local dialog = hl.get_window(selector)
    if not is_dialog(dialog) then return end

    if (dialog.fullscreen or 0) ~= 0 or (dialog.fullscreen_client or 0) ~= 0 then
      hl.dispatch(hl.dsp.window.fullscreen_state({ window = dialog, internal = 0, client = 0, action = "set" }))
    end
    if not dialog.floating then
      hl.dispatch(hl.dsp.window.float({ window = dialog, action = "set" }))
    end
  end, { type = "oneshot", timeout = 1 })
end

hl.on("window.fullscreen", restore_dialog_mode)
hl.on("window.update_state", function(window, delta)
  if delta.float == false then restore_dialog_mode(window) end
end)

o.rebind("SUPER + W", "Confirm window close", confirm_window_close)
o.rebind("SUPER + Q", "Confirm window close", confirm_window_close)
