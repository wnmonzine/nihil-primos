#!/bin/sh
# Instala em DIR (padrão: .nihil) o pacote oficial do Nihil na versão de ferramentas/nihil-versao.txt,
# conferido contra ferramentas/nihil-pacotes.sha256, e imprime o caminho do `nihil`. Uso:
#   NIHILC="$(ferramentas/instalar-nihil.sh)" testes/rodar.sh
# Plataformas: Linux x86_64, Linux arm64, macOS arm64 (Apple Silicon).
set -eu

aqui=$(cd "$(dirname "$0")" && pwd)
versao=$(cat "$aqui/nihil-versao.txt")
destino=${1:-"$aqui/../.nihil"}

case "$(uname -s)-$(uname -m)" in
    Linux-x86_64)               plataforma=linux-x86_64 ;;
    Linux-aarch64|Linux-arm64)  plataforma=linux-arm64 ;;
    Darwin-arm64)               plataforma=macos-arm64 ;;
    *) echo "instalar-nihil: não há pacote do Nihil $versao para $(uname -s) $(uname -m)" >&2; exit 1 ;;
esac

pacote="nihil-$plataforma.tar.gz"
esperado=$(awk -v p="$pacote" '$2 == p { print $1 }' "$aqui/nihil-pacotes.sha256")
[ -n "$esperado" ] || { echo "instalar-nihil: $pacote sem sha256 fixado" >&2; exit 1; }

mkdir -p "$destino"
destino=$(cd "$destino" && pwd)
raiz="$destino/nihil-$versao"
if [ ! -x "$raiz/bin/nihil" ]; then
    arquivo="$destino/$pacote"
    curl -fsSL --retry 3 -o "$arquivo" \
        "https://github.com/nihillang/nihil/releases/download/v$versao/$pacote"
    if command -v sha256sum >/dev/null 2>&1; then
        obtido=$(sha256sum "$arquivo" | awk '{ print $1 }')
    else
        obtido=$(shasum -a 256 "$arquivo" | awk '{ print $1 }')
    fi
    if [ "$obtido" != "$esperado" ]; then
        rm -f "$arquivo"
        echo "instalar-nihil: sha256 não confere para $pacote" >&2
        exit 1
    fi
    tar -xzf "$arquivo" -C "$destino"
    rm -f "$arquivo"
fi

[ "$("$raiz/bin/nihil" version)" = "nihil $versao" ] || { echo "instalar-nihil: versão inesperada" >&2; exit 1; }
echo "$raiz/bin/nihil"
