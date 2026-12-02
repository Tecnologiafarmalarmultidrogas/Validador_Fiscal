"""Gera o bloco de dados da lista CMED/Anvisa embutido no index.html.

Uso: python3 ferramentas/gerar_cmed.py caminho/lista_pmc.xlsx [index.html]
A lista oficial (PMC) é baixada em
https://www.gov.br/anvisa/pt-br/assuntos/medicamentos/cmed/precos
Só guarda o necessário: código de barras, substância, produto, tipo, lista PIS/COFINS e registro.
"""
import json, re, sys
import openpyxl

src = sys.argv[1]
html = sys.argv[2] if len(sys.argv) > 2 else 'index.html'
wb = openpyxl.load_workbook(src, read_only=True)
ws = next(wb[n] for n in wb.sheetnames if 'PMC' in n.upper() or 'PMVG' in n.upper())
data_pub = ''
for r in wb[wb.sheetnames[0]].iter_rows(values_only=True, max_row=10):
    m = re.search(r'(\d{2}/\d{2}/\d{4})', ' '.join(str(c) for c in r if c))
    if m: data_pub = m.group(1); break
it = ws.iter_rows(values_only=True)
for H in it:
    if H and any(c and 'SUBST' in str(c).upper() for c in H): break
ix = {str(h).strip(): i for i, h in enumerate(H)}
col = lambda k: next(i for h, i in ix.items() if h.upper().startswith(k))
cS, cP, cR, cT, cL = col('SUBST'), col('PRODUTO'), col('REGISTRO'), col('TIPO DE PRODUTO'), col('LISTA DE CONCESS')
cE = [col('EAN 1'), col('EAN 2'), col('EAN 3')]
S, P, T = {}, {}, {}
rows = []
idx = lambda d, v: d.setdefault(v, len(d))
for r in it:
    if not r or not r[cS]: continue
    s = re.sub(r'\s+', ' ', str(r[cS]).strip()); p = str(r[cP] or '').strip()
    t = str(r[cT] or '').strip(' -') or '?'; ll = str(r[cL] or '').strip().lower(); l = 'P' if ll.startswith('pos') else 'N' if ll.startswith('neg') else 'U' if ll.startswith('neu') else '?'
    reg = re.sub(r'\D', '', str(r[cR] or ''))
    for c in cE:
        e = re.sub(r'\D', '', str(r[c] or ''))
        if len(e) >= 8:
            rows.append(f'{e},{idx(S, s)},{idx(P, p)},{idx(T, t)},{l},{reg}')
inv = lambda d: [k for k, _ in sorted(d.items(), key=lambda x: x[1])]
blob = json.dumps({'d': data_pub, 'S': inv(S), 'P': inv(P), 'T': inv(T), 'R': ';'.join(rows)}, ensure_ascii=False, separators=(',', ':'))
s = open(html, encoding='utf-8').read()
a, b = '/*CMED-INICIO*/', '/*CMED-FIM*/'
s = s[:s.index(a) + len(a)] + 'const CMED_EMB=' + blob + ';' + s[s.index(b):]
open(html, 'w', encoding='utf-8').write(s)
print(f'{len(rows)} códigos de barras, lista de {data_pub}, {len(blob)/1e6:.1f} MB')
