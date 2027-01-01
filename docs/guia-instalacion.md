# Instalar VideoCloub 2.0.4-1

Para crear una biblioteca instala **Core** en un equipo Windows x64 o Linux de 64 bits que tenga acceso a los vídeos. Para entrar en una biblioteca existente basta con [Web](https://app.videocloub.com/) o la [APK para Android](https://videocloub.com/docs/manual/#5-instalar-la-apk-de-android).

> Si ya tienes la aplicación, instala la APK 17 sobre la versión anterior para conservar los datos. La búsqueda automática requiere un Core con descubrimiento local. Con las instalaciones anteriores puedes seguir usando el QR.

## Antes de instalar

- En Linux el asistente ofrece instalar FFmpeg y FFprobe si faltan. En Windows o al extraer Core manualmente, comprueba que `ffmpeg -version` y `ffprobe -version` funcionan antes de empezar.
- Reserva el puerto local `18765` para Core. Para vincular Android con otro puerto, usa el QR de la instalación.
- Descarga el paquete y `SHA256SUMS.txt` de la [publicación de Core 2.0.4-1](https://github.com/pericorl-tech/videocloub-release-2.0/releases/tag/v2.0.4-1). Si una suma difiere, interrumpe la instalación.
- Esta guía parte de una instalación nueva. Conserva tus archivos y las copias anteriores por separado.

## Windows x64

Para actualizar desde 2.0.3, cierra VideoCloub e instala la nueva versión con la misma cuenta y en la misma carpeta. Conserva la carpeta de datos. El instalador se ha probado en Windows 11.

Si creaste el hogar predeterminado como administrador y aparece un error de permisos, abre VideoCloub una vez como administrador con esa misma cuenta. Después ciérralo y vuelve a abrirlo normalmente. La reparación automática respeta los permisos personalizados.

1. Guarda el [instalador de Windows](https://github.com/pericorl-tech/videocloub-release-2.0/releases/download/v2.0.4-1/VideoCloub-Setup-2.0.4-1-windows-amd64.exe) en Descargas. Desde esa carpeta abre PowerShell y ejecuta el comando siguiente.
2. Compara los 64 caracteres del resultado con la fila del mismo nombre en `SHA256SUMS.txt`. El instalador carece de firma Authenticode y Windows puede mostrar un aviso de editor desconocido.
3. Ejecuta el instalador y abre VideoCloub 2 desde Inicio. Comprueba el [panel local](http://127.0.0.1:18765/).

```powershell
Get-FileHash .\VideoCloub-Setup-2.0.4-1-windows-amd64.exe -Algorithm SHA256
```

Para la versión portátil, comprueba el [ZIP de Windows](https://github.com/pericorl-tech/videocloub-release-2.0/releases/download/v2.0.4-1/videocloub-2.0.4-1-windows-amd64.zip) de la misma forma. Extrae todo en una carpeta propia. Conserva juntos `videocloub.exe`, el motor `vc-direct.exe` y `_internal`. En esa carpeta ejecuta `.\videocloub.exe hogar` y deja abierta la terminal.

## Linux x64 y ARM64

En Debian, Ubuntu y Raspberry Pi OS de 64 bits, usa el asistente de Linux. Necesitas Bash, conexión a Internet y acceso de administrador para instalar paquetes del sistema. El asistente detecta la arquitectura y comprueba las herramientas de descarga, los certificados, la extracción, la red y el vídeo.

### 1. Descargar y verificar

Guarda [install-linux.sh](https://github.com/pericorl-tech/videocloub-release-2.0/releases/download/v2.0.4-1/install-linux.sh) y [SHA256SUMS.txt](https://github.com/pericorl-tech/videocloub-release-2.0/releases/download/v2.0.4-1/SHA256SUMS.txt) juntos en una carpeta vacía. Si falta `curl`, usa el navegador o copia ambos archivos desde otro equipo. Si ya tienes `curl`, puedes descargarlos desde la terminal.

```bash
base=https://github.com/pericorl-tech/videocloub-release-2.0/releases/download/v2.0.4-1
curl -fLO "$base/install-linux.sh"
curl -fLO "$base/SHA256SUMS.txt"
```

En esa carpeta verifica el archivo. Continúa únicamente si la comprobación de `install-linux.sh` es correcta.

```bash
grep '  install-linux.sh$' SHA256SUMS.txt | sha256sum -c -
```

### 2. Iniciar el asistente

Para una Raspberry Pi o un servidor doméstico ejecuta el siguiente comando. Conserva el puerto 18765. Elige HTTPS si quieres entrar desde otro dispositivo de casa y acepta el inicio automático con systemd.

```bash
bash install-linux.sh --version v2.0.4-1 --system --server
```

Para instalar solo en tu cuenta sustituye `--system` por `--user`. Para escritorio usa `--desktop` en lugar de `--server`. Si quieres consultar el plan sin modificar el equipo, añade `--check` y, para incluir HTTPS, `--host 0.0.0.0`.

### 3. Revisar y aceptar los paquetes

- El resumen indica qué falta y cuántos paquetes propone APT. FFmpeg incluye FFprobe. Pulsa **d** para ver la lista completa, **s** para instalar o **n** o Intro para cancelar en esta pregunta.
- Si aceptas, el sistema puede pedir tu contraseña de administrador. Primero se descargan los paquetes. Si el índice falta o falla la descarga, el asistente ofrece actualizar el índice una vez y pide confirmar el nuevo plan.
- Una vez instaladas las dependencias, el asistente las vuelve a comprobar, descarga Core y verifica su SHA-256. Si persiste un error, revisa la conexión y los repositorios antes de repetir el comando.
- Para automatizar, `--yes` acepta los ajustes de Core. Solo añade `--accept-dependencies` si autorizas también los paquetes y la actualización del índice sin preguntas.

### 4. Comprobar el arranque

Si instalas el servicio de sistema por primera vez, puedes aceptar la creación de `/srv/media/peliculas` y `/srv/media/series`. Copia los vídeos con tu cuenta y permite la lectura al grupo. En la bienvenida elige **Usar /srv/media**. Si ya hay carpetas, el instalador conserva sus permisos.

Con HTTPS y systemd, el asistente permite activar el acceso del perfil principal. Escribe `ana` para usar el hogar `casa`, o elige otro nombre como `ana@salon`. Usa una frase de al menos diez caracteres y repítela. Al terminar verás el QR para Android.

Para la instalación de sistema comprueba que la primera orden devuelve `active` y las demás muestran las versiones.

```bash
systemctl is-active videocloub-2-server.service
ffmpeg -version
ffprobe -version
```

En una instalación de usuario comprueba `systemctl --user is-active videocloub-2.service`. Si el equipo carece de systemd usa `--no-systemd` y arranca con `videocloub-2 hogar` desde la cuenta de ejecución. Si eliges el paquete comprimido, extrae el contenido completo y ejecuta `./videocloub hogar` desde su carpeta.

## Probar la instalación

Abre el [panel local](http://127.0.0.1:18765/) en el mismo ordenador. Si el servidor carece de pantalla y ya dispones de acceso SSH, puedes usar `ssh -L 18765:127.0.0.1:18765 usuario@equipo` sustituyendo la cuenta y el nombre del equipo. Mantén la sesión abierta mientras usas el panel en tu ordenador.

Sigue el [manual para añadir vídeos](https://videocloub.com/docs/manual/#2-crear-la-biblioteca). Comprueba que puedes reproducir y reanudar un archivo. Para usar solo el panel local puedes terminar aquí.

## Preparar la red de casa

Si activaste HTTPS en el asistente, prueba primero la dirección que aparece al terminar. No hace falta preparar la red otra vez. Para consultar la clave pública de una instalación de sistema con la cuenta predeterminada usa `sudo -u videocloub2 videocloub-2 hogar --state-dir /var/lib/videocloub-2 --public-key`.

Reserva una IP privada para el servidor. Sustituye `192.168.1.30/24` por la dirección y el prefijo reales de su interfaz. Detén Core antes de configurar la red. Los ejemplos siguientes usan la instalación Linux de usuario. Para Windows portátil, cierra Core y sustituye `~/.local/bin/videocloub-2` por `.\videocloub.exe` en los comandos de VideoCloub.

```bash
systemctl --user stop videocloub-2.service
~/.local/bin/videocloub-2 hogar --prepare --lan 192.168.1.30/24
~/.local/bin/videocloub-2 hogar --public-key
systemctl --user start videocloub-2.service
```

Dentro de la red, abre la dirección HTTPS del servidor, por ejemplo `https://192.168.1.30:18765/`. Verifica la huella del certificado en el servidor antes de confiar en él. En Debian, el instalador comprueba Avahi con HTTPS, systemd y el puerto 18765. Así el móvil puede encontrar `videocloub.local` aunque cambie la IP. Evita publicar el panel de administración en Internet.

## Vincular Android

1. Activa HTTPS para la red de casa y conecta el móvil a la misma wifi. Activa el acceso de tu perfil en [Gestionar perfiles](http://127.0.0.1:18765/#/perfiles/gestionar).
2. Instala la [APK 17 firmada](https://app.videocloub.com/videocloub.apk).
3. Abre VideoCloub en la wifi de casa. La aplicación busca el servidor automáticamente. En instalaciones anteriores, escanea el QR del instalador o de **Ajustes → TV y dispositivos → Acceso desde la web**.
4. Comprueba el nombre del hogar y entra con tu usuario y contraseña. El [acceso desde fuera](https://videocloub.com/docs/manual/#6-ver-vídeos-fuera-de-casa) requiere autorización para cada dispositivo.

## Registrar el hogar

El registro permite buscar por alias desde un dispositivo nuevo o usar la APK 11. En una instalación con detección local puedes abrir [VideoCloub Web](https://app.videocloub.com/) desde casa sin publicar el alias.

1. Acuerda un alias con el editor mediante [Contacto](https://videocloub.com/quienes-somos/#contacto). Comparte únicamente el alias, la clave pública obtenida en el paso anterior y el certificado público `data/secrets/lan.crt` del directorio de datos.
2. Guarda en una carpeta la ficha del hogar y la interfaz firmada que recibas. Sustituye la ruta y el alias `salon` del ejemplo y ejecuta los comandos siguientes con la misma cuenta del servicio.
3. Comprueba que la importación termina correctamente. En [Gestionar perfiles](http://127.0.0.1:18765/#/perfiles/gestionar) activa el acceso con ese alias y sigue el [manual de perfiles](https://videocloub.com/docs/manual/#4-activar-el-acceso-por-perfil).
4. Comprueba el acceso por el portal. Si cambia el certificado, solicita la actualización de la ficha pública con la misma identidad.

```bash
systemctl --user stop videocloub-2.service
~/.local/bin/videocloub-2 hogar --android-dir /ruta/android-public --alias salon
systemctl --user start videocloub-2.service
```

> El estado de usuario se guarda en `~/.local/share/videocloub-2.0`. Una instalación Linux de sistema utiliza su cuenta de servicio, la unidad `videocloub-2-server.service` y `--state-dir /var/lib/videocloub-2`. Nunca compartas `web-server.pem`, `lan.key`, la base de cuentas ni la carpeta de datos.

## Copiar y recuperar la identidad

Guarda primero la biblioteca y los ajustes desde el panel. Con Core detenido ejecuta el primer comando en el origen y guarda la contraseña por separado. El segundo comando se ejecuta únicamente en el destino, antes del primer inicio y sin una carpeta `data` existente. Sustituye las rutas por ubicaciones privadas.

```bash
~/.local/bin/videocloub-2 hogar --backup-identity /ruta/privada/hogar.vc
```

```bash
~/.local/bin/videocloub-2 hogar --restore-identity /ruta/privada/hogar.vc
```

La copia de identidad cifra las cuentas, la identidad y los certificados. Guarda aparte los vídeos, plugins y credenciales de almacenamiento. Activa un solo servidor con esa identidad. Configura la dirección local, restaura la biblioteca y actualiza la ficha pública solo si usas el directorio y cambia la huella. Revisa los perfiles y vuelve a autorizar cada dispositivo.

## Actualizar o desinstalar

### Actualizar Linux desde 2.0.2, 2.0.3 o 2.0.4

Haz una copia de seguridad antes de empezar. Si el actualizador anterior rechaza la carpeta del programa por contener `vc-direct`, conserva ese archivo. Descarga el instalador de **2.0.4-1** y sus sumas en una carpeta nueva, como se indica en el apartado de Linux. Para un servidor instalado en `/opt/videocloub-2` ejecuta

```bash
grep -F '  install-linux.sh' SHA256SUMS.txt | sha256sum -c - &&
  bash install-linux.sh --update --system
```

Si lo instalaste en `~/.local/opt/videocloub-2`, usa `--user` en lugar de `--system` desde la cuenta que lo instaló. Si arrancas Core manualmente, ciérralo antes y vuelve a abrirlo después. El instalador conserva la carpeta de datos y la configuración del servicio.

### Copias y desinstalación

Comprueba la versión y los archivos en [Descargas](https://videocloub.com/descargar/). Haz una copia antes de actualizar y verifica el acceso después de reiniciar. Para retirar el programa, cierra las instancias manuales y sigue la [guía de desinstalación](https://github.com/pericorl-tech/videocloub-release-2.0/blob/main/DESINSTALAR-VIDEO-CLOUB.md). Conserva los vídeos y las copias privadas.
