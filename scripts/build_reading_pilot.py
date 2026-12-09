# Build pilot packets for reading confirmation (candidate-real, 200 cases).
import csv, json, random, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'src'))
from jp_law_lean.parse import parse_law

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / 'consult' / 'reading-pilot'
random.seed(20261209)

# title -> law_id map from per-law results
title2id = {}
for p in (ROOT / 'results' / 'per-law').glob('*.json'):
    d = json.load(open(p))
    title2id[d['title']] = d['law_id']

rows = []
with open(ROOT / 'results' / 'faults-mechanical-labels.csv') as f:
    for row in csv.DictReader(f):
        if row['mechanical_label'] == 'candidate-real':
            rows.append(row)

def dedup_key(r):
    ref = json.loads(r['ref'])
    return (r['law_id'], ref.get('src_key'), r['kind'], ref.get('ext'),
            ref.get('dst_key'), ref.get('para'), ref.get('item'))

seen = {}
for r in rows:
    seen.setdefault(dedup_key(r), []).append(r)
cases = list(seen.values())
print('candidate-real rows:', len(rows), 'unique cases:', len(cases))

def stratum(r):
    ref = json.loads(r['ref'])
    lid = r['law_id']
    typ = lid[3:5] if len(lid) > 4 else '??'
    return (r['kind'], typ)

from collections import defaultdict
strata = defaultdict(list)
for c in cases:
    strata[stratum(c[0])].append(c)
sample = []
per = max(1, 200 // max(1, len(strata)))
for k, v in sorted(strata.items()):
    random.shuffle(v)
    sample.extend(v[:per])
used = {id(c) for c in sample}
rest = [c for c in cases if id(c) not in used]
random.shuffle(rest)
sample.extend(rest[:max(0, 200 - len(sample))])
random.shuffle(sample)
sample = sample[:200]
print('sampled:', len(sample), 'strata:', len(strata))

_parse_cache = {}
def get_law(law_id):
    if law_id not in _parse_cache:
        p = ROOT / 'data' / 'corpus' / f'{law_id}.json'
        _parse_cache[law_id] = parse_law(json.load(open(p))) if p.exists() else None
    return _parse_cache[law_id]

def find_article(law, key_tuple, namespace):
    pools = []
    if namespace == 'suppl':
        for s in law.supplements:
            pools.extend(s.articles)
    else:
        pools = law.main_articles
    for a in pools:
        if tuple(a.key) == tuple(key_tuple):
            return a
    return None

def neighbor_keys(law, dst_tuple):
    keys = sorted(tuple(k) for k in law.article_keys)
    near = [k for k in keys if abs(k[0] - dst_tuple[0]) <= 2]
    return near[:14]

packets = []
for i, group in enumerate(sample, 1):
    r = group[0]
    ref = json.loads(r['ref'])
    src_law = get_law(r['law_id'])
    src_text = ''
    if src_law is not None:
        art = find_article(src_law, ref.get('src_path') or [ref.get('src', 0)], ref.get('src_namespace', 'main'))
        if art is not None:
            for para in art.paragraphs:
                if para.num == (ref.get('para_src') or 1):
                    src_text = para.text[:600]
                    break
            if not src_text and art.paragraphs:
                src_text = art.paragraphs[0].text[:600]
    target = {'resolved': False}
    if r['kind'] == 'external-bad':
        ext = ref.get('ext')
        tid = title2id.get(ext)
        target['ext_name'] = ext
        target['law_id'] = tid
        if tid:
            tl = get_law(tid)
            if tl is not None:
                target['resolved'] = True
                target['title'] = tl.title
                dst = ref.get('dst_path') or [ref.get('dst', 0)]
                ta = find_article(tl, dst, ref.get('dst_namespace', 'main'))
                target['article_exists'] = ta is not None
                if ta is not None:
                    target['para_count'] = len(ta.paragraphs)
                    target['item_counts'] = ta.item_counts
                target['neighbor_articles'] = [list(k) for k in neighbor_keys(tl, tuple(dst))]
    else:
        if src_law is not None:
            target['resolved'] = True
            target['title'] = src_law.title
            target['law_id'] = r['law_id']
            dst = ref.get('dst_path') or [ref.get('dst', 0)]
            ta = find_article(src_law, dst, ref.get('dst_namespace', 'main'))
            target['article_exists'] = ta is not None
            if ta is not None:
                target['para_count'] = len(ta.paragraphs)
                target['item_counts'] = ta.item_counts
            target['neighbor_articles'] = [list(k) for k in neighbor_keys(src_law, tuple(dst))]
    packets.append({
        'id': f'P{i:03d}', 'multiplicity': len(group),
        'src_law': r['law'], 'src_law_id': r['law_id'],
        'src_loc': {'src_key': ref.get('src_key'), 'para_src': ref.get('para_src'),
                    'namespace': ref.get('src_namespace', 'main')},
        'src_text': src_text, 'ctx': ref.get('ctx', ''),
        'kind': r['kind'],
        'ref': {'dst_key': ref.get('dst_key'), 'para': ref.get('para'),
                'item': ref.get('item'), 'ext': ref.get('ext'),
                'dst_namespace': ref.get('dst_namespace', 'main'),
                'ref_kind': ref.get('kind')},
        'target': target,
    })

OUT.mkdir(parents=True, exist_ok=True)
with open(OUT / 'packets.jsonl', 'w') as f:
    for p in packets:
        f.write(json.dumps(p, ensure_ascii=False) + '\n')

def fmt_key(k):
    if not k: return '?'
    return '第' + '条'.join(str(x) for x in k) + '条' if False else str(k)

for b in range(5):
    chunk = packets[b * 40:(b + 1) * 40]
    if not chunk: break
    lines = [f'# Reading pilot batch {b + 1}', '',
             'rubric は consult/READING-PILOT.md に従うこと。', '']
    for p in chunk:
        t = p['target']
        lines.append(f"## {p['id']} ({p['kind']}, 同一case {p['multiplicity']} rows)")
        lines.append(f"- 引用元: {p['src_law']} ({p['src_law_id']}) {p['src_loc']}")
        lines.append(f"- 引用文の文脈: {p['ctx']}")
        if p['src_text']:
            lines.append(f"- 引用元テキスト: {p['src_text']}")
        lines.append(f"- 参照: dst={p['ref']['dst_key']} para={p['ref']['para']} item={p['ref']['item']} ext={p['ref']['ext']} dst_namespace={p['ref']['dst_namespace']}")
        if t.get('resolved'):
            lines.append(f"- 対象法令: {t.get('title')} ({t.get('law_id')}) 条の存在={t.get('article_exists')} para数={t.get('para_count')} item数={t.get('item_counts')} 近傍の条={t.get('neighbor_articles')}")
        else:
            lines.append(f"- 対象法令: 名前から一意に特定できず (ext={t.get('ext_name')})")
        lines.append('')
    (OUT / f'batch-{b + 1}.md').write_text('\n'.join(lines))
print('packets written:', len(packets))
