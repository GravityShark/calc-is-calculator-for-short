{
  pkgs ? import <nixpkgs> { },
}:

with pkgs;

mkShellNoCC {
  nativeBuildInputs = [
    (pkgs.rstudioWrapper.override {
      packages = with pkgs.rPackages; [
        agricolae
        car
        dplyr
        effectsize
        ggplot2
        lubridate
      ];
    })
  ];

  buildInputs = [
  ];

  shellHook = "";
}
