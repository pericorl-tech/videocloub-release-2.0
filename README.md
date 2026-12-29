# VideoCloub Core 2.0.3

[Publicación oficial y archivos de la versión 2.0.3](https://github.com/pericorl-tech/videocloub-release-2.0/releases/tag/v2.0.3)

El servidor organiza tus películas y series en casa. VideoCloub 2.0 incorpora cuentas por hogar, acceso HTTPS en la red local y permisos de conexión exterior por dispositivo.

## Novedades

- **Linux y Raspberry Pi.** El instalador conserva la configuración del servicio y comprueba el arranque después de sustituir el programa.
- **Bibliotecas.** Instala y actualiza el plugin oficial y su servicio desde **Ajustes → Plugins**. El panel revisa el acceso a las carpetas de destino. Con el asistente de UFW habilitado, puedes autorizar los puertos de Bibliotecas en la red local.
- **Perfiles y dispositivos.** Configura el acceso web y Android en **Ajustes → Perfiles → Gestionar perfiles**. El PIN de adulto es opcional. En **TV y dispositivos** puedes autorizar el acceso exterior de cada equipo.
- **Acceso desde casa y Android.** El reproductor da prioridad a la conexión local. El servidor incluye la [APK 17 firmada](https://github.com/pericorl-tech/videocloub-android-release-2.0/releases/tag/v2.0.3) y comprueba sus manifiestos antes de ofrecerla.

## Actualización desde Linux 2.0.2

Haz una copia de seguridad antes de actualizar. Si el actualizador anterior rechaza la carpeta del programa por contener `vc-direct`, conserva ese archivo. Descarga [install-linux.sh](https://github.com/pericorl-tech/videocloub-release-2.0/releases/download/v2.0.3/install-linux.sh) y [SHA256SUMS.txt](https://github.com/pericorl-tech/videocloub-release-2.0/releases/download/v2.0.3/SHA256SUMS.txt) de esta versión en una carpeta nueva. Para una instalación de sistema en `/opt/videocloub-2`, ejecuta desde esa carpeta

```bash
grep -F '  install-linux.sh' SHA256SUMS.txt | sha256sum -c - &&
  bash install-linux.sh --update --system
```

Para una instalación en `~/.local/opt/videocloub-2`, sustituye `--system` por `--user` desde la cuenta que la instaló. Si inicias Core manualmente, ciérralo antes y vuelve a abrirlo después.

[Guía de instalación](https://videocloub.com/docs/instalacion/) · [Manual de usuario](https://videocloub.com/docs/manual/) · [Reproductor web](https://app.videocloub.com/)

La versión 2.0.3 del Core está disponible para Linux x64 y ARM64. Para Windows x64 se mantiene la [versión 2.0.2](https://github.com/pericorl-tech/videocloub-release-2.0/releases/tag/v2.0.2).

## Elige tu equipo

- **Windows x64 · 2.0.2** · [Instalador](https://github.com/pericorl-tech/videocloub-release-2.0/releases/download/v2.0.2/VideoCloub-Setup-2.0.2-windows-amd64.exe) o [ZIP portátil](https://github.com/pericorl-tech/videocloub-release-2.0/releases/download/v2.0.2/videocloub-2.0.2-windows-amd64.zip). El instalador carece de firma Authenticode. Comprueba el SHA-256 antes de ejecutarlo. · [SHA-256 de Windows](https://github.com/pericorl-tech/videocloub-release-2.0/releases/download/v2.0.2/SHA256SUMS.txt)
- **Linux** · [Instalador de usuario o sistema](https://github.com/pericorl-tech/videocloub-release-2.0/releases/download/v2.0.3/install-linux.sh), [x64](https://github.com/pericorl-tech/videocloub-release-2.0/releases/download/v2.0.3/videocloub-2.0.3-linux-amd64.tar.gz) y [ARM64](https://github.com/pericorl-tech/videocloub-release-2.0/releases/download/v2.0.3/videocloub-2.0.3-linux-arm64.tar.gz).
- **Bajas y mantenimiento** · [Cómo desinstalar](https://github.com/pericorl-tech/videocloub-release-2.0/releases/download/v2.0.3/DESINSTALAR-VIDEO-CLOUB.md) y [desinstalador Linux](https://github.com/pericorl-tech/videocloub-release-2.0/releases/download/v2.0.3/uninstall-linux.sh).

## Instalador guiado para Linux y Raspberry Pi

Descarga de nuevo [install-linux.sh](https://github.com/pericorl-tech/videocloub-release-2.0/releases/download/v2.0.3/install-linux.sh) y [SHA256SUMS.txt](https://github.com/pericorl-tech/videocloub-release-2.0/releases/download/v2.0.3/SHA256SUMS.txt). Comprueba la suma del instalador antes de ejecutarlo.

En Debian, Ubuntu y Raspberry Pi OS el asistente comprueba las dependencias, incluido FFmpeg con FFprobe. Muestra el plan de APT y espera tu aprobación. Pulsa **d** para ver la lista, **s** para instalar o **n** o Intro para cancelar. Si falla una descarga, ofrece actualizar el índice y revisar de nuevo el plan.

[Pasos para Linux](https://videocloub.com/docs/instalacion/#linux-x64-y-arm64) · [Guía de instalación en PDF](https://videocloub.com/assets/instalacion-videocloub-2.0.3.pdf)

Sigue la [guía de instalación](https://videocloub.com/docs/instalacion/). Abre `http://127.0.0.1:18765/` en el servidor y añade una carpeta. Activa HTTPS en casa. Abre [VideoCloub Web](https://app.videocloub.com/) o la APK desde la wifi de casa. Puedes [vincular Android por QR](https://videocloub.com/docs/instalacion/#vincular-android) si la detección automática falla. El [registro del alias](https://videocloub.com/docs/instalacion/#registrar-el-hogar) es opcional.

[Archivo de versiones 1.x](https://github.com/pericorl-tech/videocloub-release/releases)

[Comprobar archivos con SHA-256](https://github.com/pericorl-tech/videocloub-release-2.0/releases/download/v2.0.3/SHA256SUMS.txt) · [Manual de usuario](https://videocloub.com/docs/manual/) · [Manual en PDF](https://videocloub.com/assets/manual-videocloub-2.0.3.pdf)

## VideoCloub 2.0.3

[Core](https://github.com/pericorl-tech/videocloub-release-2.0/releases/tag/v2.0.3) · [Abrir Web](https://app.videocloub.com/) · [Android](https://github.com/pericorl-tech/videocloub-android-release-2.0/releases/tag/v2.0.3) · [Web oficial](https://videocloub.com/) · [Ayuda](https://videocloub.com/quienes-somos/#contacto)
