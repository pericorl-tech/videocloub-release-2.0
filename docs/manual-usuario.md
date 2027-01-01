# Manual de usuario de VideoCloub 2.0.5

VideoCloub reproduce los vídeos de tu propio equipo. **Core** organiza los archivos y guarda el progreso. **Web** y **Android** te permiten verlos desde otro dispositivo mientras Core está encendido.

## 1. Por dónde empezar

- **Tengo un perfil con acceso.** En la wifi de casa abre [VideoCloub Web](https://app.videocloub.com/) o la [aplicación Android](#5-instalar-la-apk-de-android).
- **Quiero crear una biblioteca.** Sigue la [guía de instalación de Core](https://videocloub.com/docs/instalacion/) en el ordenador que tiene acceso a los vídeos. Después abre el [panel local](http://127.0.0.1:18765/) en ese mismo equipo. En [Linux y Raspberry Pi](https://videocloub.com/docs/instalacion/#linux-x64-y-arm64) el asistente muestra los paquetes que faltan y pide permiso para instalarlos. Puedes empezar sin registrar un alias.
- **Quiero entrar desde otra red.** El administrador debe [autorizar el dispositivo](#6-ver-vídeos-fuera-de-casa) para ese perfil. El navegador y la aplicación Android se autorizan por separado.

### Índice

[Carpetas y biblioteca](#2-crear-la-biblioteca) · [Reproducción](#3-buscar-y-reproducir) · [Perfiles y acceso](#4-activar-el-acceso-por-perfil) · [Android](#5-instalar-la-apk-de-android) · [Acceso exterior](#6-ver-vídeos-fuera-de-casa) · [Ajustes y copias](#7-mantener-la-biblioteca) · [Ayuda](#8-resolver-problemas)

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

Si un AVI local contiene vídeo H.264 progresivo con fotogramas B sin marcas de presentación, Core ajusta los tiempos de reproducción al enviarlo por HLS. El vídeo se copia sin recodificar y se conserva el archivo original.

Con complementos compatibles, las sesiones autorizadas pueden gestionar descargas manuales. En el panel de Core y en el reproductor web, VideoCloub pide permiso antes de cargar el reproductor de OK.ru. Esta opción no está disponible en la APK 19. Si aceptas, OK.ru recibirá tu dirección IP y podrá usar cookies.

1. Elige tu perfil. Busca por título en la biblioteca o entra en **Descubrir**. Abre la ficha y, para una serie, elige temporada y episodio.
2. Si hay varias fuentes, elige la versión que quieres ver. Pulsa **Reproducir**. Prueba a pausar y a avanzar con la barra de tiempo.
3. Abre el engranaje para elegir la pista de audio y los subtítulos. Al cambiar de idioma se conserva la posición. Si falta un idioma, prueba otra versión del título. En pantalla táctil toca el vídeo para mostrar los controles.
4. Sal del reproductor y abre **Continuar viendo** con el mismo perfil. Si compartes el equipo, cambia de perfil antes de iniciar otro vídeo.

### Al cambiar de aplicación en Android

Durante la reproducción, abre el engranaje y elige **Al cambiar de aplicación → Seguir en ventana flotante**. Android debe permitir la imagen en imagen. El vídeo seguirá consumiendo datos. Al cambiar entre wifi y datos móviles puede haber una pausa mientras se recupera la conexión.

Al cambiar entre wifi y datos, la APK intenta aprovechar el vídeo ya cargado mientras verifica el perfil y el permiso exterior. Si el servidor convierte el audio o el vídeo, el reproductor puede tardar unos segundos en reanudarlo. Al cambiar de red en pausa, pulsa reproducir cuando quieras continuar.

### Pantalla grande

En la red doméstica revisa **Ajustes → TV y dispositivos**. Si usas DLNA, activa la función y busca el servidor desde el menú multimedia del televisor. El televisor y el servidor deben poder comunicarse entre sí. La compatibilidad con códecs, subtítulos y pistas depende del reproductor del televisor.

> Antes de activar DLNA en una red compartida, comprueba qué títulos muestra el televisor. Usa un perfil infantil en la aplicación cuando necesites aplicar sus filtros de edad.

En Linux, el servicio opcional `deploy/optional/msx_tv.py` requiere Python 3, el servidor de TV activo y direcciones reservadas en la misma red. Desde la raíz del paquete ejecuta `python3 -IB deploy/optional/msx_tv.py IP_SERVIDOR IP_TV MAC_TV` con los datos de tu red. En Media Station X abre **Settings → Start Parameter → Setup** y escribe la dirección del servidor seguida de `:18766`. El tráfico y el PIN viajan sin cifrar. Úsalo solo en tu red doméstica de confianza y mantén ese puerto cerrado al exterior.

## 4. Activar el acceso por perfil

En el equipo de casa abre [Gestionar perfiles](http://127.0.0.1:18765/#/perfiles/gestionar). En **Acceso web y Android**, despliega tu perfil, comprueba el identificador propuesto y establece una contraseña de al menos diez caracteres. Pulsa **Activar acceso**. Si aún no hay perfiles individuales puedes activar el principal. El primer acceso fija el nombre del servidor. Por ejemplo, Ana en el hogar salon entra con `ana@salon`.

El PIN de adulto está desactivado de inicio. Actívalo en **Gestionar perfiles** si compartes el equipo con niños. Sin este PIN, cualquier persona que use el selector local puede entrar en un perfil adulto. Para cambiarlo o desactivarlo se pide el PIN actual. El PIN de los límites de edad se configura por separado. Cada perfil conserva su historial, límites de edad e identificador de acceso aunque cambie su nombre visible. En **TV y dispositivos** puedes permitir o retirar el acceso exterior de cada equipo. Al renovar la contraseña o desactivar el acceso se cierran sus sesiones y se retiran sus permisos, conservando el perfil y su historial.

Abre [VideoCloub Web](https://app.videocloub.com/) o la aplicación Android en la wifi de casa. Comprueba el nombre del hogar antes de introducir la contraseña.

### Qué puede hacer cada persona

En casa, un adulto puede administrar la instalación. Fuera de casa puede ver contenido y consultar almacenamiento y plugins. Un perfil infantil accede al catálogo y la biblioteca con los filtros de edad. La autorización del dispositivo mantiene los límites del perfil.

Si activas los perfiles después de configurar el acceso o cambias el tipo de perfil, renueva la contraseña con el PIN adulto si está activo y autoriza otra vez los dispositivos. Esta operación invalida los permisos y las sesiones anteriores.

## 5. Instalar la APK de Android

La aplicación **VideoCloub 2.0.5**, compilación **19**, requiere Android 9 o posterior con arquitectura `arm64-v8a` o `x86_64`. Actualiza Android System WebView antes de empezar.

Si ya tienes VideoCloub, conecta con tu Core y deja la aplicación en primer plano sin reproducir vídeo. Si las actualizaciones están activadas y la red está permitida, se descargará la APK firmada. Android puede pedir autorización para instalar desde VideoCloub. Si la aplicación se cierra, vuelve a abrirla. La versión aparece en los ajustes de Android como **2.0.5 (19)**. Conserva los datos de la aplicación para mantener tu sesión.

Para instalarla manualmente sigue estos pasos.

1. [Descarga la APK firmada](https://app.videocloub.com/videocloub.apk).
2. Abre el archivo en Descargas. Si Android lo pide, permite instalar aplicaciones desde esa fuente solo durante la instalación. Pulsa **Instalar** o **Actualizar** y vuelve a desactivar ese permiso.
3. Conecta el móvil a la wifi de casa y abre VideoCloub. Si tienes una instalación anterior o usas otro puerto, escanea el QR de **Ajustes → TV y dispositivos → Acceso desde la web**.
4. Comprueba el nombre de tu hogar y escribe tu usuario y contraseña. La aplicación recuerda el servidor. En **Conexión** comprueba que indica **En casa**.
5. Para cambiar de hogar abre el enlace del nuevo servidor y confirma su nombre antes de iniciar sesión. Acepta únicamente enlaces que hayas abierto desde un panel o instalador de confianza.

### Sin salida a Internet

La aplicación instalada puede reproducir archivos locales por wifi. La web pública necesita Internet para cargar el portal y establecer la conexión. La dirección HTTPS del servidor permite entrar directamente en la red local.

## 6. Ver vídeos fuera de casa

1. Entra primero en la wifi doméstica. En **Conexión** localiza los diez caracteres de referencia del dispositivo.
2. En el panel de casa abre **Ajustes → TV y dispositivos**. Identifica el perfil y compara la referencia completa antes de pulsar **Permitir acceso desde fuera**.
3. Desconecta la wifi del móvil y usa datos. Abre un vídeo y avanza unos segundos para comprobar que la conexión funciona. Si la solicitud nace fuera de casa, el administrador tiene hasta 110 segundos para aprobarla.
4. Si la red impide el tráfico directo, cambia de red y pulsa **Reintentar**. El navegador usa WebRTC y Android también puede usar WireGuard. No hay un servidor intermedio que retransmita el vídeo.

### Cerrar sesión y retirar permisos

- **Cerrar sesión** desde **Perfiles** conserva la clave del dispositivo. La sesión dura siete días y solo se recuerda el último perfil de cada navegador.
- **Retirar acceso desde fuera** interrumpe la conexión exterior y bloquea los siguientes intentos desde fuera. El acceso doméstico sigue disponible.
- **Eliminar el dispositivo** borra su permiso y su sesión. Hazlo si pierdes el móvil. Si alguien conoce también tu contraseña, cámbiala.
- Cambiar de navegador, borrar sus datos o reinstalar la aplicación puede requerir una nueva autorización.

## 7. Mantener la biblioteca

### Copias de seguridad

Antes de actualizar, guarda una copia de la biblioteca y los ajustes desde el panel. Conserva los vídeos aparte. Para trasladar las cuentas sigue el apartado de [copia de identidad](https://videocloub.com/docs/instalacion/#copiar-y-recuperar-la-identidad). Comprueba que puedes leer la copia desde el destino antes de retirar el equipo anterior.

### Almacenamiento y plugins

Comprueba en **Ajustes** el espacio disponible, los discos montados y el acceso a tus fuentes. Antes de desconectar un disco, detén cualquier reproducción que dependa de él. Guarda por separado las claves y credenciales de los proveedores que utilices.

En el equipo que conserva los originales, abre **Almacenamiento → Integridad de Google Drive → Comprobar integridad**. Si falta un vídeo o una parte y el original coincide, pulsa **Volver a subir → Subir y conservar copia**. Al terminar, vuelve a comprobar la biblioteca. La limpieza automática respetará el original reparado.

Desde un perfil adulto en casa, entra en **Ajustes → Plugins**. Selecciona un paquete `.vcp` o `.zip` del [catálogo oficial](https://videocloub.com/plugins/) o de un desarrollador de confianza. En **Instalar plugin** se muestran el firmante y los permisos. En la primera instalación de un plugin de terceros con firma válida, la confianza y los permisos disponibles aparecen marcados. Compara la huella con la del desarrollador, desmarca los opcionales que quieras excluir y pulsa **Aceptar, instalar y activar**.

La confianza se limita a ese plugin y esa clave. Si cambia el firmante, revisa las dos huellas antes de autorizar el cambio. Los paquetes sin firma siguen en modo restringido. [Interconexión de Bibliotecas](https://videocloub.com/docs/interconexion-bibliotecas/) utiliza un servicio que puedes gestionar desde el panel a partir de Core 2.0.3. En Linux con UFW, el panel puede comprobar y configurar los dos puertos de la red local si se ha habilitado el asistente del instalador.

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
| El portal no encuentra mi perfil | Comprueba que Core esté conectado y que el navegador pueda acceder a la red local. Si el hogar está publicado, escribe usuario@servidor. |
| El móvil no detecta el servidor | Comprueba la wifi y evita la red de invitados. Si la VPN aísla la red local, permite las conexiones domésticas. Para una instalación anterior, usa el QR de Core. |
| La autorización no funciona | Compara las referencias de la APK y el navegador. Repite el acceso desde casa, autoriza la correcta y pulsa **Reintentar**. |
| Android rechaza la actualización | Revisa la arquitectura, el espacio y el origen del paquete. Si hay un conflicto de firma, detén la instalación y consulta al administrador. |

Si necesitas [ayuda](https://videocloub.com/quienes-somos/#contacto), indica la versión, el equipo, el tipo de red y el mensaje de error. Oculta nombres personales y direcciones. Nunca adjuntes contraseñas, PIN, claves privadas ni copias de identidad.
