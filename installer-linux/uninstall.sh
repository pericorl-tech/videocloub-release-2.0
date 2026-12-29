#!/usr/bin/env bash
# Contrapartida de install-linux.sh. No purga el directorio de datos.
set -euo pipefail

usage() { echo "Uso: $0 --user|--system --yes (conserva los datos)"; }
scope='' confirm=no
while (($#)); do
  case "$1" in
    --user|--system) [[ -z "$scope" ]] || { usage >&2; exit 2; }; scope=$1 ;;
    --yes) confirm=yes ;;
    --help|-h) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
  esac
  shift
done
[[ -n "$scope" && "$confirm" == yes ]] || { usage >&2; exit 2; }

if [[ "$scope" == --system ]]; then
  (( EUID == 0 )) || { echo 'Ejecuta --system con sudo.' >&2; exit 2; }
  prefix=/opt/videocloub-2
  launcher=/usr/local/bin/videocloub-2
  unit=/etc/systemd/system/videocloub-2-server.service
  data=/usr/share
  ctl=(systemctl)
else
  (( EUID != 0 )) || { echo 'Ejecuta --user con el usuario que instaló VideoCloub, sin sudo.' >&2; exit 2; }
  : "${HOME:?Falta HOME}"
  prefix=$HOME/.local/opt/videocloub-2
  launcher=$HOME/.local/bin/videocloub-2
  unit=$HOME/.config/systemd/user/videocloub-2.service
  data=${XDG_DATA_HOME:-$HOME/.local/share}
  ctl=(systemctl --user)
fi

if [[ -L "$prefix" || ( -e "$prefix" && ! -d "$prefix" ) ||
      ( -d "$prefix" && "$(realpath -e -- "$prefix")" != "$prefix" ) ]]; then
  echo "Ruta de instalación no reconocida: $prefix" >&2; exit 3
fi

remove_firewall_helper() {
  local uid=$1 name file
  local -a admin=()
  [[ "$uid" =~ ^[1-9][0-9]*$ ]] || return 0
  name="videocloub-ufw-$uid"
  for file in "/etc/systemd/system/$name.socket" "/etc/systemd/system/$name@.service"; do
    [[ -f "$file" && ! -L "$file" && "$(head -1 "$file")" == "# VideoCloub UFW $uid" ]] || return 0
  done
  if (( EUID != 0 )); then admin=(sudo); fi
  if [[ -S "/run/$name.sock" ]] && ! /usr/bin/python3 -I - "$name" <<'PY'
import json, socket, sys
def request(action):
    with socket.socket(socket.AF_UNIX) as channel:
        channel.settimeout(20)
        channel.connect("/run/" + sys.argv[1] + ".sock")
        channel.sendall((action + "\n").encode("ascii"))
        return json.loads(channel.makefile("rb").readline(2048))
state = request("check")
if "managed" in state.get("ports", {}).values():
    state = request("close " + state["scope"])
if state.get("state") in {"error", "changed"} or "managed" in state.get("ports", {}).values():
    sys.exit(1)
PY
  then
    echo "No se pudieron comprobar las reglas locales de Bibliotecas. Revisa UFW." >&2
  fi
  "${admin[@]}" systemctl disable --now "$name.socket"
  "${admin[@]}" rm -- "/etc/systemd/system/$name.socket" "/etc/systemd/system/$name@.service" "/usr/local/lib/$name.py"
  "${admin[@]}" systemctl daemon-reload
}

if [[ "$scope" == --user ]]; then
  remove_firewall_helper "$EUID"
fi

if [[ -f "$unit" && ! -L "$unit" ]] && grep -Fq -- "ExecStart=$launcher hogar " "$unit"; then
  if [[ "$scope" == --system ]]; then
    account=$(systemctl show "${unit##*/}" -p User --value)
    if [[ "$account" == videocloub2 || "$account" == videocloub2-core ]]; then
      remove_firewall_helper "$(id -u "$account")"
    fi
  fi
  "${ctl[@]}" disable --now "${unit##*/}"
  rm -- "$unit"
  "${ctl[@]}" daemon-reload
fi

if [[ -L "$launcher" ]] && [[ "$(readlink -- "$launcher")" == "$prefix/videocloub" ]]; then
  rm -- "$launcher"
fi

remove_shortcut() {
  if [[ -f "$1" && ! -L "$1" ]] && grep -Fqx 'StartupWMClass=VideoCloub' "$1"; then
    rm -- "$1"
  fi
}
remove_shortcut "$data/applications/videocloub-2.desktop"
rm -f -- "$data/icons/hicolor/scalable/apps/videocloub-2.svg"
if [[ "$scope" == --user ]]; then
  desktop=$(xdg-user-dir DESKTOP 2>/dev/null || true)
  [[ "$desktop" != /* ]] || remove_shortcut "$desktop/videocloub-2.desktop"
  remove_shortcut "$HOME/Desktop/videocloub-2.desktop"
  remove_shortcut "$HOME/Escritorio/videocloub-2.desktop"
fi

# Solo los componentes del paquete; no se retiran otros archivos del prefijo.
rm -f -- "$prefix/videocloub" "$prefix/vc-direct"
rm -rf -- "$prefix/_internal" "$prefix/deploy"
if [[ -d "$prefix" ]]; then rmdir -- "$prefix" 2>/dev/null || true; fi
echo 'Paquete binario retirado. Se conservan las bibliotecas, los datos y la configuración.'
