{
  lib,
  appimageTools,
  fetchurl,
  makeWrapper,
}:

let
  pname = "zoo-design-studio";
  version = "1.5.8";

  src = fetchurl {
    url = "https://github.com/KittyCAD/modeling-app/releases/download/v${version}/Zoo.Design.Studio-${version}-x86_64-linux.AppImage";
    hash = "sha256-tpBAcHiDZsOiqZZuSAuabf/Hhc7tSt7QjVMYWOS/LWk=";
  };

  appimageContents = appimageTools.extractType2 { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;

  extraPkgs = pkgs: with pkgs; [
    libsecret
    libGL
    vulkan-loader
  ];

  extraInstallCommands = ''
    source "${makeWrapper}/nix-support/setup-hook"
    # Use native Wayland when NIXOS_OZONE_WL=1 is set
    wrapProgram $out/bin/${pname} \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations}}"

    install -Dm444 ${appimageContents}/zoo-modeling-app.desktop \
      $out/share/applications/${pname}.desktop
    substituteInPlace $out/share/applications/${pname}.desktop \
      --replace-fail 'Exec=AppRun --no-sandbox %U' 'Exec=${pname} %U' \
      --replace-fail 'Icon=zoo-modeling-app' 'Icon=${pname}'

    install -Dm444 ${appimageContents}/usr/share/icons/hicolor/1024x1024/apps/zoo-modeling-app.png \
      $out/share/icons/hicolor/1024x1024/apps/${pname}.png
  '';

  meta = {
    description = "Zoo Design Studio (formerly KittyCAD Modeling App), AI-assisted CAD";
    homepage = "https://zoo.dev";
    license = lib.licenses.mit;
    mainProgram = "zoo-design-studio";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
