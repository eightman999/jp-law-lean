"""Aggregate Phase 4 classification counters from per-law reports."""
import json
from collections import Counter
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]

def main():
    agg=Counter(); reasons=Counter(); resolutions=Counter(); exists=Counter(); markers=Counter(); supplement_laws=0; versioned_laws=0
    by_law={}
    for path in sorted((ROOT/'results'/'per-law').glob('*.json')):
        r=json.loads(path.read_text(encoding='utf-8'))
        c=r.get('counts',{})
        for key in ['supplement_refs','unchecked_structural_refs','versioned_outdated_refs']:
            agg[key]+=c.get(key,0)
        checked=len(r.get('supplement_refs',[]))
        agg['supplement_checked_rows']+=checked
        agg['supplement_checked_valid']+=sum(1 for x in r.get('supplement_refs',[]) if x.get('exists') is True)
        agg['supplement_checked_invalid']+=sum(1 for x in r.get('supplement_refs',[]) if x.get('exists') is False)
        for x in r.get('supplement_refs',[]):
            resolutions[str(x.get('suppl_resolution'))]+=1; exists[str(x.get('exists'))]+=1
        for x in r.get('unchecked_structural_refs',[]): reasons[str(x.get('unchecked_reason'))]+=1
        for x in r.get('versioned_refs',[]): markers[str(x.get('versioned_marker'))]+=1
        if c.get('supplement_refs',0): supplement_laws+=1
        if c.get('versioned_outdated_refs',0): versioned_laws+=1
        by_law[r['law_id']]={'title':r['title'],'counts':c,'faults':r['dangling']['count']+r['relative_dangling']['count']+len(r['external_bad'])}
    out={'totals':dict(agg),'unchecked_reasons':dict(reasons),'supplement_resolutions':dict(resolutions),'supplement_exists':dict(exists),'versioned_markers':dict(markers),'laws_with_supplement_refs':supplement_laws,'laws_with_versioned_refs':versioned_laws,'by_law':by_law}
    (ROOT/'consult'/'phase4-aggregate.json').write_text(json.dumps(out,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    print(json.dumps({k:out[k] for k in ['totals','unchecked_reasons','supplement_resolutions','supplement_exists','versioned_markers']},ensure_ascii=False,indent=2))
if __name__=='__main__': main()
