hsc = require("hyprscratch")

hsc.setup({
    scratchpads = {
        btop = {
            class = "btop",
            command = "kitty --title btop -e btop",
            rules = { size = "monitor_w*0.85 monitor_h*0.85" },
            options = {
                cover = true,
                persist = true,
                sticky = true,
                shiny = true,
                lazy = true,
                show = true,
                hide = true,
                poly = true,
                special = true,
                tiled = true,
            },
        },
    },

    groups = {
        one = {
            nautilus = {
                title = "Loading…",
                command = "nautilus",
                rules = { size = "monitor_w*0.7 monitor_h*0.8" },
            },
            noname = {
                title = [[\"]],
                command = [[\']],
                options = { cover = true, lazy = true, special = true },
            },
        },
        two = {
            "btop",
            weird = {
                class = [[ a program with ' a weird ' name]],
                command = [[a "command with" \'a weird\' format]],
                options = { hide = true, show = true },
            },
        },
        three = {
            "btop",
            "noname",
        },
    },
})
