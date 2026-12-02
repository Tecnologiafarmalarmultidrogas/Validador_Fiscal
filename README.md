# Validador Fiscal – Farmácia (SP)

Ferramenta em uma página HTML (`index.html`) que importa o cadastro de produtos
exportado do sistema Alpha7 (Excel/CSV), confere NCM, alíquota de ICMS, CST/CSOSN
e CST de PIS/COFINS contra a legislação de São Paulo e gera um relatório em Excel.
Também estima o ICMS e o PIS/COFINS sobre os relatórios de vendas e compras.

Para usar: abra `index.html` no navegador. Tudo roda localmente; nenhum dado sai do computador.

As regras e as fontes oficiais usadas ficam na aba **Regras e fontes**.
O resultado é uma estimativa: a apuração oficial é do escritório de contabilidade.

## Dados da empresa usados nas regras
- UF: São Paulo
- Regime tributário: **Lucro Real** (PIS/COFINS não cumulativo, 1,65% + 7,6% = 9,25%, sem ICMS na base)

## Próximo passo
Relatório "pago a mais / pago a menos" por mês e por produto, com a regra vigente na data de cada venda.
Aguardando relatório de vendas do Alpha7 com data e código de barras (ou XMLs das NFC-e/NF-e).
