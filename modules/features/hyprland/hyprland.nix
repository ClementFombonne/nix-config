{ self, ... }: {
  flake.nixosModules.hyprland = { pkgs, ... }: {
    imports = [
      self.nixosModules.noctalia-shell
    ];

    programs.hyprland = {
      enable = true;
      xwayland.enable = true;
    };

    environment.systemPackages = with pkgs; [
      brightnessctl
      pavucontrol
      playerctl
      hyprshot
    ];

    environment.sessionVariables.NIXOS_OZONE_WL = "1";

    home-manager.users.clement.imports = [ self.homeModules.hyprland ];
  };

  flake.homeModules.hyprland =
    {
      pkgs,
      lib,
      osConfig,
      ...
    }:
    let
      monitors = osConfig.hardware.monitors or [ ];

      generateLuaMonitor = m: ''
        hl.monitor({
          output = "${m.name}",
          mode = "${toString m.width}x${toString m.height}@${toString m.refreshRate}",
          position = "${toString m.x}x${toString m.y}",
          scale = ${toString m.scale},
          transform = ${toString (m.transform or 0)}
        })
      '';

      generateLuaWorkspaces =
        m:
        lib.concatStringsSep "\n" (
          lib.imap0 (
            i: ws:
            ''
              hl.workspace_rule({
                workspace = "${toString ws}",
                monitor = "${m.name}",${lib.optionalString (i == 0) "\n  default = true,"}
                persistent = true
              })
            ''
          ) (m.workspaces or [ ])
        );

      workspaceConfigText = lib.concatStringsSep "\n" (
        lib.filter (s: s != "") (map generateLuaWorkspaces monitors)
      );

      primaryMonitor = lib.findFirst (m: m.primary or false) null monitors;

      primaryCursorConfigText = lib.optionalString (primaryMonitor != null) ''
        hl.config({
          cursor = {
            default_monitor = "${primaryMonitor.name}",
          },
        })
      '';

      fallbackMonitorText = ''
        hl.monitor({
          output = "",
          mode = "preferred",
          position = "auto",
          scale = "auto"
        })
      '';

      monitorConfigText = lib.concatStringsSep "\n" (
        (map generateLuaMonitor monitors)
        ++ [ fallbackMonitorText ]
        ++ lib.optional (primaryCursorConfigText != "") primaryCursorConfigText
        ++ lib.optional (workspaceConfigText != "") workspaceConfigText
      );
    in
    {
      home.packages = [ pkgs.hyprshot ];

      xdg.configFile."hypr/hyprland.lua".source = ./hyprland.lua;
      xdg.configFile."hypr/conf/keybinds.lua".source = ./keybinds.lua;
      xdg.configFile."hypr/conf/monitor.lua".text = monitorConfigText;
    };
}
