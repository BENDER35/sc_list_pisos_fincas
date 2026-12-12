# Mirror Status
- GitHub: https://github.com/BENDER35/sc_list_pisos_fincas
- GitLab: https://gitlab.com/BENDER_5000/sc_list_pisos_fincas

This project is mirrored between GitHub and GitLab for backup and accessibility.


Consultor local de **pisos y fincas** que, a partir de un catálogo de portales inmobiliarios y de un JSON de anuncios, permite **añadir una provincia, localidad o calle y listar todos los pisos** que coinciden. También genera las URLs de búsqueda de cada web configurada.

- Sin dependencias externas (solo Python 3.8+).
- Búsquedas parciales e insensibles a mayúsculas y acentos.
- Salida en tabla, JSON o CSV.
- Consulta opcional a Internet, desactivada por defecto y con respeto a `robots.txt`.
- Paquetes **.zip** y **.deb** publicados en cada release.
- Réplica automática **bidireccional GitHub ⇄ GitLab**.

## Instalación rápida

### Desde el código fuente

```bash
git clone https://github.com/BENDER35/sc_list_pisos_fincas.git
cd sc_list_pisos_fincas
python3 -m pisos_fincas list --localidad "Alcalá de Henares" --calle Mayor
```

### Desde el paquete .deb

```bash
sudo apt install ./sc-list-pisos-fincas_0.1.0_all.deb
pisos-fincas stats
```

### Desde el ZIP

```bash
unzip sc_list_pisos_fincas-0.1.0.zip
cd sc_list_pisos_fincas-0.1.0
python3 -m pisos_fincas webs --localidad Valencia --calle Colón
```

## Uso

```bash
# Ver todos los anuncios
pisos-fincas list

# Filtrar por provincia, localidad y calle (combinables)
pisos-fincas list --provincia Madrid --localidad "Alcalá de Henares" --calle Mayor

# El prefijo de vía y el número no importan: "Calle Mayor, 12" = "Mayor"
pisos-fincas list --calle "calle mayor, 12"

# Más filtros y orden
pisos-fincas list --provincia Barcelona --operacion alquiler --precio-max 1300 --m2-min 60 --orden m2

# Exportar
pisos-fincas list --calle Colón --formato json
pisos-fincas list --calle Colón --formato csv > colon.csv

# Añadir un anuncio nuevo al catálogo local
pisos-fincas add --provincia Madrid --localidad Getafe --calle "Calle Nueva, 1" \
  --precio 123000 --habitaciones 2 --m2 70 --portal manual

# Ver las webs del catálogo y sus URLs de búsqueda ya rellenas
pisos-fincas webs --provincia Madrid --localidad "Alcalá de Henares" --calle Mayor
pisos-fincas webs --formato json

# Resumen
pisos-fincas stats

# Consulta opcional a un portal (revisa antes robots.txt y condiciones de uso)
pisos-fincas fetch --web demo-local --localidad Valencia --allow-network
```

Ejemplo de salida de `list`:

```text
id   | provincia | localidad         | calle           | portal    | operacion | precio | m2
-----+-----------+-------------------+-----------------+-----------+-----------+--------+---
p002 | Madrid    | Alcalá de Henares | Calle Mayor, 28 | Fotocasa  | venta     | 189500 | 71
p018 | Madrid    | Alcalá de Henares | Calle Mayor, 55 | manual    | venta     | 205000 | 74
p001 | Madrid    | Alcalá de Henares | Calle Mayor, 12 | Idealista | venta     | 215000 | 88
p003 | Madrid    | Alcalá de Henares | Calle Mayor, 40 | pisos.com | alquiler  | 950    | 65
```

## Formato de datos

`data/pisos.json` es una lista de anuncios:

| Campo | Descripción |
| --- | --- |
| `id`, `provincia`, `localidad`, `calle` | Identificador y ubicación (los tres últimos son obligatorios al dar de alta). |
| `portal`, `operacion` | Portal de origen y `venta` / `alquiler`. |
| `precio`, `habitaciones`, `m2` | Datos numéricos opcionales. |
| `url`, `fecha`, `notas` | Enlace al anuncio, fecha e información libre. |

Puedes usar otro fichero con `--datos ruta/a/pisos.json`. El `.deb` lee por defecto de `/usr/share/sc-list-pisos-fincas/data/`; la variable `SC_PISOS_HOME` permite cambiar esa base.

## Catálogo de webs

`data/webs.json` contiene los portales (Idealista, Fotocasa, pisos.com, enalquiler, Milanuncios, una inmobiliaria de ejemplo y un portal `demo-local` para pruebas). Cada entrada define plantillas:

- `inicio`, `provincia`, `localidad`, `calle`.
- Marcadores: `{provincia}`, `{localidad}`, `{calle}`, `{provincia_slug}`, `{localidad_slug}`, `{calle_slug}`, `{url}`.

La herramienta elige la plantilla más específica según los filtros que pases. Las URLs son **orientativas**: comprueba el formato real en cada portal antes de usar `fetch`.

> **Aviso legal / ético:** `fetch` respeta `robots.txt`, incluye un User-Agent identificable y nunca intenta evadir bloqueos. Verifica las condiciones de uso del portal. Por defecto está desactivado; el funcionamiento normal de la herramienta es 100 % local.

## Desarrollo y pruebas

```bash
python3 -m unittest discover -s tests -v
bash scripts/build_release.sh
bash scripts/verify.sh
```

`build_release.sh` genera en `dist/`:

- `sc_list_pisos_fincas-0.1.0.zip` — código fuente, documentación, datos y pruebas.
- `sc-list-pisos-fincas_0.1.0_all.deb` — paquete Debian/Ubuntu (arquitectura `all`).

## Réplica bidireccional

```text
push en GitHub  --[GitHub Actions: scripts/mirror_to_gitlab.sh]-->  GitLab
push en GitLab  --[GitLab CI:      scripts/mirror_to_github.sh]-->  GitHub
```

Cada lado hace `push --mirror --force` hacia el otro. Para evitar bucles, los scripts comparan los SHA antes de empujar y respetan la marca `[skip mirror]` en el mensaje del último commit.

Secretos necesarios:

- En GitHub: `GITLAB_REPO_URL` (URL HTTPS con token de GitLab con `write_repository`).
- En GitLab: `GH_TOKEN` (token de GitHub con permiso `repo`).

El branch por defecto es `main`. Consulta la [guía didáctica](docs/GUIA_DIDACTICA_ES.md) para el paso a paso.

## Licencia

MIT. Consulta [LICENSE](LICENSE).

## Uso en Windows

- **WSL2 (recomendado):** `wsl --install`, después abre Ubuntu y ejecuta los scripts `.sh` como en Linux.
- **PowerShell nativo:** los scripts de espejo tienen versión `.ps1` en `scripts/`:

```powershell
$env:GITLAB_TOKEN = "tu-token-de-gitlab"
.\scripts\mirror-to-gitlab.ps1
$env:GH_TOKEN = "tu-token-de-github"
.\scripts\mirror-to-github.ps1
```

- Si el script principal solo existe en Bash, ejecútalo desde WSL o Git Bash.


## Uso en Android

- **Termux (recomendado):** instala Termux desde F-Droid y ejecuta `pkg update && pkg install git openssh`; después clona el repositorio con `git clone <url>`.
- **Scripts de espejo para Termux:** están en `scripts/` con el sufijo `.termux.sh`:

```bash
export GITLAB_TOKEN="tu-token-de-gitlab"
./scripts/mirror-to-gitlab.termux.sh
export GH_TOKEN="tu-token-de-github"
./scripts/mirror-to-github.termux.sh
```

- Los scripts `.sh` originales también funcionan en Termux. Si alguna herramienta requiere escritorio, usa `proot-distro install ubuntu`.


## Versión Windows (.NET)

El espejo también está implementado en C#/.NET 10 en `dotnet/MirrorNet`:

```powershell
cd dotnet\MirrorNet
dotnet publish -c Release -r win-x64 --self-contained false
$env:GITLAB_TOKEN = "tu-token-de-gitlab"
.\bin\Release\net10.0\win-x64\publish\MirrorNet.exe --to=gitlab
$env:GH_TOKEN = "tu-token-de-github"
.\bin\Release\net10.0\win-x64\publish\MirrorNet.exe --to=github
```

Los repositorios de destino ya vienen configurados en `mirror.json`; también puedes indicarlos con `--repo=owner/name.git`.

<!-- PLATAFORMAS:INICIO -->
## Plataformas: Windows · Android (APK) · Termux y espejo GitHub <-> GitLab

| Plataforma | Versión en este repo | Uso |
|---|---|---|
| Linux | Programa principal del repo (`pisos_fincas (__main__.py)`) | Ejecuta el programa como indica el README principal |
| Windows | `windows/sc-list-pisos-fincas.cmd` / `windows/sc-list-pisos-fincas.ps1` | `powershell -ExecutionPolicy Bypass -File windows\sc-list-pisos-fincas.ps1 --list` · `windows\sc-list-pisos-fincas.cmd` |
| Android (APK) | `android/sc-list-pisos-fincas.apk` (WebView + puente a Termux) | Instala el APK y pulsa «Ejecutar en Termux» (requiere Termux de F-Droid) |
| Termux | `termux/sc-list-pisos-fincas.sh` | `bash termux/sc-list-pisos-fincas.sh --install` · `bash termux/sc-list-pisos-fincas.sh --list` · `bash termux/sc-list-pisos-fincas.sh --run 1` |

- **Espejo bidireccional automático:** GitHub: https://github.com/BENDER35/sc_list_pisos_fincas · GitLab: https://gitlab.com/BENDER_5000/sc_list_pisos_fincas
- GitLab → GitHub: *push mirror* nativo de GitLab (Settings → Repository → Mirroring) + respaldo `mirror-pull-gitlab.yml`.
- GitHub → GitLab: workflow `mirror-to-gitlab.yml` + `scripts/mirror.sh --to gitlab` (sin `--force`; si diverge, avisa).
- Verificar sin escribir: `bash scripts/mirror.sh --to gitlab --verify` y `bash scripts/mirror.sh --to github --verify`.
- Detalle completo y comandos de compilación: [`PLATAFORMAS.md`](PLATAFORMAS.md).
<!-- PLATAFORMAS:FIN -->
