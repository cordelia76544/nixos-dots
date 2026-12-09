{
  osConfig,
  pkgs,
  lib,
  ...
}: let
  hypr = osConfig.local.wm == "hyprland";
in {
  home.sessionVariables = lib.mkIf hypr {
    QT_IM_MODULES = "wayland;fcitx;ibus";
    XMODIFIERS = "@im=fcitx";
    QT_IM_MODULE = "fcitx";
  };

  xdg.dataFile."fcitx5/rime" = {
    source = pkgs.fetchFromGitHub {
      owner = "gaboolic";
      repo = "rime-frost";
      rev = "60e84477cadd07db60bd29a852212f075f0814a9";
      sha256 = "sha256-Fwp1UGI+Ulrt/krJzEuMIOWZy/+OzzP13BP1/6gtGmQ=";
    };
    recursive = true;
  };

  xdg.dataFile."fcitx5/rime/default.custom.yaml".text = ''
    patch:
      schema_list:
        - schema: rime_frost_double_pinyin_flypy
      "menu/page_size": 10
      "style/border_height": 4
      "style/font_point": 12
      "style/line_spacing": 2

      "ascii_composer/good_old_caps_lock": true
      "ascii_composer/switch_key":
        Caps_Lock: noop
        Shift_L: noop
        Shift_R: noop
        Control_L: noop
        Control_R: noop
  '';

  xdg.dataFile."fcitx5/rime/rime_frost_double_pinyin_flypy.custom.yaml".text = ''
    patch:
      "menu/page_size": 10
      "switches/@0/reset": 1
      "key_binder/bindings/+":
        - { when: always, accept: Control+space, toggle: ascii_mode }
  '';

  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5 = {
      waylandFrontend = hypr;
      addons = with pkgs; [
        fcitx5-gtk
        qt6Packages.fcitx5-chinese-addons
        fcitx5-material-color
        (fcitx5-rime.override {
          rimeDataPkgs = [
            pkgs.rime-data
          ];
        })
      ];
      settings = {
        globalOptions = {
          Behavior = {
            ActiveByDefault = true;
            ShareInputState = "No";
            resetStateWhenFocusIn = "No";
            PreeditEnabledByDefault = true;
            ShowInputMethodInformation = true;
            CompactInputMethodInformation = true;
            DefaultPageSize = 5;
            AllowInputMethodForPassword = false;
            PreloadInputMethod = true;
            AutoSavePeriod = 30;
          };

          Hotkey = {
            EnumerateWithTriggerKeys = false;
            EnumerateSkipFirst = false;
            ModifierOnlyKeyTimeout = 250;
          };
          "Hotkey/TriggerKeys" = {};
          "Hotkey/AltTriggerKeys" = {};
          "Hotkey/ActivateKeys" = {};
          "Hotkey/DeactivateKeys" = {};
          "Hotkey/EnumerateForwardKeys" = {};
          "Hotkey/EnumerateBackwardKeys" = {};

          # 避免占用 Hyprland 的 Super+Space 等快捷键
          "Hotkey/EnumerateGroupForwardKeys" = {};
          "Hotkey/EnumerateGroupBackwardKeys" = {};

          "Hotkey/PrevPage" = {"0" = "Up";};
          "Hotkey/NextPage" = {"0" = "Down";};
          "Hotkey/PrevCandidate" = {"0" = "Shift+Tab";};
          "Hotkey/NextCandidate" = {"0" = "Tab";};
        };
        inputMethod = {
          "Groups/0" = {
            Name = "默认";
            "Default Layout" = "us";
            DefaultIM = "rime";
          };
          "Groups/0/Items/0" = {
            Name = "keyboard-us";
            Layout = "";
          };
          "Groups/0/Items/1" = {
            Name = "rime";
            Layout = "";
          };
          GroupOrder."0" = "默认";
        };
        addons = {
          classicui.globalSection = {
            "Vertical Candidate List" = false;
            WheelForPaging = true;
            Font = "Sarasa Mono SC 12";
            MenuFont = "Sarasa Mono SC 11";
            TrayFont = "Sarasa Mono SC Bold 11";
            PreferTextIcon = false;
            ShowLayoutNameInIcon = true;
            UseInputMethodLanguageToDisplayText = true;
            Theme = "Material-Color-blue";
            DarkTheme = "Material-Color-black";
            UseDarkTheme = false;
            UseAccentColor = true;
            PerScreenDPI = true; # 你 2560×1600，建议开
            EnableFractionalScale = true;
          };

          rime.globalSection = {
            PreeditMode = "Composing text";
            InputState = "No";
            PreeditCursorPositionAtBeginning = true;
            SwitchInputMethodBehavior = "Commit commit preview";
          };
        };
      };
    };
  };
}
