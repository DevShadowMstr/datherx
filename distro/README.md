# DatherX OS — distro

Perfil de `live-build` sobre **Debian 13 (trixie)**. No hay código de distro
propio aquí todavía: lo que hay es la capa de marca, idioma y selección de
software. El sistema base se arma con los repos de Debian.

## Estado

| Pieza | Estado |
|---|---|
| Configuración de live-build (`auto/config`) | lista |
| Lista de paquetes base | lista, **sin compilar todavía** |
| Escritorio XFCE / KDE | listo para elegir con `LB_EDITION` |
| Marca (os-release, tema Calamares, fondo) | lista |
| Idioma `es_MX`, teclado `latam`, TZ `America/Mexico_City` | listo |
| Instalador Calamares | usa el de Debian, con branding propio |
| ISO construida | **pendiente**: faltan herramientas en esta máquina |
| Repo propio de paquetes / updates | pendiente (fase 2) |

## Estructura

```
auto/config                      parámetros de lb config
config/package-lists/            paquetes base; `desktop.list.chroot` lo
                                 genera auto/config (edición activa)
config/hooks/normal/             scripts que corren dentro del chroot
config/includes.chroot/          archivos que se copian tal cual al sistema
  etc/calamares/branding/datherx/  logo, fondo y branding.desc
  usr/share/backgrounds/datherx/   fondos
build.sh                         construir / limpiar / verificar
```

## Construir

En una máquina Debian/Ubuntu:

```sh
sudo apt install live-build debootstrap xorriso squashfs-tools \
  dosfstools mtools grub-efi-amd64-bin syslinux-common isolinux
cd distro && ./build.sh --check
./build.sh                # edición xfce
./build.sh --edition kde
```

En Arch (AUR, requiere sudo):

```sh
sudo pacman -S --needed xorriso squashfs-tools dosfstools mtools cdrtools
yay -S --needed live-build debootstrap
sudo ./build.sh
```

Sin instalar nada: sube el repo a GitHub y corre el workflow
`.github/workflows/build-iso.yml` (contenedor Debian, minutos gratis en repo
público). Descarga la ISO desde la pestaña *Actions → Artifacts*.

Salida esperada: `datherx-os-<versión>-amd64.hybrid.iso` + `SHA256SUMS.txt`.

## Probar la ISO

```sh
qemu-system-x86_64 -m 4096 -enable-kvm -cdrom datherx-os-*.iso
```

O con `dd` a un USB (destruye su contenido):

```sh
sudo dd if=datherx-os-*.iso of=/dev/sdX bs=4M status=progress oflag=sync
```

## Pendientes reales (en orden)

1. **Primera compilación.** `auto/config` ya se probó con un `lb` simulado y
   los 86 paquetes existen en trixie (verificado en packages.debian.org),
   pero el perfil completo nunca se ha construido. `lb build` es quien lo
   dice: si algo falla, el log nombra el paquete o el hook exacto.
2. Sustituir `calamares-settings-debian` por `settings.conf` propio, cuando
   el branding ya esté probado en la ISO.
3. Tema de Plymouth con el isotipo.
4. Layout de panel de XFCE (el fondo ya va por `xfconf`, el panel aún es el
   default de Debian).
5. Repo propio (`reprepro`/`aptly`) y actualizaciones automáticas con
   rollback: eso ya no es live-build, es infraestructura.
