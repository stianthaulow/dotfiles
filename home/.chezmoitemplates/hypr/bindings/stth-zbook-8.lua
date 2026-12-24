-- Undo the last voxtype dictation (backspaces exactly what it typed). Pairs with F9 dictation.
-- Same setup as on B; the MacroPad's F10 key triggers this too when plugged in.
o.bind("F10", "Undo last dictation", "/home/stian/.local/bin/voxtype-undo", { release = true })

-- F8 sends Enter (mirrors the MacroPad's Enter key; handy after a dictation).
o.bind("F8", "Send Enter", "wtype -k Return", { release = true })

-- Macro pad dial (F16/F17/F18, see ~/.config/ch57x/macropad.yaml): turn to step
-- through open workspaces, press to toggle the scratchpad.
-- Bound by keycode: xkb names F16-F18 XF86Launch7-9, so "F16" never matches.
o.bind("code:194", "Previous workspace", hl.dsp.focus({ workspace = "e-1" }))  -- F16
o.bind("code:196", "Next workspace", hl.dsp.focus({ workspace = "e+1" }))      -- F18
o.bind("code:195", "Toggle scratchpad", hl.dsp.workspace.toggle_special("scratchpad")) -- F17

-- Macro pad bottom row (F13/F14/F15): type commit, answer yes/no prompts.
-- Typing binds fire on release: since Hyprland 0.57, a bind that fires on press eats the next key event
-- from any keyboard while the key is held, which is wtype's first key. Same for F8 and F10 above.
o.bind("code:191", "Send commit + Enter", "wtype commit -k Return", { release = true }) -- F13
o.bind("code:192", "Send yes + Enter", "wtype yes -k Return", { release = true }) -- F14
o.bind("code:193", "Send no + Enter", "wtype no -k Return", { release = true })   -- F15

-- Microsoft 365 PWAs, installed in the work Chrome profile (open or focus; window rules in hyprland.lua send Teams to 7, Outlook to 8).
-- Replaces the default SUPER+SHIFT+E and SUPER+SHIFT+ALT+E (HEY email / new email).
hl.unbind("SUPER + SHIFT + E")
o.bind("SUPER + SHIFT + E", "Outlook", o.launch_sole("chrome-faolnafnngnfdaknnbpnkhgohbobgegn-Default", "google-chrome-stable --profile-directory=Default --app-id=faolnafnngnfdaknnbpnkhgohbobgegn"))
hl.unbind("SUPER + SHIFT + ALT + E")
o.bind("SUPER + SHIFT + ALT + E", "New email", "google-chrome-stable --profile-directory=Default --app-id=faolnafnngnfdaknnbpnkhgohbobgegn --app-launch-url-for-shortcuts-menu-item=https://outlook.office.com/mail/deeplink/compose")
-- Replaces the default SUPER+SHIFT+T (Activity / btop).
hl.unbind("SUPER + SHIFT + T")
o.bind("SUPER + SHIFT + T", "Teams", o.launch_sole("chrome-cifhbcnohmdccbgoicgdjpfamggdegmo-Default", "google-chrome-stable --profile-directory=Default --app-id=cifhbcnohmdccbgoicgdjpfamggdegmo"))
-- Obsidian: the default binding's "^obsidian$" never matches the md.obsidian.Obsidian class, so it only launches.
-- Launch via the desktop entry: bare "obsidian" can resolve to ~/.local/bin/obsidian (the CLI), not the app.
hl.unbind("SUPER + SHIFT + O")
o.bind("SUPER + SHIFT + O", "Obsidian", o.launch_sole("md[.]obsidian[.]Obsidian", "obsidian.desktop"))
-- Replaces the default SUPER+A (Select all).
hl.unbind("SUPER + A")
-- Launch via the desktop entry: the AppImage has no t3code on Hyprland's PATH.
o.bind("SUPER + A", "T3 Code", o.launch_sole("com.t3tools.T3Code", "t3code.desktop"))
-- ChatGPT: the default binding only launches; its title-based focus misses since the title becomes the chat name, so match the class (any Chrome profile: the webapp opens in the last-used one).
hl.unbind("SUPER + SHIFT + A")
o.bind("SUPER + SHIFT + A", "ChatGPT", o.launch_sole("chrome-chatgpt[.]com__-[A-Za-z_0-9]+", "omarchy-launch-webapp https://chatgpt.com"))
-- Vicu (tasks on Vikunja, AppImage in ~/.local/bin): launch or focus.
o.bind("SUPER + ALT + T", "Vicu", o.launch_sole("com.rendyhd.vicu", "/home/stian/.local/bin/vicu"))

-- Chrome profiles (open or focus). Replaces the default SUPER+SHIFT+B (Browser).
-- Profile directories are the reverse of b: here "Default" = work (malling.no), "Profile 1" = personal (gmail).
hl.unbind("SUPER + SHIFT + B")
o.bind("SUPER + SHIFT + B", "Browser (personal)", "/home/stian/.local/bin/chrome-profile 'Profile 1'")
o.bind("SUPER + SHIFT + CTRL + B", "Browser (work)", "/home/stian/.local/bin/chrome-profile Default")

-- Screenshot on SUPER+SHIFT+S (the Keychron K3 has no PrtSc key). Replaces the default Google Maps webapp binding.
hl.unbind("SUPER + SHIFT + S")
o.bind("SUPER + SHIFT + S", "Screenshot", "omarchy-capture-screenshot")

-- Dictation keys from before Alt + Space and Right Alt became the defaults.
-- Remove these lines to give the keys back to applications.
if o.dictation_installed and o.dictation_installed() then
  o.rebind("SUPER + CTRL + X", "Toggle dictation", "omarchy-dictation toggle")
  o.bind_hold("F9", "Start dictation (push-to-talk)", "omarchy-dictation start", "Stop dictation (push-to-talk)", "omarchy-dictation stop")
end
