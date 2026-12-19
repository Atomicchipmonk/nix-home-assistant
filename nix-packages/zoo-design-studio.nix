{ config, pkgs, ... }:

{
  environment.systemPackages = [
    (pkgs.callPackage ./zoo-design-studio/zoo.nix { })
  ];
}
