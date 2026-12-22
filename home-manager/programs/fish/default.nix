{
  programs.fish = {
    enable = true;
    functions = {
      fish_command_not_found = {
        body = builtins.readFile ./functions/fish_command_not_found.fish;
        description = "command not found handler with nix-index lookup and 10min cache";
      };
      fish_user_key_bindings = {
        body = builtins.readFile ./functions/fish_user_key_bindings.fish;
        description = "vi-mode bindings; guards ; and , against the fish repeat-jump overflow crash";
      };
      hpick = {
        body = builtins.readFile ./functions/hpick.fish;
        description = "copy history entry to clipboard via fzf";
      };
      hclean = {
        body = builtins.readFile ./functions/hclean.fish;
        description = "delete history entries via fzf multi-select";
      };
      killport = {
        body = builtins.readFile ./functions/killport.fish;
        description = "kill process by port via fzf";
      };
      pgcsv = {
        body = builtins.readFile ./functions/pgcsv.fish;
        description = "run SQL/CSV through postgres and view with csvlens";
      };
      devBackend = {
        body = builtins.readFile ./functions/devBackend.fish;
        description = "run air dev server, auto-refresh pgcsv on form design saves";
      };
      htmlLive = {
        body = builtins.readFile ./functions/htmlLive.fish;
        description = "start live-reload preview server and open browser";
      };
      cdf = {
        body = builtins.readFile ./functions/cdf.fish;
        description = "fuzzy cd; defaults to cwd, --home for HOME, --hidden for dotfiles";
      };
      dps = {
        body = builtins.readFile ./functions/dps.fish;
        description = "docker ps with csvlens viewer";
      };
      drm = {
        body = builtins.readFile ./functions/drm.fish;
        description = "remove stopped containers; --pick for fzf multi-select stop+rm";
      };
      fipre = {
        body = builtins.readFile ./functions/fipre.fish;
        description = "fuzzy find files with bat preview";
      };
      roblox-gs = {
        body = builtins.readFile ./functions/roblox-gs.fish;
        description = "run Sober (Roblox) in gamescope on a private display for roblox-macro";
      };
      roblox-macro = {
        body = builtins.readFile ./functions/roblox-macro.fish;
        description = "loop xdotool input into roblox-gs without touching real mouse";
      };
      flist = {
        body = builtins.readFile ./functions/flist.fish;
        description = "list custom fish functions with descriptions";
      };
      alist = {
        body = builtins.readFile ./functions/alist.fish;
        description = "list shell aliases with fzf picker or --csv for csvlens view";
      };
      aflist = {
        body = builtins.readFile ./functions/aflist.fish;
        description = "list all aliases and functions with type and description, sorted alphabetically";
      };
      tls = {
        body = builtins.readFile ./functions/tls.fish;
        description = "list tmux sessions with csvlens viewer";
      };
      tclean = {
        body = builtins.readFile ./functions/tclean.fish;
        description = "kill detached tmux sessions with preview";
      };
      tbr = {
        body = builtins.readFile ./functions/tbr.fish;
        description = "rename a tmux buffer via fzf picker";
      };
      tbd = {
        body = builtins.readFile ./functions/tbd.fish;
        description = "delete tmux buffers via fzf multi-select";
      };
      nhs = {
        body = builtins.readFile ./functions/nhs.fish;
        description = "nh os switch -a, reload tmux config, reload fish shell";
      };
      pPath = {
        body = builtins.readFile ./functions/pPath.fish;
        description = "show PATH entries one per line, nix store dimmed";
      };
      yp = {
        body = builtins.readFile ./functions/yp.fish;
        description = "fuzzy find file/dir and yank path to clipboard";
      };
      ocaml = {
        body = builtins.readFile ./functions/ocaml.fish;
        description = "OCaml REPL with vi-mode line editing via rlwrap";
      };
      copyfile = {
        body = builtins.readFile ./functions/copyfile.fish;
        description = "stash file/dir path(s) in universal clipboard var; paste with pastefile";
      };
      lsTree = {
        body = builtins.readFile ./functions/lsTree.fish;
        description = "eza tree one level deep, rooted at cwd name; dotfiles need -a";
      };
      pastefile = {
        body = builtins.readFile ./functions/pastefile.fish;
        description = "cp -r the copyfile clipboard into cwd (or given dest dir)";
      };
      wl-copy = {
        body = builtins.readFile ./functions/wl-copy.fish;
        description = "wl-copy with stderr detached so tmux popups can still close";
      };
    };
    shellAliases = import ./conf.d/aliases.nix;
    shellInit = builtins.readFile ./conf.d/init.fish;
    interactiveShellInit = builtins.readFile ./conf.d/interactive.fish;
  };
}
