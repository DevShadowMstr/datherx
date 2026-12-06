# DatherX

Empresa mexicana de software: **distro Linux hoy, sistema operativo propio
después**. El kernel propio no es Linux ni Windows.

Marca y plan:
`~/Obsidian/Referencias/DatherX.md` ·
`~/Obsidian/Investigaciones/Plan de negocio — distro y OS propio.md`.

## Estado

| Fase | Estado |
|---|---|
| 0 · Empresa y redes | nombre cerrado (DatherX); dominios y cuentas pendientes |
| 1 · Distro Linux | base Debian 13 + perfil `live-build` listo; falta compilar la ISO |
| 3 · OS propio (kernel) | esqueleto hecho, **en pausa** |

## Estructura

- `distro/` — perfil de `live-build`: paquetes, marca, idioma, instalador.
  Ver `distro/README.md`.
- `brand/` — isotipo, logotipo, paleta, fondos y hoja de marca (`hoja-de-marca.html`).
- `web/` — sitio local: `./serve.sh` levanta `http://127.0.0.1:8080`, `./serve.sh stop` lo baja.
- `kernel/` — esqueleto de kernel x86_64 para Limine. `make verify` sin QEMU.
- `.github/workflows/build-iso.yml` — compila la ISO gratis en GitHub Actions,
  en contenedor Debian, sin instalar nada localmente.

## Compilar

La ISO **no se puede construir en esta máquina todavía**: faltan `lb`,
`debootstrap`, `xorriso` y `mksquashfs`. Dos caminos sin sudo local:

- GitHub Actions (recomendado, gratis): subir el repo y correr `build-iso`.
- Contenedor Debian en otra máquina.

Detalle en `distro/README.md`.

## Nombre

DatherX · producto **DatherX OS** · `datherx.com` / `datherx.mx`
(libres al 2026-12-05, sin comprar por ahora).
