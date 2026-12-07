-- Bindings shared by every host (managed by chezmoi). Per-host bindings live in
-- hypr/bindings.lua (.chezmoitemplates/hypr/bindings/<hostname>.lua).

-- Dictation. Omarchy now binds push-to-talk to Right Alt and toggle to Alt+Space;
-- keep F9 push-to-talk too. Super+D is a toggle, not push-to-talk:
-- with kanata home row mods, holding D turns it into Super, so D can't be held as the trigger.
if o.cmd_present("voxtype") then
  o.bind("SUPER + D", "Toggle dictation", "voxtype record toggle")
  o.bind_hold("F9", "Start dictation (push-to-talk)", "omarchy-dictation start", "Stop dictation (push-to-talk)", "omarchy-dictation stop")
end

-- Home row mods cheat sheet (toggle).
if o.cmd_present("kanata") then
  o.bind("SUPER + H", "Home row mods cheat sheet", "hrm-cheatsheet")
end

-- Nautilus, not Omarchy's Folio ({ omarchy = "files" } always opens Folio).
o.rebind("SUPER + SHIFT + F", "File manager", { launch = "nautilus --new-window" })
o.rebind("SUPER + ALT + SHIFT + F", "File manager (cwd)", "uwsm-app -- nautilus --new-window \"$(omarchy-cmd-terminal-cwd)\"")
