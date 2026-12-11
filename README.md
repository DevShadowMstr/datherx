# DatherX

**DatherX OS** — distro Linux hecha en México, en español de México y sin licencias por equipo.

Hoy es una distro sobre Debian 13 (trixie) con escritorio XFCE, instalador gráfico y todo en español. Mañana es un sistema operativo propio con kernel nuevo — sin herencia de Linux ni de Windows. El kernel propio está en pausa hasta que la distro facture.

---

## Estado actual: 0.4.0 «Obsidiana» (en construcción)

| Fase | Qué | Estado |
|---|---|---|
| **Empresa y redes** | Marca, paleta, sitio web, X y YouTube | ✅ Cerrado |
| **Distro Linux** | Debian 13 + perfil `live-build` + marca propia | ✅ 0.3.4 publicada en Archive.org · 0.4.0 en construcción |
| **OS propio (kernel)** | Esqueleto x86_64 para Limine | ⏸️ En pausa |

---

## Qué hay en este repositorio

| Carpeta / Archivo | Contenido |
|---|---|
| `distro/` | Perfil de `live-build`: paquetes, hooks, branding, tema de ventanas, fondo, menú de arranque. Ver [`distro/README.md`](distro/README.md). |
| `brand/` | Isotipo, logotipo, paleta ónix/oro/hueso, fondos y hoja de marca. |
| `web/` | Sitio público en GitHub Pages. `./serve.sh` levanta `http://127.0.0.1:8080` localmente. |
| `kernel/` | Esqueleto de kernel x86_64 para Limine. En pausa. |
| `.github/workflows/build-iso.yml` | Compila la ISO gratis en GitHub Actions (contenedor Debian 13). |

---

## Probar la ISO

La 0.3.4 «Incienso» ya está publicada en [Archive.org](https://archive.org/details/datherx-os-0.3.4-incenso-amd64.hybrid). La 0.4.0 «Obsidiana» se está construyendo en GitHub Actions.

1. Ve a **Actions → build-iso** en este repositorio.
2. Descarga el artefacto `datherx-os-xfce` (contiene la ISO y `SHA256SUMS.txt`).
3. Verifica la descarga:

```sh
sha256sum -c SHA256SUMS.txt
```

4. Graba a un USB (destruye su contenido):

```sh
sudo dd if=datherx-os-amd64.hybrid.iso of=/dev/sdX bs=4M status=progress oflag=sync
```

Cambia `sdX` por tu USB. Verifica con `lsblk` antes de ejecutar `dd` para no borrar el disco equivocado.

Con **Ventoy** el menú que ves es el de Ventoy; el splash de Plymouth y el escritorio sí son los de DatherX.

---

## Construir la ISO tú mismo

### En Debian o Ubuntu

```sh
sudo apt install live-build debootstrap xorriso squashfs-tools \
  dosfstools mtools grub-efi-amd64-bin syslinux-common isolinux
cd distro && ./build.sh --check
./build.sh
```

### En Arch Linux (AUR)

```sh
sudo pacman -S --needed xorriso squashfs-tools dosfstools mtools cdrtools
yay -S --needed live-build debootstrap
sudo ./build.sh
```

### Sin instalar nada localmente

Sube el repo a GitHub y el workflow `.github/workflows/build-iso.yml` compila la ISO en un contenedor Debian 13.

---

## Requisitos del sistema

- Procesador de 64 bits (x86_64)
- 4 GB de RAM
- USB de 4 GB o más
- Arranque UEFI o BIOS; Secure Boot desactivado

---

## Filosofía

- **Sin telemetría**: no medimos qué abres ni cuánto usas el equipo. La web tampoco usa cookies ni analítica.
- **Código abierto**: todo está en GitHub. Cualquiera puede revisarlo, auditarlo y contribuir.
- **Español de México**: idioma, teclado latinoamericano y zona horaria correctos desde la ISO.
- **Independencia**: sin capital de riesgo, sin intereses publicitarios, sin datos de usuarios.

---

## Licencia

El código propio de DatherX (scripts de build, hooks, marca y sitio) está bajo
**GNU General Public License v3.0 o posterior**. El texto completo está en
[`LICENSE`](LICENSE).

La ISO incluye software de Debian y de terceros con sus propias licencias; cada
paquete conserva su `copyright` en `/usr/share/doc/<paquete>/`. DatherX no
cambia esas licencias ni las sustituye.

---

## Contacto

¿Encontraste un fallo o tienes una sugerencia? [Abre un issue en GitHub](https://github.com/datherx/datherx/issues).

---

© 2026 DatherX · México · DatherX OS 0.4.0 «Obsidiana»
