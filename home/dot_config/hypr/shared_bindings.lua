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

-- Jane's window (the stian.jane shell plugin, run by the jane-desktop daemon from the Jane repo): it lives in its
-- own scratchpad from the moment the shell opens it, and Super+Shift+J shows or hides it.
o.window({ class = "^org\\.quickshell$", title = "^Jane$" }, { float = true, center = true, size = { 620, 760 }, workspace = "special:jane silent" })
o.bind("SUPER + SHIFT + J", "Jane", hl.dsp.workspace.toggle_special("jane"))
-- Super+Alt+J brings the window up with the selection (primary, what's highlighted) quoted in its text box;
-- Super+Ctrl+J drags a region (slurp) and attaches a screenshot of it. Nothing goes to Jane until Enter.
o.bind("SUPER + ALT + J", "Jane: quote the selection", "$HOME/.local/bin/jane-desktop quote")
o.bind("SUPER + CTRL + J", "Jane: attach a screenshot", "$HOME/.local/bin/jane-desktop shot")
-- Hold Pause to talk to Jane, let go to send; pressing it while she speaks cuts her off. Only where the daemon has
-- voice on (JANE_DESKTOP_VOICE in ~/.config/jane/env, b); elsewhere the daemon ignores it.
o.bind_hold("Pause", "Jane: talk (push to talk)", "$HOME/.local/bin/jane-desktop ptt down", "Jane: send what was said", "$HOME/.local/bin/jane-desktop ptt up")
