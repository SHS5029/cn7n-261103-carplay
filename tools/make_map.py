#!/usr/bin/env python3
"""아반떼 N(CN7N.KOR) 내비 261103용 HMG-API 1.1.0 훅 지도를 만든다.

이름의 출처(둘 다 순정 파일이 이 차와 같은 빌드에서 나옴):
  - 실차: 같은 빌드(NX4) 차가 스스로 만든 지도 354개 지점 (Korea Projection 이슈에 공개된 Car Report)
  - iap2 앱: HMG-API 2.0.0-beta.1의 maps/hyundai/nx4/kor/261103 (PR #610). 1.1.0이 못 찾던 10개 지점
2.0 이름표는 HMG-API의 core/hookpoints-aliases.json으로 1.1.0 id로 바꾼다.

354개는 실차 보고서와 2.0 지도가 완전히 같을 때만 쓴다. 하나라도 다르면 만들지 않는다.
iap2 말고 1.1.0이 못 찾던 29개(버튼 설정·분할화면·우측 화면)는 넣지 않는다: 카플레이에 필요 없고,
261103 차들에서 지금까지 꺼진 채로 확인된 상태를 그대로 둔다.

사용: python3 -I tools/make_map.py <HMG-API 1.1.0> <HMG-API 2.0> <출력 폴더> <실차 car-report.json>...
"""
import json, os, sys

PRODUCT = 'CN7N.KOR.'
ADD_APP = 'iap2'


def read(*p):
    with open(os.path.join(*p), encoding='utf-8') as f:
        return json.load(f)


def main():
    v1, v2, out, reports = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4:]
    if not reports:
        sys.exit(__doc__)
    src = os.path.join(v2, 'maps/hyundai/nx4/kor/261103')
    car2 = read(src, 'car.json')
    alias = read(v2, 'core/hookpoints-aliases.json')
    names = {}
    for app, h in car2['namesets'].items():
        names.update(read(v2, 'maps/names', app, h + '.json')['points'])

    # 1.1.0 목록의 모든 지점을 2.0 이름으로
    catalogue = {}
    for f in sorted(os.listdir(os.path.join(v1, 'core/hookpoints'))):
        if f.endswith('.json'):
            c = read(v1, 'core/hookpoints', f)
            catalogue[c['app']] = c
    ids = [p['id'] for c in catalogue.values() for p in c['points']]
    conv = {}
    for i in ids:
        n = alias.get(i, i)
        if n in names:
            conv[i] = dict(names[n], **({'sig': car2['sig'][n]} if n in car2['sig'] else {}))
    lost = [i for i in ids if i not in conv]
    if lost:
        sys.exit('2.0 지도에 없는 지점: %s' % lost)

    # 실차 보고서와 대조: 같은 빌드인지(순정 파일 md5), 이름이 같은지
    seen = None
    for r in reports:
        c = read(r)
        mc = c['map_car']
        if c['unit']['firmware'] != car2['firmware'] or not c['verify_map']['ok']:
            sys.exit('%s: 261103이 아니거나 차에서 확인되지 않은 보고서' % r)
        for f, m in mc['files'].items():
            if car2['files'].get(f) != m:
                sys.exit('%s: %s md5가 2.0 지도와 다름' % (r, f))
        for i, e in mc['points'].items():
            if conv.get(i) != e:
                sys.exit('%s: %s 이름이 다름\n  차  %s\n  2.0 %s' % (r, i, e, conv.get(i)))
        if seen is not None and (seen['points'] != mc['points'] or seen['not_found'] != mc['not_found'] or seen['files'] != mc['files']):
            sys.exit('%s: 앞 보고서와 다름' % r)
        seen = mc
        print('일치: %s  파일 %d/%d, 지점 %d/%d' % (c['unit']['product'], len(mc['files']), len(mc['files']), len(mc['points']), len(mc['points'])))

    points = dict(seen['points'])
    added = [i for i in ids if i not in points and i.startswith(ADD_APP + '.')]
    for i in added:
        points[i] = conv[i]
    missing = {i: w for i, w in seen['not_found'].items() if i not in points}
    if sorted(list(points) + list(missing)) != sorted(ids):
        sys.exit('1.1.0 목록과 맞지 않음')

    os.makedirs(out)   # 이미 있으면 멈춤(예전 결과와 섞이지 않게)
    apps = sorted(seen['app_files'])
    car = {
        'make': 'hyundai', 'model': 'cn7n', 'name': 'Avante N', 'region': 'kor', 'firmware': car2['firmware'],
        'products': [PRODUCT], 'status': 'mapped', 'verified': None,
        'files': dict(sorted(seen['files'].items())), 'apps': apps, 'app_files': seen['app_files'],
        'by_reference': sorted(set(seen['by_reference']) | set(i for i in added if 'sig' in conv[i])),
        'missing': dict(sorted(missing.items())),
    }
    for a in apps:
        dump({i: points[i] for i in sorted(points) if i.split('.')[0] == a}, os.path.join(out, a + '.json'))
    dump(car, os.path.join(out, 'car.json'))
    print('더한 지점 %d개: %s' % (len(added), ', '.join(added)))
    print('지도: 지점 %d개, 빼 둔 지점 %d개 → %s' % (len(points), len(missing), out))


def dump(obj, path):
    with open(path, 'w', encoding='utf-8') as f:
        json.dump(obj, f, indent=2)
        f.write('\n')


main()
