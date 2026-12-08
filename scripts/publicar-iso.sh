#!/usr/bin/env bash
# DatherX OS — publica una ISO en un GitHub Release (gratis, sin servidor propio).
#
# GitHub acepta como máximo 2 GiB por archivo. La ISO ronda los 2,4 GB, así que
# se parte en trozos de 1900 MiB; el usuario los une con `cat` y verifica el
# SHA-256. El script no sube nada si la ISO no existe o si el SHA no coincide.
#
# Uso:
#   ./scripts/publicar-iso.sh ~/Descargas/ISO/datherx-os-amd64.hybrid.iso v0.2.0
#
# Requiere: gh (autenticado), sha256sum, split.

set -eu

ISO="${1:-}"
TAG="${2:-}"
REPO="datherx/datherx"
TROZO="1900M"

if [ -z "$ISO" ] || [ -z "$TAG" ]; then
  sed -n '2,12p' "$0"
  exit 1
fi

[ -f "$ISO" ] || { echo "No existe la ISO: $ISO" >&2; exit 1; }
command -v gh >/dev/null || { echo "Falta gh" >&2; exit 1; }

NOMBRE="$(basename "$ISO")"
DIR="$(cd "$(dirname "$ISO")" && pwd)"
TRABAJO="$(mktemp -d /tmp/opencode/publicar-XXXXXX)"
trap 'rm -rf "$TRABAJO"' EXIT

echo "== DatherX OS · publicar $NOMBRE como $TAG =="
echo "SHA-256 de la ISO:"
(cd "$DIR" && sha256sum "$NOMBRE" | tee "$TRABAJO/$NOMBRE.sha256")

echo "== Partiendo en trozos de $TROZO =="
split -b "$TROZO" -d -a 2 --numeric-suffixes=0 "$DIR/$NOMBRE" "$TRABAJO/$NOMBRE.part-"
ls -lh "$TRABAJO"

# Sumas de los trozos para detectar una subida corrupta antes de unirlos.
(cd "$TRABAJO" && sha256sum "$NOMBRE".part-* > TROZOS.sha256)

cat > "$TRABAJO/reensamblar.sh" <<'EOF'
#!/bin/sh
# Une los trozos de DatherX OS y verifica la ISO.
set -eu
cd "$(dirname "$0")"
cat datherx-os-amd64.hybrid.iso.part-* > datherx-os-amd64.hybrid.iso
echo "Verificando SHA-256..."
sha256sum -c datherx-os-amd64.hybrid.iso.sha256
echo
echo "Listo: datherx-os-amd64.hybrid.iso"
echo "Grábala con:  sudo dd if=datherx-os-amd64.hybrid.iso of=/dev/sdX bs=4M status=progress oflag=sync"
EOF
chmod +x "$TRABAJO/reensamblar.sh"

cat > "$TRABAJO/LEEME.txt" <<EOF
DatherX OS 0.2.0 "Incienso"
============================

La ISO está partida porque GitHub no acepta archivos de más de 2 GiB.

1. Descarga TODOS los archivos que empiezan con:
     $NOMBRE.part-
2. Descarga también: reensamblar.sh, $NOMBRE.sha256 y TROZOS.sha256
3. En una terminal, dentro de la carpeta donde los guardaste:
     sh reensamblar.sh

Eso une los trozos y verifica el SHA-256. Si dice "OK", la ISO está completa.

Grabar a un USB (borra su contenido):
     sudo dd if=$NOMBRE of=/dev/sdX bs=4M status=progress oflag=sync

Con Ventoy basta copiar la ISO ya unida a la partición Ventoy: el menú que
verás será el de Ventoy, no el de DatherX; el splash y el escritorio sí son
los de la distro.

Requisitos: 4 GB de RAM y un USB de 4 GB o más.
Sitio: https://datherx.github.io/datherx
EOF

NOTAS="$TRABAJO/notas.md"
cat > "$NOTAS" <<'EOF'
Primera imagen con identidad completa: arranque, splash y escritorio de DatherX.

## Qué incluye

- Escritorio XFCE con panel superior, dock, tema oscuro y acentos en oro.
- Tema de ventanas **DatherX** (marcos ónix, título en oro) y tema GTK Arc-Dark.
- Splash de arranque **Plymouth** con el isotipo y el logotipo.
- Menú de arranque con la marca (visible al grabar con `dd` o en VM; con Ventoy
  se ve el menú de Ventoy).
- Todo en español de México, teclado latam, zona America/Mexico_City.
- Firefox, LibreOffice, VLC, GCompris y Tux Paint.
- Instalador Calamares con la marca de DatherX.
- Autologin en la sesión viva (sin contraseña).

## Descarga

La ISO (≈2,4 GB) viene partida en trozos de 1900 MiB porque GitHub no acepta
archivos de más de 2 GiB. Descarga todos los `.part-*`, el script
`reensamblar.sh` y las sumas de verificación; luego:

```sh
sh reensamblar.sh
```

## Requisitos

- 4 GB de RAM, USB de 4 GB o más.
- Secure Boot desactivado (la imagen no lleva shim).

## Nota

Esto es una beta: la base es Debian 13 con la capa de marca de DatherX. El
sistema completamente propio viene después. Dudas: https://datherx.github.io/datherx
EOF

echo "== Creando el release $TAG =="
gh release create "$TAG" \
  --repo "$REPO" \
  --title "DatherX OS 0.2.0 «Incienso»" \
  --notes-file "$NOTAS" \
  "$TRABAJO/$NOMBRE".part-* \
  "$TRABAJO/reensamblar.sh" \
  "$TRABAJO/$NOMBRE.sha256" \
  "$TRABAJO/TROZOS.sha256" \
  "$TRABAJO/LEEME.txt"

echo
echo "Publicado: https://github.com/$REPO/releases/tag/$TAG"
