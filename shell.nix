let
  pkgs = import ./nix/nixpkgs.nix;
in
pkgs.mkShellNoCC {
  packages = [
    pkgs.hugo
    pkgs.gnumake
    pkgs.gitMinimal
    pkgs.coreutils
    pkgs.gnused
  ];
}
