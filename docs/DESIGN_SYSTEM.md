# Design System — Validador Fiscal (Grupo Farmalar | Multidrogas)

> Padrão visual **hoje implementado** no Validador Fiscal
> (`https://tecnologiafarmalarmultidrogas.github.io/Validador_Fiscal/`).
> Base: documento "Corporate Glass" (projeto `tarefasgrupofarmalar`), com as
> decisões próprias deste sistema listadas na seção 1.
> Stack: uma página HTML (`index.html`) com CSS puro (sem Tailwind) e JavaScript,
> Supabase para login e banco. Versão: 2026-12-15.

---

## 1. Decisões deste sistema (diferenças em relação à Central)

| Ponto | Validador Fiscal | Central de Sistemas Internos (doc. de 2026-12-15) |
|---|---|---|
| Cor do menu e do painel do login | **navy escuro** `oklch(0.292 0.089 260)` (≈ `#0e2a57`) | azul institucional `#1a5494` |
| Fundo atrás dos cartões | degradê navy escuro (`--gradient-workspace`) | parte do azul do menu, mais claro |
| Tema | **segue o Windows** (claro/escuro) nas telas internas | sempre claro |
| Login, lado direito | **sempre branco**, mesmo com o Windows escuro | branco |
| Item selecionado e botões | azul `oklch(0.547 0.199 259)` com gradiente | `#1369e2` |
| Logo | símbolo da cruz (PNG transparente, embutido no HTML) + texto "FARMALAR" | logo com o nome em branco |

O visual escuro foi escolhido pela diretoria por dar mais contraste aos cartões
de vidro. Para alinhar com a Central no futuro, basta trocar os tokens da
seção 3 (`--brand-navy`, `--sidebar-light`, `--primary`) e desligar o bloco
`@media (prefers-color-scheme: dark)`.

---

## 2. Tipografia

- Fonte **Instrument Sans** (Google Fonts), pesos 400/500/600/700, por `<link>` no `<head>`.
- Base `0.875rem` (14 px), `letter-spacing: 0`.

| Elemento | Tamanho | Peso |
|---|---|---|
| Título de página (`.ph h2`) | `1.5rem` (celular `1.375rem`) | 600 |
| Título de cartão (`.card h3`) | `1.0625rem` | 600 |
| Selo "GRUPO FARMALAR MULTIDROGAS" (`.ph .co`) | `0.75rem`, uppercase, `letter-spacing: 0.12em` | 800 |
| Rótulo de grupo do menu | `10px`, uppercase | 500 |
| Rótulo de campo | `0.8125rem` | 500 |

Títulos nunca em 700.

---

## 3. Cores (tokens em oklch)

Os componentes usam só os nomes semânticos; nunca hex direto.

**Claro (`:root`)**

| Token | Valor | Uso |
|---|---|---|
| `--background` | `oklch(.976 .006 264)` | fundo base |
| `--foreground` | `oklch(.261 .046 260)` | texto |
| `--card` | `oklch(1 0 0)` | base do vidro |
| `--primary` | `oklch(.547 .199 259)` | ação principal (azul) |
| `--primary-light` | `oklch(.64 .2 255)` | início do gradiente de ação |
| `--destructive` | `oklch(.577 .215 27)` | erro / excluir / **pago a menos** |
| `--brand-navy` (= `--sidebar`) | `oklch(.292 .089 260)` | menu e painel do login |
| `--sidebar-light` | `oklch(.47 .135 260)` | meio do degradê do menu |
| `--workspace-glow` | `oklch(.32 .075 262)` | topo do fundo das telas internas |
| `--success-foreground` / `--success-vivid` | `oklch(.44 .11 155)` / `oklch(.72 .19 149)` | **pago a mais**, correto |
| `--warning-foreground` / `--warning-vivid` | `oklch(.46 .105 67)` / `oklch(.75 .19 48)` | **a verificar** |
| `--muted-foreground` | `oklch(.58 .029 258)`; dentro de cartões `oklch(.46 .035 258)` | texto secundário |

**Escuro** (`@media (prefers-color-scheme: dark)`): mesmos nomes, valores do bloco
`.dark` do Corporate Glass (`--card: oklch(.227 .029 260)`, `--primary: oklch(.686 .167 256)`,
`--brand-navy: oklch(.195 .044 260)` etc.). Dentro de cartões, `--muted-foreground: oklch(.78 .027 260)`.

**Cores de resultado fiscal (fixas em todo o sistema, tela, Excel e PDF)**

| Situação | Tela | Excel / PDF |
|---|---|---|
| Pago a mais / Correto | `--ok` (verde) | `15803D`, fundo `DCFCE7` |
| Pago a menos / Divergente | `--bad` (vermelho) | `D5022D`, fundo `FEE2E2` |
| Verificar | `--warn` (laranja) | `B45309`, fundo `FEF3C7` |
| Sem regra / Aviso de cadastro | cinza (`--muted-foreground`) | sem cor |

Ação principal é sempre **azul**; vermelho só para erro, exclusão e "pago a menos".

---

## 4. Geometria e sombras

- `--radius: 0.75rem` (botões e campos usam `calc(var(--radius) - 2px)`), `--card-radius: 0.875rem`.
- `--surface-shadow` em todo cartão de vidro; `--action-shadow` no botão primário e no item ativo do menu.
- Gradientes: `--gradient-action` (135°, primary-light → primary), `--gradient-sidebar` (155°, navy → sidebar-light → navy),
  `--gradient-workspace` (radial + linear, fundo das telas internas), `--glass-sheen` (reflexo do vidro).

---

## 5. Vidro fosco

Classes: `.card`, `.stat` (e `.corporate-dialog`, reservada).

```css
background-color: var(--glass-surface);          /* card a 58% (escuro 62%) */
background-image: var(--glass-sheen);
backdrop-filter: blur(16px) saturate(140%);
border-radius: var(--card-radius);
box-shadow: var(--surface-shadow);
```

Com fallback para `var(--card)` sem `backdrop-filter` e com `prefers-reduced-transparency`.
Todo painel novo que flutuar sobre o fundo precisa usar `.card`.

---

## 6. Layout

```
┌──────────────────────┬──────────────────────────────────────────────┐
│ Menu 18rem (fixo)    │ Barra superior sem fundo: [recolher] … [Banco │
│ degradê navy próprio │ conectado · N produtos]                        │
│ logo + FARMALAR      ├──────────────────────────────────────────────┤
│ CADASTRO             │ Cabeçalho da página (selo + título + texto)    │
│ VENDAS               │ cartões de vidro, máx. 96rem de largura        │
│ REFERÊNCIA           │                                                │
│ GESTÃO (só admin)    │                                                │
│ usuário + Sair       │                                                │
└──────────────────────┴──────────────────────────────────────────────┘
```

- **Menu** (`aside.sb`): Receita A (degradê próprio opaco), brilho `::before` no canto inferior,
  sem bordas entre cabeçalho/itens/rodapé, `height: 100vh` e `overflow: clip` (evita o menu "rolar"
  sozinho ao focar um botão). Recolhido: `3rem`, só ícones. Celular (≤768px): gaveta.
- **Itens**: ícone 16px + texto 14px, `h-10`; inativo 80% de opacidade; hover `--sidebar-accent` a 70%;
  ativo com `--gradient-action` + `--action-shadow`, peso 500.
- **Barra superior**: sem fundo, flutua sobre o degradê, texto com `text-shadow`.
- **Conteúdo**: `padding: .75rem 2rem 2rem` (menos em cima), seções com `max-width: 96rem`.
- **Cabeçalho de página** (`.ph`): selo com ícone em gradiente (`.ico`), selo "GRUPO FARMALAR MULTIDROGAS",
  título e subtítulo claros com `text-shadow`. Nada de breadcrumb.
- Todo texto solto sobre o fundo (ex.: contagem de linhas `#xpn`, título dos itens salvos) usa cor clara + `text-shadow`.

---

## 7. Componentes

- **Botões** (`button.b`): `h-10`, raio `--radius`. Primário `.p` = azul com `--gradient-action`.
  Secundário = fundo do cartão com borda. `.danger` = texto vermelho.
- **Campos**: `h-10`, borda `--input`, foco com borda azul e anel de 3px a 22%.
- **Indicadores** (`.stat`): número grande `tabular-nums`, rótulo 12px, barrinha de 3px na base com a cor
  da situação (`.g` verde, `.r` vermelho, `.w` laranja).
- **Tabelas**: dentro de `.wrap.card`, cabeçalho fixo (`position: sticky`) com fundo `--accent` a 55%,
  linhas pares com `--accent` a 30%. Larguras mínimas: resultado do cadastro 1500px; vendas e salvos 1200px.
- **Etiquetas de status** (`.tag`): gradiente brilhante — `.d` vermelho, `.v` laranja, `.o` verde, `.n`/`.a` cinza.
- **Selo "Banco conectado"** (`.pill`): bolinha verde (laranja se der erro).
- **Barra de progresso** (`.prog`): 6px com `--gradient-action`, usada nas gravações e leituras do banco.

---

## 8. Tela de login

- Duas colunas a partir de 1024px (`0.95fr / 1.05fr`); no celular só o formulário.
- **Painel esquerdo**: `--gradient-sidebar` navy, quadrado decorativo com borda girado 35°
  (`26rem`, `right: -18rem; bottom: 12%`), logo + "FARMALAR / Validador Fiscal", selo
  "GRUPO FARMALAR MULTIDROGAS", título "Validador / Fiscal", subtítulo, valores da empresa em
  cartões de vidro (`h-14`, borda branca 25%, fundo branco 10%) e rodapé
  "ICMS · Substituição tributária · PIS/COFINS · RICMS/SP". Todo texto com `text-shadow`.
- **Formulário (direita)**: **sempre branco**. O bloco `#login` redefine os tokens claros
  (`color-scheme: light`, `--card`, `--foreground`, `--primary`, `--gradient-action`, `--gradient-sidebar`…),
  então o modo escuro do Windows não o afeta.
  Selo "ACESSO CORPORATIVO", "Bem-vindo de volta", campos E-mail e Senha, botão "Entrar" com seta à
  direita, "Esqueci minha senha" (orienta pedir ao administrador), rodapé com escudo
  "Acesso exclusivo para usuários autorizados.". Erros em caixa vermelha clara.
- Usuário bloqueado vê "Seu acesso não está liberado. Fale com o administrador."

---

## 9. Logo e ícone

- Símbolo da cruz da Farmalar, PNG com fundo transparente, recortado e reduzido para 160px,
  embutido no `index.html` em base64 (a página continua sendo um arquivo só).
- `.brandmark .logo`: `3.5rem`, `object-fit: contain`, sombra leve; `2rem` com o menu recolhido.
- O mesmo PNG é o ícone da aba (`<link rel="icon">`).

---

## 10. Erros já corrigidos — não repetir

- **Formulário do login preto** com o Windows no modo escuro: o login precisa redefinir os tokens claros
  no próprio `#login`, inclusive os gradientes (eles são calculados no `:root` e herdados já resolvidos).
- **Menu "rolando" e cortando a logo** depois de clicar num item: usar `overflow: clip` e altura fixa no menu,
  e deixar só a lista de itens rolar.
- **Espaço em volta do login**: a regra de `padding` do conteúdo vale só para `#app main`, não para todo `main`.
- **Texto cinza ilegível dentro do vidro**: `--muted-foreground` mais forte dentro de `.card`/`.stat`.
- **Vermelho como cor de ação**: nunca; botão principal e item ativo são azuis.

---

## 11. Checklist para mexer no visual

1. Usar só os tokens da seção 3.
2. Painel novo sobre o fundo → `.card`.
3. Texto solto sobre o fundo → cor clara + `text-shadow`.
4. Conferir com print real nos dois temas (claro e escuro) e no celular, incluindo o login com o Windows escuro.
