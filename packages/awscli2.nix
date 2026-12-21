{ stdenvNoCC, fetchurl, xar, libarchive }:
stdenvNoCC.mkDerivation (final: {
  pname = "awscli2";
  version = "2.44.0";

  src = fetchurl {
    url = "https://awscli.amazonaws.com/AWSCLIV2-${final.version}.pkg";
    hash = "sha256-UESguqCgebElGedeXD1S/bkMolmhxNM3d654iRgMlBw=";
  };

  nativeBuildInputs = [ xar libarchive ];
  dontUnpack = true;
  dontBuild = true;
  # Preserve Amazon's signatures on the bundled executables and libraries.
  dontFixup = true;

  installPhase = ''
    xar -xf "$src"
    mkdir -p "$out/bin" "$out/libexec"
    bsdtar -xf aws-cli.pkg/Payload -C "$out/libexec"
    for tool in aws aws_completer; do
      ln -s "../libexec/aws-cli/$tool" "$out/bin/$tool"
    done
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    "$out/bin/aws" --version | grep -F "aws-cli/${final.version} "
  '';

  meta.platforms = [ "aarch64-darwin" ];
})
