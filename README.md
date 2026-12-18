# Hyprscratch

[![Static Badge](https://img.shields.io/badge/Hyprland-grey?style=for-the-badge&logo=hyprland&logoSize=auto)](https://github.com/hyprwm/Hyprland)
[![GitHub top language](https://img.shields.io/github/languages/top/sashetophizika/hyprscratch?style=for-the-badge&logo=rust&logoSize=auto&logoColor=black&color=brightgreen)](https://www.rust-lang.org/)
[![Crates.io Version](https://img.shields.io/crates/v/hyprscratch?style=for-the-badge&color=orange)](https://crates.io/crates/hyprscratch)
[![Crates.io Total Downloads](https://img.shields.io/crates/d/hyprscratch?style=for-the-badge&color=orange)](https://crates.io/crates/hyprscratch)
[![AUR Version](https://img.shields.io/aur/version/hyprscratch?style=for-the-badge&color=blue)](https://aur.archlinux.org/packages/hyprscratch)
[![AUR Votes](https://img.shields.io/aur/votes/hyprscratch?style=for-the-badge&color=blue)](https://aur.archlinux.org/packages/hyprscratch)

Hyprscratch makes scratchpads in Hyprland painless in a well-integrated and
flexible way.

## Features

* Scratchpads are part of your current workspace by default.
* Configured with lua entirely inside `hyprland.lua`.
* Makes special workspace scratchpads simpler to set up.
* Many options to easily tweak behaviour of scratchpads.
* Event listeners to automate scratchpad management.
* Allows cycling and restoring previous scratchpads.
* Supports many scratchpads active at the same time.

## Installation

### Prerequisites

Hyprland's Lua config is required as of hyprscratch `0.7`.

### [Crates](https://crates.io/crates/hyprscratch)

```bash
cargo install hyprscratch
```

### [AUR](https://aur.archlinux.org/packages/hyprscratch)

```bash
paru -S hyprscratch
```

### [Nix](https://github.com/sashetophizika/hyprscratch/blob/master/nix/README.md)

Nix installation and usage information can be found
[here](https://github.com/sashetophizika/hyprscratch/blob/master/nix/README.md).

## Usage

### Lua Helper File (Recommended)
Install or update `hyprscratch.lua` which provides the functions for configuration:

```bash
hyprscratch install-lua
```

In `hyprland.lua`:

```lua
-- Configure daemon and scratchpads
hsc = require("hyprscratch")
hsc.setup({
    daemon = {OPTIONS},
    global_options = {SCRATCHPAD_OPTIONS},
    global_rules = {HYPRLAND_RULES},
    scratchpads = {
        SCRATCHPAD_NAME = {
        -- Mandatory fields
        command = "HYPRLAND_EXEC_COMMAND",

        -- One of title or class is mandatory, title takes priority
        title = "CLIENT_TITLE",
        class = "CLIENT_CLASS",

        --Optional fields
        options = {SCRATCHPAD_OPTIONS},
        rules = {HYPRLAND_RULES},
        },
    },
    --Groups that manage multiple scratchpads are also supported
    groups = {
        GROUP_NAME = {
            -- Add existing scratchpads to the groups
            "SCRATCHPAD_NAME",

            -- Define a new scratchpad that can also be used on its own
            SCRATCHPAD_NAME = {
                command = "HYPRLAND_EXEC_COMMAND",
                title = "CLIENT_TITLE",

            }
        }
    }
})

-- Configure bindings
hl.bind("SUPER + KEY", hsc.toggle("NAME"))
```

Example scratchpad configuration:

```lua
hsc = require("hyprscratch")
hsc.setup({
    daemon = {clean = true, eager = true},
    global_options = {persist = true},
    global_rules = {size = {1280, 720}},

    scratchpads = {
        term = {
            title = "terminal",
            command = "alacritty --title terminal",
            rules = {size = {700, 800}},
        },
        browser = {
            class = "firefox",
            command = "firefox",
            options = {special = true, monitor = "1"},
        }
    },

    groups = {
        tui = {
            "term", 
            btop = {
                title = "btop",
                command = "alacritty --title btop",
                options = {persist = true, pin = true},
                rules = {size = {700, 800}, move = {0, 0}},
            },
        }
    }
})

hl.bind("SUPER + T", hsc.toggle("term"))
hl.bind("SUPER + B", hsc.toggle("btop"))
hl.bind("SUPER + F", hsc.toggle("browser"))
hl.bind("SUPER + g", hsc.toggle("tui"))
```

#### Lua Helper Functions
A table of the functions exported from the helper file. Functions returning a dispatcher are intended to be used with bindings.

| Function | Returns | Description |
|---|---|---|
| `setup(config)` | `nil` | Stores the Lua configuration. |
| `toggle(name)` | dispatcher | Toggles the scratchpad or group with the given name. |
| `show(name)` | dispatcher | Shows the scratchpad or group with the given name. |
| `hide(name)` | dispatcher | Hides the scratchpad or group with the given name. |
| `cycle([normal\|special])` | dispatcher | Cycles between scratchpads in alphabetical order. |
| `previous([show\|hide])` | dispatcher | Toggles the last used inactive scratchpad. |
| `hide_all()` | dispatcher | Hides all active scratchpads. |
| `kill_all()` | dispatcher | Closes all scratchpad clients. |
| `menu()` | dispatcher | Spawns a menu to trigger scratchpads. Uses `rofi`. |

### Optional Configuration File (Legacy)

Scratchpads can also be configured in the following way in `~/.config/hypr/hyprscratch.conf` or
`~/.config/hyprscratch/config.conf`:

```perl
scratchpad1 {
    command = command

    # Hyprland initialTitle
    title = title

    # Hyprland initialClass
    class = class

    # Scratchpad options
    options = option1 option2 option3 

    # Hyprland window rules
    rules = rule1;rule2;rule3 
}

group:group1 {
    name = scratchpad1

    scratchpad2 {
        title = title
        command = command
    }
}

# Optional globals that apply to all scratchpads
daemon_options = clean
global_options = special
global_rules = monitor_w*0.9 monitor_h*0.9
```

And in `hyprland.lua`, using the given names:

```lua
hl.on("hyprland.start", function()
    hl.exec_cmd("hyprscratch init")
end)

hl.bind("SUPER + T", hl.dsp.exec_cmd("hyprscratch toggle scratchpad1"))
hl.bind("SUPER + S", hl.dsp.exec_cmd("hyprscratch show scratchpad1"))
hl.bind("SUPER + H", hl.dsp.exec_cmd("hyprscratch hide scratchpad1"))

hl.bind("SUPER + G", hl.dsp.exec_cmd("hyprscratch toggle group1"))
```

Using a configuration file can be combined with normally configured scratchpads.

## Options

### Daemon Options

* `clean`: automatically hides all scratchpads on workspace change.

* `spotless`: automatically hides all scratchpads on focus change.

* `eager`: spawns all scratchpads hidden on start.

* `no-auto-reload`: does not reload the configuration when the files are modified.

* `config </path/to/config>`: specify a path to the configuration file.

### Scratchpad Options

* `ephemeral`: closes the scratchpad when it is hidden.

* `persist`: prevents the scratchpad from getting replaced when a new one is summoned.

* `cover`: prevents the scratchpad from replacing an already active one.

* `sticky`: prevents the scratchpad from being hidden by `clean` and `spotless`.

* `shiny`: prevents the scratchpad from being hidden by `spotless`.

* `lazy`: prevents the scratchpad from being spawned by `eager`.

* `show`: only creates or brings up the scratchpad.

* `hide`: only hides the scratchpad if active.

* `poly`: toggles all scratchpads with the same title simultaneously.

* `pin`: keeps the scratchpad active through workspace changes.

* `tiled`: spawns the scratchpad tiled instead of floating.

* `monitor <id|name>`: restricts the scratchpad to a specific monitor.

* `group <name>`: adds the scratchpad to the specified group.

* `special`: uses the special workspace. Does not work with most other options
and groups.

### Extra Subcommands

* `init <daemon_options>`: manually start the daemon.

* `install-lua [path]`: installs the lua helper file to `.config/hypr/` or a specified file.

* `toggle <name>`: toggles the scratchpad or group with the given name.

* `show <name>`: shows the scratchpad or group with the given name.

* `hide <name>`: hides the scratchpad or group with the given name.

* `cycle [normal|special]`: cycles between scratchpads (optionally only normal
or special ones) in alphabetical order.

* `previous [show|hide]`: toggles the last used inactive scratchpad.

* `hide-all`: hides all active scratchpads.

* `kill-all`: closes all scratchpad clients.

* `reload [config]`: re-parses the configuration file without restarting the daemon.

* `menu [fzf|rofi] [show|hide]`: spawns a menu to trigger
scratchpads (`rofi` for keybinds, `fzf` for cli).

* `get-config`: prints out the parsed configuration.

* `kill`: kills the hyprscratch daemon.

* `logs`: shows logs.

## Other Relevant Information

The title of a scratchpad has to be either the `initialTitle` or `initialClass`
field of the client, which can be found with `hyprctl clients`. An incorrect
title results in the scratchpad not being hidden and a new one being spawned
every time.

Terminal applications often all use the title of the terminal emulator. Usually
the title can be set with the `--title` flag to differentiate them.

Multiple commands can be bound to a single scratchpad by separating them with
`?` (e.g. `hyprscratch title "[rules1] command1 ? [rules2] command2"`). Can be
useful with the `poly` option to allow different window rules for each client.

If there are multiple clients with the same title, the program just grabs the
first one it finds. This usually results in cycling between them, every time
one is shown.
