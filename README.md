# WINLUX frissítések

A **WINLUX 26** saját frissítési csatornája – úgy működik, mint a Windows Update:
a WINLUX-os gépek a **Discoverben** (Szoftverközpont) kapják meg a WINLUX saját javításait.

- Frissítési oldal: https://csoti35.github.io/winlux-frissites/
- Bekapcsolás egy régebbi WINLUX-on: töltsd le a `winlux-frissites-bekapcsolasa.deb` fájlt az oldalról, és kattints rá duplán.

## Hogyan működik

| Mappa / fájl | Mi ez |
|---|---|
| `csomag/winlux-alap/` | A **WINLUX alapcsomag** tartalma – pontosan úgy, ahogy a gépen lesz (`/usr/...`, `/etc/...`) |
| `csomag/winlux-alap/DEBIAN/` | A csomag leírása (`control.in`) és a telepítés utáni lépések (`postinst`) |
| `csomag/VERSION` | A fő verziószám (pl. `26.1`) – a kiadás sorszáma automatikusan hozzájön |
| `kulcs.asc` | A WINLUX **nyilvános** aláíró kulcsa |
| `scripts/epites.sh` | A tároló felépítése (csomag, index, aláírás) |
| `.github/workflows/kiadas.yml` | Minden változtatásnál magától lefut, aláírja és kiteszi a frissítést |

## Új frissítés kiadása

1. Módosítsd a fájlokat a `csomag/winlux-alap/` mappában (vagy olvaszd be Claude kérését).
2. A GitHub magától felépíti, aláírja és kiteszi az új változatot (Actions fül).
3. A WINLUX-os gépek a következő frissítéskeresésnél megkapják.

## Biztonság

A frissítéseket a `WINLUX_GPG_KEY` titkos kulcs írja alá (Settings → Secrets and variables → Actions).
A titkos kulcs **csak** ott és Csóti gépén van – a tárolóban csak a nyilvános kulcs (`kulcs.asc`) található.

WINLUX 26 · Csóti & Claude
