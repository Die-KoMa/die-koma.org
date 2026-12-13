{

  perSystem =
    {
      pkgs,
      self',
      ...
    }:
    {

      apps.check-added-links = {
        type = "app";
        program = pkgs.lib.getExe (pkgs.writeShellApplication {
          name = "check-added-links";
          runtimeInputs = with pkgs; [
            coreutils
            gawk
            lychee
          ];
          text = ''
            set -- ${self'.packages.KoMaHomepage} "$@"
            ${builtins.readFile ./check-added-links.sh}
          '';
        });
      };

      apps.check-links = {
        type = "app";
        program =
          let
            checkLinks = pkgs.writeShellScript "check-links" ''
              LANG="C.UTF-8" ${pkgs.html-proofer}/bin/htmlproofer --allow-hash-href --assume-extension --empty-alt-ignore --ignore-status-codes 401 ${self'.packages.KoMaHomepage}
            '';
          in
          "${checkLinks}";
      };

    };

}
