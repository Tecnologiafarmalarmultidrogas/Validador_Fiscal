# Design System — Validador Fiscal (Grupo Farmalar | Multidrogas)

> Padrão visual **hoje implementado** no Validador Fiscal
> (`https://tecnologiafarmalarmultidrogas.github.io/Validador_Fiscal/`).
> Stack: uma página HTML (`index.html`) com CSS puro (sem Tailwind) e JavaScript;
> Supabase para login e banco. Versão: 2026-12-16 (visual sóbrio; inclui Resultados salvos, números que se ajustam ao cartão e avisos de erro).

---

## 1. Conceito

Visual **institucional e sóbrio**: fundo claro, cartões brancos sólidos com borda fina,
menu e painel do login no **azul institucional sólido** `#1a5494`.
**Sem** efeito de vidro, sem degradês, sem brilho metálico e sem azul neon: a diretoria
achou o visual "Corporate Glass" robotizado demais. Sempre claro (não segue o modo escuro do Windows).

Histórico: a primeira versão seguia o documento "Corporate Glass" (navy escuro + vidro fosco);
foi trocada por esta.

---

## 2. Tipografia

- **Instrument Sans** (Google Fonts), pesos 400/500/600/700, por `<link>` no `<head>`.
- Base `0.875rem` (14 px), `letter-spacing: 0`. Títulos sempre peso **600**, nunca 700.

| Elemento | Tamanho | Peso |
|---|---|---|
| Título de página (`.ph h2`) | `1.5rem` (celular `1.375rem`) | 600 |
| Título de cartão (`.card h3`) | `1.0625rem` | 600 |
| Selo "GRUPO FARMALAR MULTIDROGAS" (`.ph .co`) | `0.6875rem`, uppercase, `letter-spacing: .08em`, cinza | 600 |
| Rótulo de grupo do menu | `10px`, uppercase | 500 |
| Rótulo de campo | `0.8125rem` | 500 |

---

## 3. Cores

| Token | Valor | Uso |
|---|---|---|
| `--background` | `#f4f6f9` | fundo das telas internas |
| `--card` | `#ffffff` | cartões, barra superior, formulário do login |
| `--foreground` | `#1f2937` | texto |
| `--muted-foreground` | `#5a6b80` | texto secundário |
| `--border` / `--input` | `#e1e7ef` / `#d5dde8` | bordas e campos |
| `--secondary` / `--accent` | `#f3f6f9` / `#eef3f9` | cabeçalho de tabela, fundos suaves, selo de ícone |
| `--primary` | `#1a5494` | botão principal, links, foco |
| `--primary-hover` | `#154677` | hover do botão principal |
| `--sidebar` | `#1a5494` | menu e painel esquerdo do login |
| `--sidebar-accent` | `#0f3f73` | item selecionado do menu |
| `--brand-support` | `#91cdd8` | traço à esquerda do item selecionado |
| `--sidebar-ring` | `#91cdd8` | foco de teclado no menu (contorno interno) |

**Cores de resultado fiscal (iguais na tela, no Excel e no PDF)**

| Situação | Tela | Etiqueta | Excel / PDF |
|---|---|---|---|
| Pago a mais / Correto | `--ok` `#15803d` | fundo `#ecfdf3`, borda `#bbf7d0` | `15803D`, fundo `DCFCE7` |
| Pago a menos / Divergente | `--bad` `#b91c1c` | fundo `#fef2f2`, borda `#fecaca` | `D5022D`, fundo `FEE2E2` |
| Verificar | `--warn` `#b45309` | fundo `#fffbeb`, borda `#fde68a` | `B45309`, fundo `FEF3C7` |
| Sem regra / Aviso de cadastro | cinza | fundo `--secondary` | sem cor |

Ação principal sempre **azul**; vermelho só para erro, exclusão e "pago a menos".

---

## 4. Geometria e sombra

- `--radius: 0.5rem` (botões, campos, itens do menu), `--card-radius: 0.625rem` (cartões).
- Sombra única e discreta: `--shadow: 0 1px 2px rgba(16,24,40,.06), 0 1px 3px rgba(16,24,40,.04)`.
- Nada de gradiente, `backdrop-filter`, brilho ou sombra colorida.

---

## 5. Layout

```
┌──────────────────────┬──────────────────────────────────────────────┐
│ Menu 17rem (fixo)    │ Barra superior branca, borda inferior fina:   │
│ azul #1a5494 sólido  │ [recolher menu] …… ● Banco conectado · N prod.│
│ logo + FARMALAR      ├──────────────────────────────────────────────┤
│ CADASTRO             │ Cabeçalho da página: selo do ícone + selo da  │
│ VENDAS               │ empresa + título + texto                       │
│ REFERÊNCIA           │ cartões brancos, máx. 96rem de largura         │
│ GESTÃO (só admin)    │                                                │
│ usuário + Sair       │                                                │
└──────────────────────┴──────────────────────────────────────────────┘
```

- **Menu** (`aside.sb`): cor sólida, `height: 100vh`, `overflow: clip` (evita o menu rolar sozinho),
  só a lista de itens rola. Rodapé (usuário + Sair) separado por borda branca 14%.
  Recolhido: `3.25rem`, só ícones. Celular (≤768px): gaveta.
- **Itens**: ícone 16px + texto 14px, altura 40px. Inativo branco 82%; hover fundo branco 8%;
  selecionado fundo `--sidebar-accent` + traço de 3px `--brand-support` à esquerda, peso 500.
  Foco de teclado: contorno **interno** (`box-shadow: inset 0 0 0 2px`), nunca anel externo.
- **Barra superior**: branca, borda inferior `--border`, ícone de recolher à esquerda e status do banco à direita.
- **Conteúdo**: `padding: 1.5rem 2rem 2rem`, seções com `max-width: 96rem`.
- **Cabeçalho de página** (`.ph`): selo do ícone (fundo `--accent`, ícone azul), selo
  "GRUPO FARMALAR MULTIDROGAS" cinza, título escuro, subtítulo cinza. Sem breadcrumb.

---

## 6. Componentes

- **Cartão** (`.card`): branco, borda `--border`, `--card-radius`, `--shadow`, `padding: 1.5rem`.
- **Botões** (`button.b`): altura 40px. Primário `.p` = `--primary` sólido (hover `--primary-hover`).
  Secundário = branco com borda `--input` (hover `--accent`). `.danger` = texto vermelho.
- **Campos**: altura 40px, borda `--input`; foco com borda azul e anel de 3px `rgba(26,84,148,.15)`.
- **Indicadores** (`.stat`): cartão branco com **faixa de 3px no topo** na cor da situação
  (`.g` verde, `.r` vermelho, `.w` laranja); número `1.5rem` `tabular-nums`, em uma linha só.
  Grade `repeat(auto-fit, minmax(170px, 1fr))`. **Ajuste automático:** se o número não cabe no cartão
  (ex.: R$ 38.346.886,31), a função `fitNums()` diminui a fonte até caber, e refaz a conta ao redimensionar
  a janela, ao trocar de tela e quando os números mudam. O número nunca pode sair do cartão.
- **Tabelas**: dentro de `.wrap.card`; cabeçalho fixo com fundo `--secondary`, texto cinza 600;
  hover da linha `#f8fafc`. Larguras mínimas: resultado do cadastro 1500px; resumo dos resultados salvos 1250px
  (células sem quebra de linha); vendas e itens dos salvos 1200px. A tabela rola na horizontal dentro do cartão.
- **Etiquetas de status** (`.tag`): fundo claro + texto e borda na cor da situação (seção 3).
- **Status do banco** (`.pill`): bolinha verde (laranja se houver erro) + texto cinza.
- **Barra de progresso** (`.prog`): 6px, preenchimento `--primary` sólido.
- **Caixas de aviso**: erro `.err` (fundo `#fef2f2`, borda `#fecaca`, texto `--bad`) e sucesso `.okbox`
  (fundo `#ecfdf3`, borda `#bbf7d0`, texto verde). Aceitam texto longo e dizem **o que fazer**, não só o que falhou.
- **Confirmação**: ação que pode sobrescrever dados (ex.: importar um mês com menos notas do que o já salvo)
  usa a janela nativa do navegador, com texto claro e "Cancelar" mantendo o que existe.

---

## 7. Tela "Resultados salvos"

Mostra o que está guardado no banco, por loja e mês.

- **Filtros** (linha acima da tabela): Loja (280px), Mês (180px), Mostrar (230px: *Por loja e mês*,
  *Por mês (lojas somadas)*, *Por loja (meses somados)*).
- **Botões** à direita dos filtros: **Exportar tudo (.xlsx, uma aba por loja)** (primário, azul),
  **Ver itens na tela** e **Exportar só o resumo** (secundários).
- **Indicadores** com saldo (pago a mais menos pago a menos) e totais, seguidos da tabela de resumo
  com linha **TOTAL**. **Meses sempre em ordem crescente** (menor para o maior).
- **Itens na tela**: título da seleção, filtro de situação (Pago a mais, Pago a menos, Verificar, Sem regra de ICMS),
  botão *Exportar itens (.xlsx)*, quadro **"De onde vêm as diferenças"** (motivo, linhas, pago a mais,
  pago a menos, a verificar) e a lista de itens.
- **Regra de exibição:** só entra em *Pago a mais* ou *Pago a menos* o que tem dado completo na nota e regra
  confirmada na lei. Dado faltante ou dúvida fica em *Verificar* (laranja) ou *Sem regra de ICMS* (cinza).
  Nunca pintar uma diferença incerta de verde ou vermelho.

---

## 8. Tela de login

- Duas colunas a partir de 1024px (`0.95fr / 1.05fr`); no celular só o formulário.
- **Painel esquerdo**: azul `#1a5494` sólido. Logo + "FARMALAR / Validador Fiscal", selo
  "GRUPO FARMALAR MULTIDROGAS", título "Validador / Fiscal", subtítulo, valores da empresa
  (Respeito, Honestidade, Ética, Empatia, Responsabilidade, Oportunidade) em caixas só com borda
  branca 22%, e rodapé "ICMS · Substituição tributária · PIS/COFINS · RICMS/SP".
- **Formulário (direita)**: branco. Selo "ACESSO CORPORATIVO", "Bem-vindo de volta", E-mail, Senha,
  botão "Entrar" azul com seta à direita, "Esqueci minha senha" (orienta pedir ao administrador),
  rodapé com escudo "Acesso exclusivo para usuários autorizados.". Erros em caixa vermelha clara.
- Usuário bloqueado vê "Seu acesso não está liberado. Fale com o administrador."
- **Banco sem resposta** (rede ou projeto gratuito pausado): caixa vermelha com o texto
  "Não consegui falar com o banco de dados… o administrador entra em supabase.com/dashboard, abre o projeto e
  clica em *Restore project*…". Senha errada continua sendo só "E-mail ou senha incorretos."

---

## 9. Logo e ícone

- Símbolo da cruz da Farmalar, PNG transparente, recortado e reduzido para 160px,
  embutido no `index.html` em base64 (a página continua sendo um arquivo só).
- `.brandmark .logo`: `3rem`, `object-fit: contain`; `2.25rem` com o menu recolhido.
- O mesmo PNG é o ícone da aba (`<link rel="icon">`).

---

## 10. Erros já corrigidos — não repetir

- **Visual "de IA"** (vidro fosco, degradês, azul neon, brilho): trocado por cores sólidas. Não voltar.
- **Login preto** com o Windows no modo escuro: o sistema é sempre claro (`color-scheme: light`).
- **Menu rolando e cortando a logo** depois de clicar num item: `overflow: clip` e altura fixa no menu.
- **Espaço em volta do login**: o `padding` do conteúdo vale só para `#app main`.
- **Vermelho como cor de ação**: nunca.
- **Número saindo do cartão** (valores grandes nos indicadores): ajuste automático da fonte; não cortar nem esconder.
- **Meses fora de ordem** nas listas e filtros: sempre do menor para o maior.
- **Diferença incerta pintada como certa**: dado faltante ou dúvida vai para *Verificar* ou *Sem regra*.

---

## 11. Checklist para mexer no visual

1. Usar só os tokens da seção 3.
2. Painel novo → `.card` (branco, borda, sombra discreta).
3. Nada de gradiente, transparência ou brilho.
4. Conferir com print real no computador e no celular, incluindo o login.
