import json, re, collections, pathlib
root_dir=pathlib.Path('/home/hatch/workspace/jp-law-lean-pilot')
exec(open(root_dir/'analyze.py').read().split("print('articles total'")[0])
# rebuild articles with item counts per paragraph
articles2=[]
def text_of2(node):
    return text_of(node)
def walk2(node, in_suppl=False):
    if not isinstance(node,dict): return
    tag=node.get('tag')
    if tag=='SupplProvision': in_suppl=True
    if tag=='Article':
        paras=[]
        for p in node.get('children',[]):
            if isinstance(p,dict) and p.get('tag')=='Paragraph':
                items=[c for c in p.get('children',[]) if isinstance(c,dict) and c.get('tag')=='Item']
                paras.append({'text':text_of(p),'items':len(items)})
        articles2.append({'kind':'suppl' if in_suppl else 'main','num_raw':node.get('attr',{}).get('Num',''),'paras':paras})
        return
    for c in node.get('children',[]): walk2(c,in_suppl)
walk2(root)
main=[a for a in articles2 if a['kind']=='main']
main_nums=sorted(int(a['num_raw']) for a in main)
para_count={int(a['num_raw']): len(a['paras']) for a in main}
item_count={}
for a in main:
    n=int(a['num_raw'])
    for i,p in enumerate(a['paras'],1): item_count[(n,i)]=p['items']

pat=re.compile(r'第([一二三四五六七八九十百〇]+)条(?:第([一二三四五六七八九十百〇]+)項)?(?:第([一二三四五六七八九十百〇]+)号)?')
lawcite=re.compile(r'([一-龥ァ-ヶー]{1,30}法)(?:（[^）]*法律第[^）]*号）)?第')
refs=[]; externals=[]
for a in main:
    src=int(a['num_raw'])
    for pi,p in enumerate(a['paras'],1):
        ptext=p['text']
        # sentence split keeping delimiters positions: simple split by 。
        sentences=re.split(r'。', ptext)
        for sent in sentences:
            # external law names mentioned in this sentence
            ext_names=[m.group(1) for m in lawcite.finditer(sent)]
            # also bare citation with parenthetical num (art38 type)
            cite2=re.search(r'([一-龥ァ-ヶー]{1,30}法)（[^）]*法律第[^）]*号）', sent)
            for m in pat.finditer(sent):
                dst=kanji_num(m.group(1)); para=kanji_num(m.group(2)) if m.group(2) else 0; item=kanji_num(m.group(3)) if m.group(3) else 0
                before=sent[:m.start()]
                is_ext=False; ext_name=None
                mm=re.search(r'([一-龥ァ-ヶー]{1,30}法)$', before[-30:]) if False else None
                # bare: law name immediately before this reference
                mb=re.search(r'([一-龥]{1,20}法)$', before)
                if mb and mb.group(1) not in ('この法律','法律'):
                    is_ext=True; ext_name=mb.group(1)
                elif cite2 and m.start()>cite2.start():
                    is_ext=True; ext_name=cite2.group(1)
                rec={'src':src,'para_src':pi,'dst':dst,'para':para,'item':item,'ext':ext_name,'ctx':sent[max(0,m.start()-20):m.end()+5]}
                (externals if is_ext else refs).append(rec)
            for m in re.finditer(r'前条(?:第([一二三四五六七八九十百〇]+)項)?', sent):
                refs.append({'src':src,'para_src':pi,'dst':src-1,'para':kanji_num(m.group(1)) if m.group(1) else 0,'item':0,'ext':None,'ctx':'前条'})
print('main articles', len(main), 'internal refs', len(refs), 'external refs', len(externals))
for e in externals: print('EXT', e)
bad=[r for r in refs if r['dst'] not in main_nums]
badp=[r for r in refs if r['para'] and (r['dst'] not in para_count or r['para']>para_count[r['dst']])]
badi=[r for r in refs if r['item'] and r['para'] and item_count.get((r['dst'],r['para']),0)<r['item']]
print('dangling article', bad); print('dangling para', badp); print('dangling item', badi)
json.dump({'refs':refs,'externals':externals,'para_count':para_count,'item_count':{f'{k[0]}-{k[1]}':v for k,v in item_count.items()}}, open(root_dir/'data/refs.json','w'), ensure_ascii=False, indent=1)

# Generate Lean
lines=[]
lines.append('set_option maxRecDepth 10000')
lines.append('-- 電子署名法 (平成十二年法律第百二号) 本則の参照構造 - 自動生成')
lines.append('-- Source: e-Gov law API v2, law_id 412AC0000000102, revision 412AC0000000102_20250601_504AC0000000068')
lines.append('')
lines.append('structure Ref where')
lines.append('  src : Nat')
lines.append('  srcPara : Nat')
lines.append('  dst : Nat')
lines.append('  dstPara : Nat  -- 0 = 項の指定なし')
lines.append('  deriving Repr, DecidableEq')
lines.append('')
lines.append('def articles : List Nat := [' + ', '.join(str(n) for n in main_nums) + ']')
lines.append('')
lines.append('def paraCounts : List (Nat × Nat) := [' + ', '.join(f'({n}, {para_count[n]})' for n in main_nums) + ']')
lines.append('')
lines.append('def refs : List Ref := [')
for r in refs:
    lines.append(f'  {{ src := {r["src"]}, srcPara := {r["para_src"]}, dst := {r["dst"]}, dstPara := {r["para"]} }},')
lines.append(']')
lines.append('')
lines.append('def refOk (r : Ref) : Bool :=')
lines.append('  articles.contains r.dst &&')
lines.append('    (r.dstPara == 0 || match paraCounts.lookup r.dst with | some c => r.dstPara <= c | none => false)')
lines.append('')
lines.append('def allRefsOk : Bool := refs.all refOk')
lines.append('')
lines.append('theorem all_refs_ok : allRefsOk = true := by native_decide')
lines.append(f'theorem refs_count : refs.length = {len(refs)} := by native_decide')
lines.append(f'theorem articles_count : articles.length = {len(main_nums)} := by native_decide')
lines.append('')
lines.append('-- 個別の参照も証明できる例: 第38条の外部参照を除いた内部参照')
lines.append('example : Ref.mk 6 1 4 1 ∈ refs := by native_decide')
(root_dir/'DenshiShomei.lean').write_text('\n'.join(lines)+'\n', encoding='utf-8')
print('Lean written, refs', len(refs))
