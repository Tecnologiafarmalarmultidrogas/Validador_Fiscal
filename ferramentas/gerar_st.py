"""Gera a tabela de substituição tributária (Portaria CAT 68/2019, SP) embutida no index.html.

Uso: python3 ferramentas/gerar_st.py pagina_cat68.html [index.html]
A página é a da Portaria CAT 68/2019 no portal oficial:
https://legislacao.fazenda.sp.gov.br/Paginas/Portaria-CAT-68-de-2019.aspx
Para cada item guarda: anexo, item, CEST, NCMs, descrição e a data em que saiu da ST (se houver).
"""
import html as H, json, re, sys
MES = {m: i + 1 for i, m in enumerate('janeiro fevereiro março abril maio junho julho agosto setembro outubro novembro dezembro'.split())}
def data_fim(t):
    t = t.lower()
    if 'revogad' not in t: return None
    m = re.search(r'(?:a partir de|em vigor (?:em|a partir de)|efeitos a partir de)\s*(\d{1,2})[ºo°]?\s*de\s*([a-zç]+)\s*de\s*(\d{4})', t)
    if m and m.group(2) in MES: return f'{m.group(3)}-{MES[m.group(2)]:02d}-{int(m.group(1)):02d}'
    m = re.search(r'(\d{2})[-/](\d{2})[-/](\d{4})', t)  # sem data de vigência explícita: usa a data do ato
    return f'{m.group(3)}-{m.group(2)}-{m.group(1)}' if m else '0000-00-00'
def texto(p):
    s = open(p, encoding='utf-8', errors='ignore').read()
    s = re.sub(r'(?is)<(script|style).*?</\1>', '', s); s = re.sub(r'(?i)<br\s*/?>|</p>|</div>|</tr>|</td>', '\n', s)
    s = H.unescape(re.sub(r'<[^>]+>', '', s)).replace('​', '').replace('\xa0', ' ')
    return [re.sub(r'\s+', ' ', l).strip() for l in s.split('\n') if l.strip()]
L = texto(sys.argv[1]); out = 'index.html' if len(sys.argv) < 3 else sys.argv[2]
ROM = r'(?:X{0,3})(?:IX|IV|V?I{0,3})'
itens, anexo, fim_anexo, nome, i, pend = [], None, None, '', 0, {}
while i < len(L):
    l = L[i]
    m = re.match(rf'^ANEXO ({ROM})\b\s*(.*)$', l)
    if m and m.group(1):
        if m.group(1) != anexo:
            anexo, nota = m.group(1), m.group(2)
            if not nota and i + 1 < len(L) and L[i + 1].startswith('('): nota = L[i + 1]
            fim_anexo = data_fim(nota) if nota else None
            j = i + 1
            while j < len(L) and (L[j].startswith('(') or L[j] in ('ANEXO ' + anexo,)): j += 1
            nome = L[j] if j < len(L) else ''
        i += 1; continue
    m = re.match(r'^(\d+(?:\.\d+)?)\s*(\(.*)?$', l)
    k = i + 1
    nota_extra = ''
    while m and k < len(L) and L[k].startswith('('): nota_extra += ' ' + L[k]; k += 1  # nota em célula separada
    if anexo and m and k < len(L) and re.match(r'^\d{2}\.\d{3}\.\d{2}$', L[k]):
        item, nota = m.group(1), (m.group(2) or '') + nota_extra
        cest = L[k].replace('.', ''); j = k + 1; ncms = []
        while j < len(L) and re.match(r'^[\d\.\s,e]+$', L[j]) and re.search(r'\d{4}', L[j]):
            ncms += [x.replace('.', '') for x in re.findall(r'\d{4}(?:\.\d{1,2}){0,2}', L[j])]; j += 1
        desc = []
        while j < len(L) and not re.match(r'^(\d+(?:\.\d+)?)\s*(\(.*)?$', L[j]) and not L[j].startswith('ANEXO') and len(desc) < 4:
            desc.append(L[j]); j += 1
        fim = data_fim(nota) or pend.get((anexo, item))
        if fim_anexo and (not fim or fim_anexo < fim): fim = fim_anexo
        if not any(x['a'] == anexo and x['i'] == item for x in itens):  # 1ª ocorrência = redação vigente
            itens.append({'a': anexo, 'n': nome[:60], 'i': item, 'c': cest, 'm': ncms, 'd': ' '.join(desc)[:140], 'f': fim})
        i = j; continue
    if anexo and m and data_fim(l):  # linha de revogação sem conteúdo: vale para o item de mesmo número
        pend[(anexo, m.group(1))] = data_fim(l)
    i += 1
blob = json.dumps(itens, ensure_ascii=False, separators=(',', ':'))
s = open(out, encoding='utf-8').read(); a, b = '/*ST-INICIO*/', '/*ST-FIM*/'
s = s[:s.index(a) + len(a)] + 'const ST_EMB=' + blob + ';' + s[s.index(b):]
open(out, 'w', encoding='utf-8').write(s)
import collections
c = collections.Counter((x['a'], x['n'][:35]) for x in itens); v = collections.Counter((x['a'], x['f'] or 'vigente') for x in itens)
for k in sorted(c, key=lambda k: list(dict.fromkeys(x['a'] for x in itens)).index(k[0])): print(k, c[k], {f: n for (a, f), n in v.items() if a == k[0]})
print(len(itens), 'itens', len(blob) / 1e3, 'KB')
