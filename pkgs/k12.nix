{
  lib,
  stdenvNoCC,
  fetchzip,
}:

stdenvNoCC.mkDerivation {
  pname = "k12";
  version = "20150527";

  src = fetchzip {
    url = "https://ftp.iij.ad.jp/pub/osdn.jp/users/8/8542/jfdotfont-20150527.zip";
    stripRoot = false;
    hash = "sha256-Jxti1bn9UbHXROcvu5GM8Mo++28kzPBXL8GM9DdTsfg=";
  };

  installPhase = ''
    runHook preInstall
    install -Dm644 JF-Dot-K12*.ttf -t $out/share/fonts/truetype
    runHook postInstall
  '';

  passthru.skipCache = true;

  meta = with lib; {
    description = "K12 (Tachibana) 12px Japanese dot font, JF Dot Font TrueType conversion";
    homepage = "http://jikasei.me/font/jf-dotfont/";
    downloadPage = "https://fontpixel.com/en/fonts/k12/";
    license = licenses.publicDomain;
    maintainers = with maintainers; [ Moskas ];
    platforms = platforms.all;
  };
}
