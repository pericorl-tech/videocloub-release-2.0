#!/usr/bin/env bash
# Contrapartida de install-linux.sh. No purga el directorio de datos.
set -euo pipefail

usage() { echo "Uso: $0 --user|--system --yes (conserva los datos)"; }
scope= confirm=no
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

if [[ -f "$unit" && ! -L "$unit" ]] && grep -Fq -- "ExecStart=$launcher hogar " "$unit"; then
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
