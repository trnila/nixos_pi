{
  pkgs,
}:

pkgs.stdenvNoCC.mkDerivation {
  pname = "rpi_relays_holder";
  version = "0.1.0";
  src = ./.;
  nativeBuildInputs = [ pkgs.openscad ];
  buildPhase = ''
    mkdir -p $out
    openscad -D 'part="holder"' -o $out/rpi_relays_holder.stl ./rpi_relays_holder.scad
    openscad -D 'part="spacer_pi"' -o $out/rpi_relays_spacer_pi.stl ./rpi_relays_holder.scad
    openscad -D 'part="spacer_relays"' -o $out/rpi_relays_spacer_relays.stl ./rpi_relays_holder.scad
  '';
}
