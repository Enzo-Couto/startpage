#!/usr/bin/env bash
# Tabux: instala ou atualiza o Tabux no Linux e no macOS e, se você quiser, configura o Firefox.
#
# Uso:
#   curl -fsSL https://raw.githubusercontent.com/Enzo-Couto/tabux/main/install.sh | bash
#
# Rodar de novo atualiza para a versão mais nova. Suas configurações ficam no navegador e não são tocadas.
# Variáveis opcionais:
#   TABUX_DIR=~/tabux        pasta de instalação (padrão: ~/tabux)
#   TABUX_NO_FIREFOX=1       não mexe no Firefox
#   TABUX_FIREFOX_DIR=...    pasta do Firefox, se não for detectada sozinha
#   TABUX_YES=1              responde "sim" a todas as perguntas
set -euo pipefail

REPO="Enzo-Couto/tabux"
ZIP="https://github.com/$REPO/archive/refs/heads/main.zip"
DIR="${TABUX_DIR:-$HOME/tabux}"

c() { printf '\033[%sm%s\033[0m\n' "$1" "$2"; }
say() { printf '%s\n' "$*"; }
ask() {  # lê do terminal mesmo quando o script vem por "curl | bash"
  [ "${TABUX_YES:-}" = 1 ] && return 0
  local a=""
  if { exec 3<>/dev/tty; } 2>/dev/null; then
    printf '%s [S/n] ' "$1" >&3; read -r a <&3 || a="n"; exec 3>&-
  else
    say "$1 (sem terminal para perguntar: pulei; rode com TABUX_YES=1 para aceitar)"; return 1
  fi
  case "$a" in ""|s|S|sim|y|Y|yes) return 0 ;; *) return 1 ;; esac
}

c 36 ""; c 36 "== Tabux =="

# 1) baixar e extrair
tmp="$(mktemp -d 2>/dev/null || mktemp -d -t tabux)"
trap 'rm -rf "$tmp"' EXIT
say "Baixando a versão mais nova..."
if command -v curl >/dev/null 2>&1; then curl -fsSL "$ZIP" -o "$tmp/tabux.zip"
elif command -v wget >/dev/null 2>&1; then wget -q "$ZIP" -O "$tmp/tabux.zip"
else c 31 "Preciso do curl ou do wget para baixar."; exit 1; fi

if command -v unzip >/dev/null 2>&1; then unzip -q "$tmp/tabux.zip" -d "$tmp"
elif command -v bsdtar >/dev/null 2>&1; then bsdtar -xf "$tmp/tabux.zip" -C "$tmp"
elif python3 -c "" >/dev/null 2>&1; then python3 -m zipfile -e "$tmp/tabux.zip" "$tmp"
else c 31 "Preciso do unzip (ou bsdtar, ou python3) para extrair. Ex.: sudo apt install unzip"; exit 1; fi

src="$(find "$tmp" -mindepth 2 -maxdepth 2 -name index.html -print -quit)"
[ -n "$src" ] || { c 31 "O ZIP baixado não tem o index.html."; exit 1; }
src="$(dirname "$src")"

# 2) copiar para a pasta (atualiza por cima; arquivos seus, como imagens próprias, ficam)
update=0; [ -f "$DIR/index.html" ] && update=1
mkdir -p "$DIR"
cp -R "$src/." "$DIR/"
ver="$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' "$DIR/version.json" | head -n1)"
if [ "$update" = 1 ]; then c 32 "Atualizado para a v$ver em $DIR"; else c 32 "Instalado (v$ver) em $DIR"; fi

abs="$(cd "$DIR" && pwd)/index.html"
urlencode() {  # codifica byte a byte o que não for seguro numa URL (espaços, acentos...)
  local LC_ALL=C s="$1" out="" ch i
  for ((i = 0; i < ${#s}; i++)); do
    ch="${s:i:1}"
    case "$ch" in [A-Za-z0-9/._~:-]) out+="$ch" ;; *) out+="$(printf '%%%02X' "'$ch")" ;; esac
  done
  printf '%s' "$out"
}
case "$abs" in /*) url="file://$(urlencode "$abs")" ;; *) url="file:///$(urlencode "$abs")" ;; esac

# 3) Firefox
firefox_note=""
if [ "${TABUX_NO_FIREFOX:-}" != 1 ]; then
  ffdir="${TABUX_FIREFOX_DIR:-}"
  snap=0
  if [ -z "$ffdir" ]; then
    if [ "$(uname -s)" = Darwin ]; then
      [ -d /Applications/Firefox.app ] && ffdir="/Applications/Firefox.app/Contents/Resources"
    else
      bin="$(command -v firefox 2>/dev/null || true)"
      real="$( [ -n "$bin" ] && readlink -f "$bin" 2>/dev/null || true)"
      case "$bin $real" in */snap/*) snap=1 ;; esac
      if [ "$snap" = 0 ]; then
        for d in "$(dirname "${real:-/nonexistent}")" /usr/lib/firefox /usr/lib64/firefox /usr/lib/firefox-esr /opt/firefox; do
          if [ -f "$d/application.ini" ]; then ffdir="$d"; break; fi
        done
      fi
      # no Ubuntu, /usr/bin/firefox é só um atalho para o snap
      if [ -z "$ffdir" ] && command -v snap >/dev/null 2>&1 && snap list firefox >/dev/null 2>&1; then snap=1; fi
    fi
  fi

  if [ "$snap" = 1 ]; then
    c 33 ""
    c 33 "Seu Firefox é o snap (padrão do Ubuntu), que não permite configurar a nova aba."
    pol="/etc/firefox/policies/policies.json"
    if [ -e "$pol" ]; then
      c 33 "Já existe $pol, então não mexi nele. Defina a página inicial em Configurações > Início."
    elif ask "Definir o Tabux como página inicial do Firefox (pede a senha de administrador)?"; then
      printf '{\n  "policies": {\n    "Homepage": { "URL": "%s", "StartPage": "homepage" }\n  }\n}\n' "$url" > "$tmp/policies.json"
      if sudo mkdir -p /etc/firefox/policies && sudo cp "$tmp/policies.json" "$pol"; then
        c 32 "Página inicial definida. Feche o Firefox por completo e abra de novo."
      else c 33 "Não deu para gravar $pol."; fi
    fi
    firefox_note="Para ter o Tabux também na nova aba, troque o Firefox snap pelo .deb da Mozilla (veja o README)."
  elif [ -n "$ffdir" ]; then
    cfg="$ffdir/autoconfig.cfg"
    if [ -f "$cfg" ] && grep -qF "\"$url\"" "$cfg"; then
      c 32 ""; c 32 "O Firefox já está configurado para abrir o Tabux."
    elif ask "Configurar o Firefox para abrir o Tabux na página inicial e em toda nova aba?"; then
      cat > "$tmp/autoconfig.cfg" <<EOF
// autoconfig - Tabux (a primeira linha deste arquivo precisa ser um comentario)
// Criado pelo instalador do Tabux. Para desfazer, apague este arquivo e defaults/pref/autoconfig.js
const STARTPAGE = "$url";
pref("browser.startup.homepage", STARTPAGE);
try {
  const { AboutNewTab } = ChromeUtils.importESModule("resource:///modules/AboutNewTab.sys.mjs");
  AboutNewTab.newTabURL = STARTPAGE;
} catch (e) {
  Components.utils.reportError(e);
}
EOF
      cat > "$tmp/autoconfig.js" <<'EOF'
pref("general.config.filename", "autoconfig.cfg");
pref("general.config.obscure_value", 0);
pref("general.config.sandbox_enabled", false);
EOF
      run=""; [ -w "$ffdir" ] || { run="sudo"; say "Vou pedir a senha de administrador para gravar em $ffdir."; }
      ok=1
      for f in "$cfg" "$ffdir/defaults/pref/autoconfig.js"; do
        if [ -f "$f" ] && ! grep -q 'Tabux\|autoconfig\.cfg' "$f"; then $run cp "$f" "$f.bak" || ok=0; fi
      done
      $run mkdir -p "$ffdir/defaults/pref" || ok=0
      $run cp "$tmp/autoconfig.cfg" "$cfg" || ok=0
      $run cp "$tmp/autoconfig.js" "$ffdir/defaults/pref/autoconfig.js" || ok=0
      if [ "$ok" = 1 ] && grep -qF "\"$url\"" "$cfg"; then c 32 "Firefox configurado. Feche o Firefox por completo e abra de novo."
      else c 33 "Não deu para configurar o Firefox. Você pode tentar de novo rodando o instalador."; fi
    fi
  else
    c 33 ""; c 33 "Firefox não encontrado. Para usar em outro navegador, veja o endereço abaixo."
  fi
fi

# 4) resumo
copied=""
if command -v pbcopy >/dev/null 2>&1; then printf '%s' "$url" | pbcopy && copied=" (já copiado)"
elif command -v wl-copy >/dev/null 2>&1; then printf '%s' "$url" | wl-copy 2>/dev/null && copied=" (já copiado)"
elif command -v xclip >/dev/null 2>&1; then printf '%s' "$url" | xclip -selection clipboard 2>/dev/null && copied=" (já copiado)"
fi
c 36 ""; c 36 "Endereço do Tabux$copied:"
say "  $url"
[ -n "$firefox_note" ] && c 33 "$firefox_note"
say "Use como página inicial em qualquer navegador. Para atualizar no futuro, rode o mesmo comando de novo."
say ""
