# Comece aqui

Primeira vez por aqui? Calma, você não precisa entender o projeto inteiro para ver ele funcionando. São três níveis. Cada um funciona sozinho, e você para no que quiser. Os outros documentos do projeto estão em inglês.

| Nível | Tempo | Precisa de | O que você vê |
|---|---|---|---|
| 1. Assistir à célula | 5 min | Só o navegador | O robô parando com porta, cortina de luz e emergência |
| 2. Refazer a conta | 5 min | Só Python | O nível de segurança de cada função, calculado na hora |
| 3. Operar no CODESYS | 30 min ou mais | CODESYS no Windows | A célula em simulação, com você apertando os botões |

**Uma palavra antes.** A ISO 13849 mede a confiabilidade de uma função de segurança em níveis, de PL a (o mais baixo) até PL e (o mais alto). A análise de risco diz qual nível é preciso. O cálculo diz qual nível o circuito entrega. Aqui todas as funções precisam de PL d.

## Nível 1. Assistir à célula

Abra o [vídeo da demonstração](docs/media/palletising-cell-demo.mp4), com cerca de 1 minuto e meio, legendado e sem som.

![Tela da célula na simulação](docs/media/palletising-cell-screen.png)

Repare em dois momentos:

- **O palete passa pela cortina de luz e nada para.** É o *muting*: a cortina é ignorada por instantes, só para o palete.
- **A porta fecha e o robô continua parado.** Ele só volta depois de rearme e partida, para ninguém ser surpreendido lá dentro.

## Nível 2. Refazer a conta

1. Instale o Python 3.10 ou mais novo em [python.org](https://www.python.org/downloads/). No Windows, marque a opção "Add python.exe to PATH" na instalação.
2. Baixe o projeto. Quem usa Git faz `git clone https://github.com/MandyFreire/iso13849-robot-palletising-cell.git`. Quem não usa clica em **Code** e depois em **Download ZIP** aqui no GitHub, e descompacta.
3. Abra um terminal dentro da pasta do projeto e rode:

   ```
   python -m plcalc
   ```

Aparece uma tabela com uma linha por função. **PLr** é o nível exigido e **PL** é o alcançado. A última coluna mostra o componente que mais pesa: nas paradas do robô, é sempre o controlador do próprio robô, então trocar os sensores por outros melhores quase não mudaria o resultado.

Para rodar também os testes:

```
python -m pip install pytest
python -m pytest
```

O esperado é `84 passed`.

## Nível 3. Operar no CODESYS

O passo a passo está em [Safety logic in CODESYS](docs/06-codesys-simulation.md): importar um arquivo, compilar, ligar a simulação e mudar as entradas à mão. Comece abrindo a porta com a célula em produção.

## Deu ruim?

| Sintoma | O que fazer |
|---|---|
| `python` não é reconhecido | No Windows, use `py` no lugar de `python`, ou reinstale marcando "Add python.exe to PATH". No Mac e no Linux, use `python3` |
| "No module named plcalc" | O terminal não está na pasta do projeto. Entre nela com `cd` e tente de novo |
| "No module named pytest" | Rode `python -m pip install pytest`. O cálculo do nível 2 não precisa dele |
| No Linux, o `pip` recusa a instalação | Crie um ambiente com `python3 -m venv .venv`, ative com `source .venv/bin/activate` e repita |

## Por onde seguir

- [README.md](README.md), com o resultado, o que o trabalho mostrou e os limites
- [Análise de risco](docs/01-risk-assessment.md), de onde vem o PL d exigido
- [Cálculo](docs/03-pl-calculation.md), a conta explicada
- [Plano de validação](docs/04-validation-plan.md), o que ainda depende de uma célula real

É um projeto de estudo. Não use para liberar uma máquina.
