# Validador Fiscal – Farmácia (SP)

Ferramenta em uma página HTML (`index.html`) que importa o cadastro de produtos
exportado do sistema Alpha7 (Excel/CSV), confere NCM, alíquota de ICMS, CST/CSOSN
e CST de PIS/COFINS contra a legislação de São Paulo e gera um relatório em Excel.
Também estima o ICMS e o PIS/COFINS sobre os relatórios de vendas e compras.

Para usar: abra `index.html` no navegador. Tudo roda localmente; nenhum dado sai do computador.

As regras e as fontes oficiais usadas ficam na aba **Regras e fontes**.
O resultado é uma estimativa: a apuração oficial é do escritório de contabilidade.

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

## Próximo passo
Relatório "pago a mais / pago a menos" por mês e por produto, com a regra vigente na data de cada venda.
Aguardando relatório de vendas do Alpha7 com data e código de barras (ou XMLs das NFC-e/NF-e).
