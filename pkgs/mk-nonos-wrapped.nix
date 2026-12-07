{ lib, pkgs }:
{
  name,
  package,
  binary,
  profile ? null,
  allow ? [ ],
  readFiles ? [ ],
  env ? { },
  extraArgs ? [ ],
}:
let
  envRuns = lib.mapAttrsToList (key: file: "export ${key}=\"$(cat ${file})\"") env;
  nonoRun = lib.concatStringsSep " " (
    [ "exec ${pkgs.nono}/bin/nono run" ]
    ++ lib.optional (profile != null) "--profile ${profile}"
    ++ map (path: "--allow ${path}") allow
    ++ map (file: "--read-file ${file}") readFiles
    ++ [ "-- ${package}/bin/${binary}" ]
    ++ extraArgs
    ++ [ "\"$@\"" ]
  );
  runs = envRuns ++ [ nonoRun ];
in
pkgs.symlinkJoin {
  inherit name;
  paths = [
    package
    pkgs.nono
  ];
  nativeBuildInputs = [ pkgs.makeWrapper ];
  postBuild = ''
    wrapProgram $out/bin/${binary} \
      ${lib.concatMapStringsSep " \\\n" (run: "--run '${run}'") runs}
  '';
}
