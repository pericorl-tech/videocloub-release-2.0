# VideoCloub Core 2.0.2

[Publicación oficial y archivos de la versión 2.0.2](https://github.com/pericorl-tech/videocloub-release-2.0/releases/tag/v2.0.2)

El servidor organiza tus películas y series en casa. VideoCloub 2.0 incorpora cuentas por hogar, acceso HTTPS en la red local y permisos de conexión exterior por dispositivo.

## Novedades

En **Ajustes → Plugins**, selecciona un archivo `.vcp` o `.zip`. En la primera instalación de un plugin de terceros con firma válida, verás marcados la confianza en el firmante y los permisos compatibles. Comprueba la huella, revisa los permisos opcionales y pulsa **Aceptar, instalar y activar**. Si cambia el firmante, tendrás que aceptar expresamente la nueva clave. Los paquetes sin firma conservan el modo restringido.

- Los ajustes muestran primero las acciones de uso frecuente y agrupan los controles avanzados.
- Windows conserva la corrección del arranque en carpetas con espacios. El instalador y el ZIP incluyen el mismo cambio.
- El acceso web verifica la identidad del hogar antes de enviar la prueba de cuenta por el canal directo.
- Los paquetes incluyen la [APK 15 firmada](https://github.com/pericorl-tech/videocloub-android-release-2.0/releases/tag/v2.0.2).
- La interfaz incorpora promociones propias y estadísticas agregadas. Los perfiles infantiles quedan excluidos.

Haz una copia de los datos antes de actualizar. Conserva la carpeta de datos y la identidad del hogar. Si usas Linux con systemd, ejecuta el nuevo instalador para actualizar también la configuración del servicio.

## Elige tu equipo

- **Windows x64** · [Instalador](https://github.com/pericorl-tech/videocloub-release-2.0/releases/download/v2.0.2/VideoCloub-Setup-2.0.2-windows-amd64.exe) o [ZIP portátil](https://github.com/pericorl-tech/videocloub-release-2.0/releases/download/v2.0.2/videocloub-2.0.2-windows-amd64.zip). El instalador carece de firma Authenticode. Comprueba el SHA-256 antes de ejecutarlo.
- **Linux** · [Instalador de usuario o sistema](https://github.com/pericorl-tech/videocloub-release-2.0/releases/download/v2.0.2/install-linux.sh), [x64](https://github.com/pericorl-tech/videocloub-release-2.0/releases/download/v2.0.2/videocloub-2.0.2-linux-amd64.tar.gz) y [ARM64](https://github.com/pericorl-tech/videocloub-release-2.0/releases/download/v2.0.2/videocloub-2.0.2-linux-arm64.tar.gz).
- **Bajas y mantenimiento** · [Cómo desinstalar](https://github.com/pericorl-tech/videocloub-release-2.0/releases/download/v2.0.2/DESINSTALAR-VIDEO-CLOUB.md) y [desinstalador Linux](https://github.com/pericorl-tech/videocloub-release-2.0/releases/download/v2.0.2/uninstall-linux.sh).

## Instalador guiado para Linux y Raspberry Pi

Descarga de nuevo [install-linux.sh](https://github.com/pericorl-tech/videocloub-release-2.0/releases/download/v2.0.2/install-linux.sh) y [SHA256SUMS.txt](https://github.com/pericorl-tech/videocloub-release-2.0/releases/download/v2.0.2/SHA256SUMS.txt). Comprueba la suma del instalador antes de ejecutarlo.

En Debian, Ubuntu y Raspberry Pi OS el asistente comprueba las dependencias, incluido FFmpeg con FFprobe. Muestra el plan de APT y espera tu aprobación. Pulsa **d** para ver la lista, **s** para instalar o **n** o Intro para cancelar. Si falla una descarga, ofrece actualizar el índice y revisar de nuevo el plan.

[Pasos para Linux](https://videocloub.com/docs/instalacion/#linux-x64-y-arm64) · [Guía de instalación en PDF](https://videocloub.com/assets/instalacion-videocloub-2.0.2.pdf)

Sigue la [guía de instalación](https://videocloub.com/docs/instalacion/). Abre `http://127.0.0.1:18765/` en el servidor y añade una carpeta. Activa HTTPS en casa. Abre [VideoCloub Web](https://app.videocloub.com/) o la APK desde la wifi de casa. Puedes [vincular Android por QR](https://videocloub.com/docs/instalacion/#vincular-android) si la detección automática falla. El [registro del alias](https://videocloub.com/docs/instalacion/#registrar-el-hogar) es opcional.

[Archivo de versiones 1.x](https://github.com/pericorl-tech/videocloub-release/releases)

[Comprobar archivos con SHA-256](https://github.com/pericorl-tech/videocloub-release-2.0/releases/download/v2.0.2/SHA256SUMS.txt) · [Manual de usuario](https://videocloub.com/docs/manual/) · [Manual en PDF](https://videocloub.com/assets/manual-videocloub-2.0.2.pdf)

## VideoCloub 2.0.2

[Core](https://github.com/pericorl-tech/videocloub-release-2.0/releases/tag/v2.0.2) · [Abrir Web](https://app.videocloub.com/) · [Android](https://github.com/pericorl-tech/videocloub-android-release-2.0/releases/tag/v2.0.2) · [Web oficial](https://videocloub.com/) · [Ayuda](https://videocloub.com/quienes-somos/#contacto)
