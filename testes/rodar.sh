#!/bin/sh
# Compila cada programa de src/ e confere a saída com entradas pequenas contra testes/esperado/.
# Uso: testes/rodar.sh            (NIHILC=caminho/do/nihil para outro compilador; NIHIL_O0=1 sem otimizações)
#      testes/rodar.sh --gravar   (regrava as saídas esperadas: confira o diff antes de commitar)
# Roda em Linux (x86_64, arm64) e macOS (Apple Silicon); só usa POSIX sh.
set -eu

raiz=$(cd "$(dirname "$0")/.." && pwd)
esperado="$raiz/testes/esperado"
nihil=${NIHILC:-nihil}
gravar=0
[ "${1:-}" = "--gravar" ] && gravar=1

tmp=$(mktemp -d "${TMPDIR:-/tmp}/nihil-primos.XXXXXX")
mkdir "$tmp/bin"
trap 'rm -rf "$tmp"' EXIT INT TERM

if command -v sha256sum >/dev/null 2>&1; then
    hash() { sha256sum "$1" | awk '{ print $1 }'; }
else
    hash() { shasum -a 256 "$1" | awk '{ print $1 }'; }
fi

echo "$("$nihil" version), NIHIL_O0=${NIHIL_O0:-0}, $(uname -sm)"
falhas=0
total=0

# caso NOME PROGRAMA ENTRADA [ARQUIVO_GERADO, ou - para conferir a saída binária pelo sha256]
caso() {
    nome=$1 programa=$2 entrada=$3 gerado=${4:-}
    total=$((total + 1))
    dir="$tmp/$nome"
    mkdir -p "$dir"
    if [ ! -x "$tmp/bin/$programa" ]; then
        if ! "$nihil" "$raiz/src/$programa.nihil" "$tmp/bin/$programa" 2>"$dir/compilacao"; then
            echo "FALHA $nome: não compilou"; cat "$dir/compilacao"; falhas=$((falhas + 1)); return
        fi
    fi
    printf '%b' "$entrada" >"$dir/entrada"
    if ! (cd "$dir" && "$tmp/bin/$programa" <entrada >bruta 2>erro); then
        echo "FALHA $nome: terminou com erro"; cat "$dir/erro"; falhas=$((falhas + 1)); return
    fi
    if [ -s "$dir/erro" ]; then
        echo "FALHA $nome: escreveu na saída de erro"; cat "$dir/erro"; falhas=$((falhas + 1)); return
    fi
    if [ "$gerado" = "-" ]; then
        echo "sha256 da saída: $(hash "$dir/bruta")" >"$dir/saida"      # saída binária (imagem)
    else
        # tempos de relógio ("(123 ms)") variam a cada execução; o resto é determinístico
        LC_ALL=C sed 's/ *([0-9]* ms)//' "$dir/bruta" >"$dir/saida"
    fi
    if [ -n "$gerado" ] && [ "$gerado" != "-" ]; then
        echo "sha256 $gerado: $(hash "$dir/$gerado")" >>"$dir/saida"
    fi
    if [ "$gravar" = 1 ]; then
        cp "$dir/saida" "$esperado/$nome.txt"
        echo "gravado $nome"
    elif cmp -s "$dir/saida" "$esperado/$nome.txt"; then
        echo "ok    $nome"
    else
        echo "FALHA $nome: saída diferente"; diff "$esperado/$nome.txt" "$dir/saida" | head -20
        falhas=$((falhas + 1))
    fi
}

caso divisao     divisao     ''
caso crivo       crivo       ''
caso segmentado  segmentado  '10000000\n'
# 561 e 1373653: Carmichael e pseudoprimo forte na base 2 e 3; 3825123056546413051: forte nas
# bases até 23; 9223372036854775783: maior primo abaixo de 2^63
caso millerrabin millerrabin '0\n1\n2\n561\n1373653\n25326001\n3215031751\n3825123056546413051\n9223372036854775783\n9223372036854775807\n1000000007\n'
caso janela      janela      '1000000000000\n100000\n'
caso ulam        ulam        '101\n2\n' -
caso diagonais   diagonais   '10000\n'
caso gemeos      gemeos      '10000000\n'
caso chebyshev   chebyshev   '1000000\n'
caso goldbach    goldbach    '10000\ngoldbach.ppm\n' goldbach.ppm

[ "$gravar" = 1 ] && exit 0
echo "$((total - falhas))/$total casos ok"
[ "$falhas" = 0 ]
