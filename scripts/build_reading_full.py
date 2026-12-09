# Build full reading packets (candidate-real + ambiguous), packet v2.
# v2 fixes from pilot: deleted flag, target-law coverage stats, wider
# source context, supplement existence, index-based neighbor keys.
import csv, json, sys
from pathlib import Path
from collections import defaultdict
sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'src'))
from jp_law_lean.parse import parse_law

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / 'consult' / 'reading-full'

title2id = {}
for p in (ROOT / 'results' / 'per-law').glob('*.json'):
    d = json.load(open(p))
    title2id[d['title']] = d['law_id']

by_label = defaultdict(list)
with open(ROOT / 'results' / 'faults-mechanical-labels.csv') as f:
    for row in csv.DictReader(f):
        if row['mechanical_label'] in ('candidate-real', 'ambiguous'):
            by_label[row['mechanical_label']].append(row)

def dedup_key(r):
    ref = json.loads(r['ref'])
    return (r['law_id'], ref.get('src_key'), r['kind'], ref.get('ext'),
            ref.get('dst_key'), ref.get('para'), ref.get('item'))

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

def neighbors_by_index(law, dst_tuple):
    keys = sorted(tuple(k) for k in law.article_keys)
    if not keys:
        return []
    # position of the first key >= dst
    import bisect
    i = bisect.bisect_left(keys, tuple(dst_tuple))
    lo = max(0, i - 3); hi = min(len(keys), i + 3)
    return [list(k) for k in keys[lo:hi]]

def coverage(law):
    keys = [tuple(k) for k in law.article_keys]
    return {'article_count': len(keys),
            'max_article': max((k[0] for k in keys), default=None),
            'supplement_blocks': len(law.supplements)}

def target_info(dst_law, dst_tuple, namespace):
    t = {'resolved': True, 'title': dst_law.title, 'law_id': dst_law.law_id}
    t.update(coverage(dst_law))
    art = find_article(dst_law, dst_tuple, namespace)
    if art is not None and art.deleted:
        t['article_exists'] = False
        t['article_deleted_placeholder'] = True
    elif art is not None:
        t['article_exists'] = True
        t['para_count'] = len(art.paragraphs)
        t['item_counts'] = art.item_counts
    else:
        t['article_exists'] = False
        # check the other namespace too
        other = 'main' if namespace == 'suppl' else 'suppl'
        art2 = find_article(dst_law, dst_tuple, other)
        if art2 is not None and not art2.deleted:
            t['exists_in_other_namespace'] = other
    t['neighbor_articles'] = neighbors_by_index(dst_law, dst_tuple)
    return t

def build_packet(case_id, group):
    r = group[0]
    ref = json.loads(r['ref'])
    src_law = get_law(r['law_id'])
    src_text = ''
    if src_law is not None:
        art = find_article(src_law, ref.get('src_path') or [ref.get('src', 0)], ref.get('src_namespace', 'main'))
        if art is not None:
            paras = {p.num: p.text for p in art.paragraphs}
            main_para = paras.get(ref.get('para_src') or 1, '')
            if (ref.get('para_src') or 1) != 1 and 1 in paras:
                src_text = ('[第1項] ' + paras[1][:500] + ' [対象項] ' + main_para[:1000])
            else:
                src_text = main_para[:1500]
    target = {'resolved': False}
    dst = ref.get('dst_path') or [ref.get('dst', 0)]
    if r['kind'] == 'external-bad':
        ext = ref.get('ext')
        target['ext_name'] = ext
        tid = title2id.get(ext)
        target['law_id'] = tid
        if tid:
            tl = get_law(tid)
            if tl is not None:
                target = target_info(tl, dst, ref.get('dst_namespace', 'main'))
                target['ext_name'] = ext
    else:
        if src_law is not None:
            target = target_info(src_law, dst, ref.get('dst_namespace', 'main'))
    return {
        'id': case_id, 'multiplicity': len(group),
        'src_law': r['law'], 'src_law_id': r['law_id'],
        'src_loc': {'src_key': ref.get('src_key'), 'para_src': ref.get('para_src'),
                    'namespace': ref.get('src_namespace', 'main')},
        'src_text': src_text, 'ctx': ref.get('ctx', ''),
        'kind': r['kind'], 'label': r['mechanical_label'],
        'label_reason': r['label_reason'],
        'ref': {'dst_key': ref.get('dst_key'), 'para': ref.get('para'),
                'item': ref.get('item'), 'ext': ref.get('ext'),
                'dst_namespace': ref.get('dst_namespace', 'main'),
                'ref_kind': ref.get('kind')},
        'target': target,
    }

def fmt_packet_md(p):
    t = p['target']
    lines = [f"## {p['id']} ({p['kind']}/{p['label']}, 同一case {p['multiplicity']} rows, reason={p['label_reason']})",
             f"- 引用元: {p['src_law']} ({p['src_law_id']}) {p['src_loc']}",
             f"- 引用文の文脈: {p['ctx']}"]
    if p['src_text']:
        lines.append(f"- 引用元テキスト: {p['src_text']}")
    lines.append(f"- 参照: dst={p['ref']['dst_key']} para={p['ref']['para']} item={p['ref']['item']} ext={p['ref']['ext']} dst_namespace={p['ref']['dst_namespace']}")
    if t.get('resolved'):
        lines.append(f"- 対象法令: {t.get('title')} ({t.get('law_id')}) 収録条数={t.get('article_count')} 最大条番号={t.get('max_article')} 附則block数={t.get('supplement_blocks')} 条の存在={t.get('article_exists')} 削除placeholder={t.get('article_deleted_placeholder', False)} 他namespace存在={t.get('exists_in_other_namespace')} para数={t.get('para_count')} item数={t.get('item_counts')} 近傍の条={t.get('neighbor_articles')}")
    else:
        lines.append(f"- 対象法令: 名前から一意に特定できず (ext={t.get('ext_name')})")
    lines.append('')
    return lines

OUT.mkdir(parents=True, exist_ok=True)
manifest = {'batches': []}
for label, prefix in (('candidate-real', 'cr'), ('ambiguous', 'amb')):
    seen = {}
    for r in by_label[label]:
        seen.setdefault(dedup_key(r), []).append(r)
    cases = list(seen.values())
    packets = []
    for i, g in enumerate(cases, 1):
        packets.append(build_packet(f'{prefix.upper()}{i:04d}', g))
    with open(OUT / f'packets-{prefix}.jsonl', 'w') as f:
        for p in packets:
            f.write(json.dumps(p, ensure_ascii=False) + '\n')
    nb = (len(packets) + 39) // 40
    for b in range(nb):
        chunk = packets[b * 40:(b + 1) * 40]
        bid = f'{prefix}-{b + 1:03d}'
        lines = [f'# Reading full batch {bid} ({label})', '',
                 'rubric は consult/READING-PILOT.md + consult/READING-FULL.md に従うこと。', '']
        for p in chunk:
            lines.extend(fmt_packet_md(p))
        (OUT / f'batch-{bid}.md').write_text('\n'.join(lines))
        manifest['batches'].append({'id': bid, 'label': label, 'cases': len(chunk)})
    print(label, 'rows', len(by_label[label]), 'cases', len(packets), 'batches', nb)
(OUT / 'manifest.json').write_text(json.dumps(manifest, ensure_ascii=False, indent=1))
print('total batches:', len(manifest['batches']))
