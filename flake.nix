{
  inputs = {
    opam-nix.url = "github:tweag/opam-nix";
    flake-utils.url = "github:numtide/flake-utils";
    nixpkgs.follows = "opam-nix/nixpkgs";
  };
  outputs =
    {
      self,
      flake-utils,
      opam-nix,
      nixpkgs,
    }@inputs:
    # Don't forget to put the package name instead of `throw':
    let
      package = "hc_bug";
    in
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        on = opam-nix.lib.${system};
        query = {
          ocaml-base-compiler = "5.3.0";
          ocaml-lsp-server = "*";
          ocamlformat = "*";
          hardcaml = "*";
          ppx_jane = "*";
          ppx_hardcaml = "*";
          hardcaml_circuits = "*";
        };
        scope = on.buildOpamProject' { } ./. query;
        overlay = final: prev: {
          # Your overrides go here
        };
        devPackages = builtins.attrValues (pkgs.lib.getAttrs (builtins.attrNames query) scope);
      in
      rec {
        legacyPackages = scope.overrideScope overlay;

        packages.default = self.legacyarrakisPackages.${system}.${package};
        devShells.default = pkgs.mkShell {
          inputsFrom = [ legacyPackages ];
          buildInputs = devPackages;
        };
      }
    );
}
