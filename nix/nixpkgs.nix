# Pin the package set independently of channels and NIX_PATH.
import (builtins.fetchTarball {
  url = "https://github.com/NixOS/nixpkgs/archive/e713fda5ec9fad59317d86214b1ee646a11896ea.tar.gz";
  sha256 = "sha256-OKvZpNQnLc24N/vuklyiHDYmFT4ZQRb5b3Rovh1/Hkg=";
}) {
  config = {};
  overlays = [];
}
