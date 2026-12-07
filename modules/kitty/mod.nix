let
  tabTitle = builtins.concatStringsSep "" [
    "{'  ' if layout_name == 'stack' and num_windows > 1 else ''}"
    "{custom}"
  ];
  renderTheme = import ./theme.nix;
  kitty = {pkgs, ...}: {
    packages = [pkgs.kitty];

    file.config = {
      "kitty/kitty.conf".value = ''
        auto_reload_config -1
        shell_integration no-rc no-title

        active_tab_title_template ${tabTitle}
        allow_remote_control yes
        clear_all_shortcuts yes
        confirm_os_window_close 0
        cursor_trail 3
        cursor_trail_decay 0.1 0.4
        enable_audio_bell no
        enabled_layouts stack,tall
        hide_window_decorations titlebar-only
        listen_on unix:/tmp/kitty
        scrollback_lines 1000000000
        tab_bar_edge bottom
        tab_bar_margin_height 2.0 2.0
        tab_bar_min_tabs 1
        tab_bar_style custom
        tab_powerline_style angled
        tab_title_template ${tabTitle}
        window_padding_width 5

        include ~/.config/kitty/themes/seni.conf

        # === GLOBAL ===

        map shift+enter send_text all \n
        map ctrl+c copy_and_clear_or_interrupt
        map ctrl+v paste_from_clipboard
        map ctrl+equal change_font_size all +2.0
        map ctrl+minus change_font_size all -2.0
        map ctrl+shift+, load_config_file

                                        
        map ctrl+1 kitten workspace.py 1
        map ctrl+2 kitten workspace.py 2
        map ctrl+3 kitten workspace.py 3
        map ctrl+4 kitten workspace.py 4
        map ctrl+5 kitten workspace.py 5

        map --new-mode unlocked ctrl+space

        # === UNLOCKED ===

        map --mode unlocked ctrl+t new_tab_with_cwd
        map --mode unlocked ctrl+p previous_tab
        map --mode unlocked ctrl+n next_tab
        map --mode unlocked shift+n move_tab_forward
        map --mode unlocked shift+p move_tab_backward

        map --mode unlocked ctrl+w new_window_with_cwd
        map --mode unlocked ctrl+h neighboring_window left
        map --mode unlocked ctrl+left neighboring_window left
        map --mode unlocked ctrl+j neighboring_window down
        map --mode unlocked ctrl+down neighboring_window down
        map --mode unlocked ctrl+k neighboring_window up
        map --mode unlocked ctrl+up neighboring_window up
        map --mode unlocked ctrl+l neighboring_window right
        map --mode unlocked ctrl+right neighboring_window right

        map --mode unlocked shift+h move_window left
        map --mode unlocked shift+j move_window down
        map --mode unlocked shift+k move_window up
        map --mode unlocked shift+l move_window right

        map --mode unlocked ctrl+x close_window
        map --mode unlocked ctrl+shift+x close_tab

        map --mode unlocked cmd+h resize_window narrower
        map --mode unlocked cmd+l resize_window wider
        map --mode unlocked cmd+k resize_window taller
        map --mode unlocked cmd+j resize_window shorter

        map --mode unlocked ctrl+f next_layout

        # search with scrollback
        map --mode unlocked ctrl+/ combine | launch --stdin-source=@last_cmd_output --type=overlay hx | pop_keyboard_mode
        map --mode unlocked y combine | launch --type=clipboard --stdin-source=@last_cmd_output | pop_keyboard_mode

        map --mode unlocked ctrl+1 goto_tab 1
        map --mode unlocked ctrl+2 goto_tab 2
        map --mode unlocked ctrl+3 goto_tab 3
        map --mode unlocked ctrl+4 goto_tab 4
        map --mode unlocked ctrl+5 goto_tab 5
        map --mode unlocked ctrl+6 goto_tab 6
        map --mode unlocked ctrl+7 goto_tab 7
        map --mode unlocked ctrl+8 goto_tab 8
        map --mode unlocked ctrl+9 goto_tab 9

        map --mode unlocked ctrl+space pop_keyboard_mode
        map --mode unlocked escape pop_keyboard_mode
      '';

      "kitty/themes/seni.conf" = {
        facet = "theme";
        value = {theme}: renderTheme theme.value;
      };
      "kitty/tab_bar.py".value = ./tab_bar.py;
      "kitty/workspace.py".value = ./workspace.py;

      "kitty/quick-access-terminal.conf".value = ''
        edge center-sized
        lines 20
        columns 50
        kitty_override tab_bar_style=hidden
      '';
    };
    effect.kitty = {
      on = ["theme"];
      exec = {theme}: [
        (pkgs.writers.writeNu "seni-kitty-reload" ''
          let colors = r#'${renderTheme theme.value}'#
          glob /tmp/kitty-*
          | where { ($in | path type) == socket }
          | each {|socket|
              let target = $"unix:($socket)"
              let reload = (^${pkgs.kitty}/bin/kitty @ --to $target load-config | complete)
              if $reload.exit_code == 0 {
                # config reload preserves colors set by applications in individual windows
                $colors | ^${pkgs.kitty}/bin/kitty @ --to $target set-colors --all --configured /dev/stdin | complete | ignore
              }
            }
          | ignore
        '')
      ];
      ignoreFailure = true;
    };
  };

  niriRulesModule = {
    compositor.niri.config = [
      {
        window-rule = {
          match."app-id" = "^kitty$";
          scroll-factor = 1.5;
          background-effect = [{blur = true;}];
        };
      }
    ];
  };
in {
  # floating windows are only on master, so build it until the next release
  commonModules.kitty.nixpkgs.overlays = [
    (final: prev: {
      kitty =
        if !prev.stdenv.hostPlatform.isLinux
        then prev.kitty
        else
          prev.kitty.overrideAttrs (old: rec {
            version = "1.0.0-master";
            src = final.fetchFromGitHub {
              owner = "kovidgoyal";
              repo = "kitty";
              rev = "b302dcb5b221565167d441d450d8458360f0e177";
              hash = "sha256-MN0/YCkNcXlDZCzX7C7F+D2f78/i8i5YIJW62J746wU=";
            };
            goModules =
              (final.buildGo127Module {
                pname = "kitty-go-modules";
                inherit src version;
                vendorHash = "sha256-anZGKFDiJJId97esm0p58Evy09jOe+Y6Y2PIjnvGMRs=";
              }).goModules;
            nativeBuildInputs = map (p:
              if (p.pname or "") == "go"
              then final.go_1_27
              else p)
            old.nativeBuildInputs;
            buildInputs = old.buildInputs ++ [final.fribidi];
            env = (old.env or {}) // {NIX_LDFLAGS = "-L${final.shader-slang.out}/lib";};
            # master dlopens this by bare name, which nix cannot resolve
            postPatch =
              (old.postPatch or "")
              + ''
                substituteInPlace gpu/opengl/egl.c --replace-fail "libwayland-egl.so.1" "${final.wayland}/lib/libwayland-egl.so.1"
              '';
            doCheck = false;
            doInstallCheck = false;
          });
    })
  ];
  homeModules.kitty = kitty;
  nixosModules.kitty = niriRulesModule;
}
