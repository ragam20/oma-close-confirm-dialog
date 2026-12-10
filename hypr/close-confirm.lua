local dialog_title = "Omarchy Close Confirmation"

local function confirm_window_close()
  local window = hl.get_active_window()
  if not window or (window.class == "org.quickshell" and window.title == dialog_title) then
    return
  end

  local address = window.address:lower():gsub("^0x", "")
  if #address > 16 or not address:match("^%x+$") then
    return
  end

  hl.exec_cmd("omarchy-shell shell summon dialog.close-confirm '{\"address\":\"0x" .. address .. "\"}'")
end

o.window({ class = "^org\\.quickshell$", title = "^" .. dialog_title .. "$" }, {
  float = true,
  center = true,
  no_anim = true,
})

o.rebind("SUPER + W", "Confirm window close", confirm_window_close)
o.rebind("SUPER + Q", "Confirm window close", confirm_window_close)
