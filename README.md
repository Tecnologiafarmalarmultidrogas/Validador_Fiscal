# Validador Fiscal – Farmácia (SP)

Ferramenta em uma página HTML (`index.html`) que importa o cadastro de produtos
exportado do sistema Alpha7 (Excel/CSV), confere NCM, alíquota de ICMS, CST/CSOSN
e CST de PIS/COFINS contra a legislação de São Paulo e gera um relatório em Excel.
Também estima o ICMS e o PIS/COFINS sobre os relatórios de vendas e compras.

Para usar: abra `index.html` no navegador e entre com seu e-mail e senha.

## Login e banco de dados (Supabase)
- O validador tem login. Só entra quem o administrador cadastrou no Supabase
  (Authentication → Users → Add user, marcando “Auto Confirm User”) e que está **Liberado** na tela **Usuários**.
  O primeiro usuário cadastrado vira administrador.
- **Cadastro salvo no banco:** a planilha de produtos e a lista de códigos de barras ficam gravadas. Ao entrar,
  o validador já carrega e valida o cadastro salvo. Ao importar de novo, só o que mudou é gravado, e cada
  campo alterado fica no histórico (ex.: Perfil ICMS 18% → 25%), visível em **Cadastro de produtos**.
- **Vendas:** os XMLs são lidos só no computador (têm CPF de clientes e não vão para o banco).
  No banco fica apenas o resultado por loja e mês, em **Resultados salvos**. Reprocessar um mês substitui o anterior.
- A chave que está no `index.html` é a pública (publishable). Ela não dá acesso a nada sem login:
  as regras de segurança do banco (RLS) bloqueiam quem não está cadastrado e liberado.
  A chave secreta (service_role/secret) nunca vai no código.
- Estrutura do banco: `supabase/migrations/0001_estrutura_inicial.sql` (rodar uma vez no SQL Editor do Supabase).
- Visual: padrão “Corporate Glass” do Grupo Farmalar Multidrogas (fonte Instrument Sans, azul/navy, vidro fosco),
  com tema claro ou escuro conforme o Windows.

As regras e as fontes oficiais usadas ficam na aba **Regras e fontes**.
O resultado é uma estimativa: a apuração oficial é do escritório de contabilidade.

## Arquivos do Alpha7 para importar
1. **Planilha de produtos** (relatório completo, com Perfil ICMS, Perfil PIS, NCM, CEST, Classificação…): perfil fiscal.
2. **Lista de códigos de barras e etiquetas** (Codigo Produto, Barra, Etiqueta): opcional, mas recomendada.
   É cruzada com a planilha 1 pelo código do produto. Traz os códigos de barras (para usar a CMED) e a
   etiqueta, que é o código que vai nas notas (`cProd` do XML), para ligar notas e cadastro sem depender da descrição.

## Lista oficial CMED/Anvisa (medicamentos)
O `index.html` já traz embutida a lista de preços da CMED/Anvisa (código de barras → substância, tipo de produto,
lista PIS/COFINS e registro). Com a coluna de código de barras mapeada, o validador usa esses dados oficiais
no lugar da descrição e da Classificação do cadastro.

A CMED publica lista nova todo mês em gov.br/anvisa (Medicamentos › CMED › Preços). Duas formas de atualizar:
- na tela, em **Importar e validar**, carregando a planilha nova (vale só enquanto a página estiver aberta);
- de forma permanente, regravando o bloco embutido:
  `python3 ferramentas/gerar_cmed.py lista_pmc.xlsx index.html`

## Dados da empresa usados nas regras
- UF: São Paulo
- Regime tributário: **Lucro Real** (PIS/COFINS não cumulativo, 1,65% + 7,6% = 9,25%, sem ICMS na base)

## Vendas pelos XMLs (pago a mais / pago a menos)
Aba **Vendas (XML)**: carregue os XMLs das NFC-e/NF-e (.zip de uma loja, .zip com todas, vários .zip ou .xml).
A loja é reconhecida pelo CNPJ do emitente; notas com evento de cancelamento são excluídas.
Cada item é comparado com a regra vigente **na data da venda** (fim da ST de medicamentos em 01/01/2026 e de
perfumaria/higiene em 01/04/2026; carga de 7% até 31/12/2026). Frete e outras despesas entram na base (LC 87/96).
Exporta Excel (resumo por loja e mês + diferenças por produto + premissas) e PDF.

Lojas cadastradas (código, nome, CNPJ) ficam na constante `LOJAS` do `index.html`.

Substituição tributária de todos os segmentos (alimentos, bebidas, limpeza, papelaria…) vem da tabela completa
da Portaria CAT 68/2019 embutida no `index.html` (760 itens, com a data de saída de cada um), ligada pelo CEST da nota.
Para atualizar a tabela: salve a página oficial da CAT 68/2019 e rode
`python3 ferramentas/gerar_st.py pagina.html index.html`.

Ainda não conferido: alíquotas próprias de alimentos que saíram da ST (estimadas em 18%, como "Verificar"),
isenções específicas e o crédito do estoque com ST (Portaria CAT 28/2020).
