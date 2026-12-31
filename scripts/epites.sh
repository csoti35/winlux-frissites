#!/usr/bin/env bash
# A WINLUX frissítési tároló felépítése (a GitHub Actions futtatja minden kiadáskor).
# Bemenet: csomag/winlux-alap (a csomag tartalma), csomag/VERSION, kulcs.asc (nyilvános kulcs)
# Kimenet: _site/ (ezt teszi ki a GitHub Pages) – dists/, pool/, kulcs.asc, bekapcsoló csomag, kezdőlap
set -euo pipefail
cd "$(dirname "$0")/.."
VER="$(cat csomag/VERSION).${BUILD_NUMBER:-0}"
OUT=_site; rm -rf "$OUT" _build; mkdir -p "$OUT/pool/main" "$OUT/dists/stabil/main/binary-all" "$OUT/dists/stabil/main/binary-amd64" _build

# 1) Csomag összerakása
cp -a csomag/winlux-alap _build/pkg
sed "s/@VERSION@/$VER/" _build/pkg/DEBIAN/control.in > _build/pkg/DEBIAN/control && rm _build/pkg/DEBIAN/control.in
mkdir -p _build/pkg/usr/share/keyrings _build/pkg/etc
gpg --dearmor < kulcs.asc > _build/pkg/usr/share/keyrings/winlux-frissites.gpg
# WineHQ aláíró kulcsa (a Wine hivatalos tárolójához) – ujjlenyomat-ellenőrzéssel
WINEHQ_FPR=D43F640145369C51D786DDEA76F1A20FF987672F
curl -fsSL https://dl.winehq.org/wine-builds/winehq.key -o _build/winehq.key
G=$(mktemp -d); gpg --homedir "$G" -q --import _build/winehq.key
gpg --homedir "$G" --with-colons --fingerprint | grep -q "^fpr:::::::::$WINEHQ_FPR:" || { echo "HIBA: a WineHQ-kulcs ujjlenyomata nem egyezik"; exit 1; }
gpg --dearmor < _build/winehq.key > _build/pkg/usr/share/keyrings/winlux-winehq.gpg; rm -rf "$G"
echo "WINLUX 26 – alapcsomag $VER" > _build/pkg/etc/winlux-alap-verzio
find _build/pkg -path '*/DEBIAN' -prune -o -type f -print0 | xargs -0 chmod go-w
DEB="winlux-alap_${VER}_all.deb"
dpkg-deb --root-owner-group -Zxz --build _build/pkg "$OUT/pool/main/$DEB"

# 2) Tároló-index
( cd "$OUT" && apt-ftparchive packages pool > dists/stabil/main/binary-all/Packages )
cp "$OUT/dists/stabil/main/binary-all/Packages" "$OUT/dists/stabil/main/binary-amd64/Packages"
for d in binary-all binary-amd64; do gzip -9kn "$OUT/dists/stabil/main/$d/Packages"; done
apt-ftparchive \
  -o APT::FTPArchive::Release::Origin=WINLUX \
  -o APT::FTPArchive::Release::Label="WINLUX frissítések" \
  -o APT::FTPArchive::Release::Suite=stabil \
  -o APT::FTPArchive::Release::Codename=stabil \
  -o APT::FTPArchive::Release::Architectures="amd64 all" \
  -o APT::FTPArchive::Release::Components=main \
  -o APT::FTPArchive::Release::Description="WINLUX 26 saját frissítései" \
  release "$OUT/dists/stabil" > _build/Release
mv _build/Release "$OUT/dists/stabil/Release"

# 3) Aláírás (ha van kulcs – a GitHubon a WINLUX_GPG_KEY titokból)
if gpg --list-secret-keys >/dev/null 2>&1 && [ -n "$(gpg --list-secret-keys --with-colons | grep '^sec')" ]; then
  gpg --batch --yes --clearsign -o "$OUT/dists/stabil/InRelease" "$OUT/dists/stabil/Release"
  gpg --batch --yes -abs -o "$OUT/dists/stabil/Release.gpg" "$OUT/dists/stabil/Release"
else
  echo "FIGYELEM: nincs aláíró kulcs – a tároló aláíratlan (csak próbának jó)"
fi

# 4) Nyilvános kulcs, bekapcsoló csomag, kezdőlap
cp kulcs.asc "$OUT/kulcs.asc"
cp "$OUT/pool/main/$DEB" "$OUT/winlux-frissites-bekapcsolasa.deb"
sed "s/@VERSION@/$VER/g" oldal/frissites.html > "$OUT/frissites.html"
# Letöltési oldal + admin + adatok (az admin oldal az adatok.json-t szerkeszti a GitHubon)
cp oldal/index.html oldal/admin.html oldal/adatok.json "$OUT/"
mkdir -p "$OUT/kep" && cp oldal/kep/* "$OUT/kep/"
# Letölthető leírások (Kézikönyv, NFO) – a torrenthez és a weboldalhoz
mkdir -p "$OUT/letoltes"
cp csomag/winlux-alap/usr/share/doc/winlux/WINLUX-26-Kezikonyv.pdf "$OUT/letoltes/WINLUX-26-Kezikonyv.pdf"
cp oldal/letoltes/* "$OUT/letoltes/"
touch "$OUT/.nojekyll"
echo "KÉSZ: $DEB"
