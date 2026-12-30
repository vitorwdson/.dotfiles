{ lib, pkgs, config, ... }:

{
  options.dotfiles.audio.enable = lib.mkEnableOption "low-latency pro-audio setup (DAWs, plugins, zen kernel, performance governor)";

  config = lib.mkMerge [
  # Basic sound, always on
  {
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
    # No jack.enable: it's deprecated (sets a global LD_LIBRARY_PATH).
    # JACK apps are wrapped with PipeWire's libjack below, or run via `pw-jack`.
    wireplumber.enable = true;
  };
  # RTKit handles real-time privileges via D-Bus/Polkit.
  security.rtkit.enable = true;
  }

  # Pro-audio setup
  (lib.mkIf config.dotfiles.audio.enable {
  services.pipewire = {
    alsa.support32Bit = true; # Required for yabridge/wine VST bridging

    # Keep the JBL USB adapter open when idle. Suspending it cuts off the
    # first 1-2s of audio, which swallows short notification sounds.
    wireplumber.extraConfig."51-jbl-no-suspend" = {
      "monitor.alsa.rules" = [
        {
          matches = [ { "node.name" = "~alsa_output.usb-JBL_JBL_Quantum_300.*"; } ];
          actions.update-props = {
            "session.suspend-timeout-seconds" = 0; # never suspend this sink
          };
        }
      ];
    };
    
    # Global low-latency defaults for native JACK clients
    extraConfig.pipewire."92-low-latency" = {
      "context.properties" = {
        "default.clock.rate" = 48000;  # Fixed rate avoids resampling latency
        "default.clock.quantum" = 128;      # ~5ms latency at 48kHz
        "default.clock.min-quantum" = 64;   # ~2.5ms latency at 48kHz
        "default.clock.max-quantum" = 512;
      };
    };

    # Crucial: Match low-latency for PulseAudio clients (browsers, Steam/Rocksmith)
    extraConfig.pipewire-pulse."92-low-latency" = {
      "pulse.properties" = {
        "pulse.min.req" = "64/48000";    # Start with 64, not 32, for stability
        "pulse.default.req" = "64/48000";
        "pulse.max.req" = "128/48000";
      };
    };
  };

  # 2. Real-time Scheduling
  
  # Critical: Allow unlimited memlock for real-time audio buffers
  security.pam.loginLimits = [
    { domain = "@audio"; item = "memlock"; type = "-"; value = "unlimited"; }
    { domain = "@audio"; item = "rtprio"; type = "-"; value = "99"; }
    { domain = "@audio"; item = "nofile"; type = "hard"; value = "99999"; }
    { domain = "@audio"; item = "nofile"; type = "soft"; value = "99999"; }
  ];
  
  users.users.vitorwdson.extraGroups = [ "audio" ]; # Replace 'yourname' with your username

  # 3. Kernel and Performance Tweaks
  boot.kernelPackages = pkgs.linuxPackages_zen; 
  boot.kernelParams = [ 
    "threadirqs"
    "preempt=full"              # Optional: add if experiencing Xruns
    "amd_pstate=passive"        # Zen 4/5: passive + performance governor = stable freq
    # For Intel or older AMD: remove amd_pstate or use "intel_pstate=active"
    "usbcore.autosuspend=-1"    # Prevent USB audio interface sleep
  ];

  powerManagement.cpuFreqGovernor = "performance";
  
  # 4. Plugin Search Paths (Crucial for NixOS DAWs)
  # Use sessionVariables for GUI apps launched from DE menu
  environment.sessionVariables = let
    makePluginPath = format:
      (pkgs.lib.makeSearchPath format [
        "$HOME/.nix-profile/lib"
        "/run/current-system/sw/lib"
        "/etc/profiles/per-user/$USER/lib"
      ]) + ":$HOME/.${format}";
  in {
    LV2_PATH = makePluginPath "lv2";
    VST3_PATH = makePluginPath "vst3";
    CLAP_PATH = makePluginPath "clap";  # Modern plugin format, supported by LSP/Chow
  };

  # 5. Essential Packages
  nixpkgs.config.allowUnfree = true; # Required for REAPER, Tonelib, etc.
  environment.systemPackages = let
    # Point an app at PipeWire's libjack instead of jack2's, so it talks to
    # PipeWire without a global LD_LIBRARY_PATH (same effect as `pw-jack app`).
    withPwJack = pkg: pkgs.symlinkJoin {
      name = "${pkg.name}-pw-jack";
      paths = [ pkg ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        for f in $out/bin/*; do
          wrapProgram "$f" --prefix LD_LIBRARY_PATH : ${pkgs.pipewire.jack}/lib
        done
      '';
    };
  in with pkgs; [
    # --- Utilities & Routing ---
    pipewire.jack       # Provides `pw-jack` for running other JACK apps on PipeWire
    qpwgraph            # Visual patchbay for PipeWire
    pavucontrol         # Profile selection (Pro Audio mode)
    # pw-top              # Real-time CPU usage per audio node
    # pw-cli              # Modern alternative to pw-metadata
    # cpupower            # CPU frequency scaling controls
    alsa-scarlett-gui   # Hardware mixer for Focusrite Scarlett (may require firmware)

    # --- DAWs ---
    (withPwJack ardour)
    (withPwJack reaper)

    # --- Plugin Hosts ---
    (withPwJack carla)  # Modular plugin host / pedalboard, supports Windows VST via yabridge

    # --- Standalone Guitar Processors ---
    (withPwJack guitarix)

    # --- Plugins (LV2/CLAP) ---
    neural-amp-modeler-lv2  # NAM: loads .nam files from https://tonehunt.org
    lsp-plugins             # Includes latency meter, compressors, IR loader
    calf
    dragonfly-reverb
    gxplugins-lv2
    kapitonov-plugins-pack  # Profile-based amp models (KPP)
    chow-centaur            # Klon Centaur emulation
    chow-phaser

    # --- Practice & Learning ---
    tuxguitar
    (withPwJack hydrogen)

    # --- Windows VST Compatibility ---
    yabridge
    yabridgectl
    wineWow64Packages.stable  # Use wineWow64Packages, as wineWowPackages is deprecated
  ];
  })
  ];
}
