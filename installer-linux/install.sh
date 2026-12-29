#!/usr/bin/env bash
# ============================================================================
# VideoCloub · Instalador interactivo para Ubuntu, Debian, Raspberry Pi OS y Linux
#
# Características:
#   - Autodetecta arquitectura (amd64 / arm64) y entorno (Escritorio vs Servidor).
#   - Asistente interactivo claro y configurable (o modo desatendido con --yes).
#   - Verificación criptográfica SHA-256 obligatoria de la release oficial.
#   - Modo Escritorio: crea lanzador de aplicación (.desktop + icono) para abrir
#     VideoCloub en su propia ventana de aplicación (`videocloub desktop`).
#   - Configuración opcional de servicio systemd (24/7), puerto, acceso LAN,
#     cortafuegos UFW e instalación de ffmpeg.
#
# Uso:
#   bash deploy/install-linux.sh
#   bash deploy/install-linux.sh --yes --desktop --port 18765
#   sudo bash deploy/install-linux.sh --yes --system --server --host 0.0.0.0
# ============================================================================

set -euo pipefail

REPO="${VIDEOCLOUB_RELEASE_REPO:-pericorl-tech/videocloub-release-2.0}"
VERSION=""
NON_INTERACTIVE=0
CHECK_ONLY=no
UPDATE_ONLY=no
ACCEPT_DEPS=no

# Valores que el asistente puede ajustar o recibir por flags
INSTALL_SCOPE=""      # user | system
PROFILE=""            # desktop | server
BIND_HOST=""          # 0.0.0.0 | 127.0.0.1
PORT=""               # 18765
ENABLE_SYSTEMD=""     # yes | no
ENABLE_LINGER=""      # yes | no
INSTALL_APP_MENU=""   # yes | no
CREATE_DESKTOP_ICON="" # yes | no
INSTALL_FFMPEG="yes"  # yes | no
LIBRARIES_UFW=no
CONFIGURE_UFW=""      # yes | no

usage() {
  cat <<'EOF'
Instalador oficial de VideoCloub para Linux (Ubuntu / Debian / Raspberry Pi OS)

Opciones:
  --version <vX.Y.Z>    Instalar una versión específica (por defecto: última release)
  --update              Actualizar solo el programa de una instalación existente
  --user                Instalar en modo usuario (~/.local/opt/videocloub-2, sin sudo)
  --system              Instalar en modo sistema (/opt/videocloub-2, requiere sudo/root)
  --desktop             Perfil Escritorio (crea ventana de aplicación y lanzador .desktop)
  --server              Perfil Servidor / Headless (sin lanzador gráfico)
  --host <ip>           IPv4 de la LAN para HTTPS (por defecto solo localhost)
  --port <puerto>       Puerto HTTP (por defecto: 18765)
  --with-systemd        Activar servicio automático systemd
  --no-systemd          No configurar servicio systemd
  --libraries-ufw       Autorizar en instalación de usuario el asistente de UFW de Bibliotecas
  --no-ffmpeg           Omitir FFmpeg y FFprobe (puede limitar la reproducción)
  --desktop-icon        Crear también acceso directo en el Escritorio (modo --desktop)
  --check               Mostrar el plan sin instalar ni modificar el equipo
  --yes, -y             Automatizar VideoCloub sin aprobar paquetes del sistema
  --accept-dependencies Aprobar expresamente los paquetes necesarios de APT
  -h, --help            Muestra esta ayuda
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --version) VERSION="${2:?Falta valor para --version}"; shift 2 ;;
    --update) UPDATE_ONLY=yes; shift ;;
    --user) INSTALL_SCOPE="user"; shift ;;
    --system) INSTALL_SCOPE="system"; shift ;;
    --desktop) PROFILE="desktop"; shift ;;
    --server) PROFILE="server"; shift ;;
    --host) BIND_HOST="${2:?Falta valor para --host}"; shift 2 ;;
    --port) PORT="${2:?Falta valor para --port}"; shift 2 ;;
    --with-systemd) ENABLE_SYSTEMD="yes"; shift ;;
    --no-systemd) ENABLE_SYSTEMD="no"; shift ;;
    --libraries-ufw) LIBRARIES_UFW=yes; shift ;;
    --no-ffmpeg) INSTALL_FFMPEG="no"; shift ;;
    --desktop-icon) CREATE_DESKTOP_ICON="yes"; shift ;;
    --accept-dependencies) ACCEPT_DEPS=yes; shift ;;
    --check) CHECK_ONLY=yes; NON_INTERACTIVE=1; shift ;;
    --yes|-y) NON_INTERACTIVE=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Opción desconocida: $1" >&2; usage >&2; exit 2 ;;
  esac
done

# ---------------------------------------------------------------------------
# Utilidades de terminal y autodetección
# ---------------------------------------------------------------------------
has_tty() {
  [[ -t 0 ]]
}

if ! has_tty && [[ "$NON_INTERACTIVE" -eq 0 ]]; then
  echo "Sin terminal, usa --check para ver el plan o --yes para instalar VideoCloub." >&2
  exit 2
fi

read_prompt() {
  local prompt="$1"
  local var=""
  if [[ -t 0 ]]; then
    read -r -p "$prompt" var || true
  fi
  printf '%s' "$var"
}

ask_yes_no() {
  local question="$1"
  local default_ans="$2" # yes | no
  if [[ "$NON_INTERACTIVE" -eq 1 ]] || ! has_tty; then
    printf '%s' "$default_ans"
    return 0
  fi
  local hint="[S/n]"
  [[ "$default_ans" == "no" ]] && hint="[s/N]"
  while true; do
    local ans
    ans="$(read_prompt "  ${question} ${hint}: ")"
    ans="${ans,,}"
    if [[ -z "$ans" ]]; then
      printf '%s' "$default_ans"
      return 0
    fi
    case "$ans" in
      s|si|sí|y|yes) printf 'yes'; return 0 ;;
      n|no) printf 'no'; return 0 ;;
      *) echo "    Responde 's' (sí) o 'n' (no)." >&2 ;;
    esac
  done
}

ask_value() {
  local question="$1"
  local default_val="$2"
  if [[ "$NON_INTERACTIVE" -eq 1 ]] || ! has_tty; then
    printf '%s' "$default_val"
    return 0
  fi
  local ans
  ans="$(read_prompt "  ${question} [${default_val}]: ")"
  if [[ -z "$ans" ]]; then
    printf '%s' "$default_val"
  else
    printf '%s' "$ans"
  fi
}

detect_arch() {
  local machine
  if command -v uname >/dev/null; then
    machine="$(uname -m)"
  elif command -v dpkg >/dev/null; then
    machine="$(dpkg --print-architecture)"
  else
    echo "Se necesita uname o dpkg para detectar la arquitectura." >&2
    exit 1
  fi
  case "$machine" in
    x86_64|amd64) echo "amd64" ;;
    aarch64|arm64) echo "arm64" ;;
    *)
      echo "Error: arquitectura no soportada ($machine). Se requiere amd64 o arm64 (64 bits)." >&2
      exit 1
      ;;
  esac
}

detect_desktop_env() {
  # Devuelve "desktop" si detecta entorno gráfico local, o "server" en caso contrario
  local is_ssh=0
  [[ -n "${SSH_CONNECTION:-}" || -n "${SSH_TTY:-}" ]] && is_ssh=1

  if [[ -n "${WAYLAND_DISPLAY:-}" || -n "${DISPLAY:-}" ]]; then
    echo "desktop"
    return 0
  fi
  if [[ -n "${XDG_CURRENT_DESKTOP:-}" || -n "${DESKTOP_SESSION:-}" ]] && [[ "$is_ssh" -eq 0 ]]; then
    echo "desktop"
    return 0
  fi
  if [[ "$is_ssh" -eq 0 ]]; then
    for wm in gnome-shell plasmashell xfce4-session cinnamon mate-session sway hyprland; do
      if command -v "$wm" >/dev/null 2>&1; then
        echo "desktop"
        return 0
      fi
    done
  fi
  echo "server"
}

run_as_root() {
  if [[ $EUID -eq 0 ]]; then
    "$@"
  elif command -v sudo >/dev/null 2>&1; then
    sudo "$@"
  else
    echo "Error: se necesitan permisos de administrador (root/sudo) para: $*" >&2
    exit 1
  fi
}

# El panel no ejecuta sudo. systemd ofrece tres operaciones fijas a la cuenta del Core.
install_libraries_firewall() (
  set -eu
  local uid=$1 worker=$2 name target tmp
  [[ "$uid" =~ ^[1-9][0-9]*$ ]] || return 1
  name="videocloub-ufw-$uid"
  target="/usr/local/lib/$name.py"
  tmp="$(run_as_root mktemp -d /run/videocloub-ufw-XXXXXXXX)" || return 1
  trap 'run_as_root rm -f -- "$tmp/helper.py" "$tmp/$name.socket" "$tmp/$name@.service"; run_as_root rmdir "$tmp"' EXIT
  # Una instalación de usuario puede cambiar su paquete. Comprobar la copia privada antes de autorizarla.
  run_as_root install -m 0644 "$worker" "$tmp/helper.py" || return 1
  local digest
  digest="$(run_as_root sha256sum "$tmp/helper.py")" || return 1
  [[ "${digest%% *}" == "2533445ebc1e47b0888103b67f3d21eda46a6feeb8150b618a48e329729930c1" ]] || return 1
  run_as_root tee "$tmp/$name.socket" >/dev/null <<EOF || return 1
# VideoCloub UFW $uid
[Socket]
ListenStream=/run/$name.sock
SocketUser=$uid
SocketMode=0600
Accept=yes
MaxConnections=4
RemoveOnStop=yes

[Install]
WantedBy=sockets.target
EOF
  run_as_root tee "$tmp/$name@.service" >/dev/null <<EOF || return 1
# VideoCloub UFW $uid
[Service]
Type=oneshot
StandardInput=socket
StandardOutput=socket
StandardError=journal
ExecStart=/usr/bin/python3 -I -B $target $uid
TimeoutStartSec=25s
NoNewPrivileges=yes
ProtectHome=yes
PrivateTmp=yes
ProtectSystem=full
ReadWritePaths=/etc/ufw
CapabilityBoundingSet=CAP_NET_ADMIN CAP_NET_RAW
EOF
  local unit
  for unit in "$name.socket" "$name@.service"; do
    if [[ -e "/etc/systemd/system/$unit" || -L "/etc/systemd/system/$unit" ]]; then
      [[ ! -L "/etc/systemd/system/$unit" && "$(head -1 "/etc/systemd/system/$unit")" == "# VideoCloub UFW $uid" ]] || return 1
    fi
  done
  run_as_root install -D -m 0644 "$tmp/helper.py" "$target" || return 1
  run_as_root install -m 0644 "$tmp/$name.socket" "$tmp/$name@.service" /etc/systemd/system/ || return 1
  run_as_root systemctl daemon-reload || return 1
  run_as_root systemctl enable --now "$name.socket"
)

prepare_libraries_firewall() {
  local uid account
  [[ "$HAS_SYSTEMD" == 1 && -x /usr/sbin/ufw && -x /usr/bin/python3 ]] || return 0
  if [[ "$INSTALL_SCOPE" == system ]]; then
    [[ -f "$UNIT_PATH" ]] || return 0
    account="$(systemctl show "$UNIT" -p User --value)" || return 0
    [[ "$account" == videocloub2 || "$account" == videocloub2-core ]] || return 0
    uid="$(id -u "$account")" || return 0
  else
    uid="$(id -u)"
    if [[ "$LIBRARIES_UFW" != yes && ! -f "/etc/systemd/system/videocloub-ufw-$uid.socket" ]]; then
      [[ "$NON_INTERACTIVE" == 0 ]] && has_tty || return 0
      [[ "$(ask_yes_no "¿Permitir que el panel gestione los dos puertos locales de Bibliotecas en UFW? Requiere autorización de administrador." "yes")" == yes ]] || return 0
    fi
  fi
  install_libraries_firewall "$uid" "$INSTALL_DIR/deploy/libraries-firewall.py" ||
    echo "No se pudo preparar el asistente de UFW. Bibliotecas seguirá disponible sin gestión del cortafuegos." >&2
}

# Solo desde consola, contra el servicio de este equipo. Sin proxy, redirecciones,
# archivos de configuración de curl ni credenciales en argumentos de procesos.
local_core() {
  local endpoint="$1"
  shift
  curl -q --noproxy '*' --max-time 10 --fail --silent \
    -H 'Content-Type: application/json' "$@" "http://127.0.0.1:${PORT}/api/v1/${endpoint}"
}

# Antes de pedir o enviar la contraseña, verifica que el puerto de bucle
# local pertenece al proceso que acaba de iniciar systemd.
owns_local_port() {
  local pid listeners
  if [[ "$INSTALL_SCOPE" == system ]]; then
    pid="$(systemctl show -p MainPID --value videocloub-2-server.service)" || return 1
    listeners="$(run_as_root ss -H -ltnp "sport = :$PORT")" || return 1
  else
    pid="$(systemctl --user show -p MainPID --value videocloub-2.service)" || return 1
    listeners="$(ss -H -ltnp "sport = :$PORT")" || return 1
  fi
  [[ "$pid" =~ ^[1-9][0-9]*$ ]] || return 1
  awk -v addr="127.0.0.1:$PORT" -v pid="pid=$pid," '
    $4 == addr { n++; if (index($0, pid)) owner = 1 }
    END { exit !(n == 1 && owner) }
  ' <<<"$listeners"
}

first_account() (
  set +x
  local snapshot login passphrase confirmation escaped
  owns_local_port || return 1
  snapshot="$(local_core web-access)" || return 1
  if ! grep -Eq '"users"[[:space:]]*:[[:space:]]*\[[[:space:]]*\]' <<<"$snapshot"; then
    echo "Se conservan las cuentas y la configuración del hogar."
    return 0
  fi
  echo "Puedes crear la primera cuenta aquí y entrar por HTTPS desde la red de casa."
  echo "El acceso desde Internet sigue desactivado. La ficha de Android se firma automáticamente en este equipo."
  [[ "$(ask_yes_no "¿Crear la primera cuenta ahora?" yes)" == yes ]] || return 0
  while true; do
    login="$(read_prompt "  Usuario (ejemplo: cine o cine@salon, Intro para omitir): ")"
    [[ -n "$login" ]] || return 0
    login="${login,,}"
    if [[ "$login" != *@* ]]; then login+="@casa"; fi
    if [[ ! "$login" =~ ^[a-z0-9][a-z0-9._-]{0,30}@[a-z0-9][a-z0-9._-]{0,30}$ ]]; then
      echo "Usa usuario@hogar, con letras sin tildes, números, punto, guion o guion bajo."
      continue
    fi
    IFS= read -rs -p "  Contraseña (mínimo 10 caracteres, puedes usar varias palabras): " passphrase || return 1
    echo
    IFS= read -rs -p "  Repite la contraseña: " confirmation || return 1
    echo
    if [[ "$passphrase" != "$confirmation" || ${#passphrase} -lt 10 || "$passphrase" =~ [[:cntrl:]] ]]; then
      echo "Revisa la longitud y confirma la misma contraseña."
      continue
    fi
    escaped=${passphrase//\\/\\\\}
    escaped=${escaped//\"/\\\"}
    owns_local_port || return 1
    if printf '{"action":"create","only_if_empty":true,"login":"%s","password":"%s"}' "$login" "$escaped" |
      local_core web-access --data-binary @- >/dev/null; then
      echo "Cuenta creada. En la red de casa puedes entrar como ${login%@*}."
      local qr
      if [[ -t 1 ]] && owns_local_port && qr="$(local_core web-access/android-qr)" && [[ -n "$qr" ]]; then
        echo "Con VideoCloub instalado en Android, escanea este QR con la cámara del móvil en la wifi de casa."
        printf '%s\n' "$qr"
      fi
      echo "También puedes vincular el móvil desde Ajustes → TV y dispositivos → Acceso desde la web."
      return 0
    fi
    echo "No se pudo crear la cuenta. Comprueba el alias reservado, los permisos y la longitud (hasta 96 bytes)." >&2
    return 1
  done
)

prepare_media() {
  local owner
  owner="$(id -un)"
  if [[ "$EUID" == 0 && -n "${SUDO_USER:-}" ]]; then owner="$SUDO_USER"; fi
  if [[ -e /srv/media || -L /srv/media || -L /srv || ! -d /srv ]]; then
    echo "Se mantienen las carpetas existentes. Comprueba sus permisos en el asistente de biblioteca."
    return 0
  fi
  echo "En /srv/media se crearán peliculas y series. $owner y el servicio $SERVICE_USER podrán leer y escribir en ambas carpetas para importar vídeos."
  [[ "$(ask_yes_no "¿Crear estas carpetas?" yes)" == yes ]] || return 0
  # Crear sólo si la ruta sigue libre. La cuenta de copia no controla el directorio padre.
  run_as_root mkdir -m 755 /srv/media || return 1
  run_as_root install -d -o "$owner" -g "$SERVICE_USER" -m 2770 /srv/media/peliculas /srv/media/series || return 1
  echo "En la bienvenida elige «Usar /srv/media». Copia los vídeos con lectura para el grupo."
}

media_write_paths() {
  # Solo las dos carpetas gestionadas, bajo padres que nadie salvo root pueda cambiar.
  local path mode
  MEDIA_WRITE_PATHS=""
  for path in /srv /srv/media; do
    [[ -d "$path" && ! -L "$path" && "$(stat -c '%u' "$path")" == 0 ]] || return 0
    mode="$(stat -c '%a' "$path")" || return 1
    (( (8#$mode & 0022) == 0 )) || return 0
  done
  for path in /srv/media/peliculas /srv/media/series; do
    [[ -d "$path" && ! -L "$path" && "$(stat -c '%G' "$path")" == "$SERVICE_USER" ]] || continue
    mode="$(stat -c '%a' "$path")" || return 1
    if [[ "$mode" == 2750 && "$NON_INTERACTIVE" == 0 ]]; then
      if [[ "$(ask_yes_no "¿Permitir que VideoCloub escriba en $path para importar vídeos?" no)" == yes ]]; then
        run_as_root chmod 2770 "$path" || return 1
        mode=2770
      fi
    fi
    if [[ "$mode" == 2770 ]]; then
      MEDIA_WRITE_PATHS+=" -$path"
    fi
  done
}

# El servicio integrado sólo puede ejecutar los dos binarios del sistema.
# Una copia en el PATH del instalador no basta para Landlock o Bubblewrap.
media_tools_ready() {
  local tool mode owner
  for tool in /usr/bin/ffmpeg /usr/bin/ffprobe; do
    [[ -f "$tool" && -x "$tool" && ! -L "$tool" ]] || return 1
    read -r owner mode < <(stat -c '%u %a' "$tool") || return 1
    [[ "$owner" == 0 ]] && (( (8#$mode & 06022) == 0 && (8#$mode & 0001) != 0 )) || return 1
    env -i PATH=/usr/bin:/bin LANG=C "$tool" -version </dev/null >/dev/null 2>&1 || return 1
  done
}

# Comprobación de requisitos básicos. La simulación y el diagnóstico no usan sudo.
declare -a PACKAGES=()
declare -a APT_ARGS=()
APT_GET=/usr/bin/apt-get
CA_BUNDLE=/etc/ssl/certs/ca-certificates.crt

check_dependencies() {
  PACKAGES=()
  local tool
  for tool in uname sha256sum sort stat env mkdir rm mv chmod chown ln mktemp head cut tee id install sleep; do
    if ! command -v "$tool" >/dev/null; then
      PACKAGES+=(coreutils)
      break
    fi
  done
  curl --version >/dev/null 2>&1 || PACKAGES+=(curl)
  tar --version >/dev/null 2>&1 || PACKAGES+=(tar)
  gzip --version >/dev/null 2>&1 || PACKAGES+=(gzip)
  grep --version >/dev/null 2>&1 || PACKAGES+=(grep)
  if [[ -x "$APT_GET" && ( ! -s "$CA_BUNDLE" || ! -r "$CA_BUNDLE" ) ]]; then
    PACKAGES+=(ca-certificates)
  fi
  if [[ "$LAN_ENABLED" == yes ]]; then
    if ! ip -V >/dev/null 2>&1 || ! command -v ss >/dev/null; then PACKAGES+=(iproute2); fi
    command -v awk >/dev/null || PACKAGES+=(mawk)
    if [[ "$ENABLE_SYSTEMD" == yes && "$PORT" == 18765 && -x "$APT_GET" ]]; then
      [[ -x /usr/bin/avahi-publish-address ]] || PACKAGES+=(avahi-utils)
      [[ -x /usr/sbin/avahi-daemon ]] || PACKAGES+=(avahi-daemon)
    fi
  fi
  if [[ "$ENABLE_SYSTEMD" == yes && "$INSTALL_SCOPE" == system ]]; then
    [[ -x /usr/sbin/useradd ]] || PACKAGES+=(passwd)
    command -v getent >/dev/null || PACKAGES+=(libc-bin)
  fi
  if [[ "$INSTALL_FFMPEG" == yes ]] && ! media_tools_ready; then
    PACKAGES+=(ffmpeg)
  fi
}

approve_packages() {
  local answer details="${2:-}"
  if [[ "$ACCEPT_DEPS" == yes || "$NON_INTERACTIVE" == 1 ]]; then
    if [[ -n "$details" ]]; then printf '%s\n' "$details"; fi
  fi
  if [[ "$CHECK_ONLY" == yes ]]; then return 0; fi
  if [[ "$ACCEPT_DEPS" == yes ]]; then
    echo "Plan aceptado mediante --accept-dependencies."
    return 0
  fi
  if ! has_tty || [[ "$NON_INTERACTIVE" == 1 ]]; then
    echo "Falta autorización para instalar paquetes. Repite en una terminal sin --yes" >&2
    echo "o usa --accept-dependencies para aprobarlos expresamente." >&2
    return 1
  fi
  if [[ -z "$details" ]]; then
    [[ "$(ask_yes_no "$1" no)" == yes ]]
    return
  fi
  while true; do
    echo "  s = instalar    n = cancelar    d = ver todos los paquetes"
    answer="$(read_prompt "  $1 [s/N/d]: ")"
    case "${answer,,}" in
      s|si|sí|yes|y) return 0 ;;
      d) printf '%s\n' "$details" ;;
      n|no|"") return 1 ;;
      *) echo "Elige s, n o d." >&2 ;;
    esac
  done
}

# Mismos argumentos en la simulación y en la operación real. No permitir bajas.
apt_plan() {
  local output line name names="" count=0
  if ! output="$(LC_ALL=C "$APT_GET" -s "${APT_ARGS[@]}" 2>&1)"; then
    printf '%s\n' "$output" >&2
    return 1
  fi
  while IFS= read -r line; do
    case "$line" in
      'Inst '*)
        name=${line#Inst }
        name=${name%% *}
        if (( ${#names} + ${#name} > 86 )); then
          printf '    %s\n' "$names"
          names=""
        fi
        names="${names:+$names }$name"
        ((count+=1))
        ;;
      'Remv '*|'Purg '*) echo "APT propone eliminar paquetes. Operación cancelada." >&2; return 2 ;;
    esac
  done <<< "$output"
  if (( count == 0 )); then
    echo "APT no ha encontrado una instalación válida para ${PACKAGES[*]}." >&2
    return 1
  fi
  printf '    %s\n' "$names"
  echo "  Total de paquetes que APT instalará, actualizará o reparará: $count" >&2
}

prepare_dependencies() {
  check_dependencies
  if (( ${#PACKAGES[@]} == 0 )); then
    echo "Dependencias completas. No se modificarán paquetes del sistema."
    if [[ "$NON_INTERACTIVE" == 0 ]]; then
      [[ "$(ask_yes_no "¿Instalar VideoCloub con estas opciones?" no)" == yes ]] || return 1
    fi
    return 0
  fi
  echo "Paquetes necesarios: ${PACKAGES[*]}"
  if [[ " ${PACKAGES[*]} " == *" ffmpeg "* ]]; then
    echo "  FFmpeg incluye FFprobe para analizar y reproducir los vídeos."
  fi
  if [[ " ${PACKAGES[*]} " == *" avahi-"* ]]; then
    echo "  Avahi permite que la APK encuentre el hogar registrado en la wifi como videocloub.local."
  fi
  if [[ ! -x "$APT_GET" ]]; then
    echo "Instala estos paquetes con el gestor de tu distribución y vuelve a ejecutar el instalador." >&2
    return 1
  fi

  APT_ARGS=(install --no-install-recommends --no-remove --reinstall "${PACKAGES[@]}")
  echo "Consultando APT. Se requieren permisos de administrador para instalar estos paquetes."
  # Separar la descarga de la instalación permite recuperar un índice obsoleto
  # sin repetir una operación de dpkg parcialmente ejecutada.
  local plan status refreshed=no
  while true; do
    if plan="$(apt_plan)"; then
      approve_packages "¿Instalar estas dependencias y VideoCloub?" "$plan" || return 1
      if [[ "$CHECK_ONLY" == yes ]]; then return 0; fi
      echo "Descargando los paquetes antes de instalarlos..."
      if run_as_root "$APT_GET" -y --download-only "${APT_ARGS[@]}"; then
        break
      fi
      echo "No se pudieron descargar todos los paquetes. Comprueba tu conexión." >&2
    else
      status=$?
      if [[ "$status" != 1 ]]; then return 1; fi
      echo "No se pudo calcular el plan con los índices locales." >&2
      if [[ "$CHECK_ONLY" == yes ]]; then
        echo "Vuelve a ejecutar el asistente sin --check para autorizar la actualización del índice." >&2
        return 1
      fi
    fi
    if [[ "$refreshed" == yes ]]; then
      echo "Revisa los repositorios APT y vuelve a intentarlo." >&2
      return 1
    fi
    approve_packages "¿Actualizar el índice de APT y volver a calcular el plan?" || return 1
    run_as_root "$APT_GET" update -qq || return 1
    refreshed=yes
  done

  if ! run_as_root env DEBIAN_FRONTEND=noninteractive "$APT_GET" -y --no-download "${APT_ARGS[@]}"; then
    echo "APT no pudo completar la instalación. Revisa los errores antes de reintentar." >&2
    return 1
  fi
  hash -r
  check_dependencies
  if (( ${#PACKAGES[@]} )); then
    echo "Las siguientes dependencias siguen sin funcionar: ${PACKAGES[*]}." >&2
    return 1
  fi
  echo "Dependencias instaladas y comprobadas."
}

ARCH="$(detect_arch)"
DETECTED_PROFILE="$(detect_desktop_env)"
HAS_FFMPEG=0
media_tools_ready && HAS_FFMPEG=1
HAS_SYSTEMD=0
command -v systemctl >/dev/null 2>&1 && [[ -d /run/systemd/system ]] && HAS_SYSTEMD=1
HAS_UFW=0
if command -v ufw >/dev/null 2>&1; then
  if [[ "$(LC_ALL=C ufw status 2>/dev/null)" == *"Status: active"* ]]; then
    HAS_UFW=1
  fi
fi

echo ""
echo "=================================================================="
echo "  VideoCloub · Instalador para Linux (${ARCH})"
echo "=================================================================="
echo "  Entorno detectado : $([[ "$DETECTED_PROFILE" == "desktop" ]] && echo "Escritorio (${XDG_CURRENT_DESKTOP:-GUI})" || echo "Servidor / Headless")"
echo "  FFmpeg y FFprobe  : $([[ "$HAS_FFMPEG" -eq 1 ]] && echo "Disponibles" || echo "Faltan o requieren reparación")"
echo "  systemd           : $([[ "$HAS_SYSTEMD" -eq 1 ]] && echo "Disponible" || echo "No disponible")"
echo "=================================================================="
echo ""

# ---------------------------------------------------------------------------
# Asistente interactivo de configuración
# ---------------------------------------------------------------------------
# Detectar antes de proponer los valores de una instalación nueva. No crear un
# segundo hogar por ejecutar sin sudo el instalador de una unidad de sistema.
if [[ -z "$INSTALL_SCOPE" ]]; then
  if [[ -d /opt/videocloub-2 && -d "$HOME/.local/opt/videocloub-2" ]]; then
    echo "Hay dos instalaciones. Elige --user o --system para actualizar una de ellas." >&2
    exit 2
  elif [[ -d /opt/videocloub-2 ]]; then
    INSTALL_SCOPE=system
  elif [[ -d "$HOME/.local/opt/videocloub-2" ]]; then
    INSTALL_SCOPE=user
  fi
fi
if [[ -z "$PROFILE" && "$UPDATE_ONLY" != yes &&
      ! ( "$INSTALL_SCOPE" == system && -d /opt/videocloub-2 ) &&
      ! ( "$INSTALL_SCOPE" == user && -d "$HOME/.local/opt/videocloub-2" ) ]]; then
  if [[ "$NON_INTERACTIVE" -eq 1 ]] || ! has_tty; then
    PROFILE="$DETECTED_PROFILE"
  else
    echo "1) Tipo de equipo / experiencia:"
    echo "   [1] Escritorio (añade icono en Menú de Aplicaciones y abre en ventana propia)"
    echo "   [2] Servidor / Headless (solo servicio web en red, sin lanzador gráfico)"
    default_choice="$([[ "$DETECTED_PROFILE" == "desktop" ]] && echo "1" || echo "2")"
    choice="$(ask_value "Elige perfil (1 o 2)" "$default_choice")"
    if [[ "$choice" == "1" ]]; then
      PROFILE="desktop"
    else
      PROFILE="server"
    fi
    echo ""
  fi
fi

if [[ -z "$INSTALL_SCOPE" ]]; then
  default_scope="$([[ $EUID -eq 0 ]] && echo "system" || echo "user")"
  if [[ "$NON_INTERACTIVE" -eq 1 ]] || ! has_tty; then
    INSTALL_SCOPE="$default_scope"
  else
    echo "2) Ámbito de instalación:"
    echo "   [1] Usuario actual (~/.local/opt/videocloub-2, sin sudo — recomendado en escritorio)"
    echo "   [2] Sistema (/opt/videocloub-2, para todos los usuarios — recomendado en servidores)"
    default_scope_num="$([[ "$default_scope" == "system" ]] && echo "2" || echo "1")"
    scope_choice="$(ask_value "Elige ámbito (1 o 2)" "$default_scope_num")"
    if [[ "$scope_choice" == "2" ]]; then
      INSTALL_SCOPE="system"
    else
      INSTALL_SCOPE="user"
    fi
    echo ""
  fi
fi

if [[ "$INSTALL_SCOPE" == system ]]; then
  INSTALL_DIR=/opt/videocloub-2
  BIN_LINK=/usr/local/bin/videocloub-2
  UNIT=videocloub-2-server.service
  UNIT_PATH=/etc/systemd/system/$UNIT
  as_owner() { run_as_root "$@"; }
else
  INSTALL_DIR="$HOME/.local/opt/videocloub-2"
  BIN_LINK="$HOME/.local/bin/videocloub-2"
  UNIT=videocloub-2.service
  UNIT_PATH="$HOME/.config/systemd/user/$UNIT"
  as_owner() { "$@"; }
fi
if [[ -e "$INSTALL_DIR" || -L "$INSTALL_DIR" ]]; then
  UPDATE_ONLY=yes
  if [[ -L "$INSTALL_DIR" || -L "$INSTALL_DIR/videocloub" || -L "$INSTALL_DIR/_internal" ||
        ! -x "$INSTALL_DIR/videocloub" || ! -d "$INSTALL_DIR/_internal" ||
        ! -L "$BIN_LINK" || ! "$BIN_LINK" -ef "$INSTALL_DIR/videocloub" ]]; then
    echo "La instalación o su enlace no corresponden a VideoCloub. No se modificarán." >&2
    exit 1
  fi
  # En una actualización no se reescriben la unidad, las rutas, la LAN ni el lanzador.
  PORT=18765 BIND_HOST=127.0.0.1 ENABLE_SYSTEMD=no INSTALL_APP_MENU=no PROFILE=server
elif [[ "$UPDATE_ONLY" == yes || -e "$BIN_LINK" || -L "$BIN_LINK" || -e "$UNIT_PATH" ]]; then
  echo "No hay una instalación completa en $INSTALL_DIR. Revisa el ámbito y el enlace." >&2
  exit 1
fi

if [[ -z "$PORT" ]]; then
  PORT="$(ask_value "3) Puerto HTTP de VideoCloub" "18765")"
fi
if ! [[ "$PORT" =~ ^[0-9]+$ ]] || (( PORT < 1 || PORT > 65535 )); then
  echo "Error: puerto inválido '$PORT' (debe estar entre 1 y 65535)." >&2
  exit 2
fi

if ! [[ "$REPO" =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]]; then
  echo "Error: repositorio de releases inválido '$REPO'." >&2
  exit 2
fi
if [[ -n "$VERSION" ]] && ! [[ "$VERSION" =~ ^v?2\.[0-9]+\.[0-9]+(-[A-Za-z0-9.]+)?$ ]]; then
  echo "Error: versión inválida '$VERSION' (esperado p. ej. v2.0.0)." >&2
  exit 2
fi

LAN_ARGS=""
LAN_ENABLED=no
if [[ -z "$BIND_HOST" ]]; then
  BIND_HOST="127.0.0.1"
  if [[ "$NON_INTERACTIVE" != 1 ]] && [[ "$(ask_yes_no "¿Activar HTTPS en la red doméstica?" "no")" == yes ]]; then
    BIND_HOST="0.0.0.0"
  fi
fi
if [[ "$BIND_HOST" != 127.0.0.1 && "$BIND_HOST" != localhost ]]; then
  LAN_ENABLED=yes
fi

if [[ -z "$ENABLE_SYSTEMD" ]]; then
  if [[ "$HAS_SYSTEMD" -eq 1 ]]; then
    ENABLE_SYSTEMD="$(ask_yes_no "¿Configurar inicio automático en segundo plano con systemd?" "yes")"
  else
    ENABLE_SYSTEMD="no"
  fi
fi

if [[ "$ENABLE_SYSTEMD" == "yes" && "$INSTALL_SCOPE" == "user" && -z "$ENABLE_LINGER" ]]; then
  default_linger="$([[ "$PROFILE" == "server" ]] && echo "yes" || echo "no")"
  ENABLE_LINGER="$(ask_yes_no "¿Mantener el servidor activo 24/7 aunque cierres sesión (loginctl enable-linger)?" "$default_linger")"
fi

if [[ "$PROFILE" == "desktop" ]]; then
  if [[ -z "$INSTALL_APP_MENU" ]]; then
    INSTALL_APP_MENU="$(ask_yes_no "¿Crear lanzador en el Menú de Aplicaciones para abrir VideoCloub como ventana de app?" "yes")"
  fi
  if [[ "$INSTALL_APP_MENU" == "yes" && "$INSTALL_SCOPE" == "user" && -z "$CREATE_DESKTOP_ICON" ]]; then
    CREATE_DESKTOP_ICON="$(ask_yes_no "¿Crear también un acceso directo en el Escritorio?" "yes")"
  fi
else
  INSTALL_APP_MENU="no"
  CREATE_DESKTOP_ICON="no"
fi

if [[ "$HAS_UFW" -eq 1 && "$LAN_ENABLED" == yes && -z "$CONFIGURE_UFW" ]]; then
  CONFIGURE_UFW="$(ask_yes_no "Se detectó el cortafuegos UFW activo. ¿Abrir el puerto ${PORT}/tcp para tu red local?" "yes")"
fi

echo ""
if [[ "$UPDATE_ONLY" == yes ]]; then
  echo "Actualización de $INSTALL_DIR a ${VERSION:-la última versión 2.x}."
  echo "Se conservan los datos, el puerto, la red y la configuración del servicio."
  echo "Si el servicio está activo, se reiniciará para verificar la versión."
else
  echo "Resumen de instalación de VideoCloub ${VERSION:-2.x} para ${ARCH}:"
  echo "  - Perfil           : $([[ "$PROFILE" == server ]] && echo "Servidor" || echo "Escritorio")"
  echo "  - Ámbito           : $([[ "$INSTALL_SCOPE" == system ]] && echo "Todo el equipo" || echo "Usuario actual")"
  echo "  - Puerto           : ${PORT}"
  echo "  - HTTPS doméstico  : $([[ "$LAN_ENABLED" == yes ]] && echo "sí" || echo "no")"
  if [[ "$INSTALL_FFMPEG" == no ]]; then
    echo "  - Se omitirá FFmpeg. Pueden fallar el análisis y la reproducción."
  fi
  echo "  - Inicio automático: $([[ "$ENABLE_SYSTEMD" == yes ]] && echo "sí" || echo "no")"
  if [[ "$PROFILE" == "desktop" ]]; then
    echo "  - Ventana de app   : Menú=${INSTALL_APP_MENU}, Escritorio=${CREATE_DESKTOP_ICON:-no}"
  fi
  echo ""
fi

# ---------------------------------------------------------------------------
# Detectar y confirmar antes de descargar o reemplazar una instalación.
if [[ "$ENABLE_SYSTEMD" == yes && "$HAS_SYSTEMD" == 0 ]]; then
  echo "systemd no está activo en este equipo. Usa --no-systemd para el arranque manual." >&2
  exit 1
fi
if ! prepare_dependencies; then
  echo "Instalación cancelada. No se ha sustituido VideoCloub." >&2
  exit 1
fi
if [[ "$CHECK_ONLY" == yes ]]; then
  echo "Solo diagnóstico. No se ha modificado el equipo."
  exit 0
fi
if [[ "$LAN_ENABLED" == yes ]]; then
  LAN_CIDR="$(ip -o -4 addr show scope global | awk -v host="$BIND_HOST" '
    {split($4,a,"/"); if ((host=="0.0.0.0" || a[1]==host) && a[1] ~ /^(10[.]|192[.]168[.]|172[.](1[6-9]|2[0-9]|3[01])[.])/) {print $4; exit}}')"
  [[ -n "$LAN_CIDR" ]] || { echo "No se encontró una dirección privada para --host" >&2; exit 2; }
  # El navegador puede seguir conectado por WebRTC mientras la APK usa WireGuard.
  LAN_ARGS=" --lan $LAN_CIDR --udp-port 28765 --ice-port 28766 --no-port-mapping"
fi

# Descarga y verificación SHA-256 del paquete oficial
# ---------------------------------------------------------------------------
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

if [[ -z "$VERSION" ]]; then
  echo "-> Consultando última versión disponible en ${REPO}..."
  MANIFEST_URL="https://github.com/${REPO}/releases/latest/download/manifest-latest.json"
  curl --proto '=https' --tlsv1.2 -fsSL "$MANIFEST_URL" -o "${TMP_DIR}/manifest.json"
  VERSION="$(grep -oE '"tag"[[:space:]]*:[[:space:]]*"[^"]+"' "${TMP_DIR}/manifest.json" | head -n 1 | cut -d'"' -f4)"
  if [[ -z "$VERSION" ]] || ! [[ "$VERSION" =~ ^v?[0-9]+\.[0-9]+\.[0-9]+(-[A-Za-z0-9.]+)?$ ]]; then
    echo "Error: no se pudo determinar una versión válida desde ${MANIFEST_URL}." >&2
    exit 1
  fi
fi

VERSION="v${VERSION#v}"
[[ "$VERSION" =~ ^v2\. ]] || { echo "Se requiere una versión v2.x" >&2; exit 2; }
BASE_URL="https://github.com/${REPO}/releases/download/${VERSION}"
VER_NO_V="${VERSION#v}"
ARCHIVE_NAME="videocloub-${VER_NO_V}-linux-${ARCH}.tar.gz"

if [[ "$UPDATE_ONLY" == yes ]]; then
  installed="$("$INSTALL_DIR/videocloub" --version | grep -E '^  version: 2[.][0-9]+[.][0-9]+(-[A-Za-z0-9.]+)?$' || true)"
  installed="${installed#  version: }"
  if [[ -z "$installed" || "$installed" == *$'\n'* ]]; then
    echo "No se pudo confirmar la versión instalada. Se conserva el programa." >&2
    exit 1
  fi
  if [[ "$installed" == "$VER_NO_V" ]]; then
    echo "VideoCloub $VERSION ya está instalado."
    exit 0
  fi
  if ! printf '%s\n' "$installed" "$VER_NO_V" | sort -VC; then
    echo "La versión instalada ($installed) es posterior a $VER_NO_V. Se cancela la actualización." >&2
    exit 1
  fi
fi

echo "-> Descargando SHA256SUMS.txt y ${ARCHIVE_NAME} (${VERSION})..."
curl --proto '=https' --tlsv1.2 -fsSL "${BASE_URL}/SHA256SUMS.txt" -o "${TMP_DIR}/SHA256SUMS.txt"
curl --proto '=https' --tlsv1.2 -fL --progress-bar "${BASE_URL}/${ARCHIVE_NAME}" -o "${TMP_DIR}/${ARCHIVE_NAME}"

echo "-> Verificando integridad criptográfica SHA-256..."
(
  cd "$TMP_DIR"
  expected="$(while read -r hash file; do
    if [[ "$file" == "$ARCHIVE_NAME" ]]; then echo "$hash"; fi
  done < SHA256SUMS.txt)"
  [[ "$expected" =~ ^[[:xdigit:]]{64}$ ]] || { echo "Suma ausente o ambigua." >&2; exit 1; }
  printf '%s  %s\n' "$expected" "$ARCHIVE_NAME" | sha256sum -c -
)

# ---------------------------------------------------------------------------
# Extracción e instalación del binario
# ---------------------------------------------------------------------------
# Mismo sistema de archivos que el destino. Un fallo de tar nunca afecta al hogar.
as_owner mkdir -p "${INSTALL_DIR%/*}" "${BIN_LINK%/*}"
STAGE="$(as_owner mktemp -d "${INSTALL_DIR%/*}/.vc-install-XXXXXXXX")"
cleanup_install() {
  rm -rf -- "$TMP_DIR"
  if [[ -n "$STAGE" ]]; then as_owner rm -rf -- "$STAGE"; fi
}
trap cleanup_install EXIT
CANDIDATE="$STAGE/bundle"
as_owner mkdir -m 755 "$CANDIDATE"
as_owner tar --no-same-owner --no-same-permissions -xzf "$TMP_DIR/$ARCHIVE_NAME" -C "$CANDIDATE" --strip-components=1
for tool in videocloub vc-direct; do
  if ! as_owner test -f "$CANDIDATE/$tool" || ! as_owner test -x "$CANDIDATE/$tool" ||
     as_owner test -L "$CANDIDATE/$tool"; then
    echo "Paquete incompleto o inválido." >&2
    exit 1
  fi
done
version_output="$(as_owner "$CANDIDATE/videocloub" --version)"
if ! grep -Fxq "  version: $VER_NO_V" <<< "$version_output"; then
  echo "La versión del binario no coincide con la descarga." >&2
  exit 1
fi

if [[ "$UPDATE_ONLY" == yes ]]; then
  unit_args=()
  if [[ -e "$UNIT_PATH" ]]; then
    state="$(as_owner systemctl "--$INSTALL_SCOPE" show "$UNIT" -p ActiveState --value)"
    case "$state" in
      active) unit_args=(--unit "$UNIT") ;;
      inactive) ;;
      *) echo "Revisa el estado de $UNIT antes de actualizar." >&2; exit 1 ;;
    esac
  fi
  # Durante el intercambio el temporal puede contener el programa anterior.
  # Si el proceso se interrumpe, conservarlo para la recuperación.
  recovery="$STAGE"
  candidate_id="$(as_owner stat -c '%d:%i' "$CANDIDATE")"
  STAGE=""
  if ! as_owner "$CANDIDATE/videocloub" update --install-staged "--$INSTALL_SCOPE" "${unit_args[@]}"; then
    if [[ "$(as_owner stat -c '%d:%i' "$CANDIDATE")" == "$candidate_id" ]]; then
      STAGE="$recovery"
      echo "Falló la actualización. Se conserva el programa anterior. Comprueba el servicio." >&2
    else
      echo "Revisa $INSTALL_DIR y la copia en $recovery antes de reintentar." >&2
    fi
    exit 1
  fi
  STAGE="$recovery"
  prepare_libraries_firewall
  if (( ${#unit_args[@]} )); then
    echo "VideoCloub $VERSION activo y verificado en $UNIT."
  else
    echo "VideoCloub $VERSION instalado. Abre de nuevo la aplicación para usarlo."
  fi
  exit 0
fi

as_owner mv -T -- "$CANDIDATE" "$INSTALL_DIR"
as_owner ln -s -- "$INSTALL_DIR/videocloub" "$BIN_LINK"

if [[ -n "$LAN_ARGS" && "$INSTALL_SCOPE" == user ]]; then
  "$BIN_LINK" hogar --prepare --lan "$LAN_CIDR" >/dev/null
fi
echo "-> Validando binario instalado..."
"$BIN_LINK" --version

# ---------------------------------------------------------------------------
# Servicio systemd opcional
# ---------------------------------------------------------------------------
if [[ "$ENABLE_SYSTEMD" == "yes" ]]; then
  if [[ "$INSTALL_SCOPE" == "system" ]]; then
    UNIT_PATH="/etc/systemd/system/videocloub-2-server.service"
    if [[ -f "$UNIT_PATH" ]] && ! run_as_root grep -q '^User=' "$UNIT_PATH" && run_as_root test -d /root/.local/share/videocloub; then
      echo "Se conserva la unidad antigua con su biblioteca. El servicio integrado necesita una cuenta sin privilegios."
    else
      SERVICE_USER="videocloub2"
      DATA_DIR="/var/lib/videocloub-2"
      NEW_HOME=no
      if [[ "$NON_INTERACTIVE" == 0 ]] && ! run_as_root test -e "$DATA_DIR"; then
        NEW_HOME=yes
      fi
      # El instalador de fuentes también puede reservar un UID alto para el servicio.
      is_service_user() {
        local login_shell
        login_shell="$(getent passwd "$1" | cut -d: -f7)" || return 1
        [[ "$(id -u "$1")" != 0 && "$(id -Gn "$1")" == "$1" ]] || return 1
        [[ "$login_shell" == */nologin || "$login_shell" == */false ]]
      }
      if id -u "$SERVICE_USER" >/dev/null 2>&1 && ! is_service_user "$SERVICE_USER"; then
        SERVICE_USER="videocloub2-core"
      fi
      if ! id -u "$SERVICE_USER" >/dev/null 2>&1; then
        echo "-> Creando usuario de sistema sin privilegios '${SERVICE_USER}'..."
        run_as_root /usr/sbin/useradd --system --home-dir "$DATA_DIR" --shell /usr/sbin/nologin --user-group "$SERVICE_USER"
      fi
      if ! is_service_user "$SERVICE_USER"; then
        echo "La cuenta $SERVICE_USER no es una cuenta de sistema sin privilegios." >&2
        exit 1
      fi
      run_as_root mkdir -p "$DATA_DIR"
      run_as_root chown -R "${SERVICE_USER}:${SERVICE_USER}" "$DATA_DIR"
      run_as_root chmod 750 "$DATA_DIR"
      if [[ "$NEW_HOME" == yes ]]; then
        prepare_media || echo "No se pudieron preparar las carpetas. Puedes elegir otras al entrar." >&2
      fi

      media_write_paths
      echo "-> Configurando servicio systemd de sistema (${UNIT_PATH})..."
      cat <<EOF | run_as_root tee "$UNIT_PATH" >/dev/null
[Unit]
Description=VideoCloub Personal Media Server
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=${SERVICE_USER}
Group=${SERVICE_USER}
ExecStart=${BIN_LINK} hogar --state-dir ${DATA_DIR} --port ${PORT}${LAN_ARGS}
Restart=on-failure
RestartSec=5
NoNewPrivileges=yes
PrivateTmp=yes
ProtectSystem=strict
ProtectHome=read-only
ReadWritePaths=${DATA_DIR}${MEDIA_WRITE_PATHS}
Environment=PATH=/usr/local/bin:/usr/bin:/bin
Environment=HOME=${DATA_DIR}

[Install]
WantedBy=multi-user.target
EOF
    fi
    run_as_root systemctl daemon-reload
    # Un servicio ya activo debe volver a detectar las herramientas al crear el aislamiento.
    run_as_root systemctl enable videocloub-2-server.service
    run_as_root systemctl restart videocloub-2-server.service
  else
    UNIT_DIR="${HOME}/.config/systemd/user"
    UNIT_PATH="${UNIT_DIR}/videocloub-2.service"
    echo "-> Configurando servicio systemd de usuario (${UNIT_PATH})..."
    mkdir -p "$UNIT_DIR"
    cat <<EOF >"$UNIT_PATH"
[Unit]
Description=VideoCloub Personal Media Server
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
ExecStart=${BIN_LINK} hogar --port ${PORT}${LAN_ARGS}
Restart=on-failure
RestartSec=5
Environment=PATH=${HOME}/.local/bin:/usr/local/bin:/usr/bin:/bin

[Install]
WantedBy=default.target
EOF
    systemctl --user daemon-reload
    systemctl --user enable videocloub-2.service
    systemctl --user restart videocloub-2.service
    if [[ "${ENABLE_LINGER:-no}" == "yes" ]] && command -v loginctl >/dev/null 2>&1; then
      run_as_root loginctl enable-linger "$USER" || true
    fi
  fi
fi

# ---------------------------------------------------------------------------
# Lanzador de ventana de aplicación (.desktop) en modo Escritorio
# ---------------------------------------------------------------------------
if [[ "$INSTALL_APP_MENU" == "yes" ]]; then
  echo "-> Instalando lanzador de aplicación de escritorio..."
  DESKTOP_ARGS=(desktop --install-shortcut --host "$BIND_HOST" --port "$PORT")
  [[ "$CREATE_DESKTOP_ICON" == "yes" ]] && DESKTOP_ARGS+=(--desktop-icon)
  if [[ "$INSTALL_SCOPE" == "system" ]]; then
    DESKTOP_ARGS+=(--system)
    run_as_root "$BIN_LINK" "${DESKTOP_ARGS[@]}" >/dev/null
  else
    "$BIN_LINK" "${DESKTOP_ARGS[@]}" >/dev/null
  fi
  if command -v update-desktop-database >/dev/null 2>&1; then
    if [[ "$INSTALL_SCOPE" == "system" ]]; then
      run_as_root update-desktop-database /usr/share/applications >/dev/null 2>&1 || true
    else
      update-desktop-database "${HOME}/.local/share/applications" >/dev/null 2>&1 || true
    fi
  fi
fi

# ---------------------------------------------------------------------------
prepare_libraries_firewall

# Regla de cortafuegos UFW opcional
# ---------------------------------------------------------------------------
if [[ "${CONFIGURE_UFW:-no}" == "yes" ]]; then
  echo "-> Abriendo puerto ${PORT}/tcp en UFW para redes locales privadas..."
  run_as_root ufw allow from 192.168.0.0/16 to any port "$PORT" proto tcp comment "VideoCloub LAN" >/dev/null || true
  run_as_root ufw allow from 10.0.0.0/8 to any port "$PORT" proto tcp comment "VideoCloub LAN" >/dev/null || true
fi

# ---------------------------------------------------------------------------
# Resumen final
# ---------------------------------------------------------------------------
LAN_IP="${LAN_CIDR:-}"
LAN_IP="${LAN_IP%/*}"

echo ""
echo "=================================================================="
echo "  ¡VideoCloub ${VERSION} instalado correctamente!"
echo "=================================================================="
echo "  Acceso local     : http://127.0.0.1:${PORT}"
if [[ -n "$LAN_IP" ]]; then
  echo "  Acceso red local : https://${LAN_IP}:${PORT}"
fi
if [[ -n "$LAN_IP" && "$ENABLE_SYSTEMD" == yes && "$NON_INTERACTIVE" == 0 ]]; then
  for _ in {1..20}; do
    if local_core health >/dev/null; then break; fi
    sleep 1
  done
  if ! first_account; then
    echo "Para completar el alta abre el panel local en el servidor o utiliza un túnel SSH." >&2
  fi
fi
if [[ "$INSTALL_APP_MENU" == "yes" ]]; then
  echo "  Modo aplicación  : Busca 'VideoCloub' en tu Menú de Aplicaciones"
  echo "                     o ejecuta: ${BIN_LINK} desktop"
fi
if [[ "$INSTALL_SCOPE" == "user" ]] && [[ ":${PATH}:" != *":${HOME}/.local/bin:"* ]]; then
  echo ""
  echo "  Nota: añade ~/.local/bin a tu PATH para escribir 'videocloub-2' directamente:"
  echo "    echo 'export PATH=\"\$HOME/.local/bin:\$PATH\"' >> ~/.bashrc"
fi
echo "=================================================================="
