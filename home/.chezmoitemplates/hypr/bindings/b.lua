-- Undo the last voxtype dictation (backspaces exactly what it typed). Pairs with F9 dictation.
o.bind("F10", "Undo last dictation", "/home/stian/.local/bin/voxtype-undo", { release = true }) -- release: Hyprland 0.57 eats the first key of a press bind

-- MX Master 3S gesture (thumb) button -> toggle fullscreen. Button emits BTN_FORWARD (mouse:277).
o.bind("mouse:277", "Toggle fullscreen (MX gesture button)", hl.dsp.window.fullscreen({ mode = "fullscreen" }), { mouse = true })

-- T3 Code: launch or focus.
-- Replaces the default SUPER+A (Select all).
hl.unbind("SUPER + A")
o.bind("SUPER + A", "T3 Code", 'omarchy-launch-or-focus T3Code "uwsm-app -- t3code"')
-- ChatGPT: the default binding only launches; its title-based focus misses since the title becomes the chat name, so match the class.
hl.unbind("SUPER + SHIFT + A")
o.bind("SUPER + SHIFT + A", "ChatGPT", o.launch_sole("chrome-chatgpt[.]com__-Default", "omarchy-launch-webapp https://chatgpt.com"))

-- Vicu (tasks on Vikunja, AppImage in ~/.local/bin): launch or focus.
o.bind("SUPER + ALT + T", "Vicu", 'omarchy-launch-or-focus com.rendyhd.vicu "uwsm-app -- vicu"')

-- Gmail (personal "Default") instead of HEY for email: launch or focus, and compose in its own window.
hl.unbind("SUPER + SHIFT + E")
o.bind("SUPER + SHIFT + E", "Gmail", o.launch_sole("chrome-mail.google.com__-Default", "google-chrome-stable --profile-directory=Default --app=https://mail.google.com/"))
hl.unbind("SUPER + SHIFT + ALT + E")
o.bind("SUPER + SHIFT + ALT + E", "New email", "google-chrome-stable --profile-directory=Default --app=\"https://mail.google.com/mail/?view=cm&fs=1\"")

-- Teams PWA: launch or focus (class matches the workspace 8 rule).
hl.unbind("SUPER + SHIFT + T")
o.bind("SUPER + SHIFT + T", "Teams", 'omarchy-launch-or-focus chrome-cifhbcnohmdccbgoicgdjpfamggdegmo-Profile_1 "uwsm-app -- google-chrome-stable --profile-directory=\\"Profile 1\\" --app-id=cifhbcnohmdccbgoicgdjpfamggdegmo"')

-- F18 key (xkb sends it as XF86Launch9): toggle btop, closing it if open (Omarchy's SUPER+SHIFT+T Activity binding is taken by Teams above).
o.bind("XF86Launch9", "Activity (toggle)", [[sh -c 'a=$(hyprctl clients -j | jq -r "[.[] | select(.class == \"org.omarchy.btop\")][0].address // empty"); if [ -n "$a" ]; then hyprctl dispatch "hl.dsp.window.close({ window = \"address:$a\" })"; else omarchy-launch-tui btop; fi']])

-- Chrome profiles: launch or focus. Profile directories are the reverse of z: here "Default" = personal (gmail), "Profile 1" = work (Malling).
hl.unbind("SUPER + SHIFT + B")
o.bind("SUPER + SHIFT + B", "Browser (Stian)", "/home/stian/.local/bin/chrome-profile Default")
o.bind("SUPER + SHIFT + CTRL + B", "Browser (Work)", "/home/stian/.local/bin/chrome-profile 'Profile 1'")

-- Obsidian: launch or focus. Default pattern "^obsidian$" never matches the real class (md.obsidian.Obsidian).
-- Launch via the desktop entry: bare "obsidian" resolves to ~/.local/bin/obsidian (the CLI), not the app.
hl.unbind("SUPER + SHIFT + O")
o.bind("SUPER + SHIFT + O", "Obsidian", 'omarchy-launch-or-focus md.obsidian.Obsidian "uwsm-app -- obsidian.desktop"')
