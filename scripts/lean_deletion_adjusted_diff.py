import json,sys
sys.path.insert(0,'src');sys.path.insert(0,'.')
from jp_law_lean.parse import parse_law
from scripts.golden_diff import CASES
from scripts.lean_golden_diff import generate_current,parse_new_lean

def read(p):return json.load(open(p))
golden=read('consult/lean-golden-phase2-articleid.json')['files']
file_names={
 'denshi':'DenshiShomei.lean','kenpo':'lean/Kenpo.lean','minpo':'lean/Minpo.lean','shoho':'lean/Shoho.lean','keiho':'lean/Keiho.lean','minso':'lean/Minso.lean','keiso':'lean/Keiso.lean','kaishaho-seirei':'lean/KaishahoSeirei.lean','kaishaho-kisoku':'lean/KaishahoKisoku.lean'}
legacy=json.load(open('consult/lean-golden-diff-phase3-legacy-numbering-final.json'))
out={}
for case in CASES:
 n=case['name'];fn=file_names[n]
 st=parse_law(read(case['law']))
 deleted={tuple(a.key) for a in st.main_articles if a.deleted}
 cur=parse_new_lean(generate_current(case,legacy_numbering=True))
 before=golden[fn]
 def filt_table(entries,kind):
  if kind=='articles':return [x for x in entries if tuple(x) not in deleted]
  return [x for x in entries if tuple(x['article']) not in deleted]
 tables={}
 ok=True
 for group,names in [('article_tables',['articles']),('para_tables',['paraCounts']),('item_tables',['itemCounts'])]:
  for name in names:
   b=filt_table(before[group].get(name,[]),'articles' if group=='article_tables' else 'counts')
   a=filt_table(cur[group].get(name,[]),'articles' if group=='article_tables' else 'counts')
   tables[name]={'exact_after_removing_deleted':b==a,'filtered_before_entries':len(b),'filtered_after_entries':len(a),'deleted_entries_removed':len(before[group].get(name,[]))-len(b)}
   ok = ok and b==a
 refs=legacy[n]['summary']
 out[n]={
  'deleted_main_articles':len(deleted),
  'main_structure_exact_after_removing_deleted':ok,
  'tables':tables,
  'ref_lists_exact':refs['ref_lists_exact'],
  'ref_lists':refs['ref_lists'],
 }
open('consult/lean-golden-diff-phase3-deletion-adjusted.json','w').write(json.dumps(out,ensure_ascii=False,indent=1)+'\n')
print(json.dumps({k:{'structure':v['main_structure_exact_after_removing_deleted'],'refs':f"{v['ref_lists_exact']}/{v['ref_lists']}",'deleted':v['deleted_main_articles']} for k,v in out.items()},ensure_ascii=False,indent=1))
