{...}: {
  homeModules.lazygit = {pkgs, ...}: let
    yamlFormat = pkgs.formats.yaml {};

    hide = "kitten @ set-float-spec --match id:$KITTY_WINDOW_ID hidden=yes";

    # hiding the float returns focus to the window below it, which is helix
    openInHelix = format: args: let
      match = "--match state:focused";
    in ''${hide} && kitten @ send-key ${match} escape && printf ':open ${format}\r' ${args} | kitten @ send-text ${match} --stdin'';

    mkSettings = theme: let
      colors = theme.colors.withHashtag;
    in {
      os = {
        edit = openInHelix "%s" "{{filename}}";
        editAtLine = openInHelix "%s:%s" "{{filename}} {{line}}";
      };

      git = {
        diffRenderers = [
          {
            command = "difft --color=always --background=${theme.polarity}";
            type = "extDiff";
          }
        ];
        overrideGpg = true;
      };

      customCommands = [
        {
          key = "<c-g>";
          context = "global";
          command = hide;
        }
      ];

      notARepository = "skip";
      promptToReturnFromSubprocess = false;

      gui = {
        sidePanelWidth = 0.25;
        theme = {
          activeBorderColor = [
            colors.base0D
            "bold"
          ];
          inactiveBorderColor = [colors.base03];
          searchingActiveBorderColor = [
            colors.base04
            "bold"
          ];
          optionsTextColor = [colors.base06];
          selectedLineBgColor = ["reverse"];
          cherryPickedCommitBgColor = [colors.base02];
          cherryPickedCommitFgColor = [colors.base03];
          unstagedChangesColor = [colors.base08];
          defaultFgColor = [colors.base05];
        };
      };
    };
  in {
    packages = [pkgs.lazygit];
    zsh.aliases.lg = "lazygit";
    file.config."lazygit/config.yml" = {
      facet = "theme";
      value = {theme}: yamlFormat.generate "seni-lazygit-${theme.variant}.yml" (mkSettings theme.value);
    };
  };
}
