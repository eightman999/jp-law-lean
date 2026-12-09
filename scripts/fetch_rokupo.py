# 六法の法令JSONを e-Gov 法令API v2 から取得し、外部参照照合用の構造JSONを作る
import json, pathlib, sys, urllib.request
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent / 'src'))
from jp_law_lean.parse import parse_law

LAWS = {
    'kenpo': '321CONSTITUTION',
    'minpo': '129AC0000000089',
    'shoho': '132AC0000000048',
    'keiho': '140AC0000000045',
    'minso': '408AC0000000109',
    'keiso': '323AC0000000131',
}
BASE = pathlib.Path(__file__).resolve().parent.parent / 'data' / 'rokupo'

def main():
    BASE.mkdir(parents=True, exist_ok=True)
    for name, law_id in LAWS.items():
        path = BASE / f'{name}.json'
        if not path.exists():
            with urllib.request.urlopen(f'https://laws.e-gov.go.jp/api/2/law_data/{law_id}', timeout=120) as r:
                path.write_bytes(r.read())
        data = json.loads(path.read_text(encoding='utf-8'))
        law = parse_law(data)
        out = {
            'law_id': data['law_info']['law_id'],
            'title': data['revision_info']['law_title'],
            'law_num': data['law_info']['law_num'],
            'articles': [
                {'num': a.raw_num, 'paras': [p.item_count for p in a.paragraphs]}
                for a in law.main_articles
                if not a.deleted
            ],
        }
        (BASE / f'external-{name}.json').write_text(json.dumps(out, ensure_ascii=False, indent=1), encoding='utf-8')
        print(name, out['title'], 'main articles', len(out['articles']))

if __name__ == '__main__':
    main()
