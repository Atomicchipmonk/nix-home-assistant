{ config, pkgs, ... }:

let
  unstable = import <nixos-unstable> { config.allowUnfree = true; };
in {
    environment.systemPackages = (with pkgs; [
      lm_sensors
      htop
      nmap
      vscode
      git
      libreoffice
      pi-coding-agent
    ]) ++ [
      unstable.claude-code
    ];

    nixpkgs.config.allowUnfree = true;
}

