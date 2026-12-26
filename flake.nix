{
  description = "Infineon XMC Library";
  inputs = {
    nixpkgs.url = "nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      supportedSystems = [
        "x86_64-linux"
        "arrch64-linux"
      ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = import nixpkgs { inherit system; };
        in
        {
          xmclib = pkgs.stdenvNoCC.mkDerivation {
            pname = "xmclib";
            version = "local";
            src = ./.;

            dontBuild = true;
            dontConfigure = true;

            installPhase = ''
              runHook preInstall
              mkdir -p $out/XMC_Peripheral_Library_v2.1.16
              cp -r ./* $out/XMC_Peripheral_Library_v2.1.16 
              runHook postInstall
            '';
          };
          default = self.packages.${system}.xmclib;
        }
      );

      nixosModules.default = { pkgs, ... }: {
        systemd.tmpfiles.rules = [
          "d /opt 0755 root root -"
          "L+ /opt/XMClib/XMC_Peripheral_Library_v2.1.16 - - - - ${self.packages.${pkgs.stdenv.hostPlatform.system}.xmclib}"
        ];
      };
    };
}
