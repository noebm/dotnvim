{
  inputs = {
    nixvim = {
      url = "github:nix-community/nixvim";
    };
  };
  outputs =
    {
      self,
      nixvim,
      ...
    }:
    let
      system = "x86_64-linux";
    in
    {
      checks.${system}.hover-sizing =
        let
          pkgs = nixvim.inputs.nixpkgs.legacyPackages.${system};
        in
        pkgs.runCommand "neovim-hover-sizing" { } ''
          export XDG_CACHE_HOME="$TMPDIR/cache"
          export XDG_STATE_HOME="$TMPDIR/state"
          export NVIM_LOG_FILE="$TMPDIR/nvim.log"
          ${self.packages.${system}.nvim}/bin/nvim --headless \
            -c 'luafile ${./tests/hover-sizing.lua}'
          touch "$out"
        '';

      packages.${system} = rec {
        default = nvim;

        nvim =
          let
            nixvim' = nixvim.legacyPackages.${system};
            module = {
              inherit system;
              module =
                { pkgs, ... }:
                {
                  imports = [ ./config ];
                  package = pkgs.callPackage ./pkgs/neovim { };
                };
            };
          in
          nixvim'.makeNixvimWithModule module;
      };
    };
}
