self: {
  config,
  pkgs,
  lib,
  ...
}: let
  inherit (lib.modules) mkIf;
  inherit (lib.options) mkOption mkEnableOption literalExpression mergeOneOption;
  inherit (lib.generators) toLua;
  inherit (lib.types) attrsOf package;

  cfg = config.programs.hyprscratch;

  luaValue = lib.types.mkOptionType {
    name = "luaValue";
    description = "Lua-serializable value";
    check = value:
      value == null
      || builtins.isBool value
      || builtins.isInt value
      || builtins.isFloat value
      || builtins.isString value
      || builtins.isPath value
      || (builtins.isList value && builtins.all luaValue.check value)
      || (builtins.isAttrs value && builtins.all luaValue.check (builtins.attrValues value));
    merge = mergeOneOption;
  };
in {
  options.programs.hyprscratch = {
    enable = mkEnableOption "hyprscratch";

    package = mkOption {
      type = package;
      default = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
      defaultText = literalExpression ''
        hyprscratch.packages.''${pkgs.stdenv.hostPlatform.system}.default
      '';
      description = ''
        Hyprscratch package to use. Defaults to the one provided by the flake.
      '';
    };

    settings = mkOption {
      type = attrsOf luaValue;
      default = {};
      description = ''
        Hyprscratch configuration passed to `hsc.setup` in `hyprland.lua`.
      '';
      example = literalExpression ''
        {
          daemon = {
            clean = true;
            eager = true;
          };
          global_options = {
            persist = true;
          };
          global_rules = {
            size = [ 1280 720 ];
          };
          scratchpads = {
            btop = {
              class = "btop";
              command = "kitty --title btop -e btop";
              options = {
                cover = true;
                sticky = true;
              };
              rules = {
                size = [ "85%" "85%" ];
              };
            };
          };
          groups = {
            tui = {
              btop = "btop";
            };
          };
        }
      '';
    };
  };

  config = mkIf cfg.enable {
    home.packages = [cfg.package];

    xdg.configFile = {
      "hypr/hyprscratch.lua".source = ../lua/hyprscratch.lua;

      "hypr/hyprscratch-config.lua".text = ''
        local hsc = require("hyprscratch")

        hsc.setup(${toLua {} cfg.settings})
      '';
    };
  };
}
