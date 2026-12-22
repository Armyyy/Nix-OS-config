{ lib, pkgs, ... }:
{
  # roblox-gs / roblox-macro fish functions: run Sober inside gamescope (private
  # Xwayland display) and drive it with xdotool, so macros never touch the real
  # cursor/keyboard.
  # gamescope itself comes from programs.gamescope in nixos/configuration.nix.
  home.packages = [ pkgs.xdotool ];

  # Sober (Roblox) is installed as a flatpak (see nixos/configuration.nix).
  # Its bundled GTK/Pango + cairo cannot instantiate variable fonts, so any
  # text that resolves to NixOS's variable Noto fonts (e.g. NotoSans[wdth,wght].ttf)
  # renders as tofu boxes. Give Sober a per-app fontconfig that rejects variable
  # font files, forcing fc-match onto the static NotoSans.ttf / NotoSansThai.ttf
  # that noto-fonts also ships.
  home.file.".var/app/org.vinegarhq.Sober/config/fontconfig/fonts.conf".text = ''
    <?xml version="1.0"?>
    <!DOCTYPE fontconfig SYSTEM "fonts.dtd">
    <fontconfig>
      <selectfont>
        <rejectfont>
          <glob>*wght*.ttf</glob>
        </rejectfont>
      </selectfont>
    </fontconfig>
  '';

  # nix flake update rotates the /nix/store paths of the font files, which leaves
  # Sober's persistent per-app fontconfig cache pointing at stale scans that still
  # prefer the variable font -> tofu returns. Wipe the cache on every activation so
  # fontconfig rebuilds it fresh (honouring the rejectfont rule above) on next launch.
  home.activation.soberFontcacheReset = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run rm -rf "$HOME/.var/app/org.vinegarhq.Sober/cache/fontconfig"
  '';
}
