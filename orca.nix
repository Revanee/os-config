# orca.dev - Agent Development Environment, not packaged in nixpkgs.
# Ships multiple releases per day via electron-builder; pin a version and bump manually.
{ lib, fetchurl, appimageTools }:

let
  pname = "orca";
  version = "1.4.287";

  src = fetchurl {
    url = "https://github.com/stablyai/orca/releases/download/v${version}/orca-linux.AppImage";
    hash = "sha256-IadGa3595wfJx1jFRIYj1cAV/SuH4B6pkQbfrKoEy/k=";
  };

  appimageContents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;

  extraInstallCommands = ''
    install -Dm444 ${appimageContents}/orca-ide.desktop $out/share/applications/orca.desktop
    install -Dm444 ${appimageContents}/usr/share/icons/hicolor/512x512/apps/orca-ide.png \
      $out/share/icons/hicolor/512x512/apps/orca.png
    substituteInPlace $out/share/applications/orca.desktop \
      --replace-fail 'Exec=AppRun %U' 'Exec=orca %U' \
      --replace-fail 'Icon=orca-ide' 'Icon=orca'
  '';

  meta = {
    description = "Agent Development Environment for running coding agents (Claude Code, Codex, etc.) in parallel";
    homepage = "https://orca.dev";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
    mainProgram = "orca";
  };
}
