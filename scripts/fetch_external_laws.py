# 六法が参照する六法以外の法令の構造JSONを e-Gov 法令API v2 から取得する
import json, pathlib, sys, urllib.parse, urllib.request
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent / 'src'))
from jp_law_lean.parse import parse_law

TITLES = [
    '組織的な犯罪の処罰及び犯罪収益の規制等に関する法律',
    '保険法',
    '出入国管理及び難民認定法',
    '民事執行法',
    '国の利害に関係のある訴訟についての法務大臣の権限等に関する法律',
    '児童福祉法',
    '児童買春、児童ポルノに係る行為等の規制及び処罰並びに児童の保護等に関する法律',
    '性的な姿態を撮影する行為等の処罰及び押収物に記録された性的な姿態の影像に係る電磁的記録の消去等に関する法律',
    '検察審査会法',
    '民間事業者による信書の送達に関する法律',
    '自動車の運転により人を死傷させる行為等の処罰に関する法律',
    '非訟事件手続法',
    '借地借家法',
    '公証人法',
    '不正競争防止法',
    '公文書等の管理に関する法律',
    '無差別大量殺人行為を行った団体の規制に関する法律',
    '仲裁法',
    '電子記録債権法',
    '裁判外紛争解決手続の利用の促進に関する法律',
    '地方自治法',
    '航空法',
    '会社法',
    '知的財産基本法',
    '家畜遺伝資源に係る不正競争の防止に関する法律',
    '社債、株式等の振替に関する法律',
    '刑事確定訴訟記録法',
    '刑事補償法',
    '盗犯等の防止及び処分に関する法律',
    '破壊活動防止法',
    '暴力団員による不当な行為の防止等に関する法律',
    '公職選挙法',
]
ALIASES = {
    '組織的な犯罪の処罰及び犯罪収益の規制等に関する法律': ['組織的犯罪処罰法'],
    '出入国管理及び難民認定法': ['入管法'],
    '児童買春、児童ポルノに係る行為等の規制及び処罰並びに児童の保護等に関する法律': ['児童ポルノに係る行為等の規制及び処罰並びに児童の保護等に関する法律'],
    '社債、株式等の振替に関する法律': ['株式等の振替に関する法律'],
}
BASE = pathlib.Path(__file__).resolve().parent.parent / 'data' / 'rokupo'

def find_law_id(title):
    q = urllib.parse.quote(title)
    with urllib.request.urlopen(f'https://laws.e-gov.go.jp/api/2/laws?law_title={q}', timeout=60) as r:
        d = json.load(r)
    for law in d['laws']:
        ri = law['revision_info']
        if ri['law_title'] == title and ri['current_revision_status'] == 'CurrentEnforced':
            return law['law_info']['law_id']
    return None

def main():
    for title in TITLES:
        law_id = find_law_id(title)
        if not law_id:
            print('NOT FOUND:', title)
            continue
        out_path = BASE / f'external-{law_id}.json'
        if out_path.exists():
            print('exists:', title)
            continue
        with urllib.request.urlopen(f'https://laws.e-gov.go.jp/api/2/law_data/{law_id}', timeout=120) as r:
            data = json.loads(r.read())
        law = parse_law(data)
        out = {
            'law_id': law_id,
            'title': title,
            'law_num': data['law_info']['law_num'],
            'aliases': ALIASES.get(title, []),
            'articles': [
                {'num': a.raw_num, 'paras': [p.item_count for p in a.paragraphs]}
                for a in law.main_articles
                if not a.deleted
            ],
        }
        out_path.write_text(json.dumps(out, ensure_ascii=False, indent=1), encoding='utf-8')
        print('fetched:', title, law_id, 'articles', len(out['articles']))

if __name__ == '__main__':
    main()
