{
  description = "A Cargo workspace built one Nix derivation per crate on the build base.";

  inputs.base.url = "github:LiGoldragon/build-base";

  # Cargo.nix is generated from Cargo.lock by the build base's crate2nix and
  # committed, so evaluation imports no derivation:
  #   nix run github:LiGoldragon/build-base#crate2nix -- generate
  outputs =
    { self, base }:
    base.lib.workspaceOutputs {
      cargoNix = ./Cargo.nix;

      # rustdoc over each library, warnings refused; the test build is the
      # lint gate, example-word's under its json feature too.
      memberChecks = { check, ... }: {
        example-word = check "example-word" [ "default" "json" ];
      };

      extraChecks =
        { doc, libraryMembers, pkgs, ... }:
        {
          doc = pkgs.linkFarm "workspace-doc" (
            pkgs.lib.mapAttrs (
              name: _: doc name [ "default" ] [ "-D" "warnings" ]
            ) libraryMembers
          );
          doc-word-json = doc "example-word" [ "default" "json" ] [ "-D" "warnings" ];
        };
    };
}
