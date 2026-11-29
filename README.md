# nihil-primos

[![testes](https://github.com/wnmonzine/nihil-primos/actions/workflows/testes.yml/badge.svg)](https://github.com/wnmonzine/nihil-primos/actions/workflows/testes.yml)

Estudo de números primos escrito em [Nihil](https://nihil-lang.dev), uma linguagem
sem palavras-chave que compila direto para código de máquina nativo.

## Como rodar

Roda em Linux (x86_64 e arm64) e macOS (Apple Silicon). Requer Nihil **4.19.0** ou mais
novo (`nihil version`), que traz a biblioteca `std:math`.

```sh
curl -fsSL https://nihil-lang.dev/install.sh | sh
nihil run src/crivo.nihil
echo 1000000000 | nihil run src/segmentado.nihil   # N pela entrada padrão (padrão: 10^10)
```

## Testes

`testes/rodar.sh` compila os 10 programas e confere a saída de cada um, com entradas pequenas,
contra `testes/esperado/` (imagens pelo sha256). Leva poucos segundos. O CI roda a suíte em
Linux x86_64, Linux arm64 e macOS, com e sem otimizações (`NIHIL_O0=1`), usando o Nihil fixado
em `ferramentas/nihil-versao.txt`:

```sh
testes/rodar.sh                                          # com o nihil do PATH
NIHILC="$(ferramentas/instalar-nihil.sh)" testes/rodar.sh  # com a versão fixada, sha256 conferido
```

A saída é a mesma, byte a byte, nas três plataformas, inclusive os números de ponto flutuante:
`sqrt` e `ln` da `std:math` são escritos em Nihil, sem depender da libm do sistema.

## Programas

| Arquivo | O que faz | Resultado |
|---|---|---|
| `src/divisao.nihil` | Divisão por tentativa até √n — a própria definição de primo | π(10⁶) = 78.498 |
| `src/crivo.nihil` | Crivo de Eratóstenes até 10⁸, conferido contra a OEIS A006880 | π(10⁸) = 5.761.455 em ~0,8 s (Apple M-series) |
| `src/segmentado.nihil` | Crivo segmentado só com ímpares até 10¹⁰, bloco de 62,5 KB reaproveitado (cabe no L1) | π(10¹⁰) = 455.052.511 em ~9,4 s, ~38 MB de pico |
| `src/millerrabin.nihil` | Miller-Rabin determinístico para **todo** inteiro positivo de 64 bits; lê um número por linha | 126 mil casos conferidos contra Python e OpenSSL, inclusive pseudoprimos fortes como 3825123056546413051 |
| `src/janela.nihil` | Conta primos numa janela [A, A+L) | 22.968 primos nos 10⁶ números abaixo de 2⁶³ em ~1,3 s |
| `src/ulam.nihil` | Espiral de Ulam em imagem PPM (lado e escala pela entrada) | [`resultados/ulam.png`](resultados/ulam.png) |
| `src/diagonais.nihil` | Conta primos nas diagonais da espiral e compara com o acaso | [`resultados/diagonais.txt`](resultados/diagonais.txt) |
| `src/gemeos.nihil` | Primos gêmeos e lacunas recordes até N, no crivo segmentado | [`resultados/gemeos.txt`](resultados/gemeos.txt) — até 10¹⁰ em ~10 s |
| `src/chebyshev.nihil` | Corrida 4k+3 × 4k+1 (e 3k+2 × 3k+1) até N | [`resultados/chebyshev.txt`](resultados/chebyshev.txt) — até 10¹⁰ em ~12 s |
| `src/goldbach.nihil` | Cometa de Goldbach: G(n) para todo par até M, imagem e faixas | [`resultados/goldbach.png`](resultados/goldbach.png), [`resultados/goldbach.txt`](resultados/goldbach.txt) — M = 10⁶ em ~3,5 s |

## Espiral de Ulam

Escreva 1, 2, 3, … em espiral a partir do centro e pinte os primos: aparecem
segmentos diagonais. Cada meia-diagonal é um polinômio quadrático, e alguns
concentram muito mais primos que o acaso.

<p align="center"><img src="resultados/ulam.png" width="600" alt="Espiral de Ulam, 301×301"></p>

Primos entre os primeiros 10⁶ valores de cada polinômio
(`echo 1000000 | nihil run src/diagonais.nihil`):

| Polinômio | Primos | Esperado ao acaso | Razão | vs. ímpares |
|---|---:|---:|---:|---:|
| 4k² + 1 (diagonal NO) | 102.204 | 37.263 | 2,74 | **1,37** |
| 4k² − 2k + 1 (diagonal NE) | 83.712 | 37.264 | 2,24 | 1,12 |
| 4k² + 2k + 1 (diagonal SO) | 83.456 | 37.263 | 2,23 | 1,11 |
| (2k + 1)² (diagonal SE) | 0 | 37.263 | 0 | 0 |
| 4k² + 4k + 3 | 52.980 | 37.264 | 1,42 | 0,71 |
| k² + k + 41 (Euler) | 261.081 | 39.312 | 6,64 | **3,32** |

"Esperado" é a soma de 1/ln f(k) (teorema dos números primos). Como todos esses
polinômios só dão ímpares — que têm o dobro da chance de ser primos —, a última
coluna desconta esse fator e reproduz as constantes de Hardy-Littlewood conhecidas:
1,3728… para (2k)² + 1 e 3,3197… para o polinômio de Euler. Contagens conferidas
contra Python.

## Primos gêmeos e lacunas recordes

Até 10¹⁰ (`nihil run src/gemeos.nihil < /dev/null`, ~10 s):

| N | Pares (p, p+2) | Hardy-Littlewood 2·C₂·∫dt/ln²t | Razão |
|---|---:|---:|---:|
| 10⁶ | 8.169 | 8.101 | 1,0084 |
| 10⁷ | 58.980 | 58.606 | 1,0064 |
| 10⁸ | 440.312 | 440.220 | 1,0002 |
| 10⁹ | 3.424.506 | 3.425.161 | 0,9998 |
| 10¹⁰ | 27.412.679 | 27.411.269 | 1,0001 |

A conjectura dos primos gêmeos (há infinitos pares) continua em aberto, mas a
estimativa de Hardy-Littlewood acerta a contagem na quarta casa decimal.

Lacunas recordes: 35 até 10¹⁰, de 1 (depois de 2) a **354** (depois de
4.302.407.359). A razão de Cramér lacuna / ln²(p) não passa de 0,74 em nenhum
recorde a partir de p = 23 (o máximo é a lacuna de 210 depois de 20.831.323) —
a conjectura de Cramér diz que ela fica abaixo de ~1. Contagens e recordes conferem com a OEIS (A007508, A002386) e,
até 10⁸, com um crivo em Python.

## Viés de Chebyshev

Conte os primos 4k+3 e os 4k+1 até x: os 4k+3 estão na frente quase sempre.
Até 10¹⁰ os 4k+1 só lideram em 5 ondas (`nihil run src/chebyshev.nihil < /dev/null`, ~12 s):

| Onda | De | Até | Trechos | x com 4k+1 na frente | Maior vantagem |
|---:|---:|---:|---:|---:|---:|
| 1 | 26.861 | 26.863 | 1 | 2 | 1 |
| 2 | 616.841 | 633.799 | 52 | 3.404 | 8 |
| 3 | 12.306.137 | 12.382.327 | 75 | 27.218 | 24 |
| 4 | 951.784.481 | 952.223.491 | 182 | 120.308 | 48 |
| 5 | 6.309.280.709 | 6.403.150.199 | 3.117 | 72.069.430 | 1.374 |

- Em 10¹⁰ os 4k+3 estão 5.960 primos à frente. Os 4k+1 lideram em 0,72% de
  [1, 10¹⁰] — quase tudo na quinta onda — e em 0,083% com peso logarítmico.
  Rubinstein e Sarnak (1994) mostraram que, no limite, essa fração logarítmica é
  0,41%: as ondas ficam raras, mas não acabam (Littlewood, 1914, provou que a
  liderança troca de mãos infinitas vezes).
- A corrida mod 3 é ainda mais desequilibrada: até 10¹⁰ os 3k+1 **nunca**
  passam à frente; a primeira vez é em 608.981.813.029 (Bays e Hudson, 1978).
- Trechos e totais conferidos contra Python até 10⁸.

## Cometa de Goldbach

G(n) é de quantas formas o par n se escreve como p + q, com p ≤ q primos. A
conjectura de Goldbach (1742, em aberto) diz que G(n) ≥ 1 para todo par n ≥ 4.
Desenhando G(n) contra n até 10⁶ (múltiplos de 3 em âmbar):

<p align="center"><img src="resultados/goldbach.png" width="700" alt="Cometa de Goldbach até 10⁶"></p>

(`printf '1000000\nresultados/goldbach.ppm\n' | nihil run src/goldbach.nihil`, ~3,5 s)

- Nenhum par até 10⁶ fica sem decomposição; G(10⁶) = 5.402. Os últimos pares
  com exatamente 1, 2, 3, 4 e 5 formas são 12, 68, 128, 152 e 188 (OEIS A000954).
- **As faixas do cometa** vêm do fator S(n) = Π (p − 1)/(p − 2) sobre os primos
  ímpares que dividem n. Medido entre 10⁵ e 10⁶:

  | n divisível por | Medido | S previsto |
  |---|---:|---:|
  | nenhum de 3, 5, 7 | 1,000 | 1 |
  | só 3 | 2,000 | 2 |
  | só 5 | 1,333 | 4/3 |
  | só 7 | 1,200 | 6/5 |
  | 3 e 5 | 2,666 | 8/3 |
  | 3 e 7 | 2,399 | 12/5 |
  | 3, 5 e 7 | 3,199 | 16/5 |

- A previsão completa de Hardy-Littlewood, C₂ · S(n) · ∫ dt/(ln t · ln(n − t)),
  fica a ~1,5% do medido (razão 0,985 entre 10⁵ e 10⁶), uma diferença que
  encolhe devagar conforme n cresce.
- G(10ᵏ) e os últimos pares com G = 1…5 conferidos contra Python.

## Biblioteca

Os programas usam `std:math.nihil`, a biblioteca padrão de números do Nihil
(`@ "std:math.nihil";`), que nasceu deste projeto e entrou na linguagem na v4.19.0:

- `is_prime(n)`: Miller-Rabin com as 12 primeiras bases primas, exato para todo
  inteiro de 64 bits;
- `mulmod`, `powmod`: aritmética modular sem estouro até 2⁶³, com o produto de
  128 bits montado em metades de 32 bits (multiplicação de Montgomery);
- `sqrt` (arredondamento correto), `ln` (erro ≤ 2 ulp), `isqrt`.

Montgomery contra a multiplicação por duplicação, na janela de 10⁶ números
abaixo de 2⁶³: 1,3 s contra 14,3 s (~11×). A primeira versão de `ln` deste
projeto perdia até 10 ulp logo abaixo de 1; a da biblioteca padrão corrige isso.

> **Cuidado no Nihil:** locais nunca escondem globais. Se o programa tem uma
> global `i` ou `k`, um método com uma local de mesmo nome a altera. Por isso o
> código principal dos programas fica num método (veja `src/diagonais.nihil`);
> a biblioteca padrão evita o problema nomeando suas locais com `__`.

## Roteiro

**Fase 1 — fundamentos**
- [x] Divisão por tentativa
- [x] Crivo de Eratóstenes até 10⁸
- [x] Crivo segmentado até 10¹⁰ (memória constante)

**Fase 2 — teste rápido**
- [x] `mulmod` sem inteiros de 128 bits (duplicação e Montgomery)
- [x] Miller-Rabin determinístico para todo inteiro de 64 bits

**Fase 3 — estudo**
- [x] Espiral de Ulam em imagem PPM, com a contagem de primos nas diagonais
- [x] Primos gêmeos e lacunas recordes
- [x] Viés de Chebyshev: a "corrida" entre primos ≡ 1 e ≡ 3 (mod 4)
- [x] Cometa de Goldbach: de quantas formas cada par é soma de dois primos

## Licença

MIT
