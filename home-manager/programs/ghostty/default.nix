{
  lib,
  pkgs,
  ...
}:
{
  programs.ghostty = {
    enable = true;
    enableFishIntegration = true;
    settings = {
      window-decoration = "none";

      # window height is never an exact multiple of the cell height; the
      # remainder shows up as a dead strip under the last row (helix's
      # statusline). balance splits it between top and bottom instead of
      # dumping it all at the bottom, so the gap is roughly halved. clearing
      # it entirely needs a top padding tuned to one monitor + one font size,
      # which isn't worth hardcoding here.
      window-padding-y = 0;
      window-padding-balance = true;

      background = "000000";
      background-image = "/home/army/Pictures/Castorice/the_pink_team.1.jpg";
      background-image-opacity = 0.008;
      background-image-fit = "cover";

      selection-foreground = "cell-background";
      selection-background = "cell-foreground";

      custom-shader = "/home/army/Documents/nix-config/home-manager/programs/ghostty/shaders/cursor-blaze.glsl";
    };
  };

  # KWin script that snaps new Ghostty windows to the right half of their screen.
  # KWin 6.8 reads scripts from kwin/ again; 6.7 on Wayland used kwin-wayland/.
  xdg.dataFile."kwin/scripts/ghostty-tile" = {
    source = ./kwin-script;
    recursive = true;
  };

  # kwinrc is owned and rewritten by Plasma, so the plugin is toggled with
  # kwriteconfig6 instead of being managed as a file. Runs after linkGeneration so
  # the script is already in place when KWin is told to reconfigure.
  home.activation.enableGhosttyKwinScript = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 \
      --file kwinrc --group Plugins --key ghostty-tileEnabled true

    if [ -n "''${DBUS_SESSION_BUS_ADDRESS:-}" ]; then
      run ${pkgs.systemd}/bin/busctl --user call \
        org.kde.KWin /KWin org.kde.KWin reconfigure || true
    fi
  '';
}
