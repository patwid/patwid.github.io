# Renders every icon the site needs from the single source icons/icon.svg.
{
  perSystem =
    { config, pkgs, ... }:
    {
      packages.icons =
        pkgs.runCommand "icons"
          {
            src = ../icons/icon.svg;
            nativeBuildInputs = [
              pkgs.resvg
              pkgs.imagemagick
            ];
          }
          ''
            mkdir -p $out/images
            render() { resvg --width "$1" --height "$1" "''${3:-$src}" "$2"; }

            cp "$src" $out/favicon.svg
            # iOS applies its own mask and paints transparency black, so the
            # touch icon stays a full square.
            sed 's/ rx="[^"]*"//' "$src" > square.svg
            render 180 $out/apple-touch-icon.png square.svg
            render 512 $out/images/icon.png

            for size in 16 32 48; do render $size ico-$size.png; done
            magick ico-16.png ico-32.png ico-48.png $out/favicon.ico
          '';

      devShellHooks = ''
        mkdir -p generated
        ln -sfT ${config.packages.icons} generated/icons
      '';
    };
}
