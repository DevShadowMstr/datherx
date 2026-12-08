# DatherX OS — distro

Perfil de `live-build` sobre **Debian 13 (trixie)**. No hay código de distro
propio aquí todavía: lo que hay es la capa de marca, idioma, apariencia y
selección de software. El sistema base se arma con los repos de Debian.

## Estado

| Pieza | Estado |
|---|---|
| Configuración de live-build (`auto/config`) | lista |
| Lista de paquetes base | lista y compilada |
| Escritorio XFCE / KDE | XFCE probado en hardware real; KDE sin probar |
| Marca (os-release, tema Calamares, fondos) | lista, versión 0.2.0 «Incienso» |
| Idioma `es_MX`, teclado `latam`, TZ `America/Mexico_City` | probado (arranca en español) |
| Autologin de la sesión viva | probado |
| Panel, tema oscuro, tipografía y fondo propios | listo para la ISO 0.2.0 |
| Splash Plymouth con isotipo y menú de arranque propio | listo para la ISO 0.2.0 |
| Instalador Calamares | usa el de Debian, con branding propio |
| ISO construida | sí: 0.1.0 compilada y probada; 0.2.0 en curso |
| Repo propio de paquetes / updates | pendiente (fase 2) |

## Estructura

```
auto/config                       parámetros de lb config
config/package-lists/             paquetes base; `desktop.list.chroot` lo
                                  genera auto/config (edición activa)
config/hooks/normal/              scripts que corren dentro del chroot
config/includes.chroot/           archivos que se copian tal cual al sistema
  etc/calamares/branding/datherx/   logo, fondo y branding.desc
  etc/xdg/xfce4/                    panel, fondo, tema GTK y xfwm4
  etc/skel/                         home inicial (carpetas en español, iconos)
  usr/share/backgrounds/datherx/   fondos
  usr/share/plymouth/themes/datherx/  splash de arranque
  usr/share/themes/DatherX/        decoración de ventanas propia
  usr/share/icons/hicolor/         icono datherx en todos los tamaños
config/bootloaders/               menú de arranque
  splash.svg                        fondo del menú (syslinux y GRUB)
  syslinux_common/                  textos y colores del menú BIOS
  grub-pc/                          menú y tema de GRUB (UEFI)
build.sh                          construir / limpiar / verificar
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

Con **Ventoy** el menú que se ve es el de Ventoy, no el de DatherX; el splash
de Plymouth y el escritorio sí son los de la distro.

## Pendientes reales (en orden)

1. **Probar la ISO 0.2.0** en hardware real: fondo, panel, tema, splash.
2. Sustituir `calamares-settings-debian` por `settings.conf` propio, cuando
   el branding ya esté probado en la ISO.
3. Publicar la ISO (Archive.org o Release por partes) con su SHA-256.
4. Tema propio de iconos (hoy Adwaita) y cursores de marca.
5. Repo propio (`reprepro`/`aptly`) y actualizaciones automáticas con
   rollback: eso ya no es live-build, es infraestructura.
