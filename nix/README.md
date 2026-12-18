## Nix Installation Instructions

### Flake

```nix
inputs = {
  hyprscratch = {
    url = "github:sashetophizika/hyprscratch";
    inputs.nixpkgs.follows = "nixpkgs";
  };
};
```

### Home Manager

```nix
{inputs, ...}: {
  imports = [inputs.hyprscratch.homeModules.default];

  programs.hyprscratch = {
    enable = true;
    settings = {
      daemon = {
        clean = true;
      };
      global_options = {
        persist = true;
      };
      scratchpads = {
        btop = {
          class = "btop";
          command = "kitty --title btop -e btop";
          options = {
            cover = true;
            persist = true;
            sticky = true;
          };
          rules = {
            size = [ "85%" "85%" ];
          };
        };
      };
      groups = {
        tui = {
          # Reference an existing scratchpad by name.
          btop = "btop";

          # Or define a scratchpad inline.
          htop = {
            class = "htop";
            command = "kitty --title htop -e htop";
            options = {
              persist = true;
            };
          };
        };
      };
    };
  };
}
```

The module installs the `hyprscratch` Lua helper to
`~/.config/hypr/hyprscratch.lua` and generates
`~/.config/hypr/hyprscratch-config.lua`. Load the generated configuration at
the top of `hyprland.lua`:

```lua
local hsc = require("hyprscratch")
require("hyprscratch-config")

hl.bind("SUPER + T", hsc.toggle("btop"))
hl.bind("SUPER + G", hsc.toggle("tui"))
```

### Non-Home-Manager

The package installs the Lua helper to
`$out/share/hyprscratch/hyprscratch.lua`. Install it as
`~/.config/hypr/hyprscratch.lua`, then follow the [main README](../README.md) for configuration. 

### Non-NixOS

```bash
nix profile install github:sashetophizika/hyprscratch
```
