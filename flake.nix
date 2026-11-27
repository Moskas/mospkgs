{
  description = "Moskas' packages and modules flake";

  # Inputs are pinned by tack: edit .tack/pins.toml, relock with `tack update`
  outputs =
    { ... }@args:
    let
      inherit ((import ./.tack) { overrides = args.tackOverrides or { }; }) nixpkgs;

      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      inherit (nixpkgs) lib;

      pkgsFor =
        system:
        import nixpkgs {
          inherit system;
          # Required for packages such as dwproton
          config.allowUnfree = true;
        };

      # Build all packages for a system, filtered to those whose meta.platforms includes it.
      # Packages without meta.platforms are included on all systems.
      packagesForSystem =
        system:
        let
          pkgs = pkgsFor system;
          allPkgs = import ./pkgs { inherit pkgs; };
        in
        lib.filterAttrs (_: drv: builtins.elem system (drv.meta.platforms or [ system ])) allPkgs;

      # Repackaged upstream binaries cost no build time but a lot of cache space, so only
      # packages built from source are checks (built and pushed by CI).
      # Set passthru.skipCache to opt out manually.
      isCacheable =
        drv: !(drv.skipCache or false) && !(lib.any (t: !t.isSource) (drv.meta.sourceProvenance or [ ]));
    in
    {
      packages = lib.genAttrs systems packagesForSystem;

      checks = lib.genAttrs systems (system: lib.filterAttrs (_: isCacheable) (packagesForSystem system));

      devShells = lib.genAttrs systems (system: {
        default = (pkgsFor system).mkShell {
          name = "mospkgs dev shell";
          packages = with (pkgsFor system); [
            cachix
            nurl
          ];
        };
      });

      overlays.default = import ./overlays;

      formatter = lib.genAttrs systems (system: (pkgsFor system).nixfmt-tree);

      homeManagerModules =
        lib.mapAttrs' (file: _: lib.nameValuePair (lib.removeSuffix ".nix" file) (import ./modules/${file}))
          (lib.filterAttrs (n: _: lib.hasSuffix ".nix" n && n != "default.nix") (builtins.readDir ./modules));
    };
}
