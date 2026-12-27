# Manual de usuario de VideoCloub 2.0.2

VideoCloub reproduce los vídeos de tu propio equipo. **Core** organiza los archivos y guarda el progreso. **Web** y **Android** te permiten verlos desde otro dispositivo mientras Core está encendido.

## 1. Por dónde empezar

- **Tengo una cuenta.** En la wifi de casa abre [VideoCloub Web](https://app.videocloub.com/) o la [aplicación Android](#5-instalar-la-apk-de-android).
- **Quiero crear una biblioteca.** Sigue la [guía de instalación de Core](https://videocloub.com/docs/instalacion/) en el ordenador que tiene acceso a los vídeos. Después abre el [panel local](http://127.0.0.1:18765/) en ese mismo equipo. En [Linux y Raspberry Pi](https://videocloub.com/docs/instalacion/#linux-x64-y-arm64) el asistente muestra los paquetes que faltan y pide permiso para instalarlos. Puedes empezar sin registrar un alias.
- **Quiero entrar desde otra red.** El administrador debe [autorizar el dispositivo](#6-ver-vídeos-fuera-de-casa) para esa cuenta. El navegador y la aplicación Android se autorizan por separado.

### Índice

[Carpetas y biblioteca](#2-crear-la-biblioteca) · [Reproducción](#3-buscar-y-reproducir) · [Cuentas y perfiles](#4-crear-cuentas-y-proteger-perfiles) · [Android](#5-instalar-la-apk-de-android) · [Acceso exterior](#6-ver-vídeos-fuera-de-casa) · [Ajustes y copias](#7-mantener-la-biblioteca) · [Ayuda](#8-resolver-problemas)

> Con la detección local activada, la web y la aplicación buscan tu servidor en casa al abrirse. Si ya hay una sesión válida, se abre la biblioteca.

## 2. Crear la biblioteca

1. Crea una carpeta de prueba con una película y dos episodios. Usa nombres reconocibles como `Viaje (2025).mp4` y `Bosques S01E02.mkv`. Si tienes un disco externo, comprueba que esté montado.
2. En la bienvenida abre **Carpetas** y pulsa **Explorar**. Si el instalador de Linux creó las carpetas, pulsa **Usar /srv/media**. Cuando entras desde otro equipo, el explorador muestra los archivos de Core.
3. Pulsa **Comprobar**. El aviso de solo lectura permite reproducir. Si falla, revisa los permisos de lectura del usuario que ejecuta Core y el acceso a las carpetas superiores.
4. En **Reproducción e IA** revisa las opciones. Puedes empezar con la IA desactivada. Pulsa **Guardar y buscar vídeos**.
5. Abre **Biblioteca** y comprueba que puedes ver y reproducir los tres archivos. Añade después el resto de carpetas. Evita añadir a la vez una carpeta y sus subcarpetas.

### Incorporar nuevos vídeos

Cuando copies más archivos, usa **Actualizar biblioteca** y elige **Buscar vídeos nuevos**. Espera a que termine el análisis. Si falta un título, revisa primero la ruta y el nombre del archivo. Si falta un disco entero, vuelve a conectarlo antes de modificar el catálogo.

## 3. Buscar y reproducir

1. Elige tu perfil. Busca por título en la biblioteca o entra en **Descubrir**. Abre la ficha y, para una serie, elige temporada y episodio.
2. Si hay varias fuentes, elige la versión que quieres ver. Pulsa **Reproducir**. Prueba a pausar y a avanzar con la barra de tiempo.
3. Abre el engranaje para elegir la pista de audio y los subtítulos. Al cambiar de idioma se conserva la posición. Si falta un idioma, prueba otra versión del título. En pantalla táctil toca el vídeo para mostrar los controles.
4. Sal del reproductor y abre **Continuar viendo** con el mismo perfil. Si compartes el equipo, cambia de perfil antes de iniciar otro vídeo.

### Pantalla grande

En la red doméstica revisa **Ajustes → TV y dispositivos**. Si usas DLNA, activa la función y busca el servidor desde el menú multimedia del televisor. El televisor y el servidor deben poder comunicarse entre sí. La compatibilidad con códecs, subtítulos y pistas depende del reproductor del televisor.

> Antes de activar DLNA en una red compartida, comprueba qué títulos muestra el televisor. Usa un perfil infantil en la aplicación cuando necesites aplicar sus filtros de edad.

## 4. Crear cuentas y proteger perfiles

Un **perfil** separa el progreso y los límites de edad. Una **cuenta** permite entrar a ese perfil desde Web o Android. El **alias** identifica el servidor. En `ana@salon`, el usuario es `ana` y el hogar es `salon`.

1. En casa, configura los perfiles en **Ajustes**. Elige el tipo adulto o infantil y guarda el PIN adulto en un lugar privado.
2. En el servidor abre [Acceso desde la web](http://127.0.0.1:18765/#/ajustes?seccion=interop&acceso=web). Pulsa **Crear cuenta**. Escribe solo el usuario para usar el hogar actual o elige el primer alias escribiendo `ana@salon`. Si ya creaste la cuenta en el instalador, úsala directamente.
3. Define la contraseña y elige el perfil. Si es adulto y tienes perfiles activos, confirma con el PIN. Guarda con **Crear cuenta web**.
4. Abre la app o el [reproductor web](https://app.videocloub.com/) en la wifi de casa. Comprueba el nombre del hogar y entra con tu usuario y contraseña. Si el hogar está publicado, también puedes usar la cuenta completa.

### Qué puede hacer cada persona

En casa, un adulto puede administrar la instalación. Fuera de casa puede ver contenido y consultar almacenamiento y plugins. Un perfil infantil accede al catálogo y la biblioteca con los filtros de edad. La autorización del dispositivo mantiene los límites del perfil.

Si activas los perfiles después de crear cuentas o cambias su tipo, vuelve al panel, confirma la asignación con el PIN adulto y autoriza de nuevo los dispositivos. Esta operación invalida los permisos y las sesiones anteriores.

## 5. Instalar la APK de Android

La aplicación **VideoCloub 2.0.2**, compilación **15**, requiere Android 9 o posterior con arquitectura `arm64-v8a` o `x86_64`. Actualiza Android System WebView antes de empezar.

1. [Descarga la APK firmada](https://app.videocloub.com/videocloub.apk).
2. Abre el archivo en Descargas. Si Android lo pide, permite instalar aplicaciones desde esa fuente solo durante la instalación. Pulsa **Instalar** o **Actualizar** y vuelve a desactivar ese permiso.
3. Conecta el móvil a la wifi de casa y abre VideoCloub. Si tienes una instalación anterior o usas otro puerto, escanea el QR de **Ajustes → TV y dispositivos → Acceso desde la web**.
4. Comprueba el nombre de tu hogar y escribe tu usuario y contraseña. La aplicación recuerda el servidor. En **Conexión** comprueba que indica **En casa**.
5. Para cambiar de hogar abre el enlace del nuevo servidor y confirma su nombre antes de iniciar sesión. Acepta únicamente enlaces que hayas abierto desde un panel o instalador de confianza.

### Sin salida a Internet

La aplicación instalada puede reproducir archivos locales por wifi. La web pública necesita Internet para cargar el portal y establecer la conexión. La dirección HTTPS del servidor permite entrar directamente en la red local.

## 6. Ver vídeos fuera de casa

1. Entra primero en la wifi doméstica. En **Conexión** localiza los diez caracteres de referencia del dispositivo.
2. En el panel de casa abre **Ajustes → TV y dispositivos**. Identifica la cuenta y compara la referencia completa antes de pulsar **Permitir acceso desde fuera**.
3. Desconecta la wifi del móvil y usa datos. Abre un vídeo y avanza unos segundos para comprobar que la conexión funciona. Si la solicitud nace fuera de casa, el administrador tiene hasta 110 segundos para aprobarla.
4. Si la red impide el tráfico directo, cambia de red y pulsa **Reintentar**. El navegador usa WebRTC y Android también puede usar WireGuard. No hay un servidor intermedio que retransmita el vídeo.

### Cerrar sesión y retirar permisos

- **Cerrar sesión** desde **Perfiles** conserva la clave del dispositivo. La sesión dura siete días y solo se recuerda la última cuenta de cada navegador.
- **Retirar acceso desde fuera** interrumpe la conexión exterior y bloquea los siguientes intentos desde fuera. El acceso doméstico sigue disponible.
- **Eliminar el dispositivo** borra su permiso y su sesión. Hazlo si pierdes el móvil. Si alguien conoce también tu contraseña, cámbiala.
- Cambiar de navegador, borrar sus datos o reinstalar la aplicación puede requerir una nueva autorización.

## 7. Mantener la biblioteca

### Copias de seguridad

Antes de actualizar, guarda una copia de la biblioteca y los ajustes desde el panel. Conserva los vídeos aparte. Para trasladar las cuentas sigue el apartado de [copia de identidad](https://videocloub.com/docs/instalacion/#copiar-y-recuperar-la-identidad). Comprueba que puedes leer la copia desde el destino antes de retirar el equipo anterior.

### Almacenamiento y plugins

Comprueba en **Ajustes** el espacio disponible, los discos montados y el acceso a tus fuentes. Antes de desconectar un disco, detén cualquier reproducción que dependa de él. Guarda por separado las claves y credenciales de los proveedores que utilices.

Desde un perfil adulto en casa, entra en **Ajustes → Plugins**. Selecciona un paquete `.vcp` o `.zip` del [catálogo oficial](https://videocloub.com/plugins/) o de un desarrollador de confianza. En **Instalar plugin** se muestran el firmante y los permisos. En la primera instalación de un plugin de terceros con firma válida, la confianza y los permisos disponibles aparecen marcados. Compara la huella con la del desarrollador, desmarca los opcionales que quieras excluir y pulsa **Aceptar, instalar y activar**.

La confianza se limita a ese plugin y esa clave. Si cambia el firmante, revisa las dos huellas antes de autorizar el cambio. Los paquetes sin firma siguen en modo restringido. [Interconexión de Bibliotecas](https://videocloub.com/docs/interconexion-bibliotecas/) necesita además su propio servicio.

### Gemini Decision para muchas consultas

La IA es opcional. Si tu proveedor ofrece Gemini Decision 2, puedes seleccionarlo para comparar títulos y configurar Decision 1 como respaldo. Comprueba los límites de tu cuenta antes de analizar toda la biblioteca. Empieza por unos pocos títulos y revisa los resultados.

### Actualizaciones

Consulta [Descargas](https://videocloub.com/descargar/) y compara la versión instalada. En **Actualizaciones de Android** del servidor revisa el canal y las redes permitidas. Para actualizar la APK manualmente conserva la instalación y usa el paquete oficial firmado.

## 8. Resolver problemas

| Síntoma | Qué comprobar |
| --- | --- |
| El panel local no abre | En el equipo del servidor comprueba que Core esté activo y abre `http://127.0.0.1:18765/`. Desde el móvil esa dirección apunta al propio móvil. |
| La biblioteca está vacía | Revisa la carpeta, los permisos del servicio y el perfil activo. Prueba la búsqueda de vídeos nuevos. |
| Hay imagen sin sonido o el vídeo se corta | Prueba otra pista y otro archivo en casa. Comprueba FFmpeg y FFprobe. Si solo ocurre fuera, revisa la subida de la conexión doméstica. |
| El portal no encuentra mi cuenta | Comprueba que Core esté conectado y que el navegador pueda acceder a la red local. Si el hogar está publicado, escribe usuario@servidor. |
| El móvil no detecta el servidor | Comprueba la wifi y evita la red de invitados. Si la VPN aísla la red local, permite las conexiones domésticas. Para una instalación anterior, usa el QR de Core. |
| La autorización no funciona | Compara las referencias de la APK y el navegador. Repite el acceso desde casa, autoriza la correcta y pulsa **Reintentar**. |
| Android rechaza la actualización | Revisa la arquitectura, el espacio y el origen del paquete. Si hay un conflicto de firma, detén la instalación y consulta al administrador. |

Si necesitas [ayuda](https://videocloub.com/quienes-somos/#contacto), indica la versión, el equipo, el tipo de red y el mensaje de error. Oculta nombres personales y direcciones. Nunca adjuntes contraseñas, PIN, claves privadas ni copias de identidad.
