{ self, ... }:
{
  flake.nixosModules.plasma =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      services.desktopManager.plasma6.enable = true;

      # Use SDDM only when noctalia-greeter (greetd) is not enabled
      services.displayManager.sddm.enable = lib.mkDefault (
        !(config.services.displayManager.noctalia-greeter.enable or false)
      );

      # Let Plasma manage Qt theming instead of desktop-theme's GNOME/Adwaita overrides
      qt = {
        enable = true;
        platformTheme = lib.mkForce "kde";
        style = lib.mkForce null;
      };

      environment.systemPackages = with pkgs; [
        playerctl
        wl-clipboard
        kdePackages.kate
        kdePackages.filelight
        # Expose share/wayland-sessions/plasma.desktop in /run/current-system/sw for greetd/noctalia-greeter
        kdePackages.plasma-workspace.sessions
      ];

      environment.sessionVariables.NIXOS_OZONE_WL = "1";

      home-manager.users.clement.imports = [ self.homeModules.plasma ];
    };

  flake.homeModules.plasma =
    {
      pkgs,
      lib,
      osConfig,
      ...
    }:
    let
      monitors = osConfig.hardware.monitors or [ ];

      rotationMap = {
        "0" = "none";
        "1" = "left";
        "2" = "inverted";
        "3" = "right";
      };

      generateKscreenArg =
        m:
        let
          rot = rotationMap.${toString (m.transform or 0)} or "none";
          refresh = builtins.floor (m.refreshRate + 0.5);
        in
        lib.concatStringsSep " " (
          [
            "output.${m.name}.mode.${toString m.width}x${toString m.height}@${toString refresh}"
            "output.${m.name}.position.${toString m.x},${toString m.y}"
            "output.${m.name}.scale.${toString m.scale}"
            "output.${m.name}.rotation.${rot}"
          ]
          ++ lib.optional (m.primary or false) "output.${m.name}.priority.1"
        );

      kscreenArgs = lib.concatStringsSep " " (map generateKscreenArg monitors);
    in
    {
      # Avoid overriding KDE Plasma's native Qt theme with desktop-theme's Adwaita Qt env vars
      qt.enable = lib.mkForce false;

      # Plasma's kde-gtk-config and xdg-user-dirs write these files, which otherwise clobber HM activation
      gtk.gtk2.force = true;
      xdg.configFile."gtk-3.0/settings.ini".force = true;
      xdg.configFile."gtk-4.0/settings.ini".force = true;
      xdg.configFile."user-dirs.dirs".force = true;

      home.packages = with pkgs; [
        kdePackages.spectacle
      ];

      systemd.user.services.plasma-monitor-setup = lib.mkIf (monitors != [ ]) {
        Unit = {
          Description = "Apply declarative monitor layout via kscreen-doctor";
          After = [ "plasma-kwin_wayland.service" ];
          PartOf = [ "graphical-session.target" ];
        };
        Service = {
          Type = "oneshot";
          ExecStart = "${pkgs.kdePackages.libkscreen}/bin/kscreen-doctor ${kscreenArgs}";
        };
        Install = {
          WantedBy = [ "plasma-workspace.target" ];
        };
      };
    };
}
