# nihil-primos

Estudo de números primos escrito em [Nihil](https://nihil-lang.dev), uma linguagem
sem palavras-chave que compila direto para código de máquina nativo.

## Como rodar

Requer Nihil **4.18.1** ou mais novo (`nihil version`).

```sh
curl -fsSL https://nihil-lang.dev/install.sh | sh
nihil run src/crivo.nihil
echo 1000000000 | nihil run src/segmentado.nihil   # N pela entrada padrão (padrão: 10^10)
```

## Programas

| Arquivo | O que faz | Resultado |
|---|---|---|
| `src/divisao.nihil` | Divisão por tentativa até √n — a própria definição de primo | π(10⁶) = 78.498 |
| `src/crivo.nihil` | Crivo de Eratóstenes até 10⁸, conferido contra a OEIS A006880 | π(10⁸) = 5.761.455 em ~0,8 s (Apple M-series) |
| `src/segmentado.nihil` | Crivo segmentado só com ímpares até 10¹⁰, bloco de 62,5 KB reaproveitado (cabe no L1) | π(10¹⁰) = 455.052.511 em ~9,4 s, ~38 MB de pico |
| `src/millerrabin.nihil` | Miller-Rabin determinístico para **todo** inteiro positivo de 64 bits; lê um número por linha | 126 mil casos conferidos contra Python e OpenSSL, inclusive pseudoprimos fortes como 3825123056546413051 |
| `src/janela.nihil` | Conta primos numa janela [A, A+L) | 22.968 primos nos 10⁶ números abaixo de 2⁶³ em ~1,3 s |

## Biblioteca

`lib/aritmetica.nihil` — aritmética modular em 64 bits sem inteiros de 128 bits:

- `mulmod_dup`: multiplicação modular por duplicação (simples, ~63 iterações);
- `mulhi` + `montmul`: multiplicação de Montgomery (R = 2⁶⁴), com o produto
  64×64→128 montado em metades de 32 bits e comparação sem sinal emulada;
- `eh_primo`: Miller-Rabin com as 12 primeiras bases primas, exato até 3,3·10²⁴.

Na janela abaixo de 2⁶³, Montgomery leva 1,3 s contra 14,3 s da duplicação (~11×).

## Roteiro

**Fase 1 — fundamentos**
- [x] Divisão por tentativa
- [x] Crivo de Eratóstenes até 10⁸
- [x] Crivo segmentado até 10¹⁰ (memória constante)

**Fase 2 — teste rápido**
- [x] `mulmod` sem inteiros de 128 bits (duplicação e Montgomery)
- [x] Miller-Rabin determinístico para todo inteiro de 64 bits

**Fase 3 — estudo**
- [ ] Espiral de Ulam em imagem PPM
- [ ] Primos gêmeos e lacunas recordes
- [ ] Viés de Chebyshev: a "corrida" entre primos ≡ 1 e ≡ 3 (mod 4)
- [ ] Cometa de Goldbach: de quantas formas cada par é soma de dois primos

## Licença

MIT
