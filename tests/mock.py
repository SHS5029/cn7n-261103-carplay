#!/usr/bin/env python3
"""가짜 CN7N 261103 차를 만든다: HMG-API 1.1.0 릴리스의 지도 전부 + 차가 스스로 만든 지도(실차 354개 지점).
사용: mock.py car <root> <HMG-API 1.1.0> <실차 report> [md5를 바꿀 순정 파일]
      mock.py mapcar <root> <HMG-API 1.1.0> <실차 report> --write|--local   (HMG-API의 map-car 흉내: 순정 odex가 없어 엔진 것은 못 돌림)
"""
import json, os, subprocess, sys

PROD = 'CN7N.KOR.0000.V040.001.261103'


def put(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'w') as f:
        f.write(text)


def local_map(rep, whole):
    mc = rep['map_car']
    if not whole:   # MapProbe.writeLocal: 우리 지도의 missing은 "newer than…"이 아니라서 더할 지점이 없다
        return {'whole': False, 'key': 'x', 'files': {}, 'points': {}, 'failed': {}, 'skipped': {}}
    return {'whole': True, 'make': 'hyundai', 'model': 'cn7n', 'name': 'CN7N', 'region': 'kor', 'firmware': '261103', 'product': PROD,
            'products': ['CN7N.KOR.'], 'status': 'probed', 'verified': None, 'files': mc['files'], 'apps': sorted(mc['app_files']),
            'app_files': mc['app_files'], 'missing': mc['not_found'], 'by_reference': mc['by_reference'], 'points': mc['points']}


cmd, root, v1, report = sys.argv[1:5]
rep = json.load(open(report))
hd = root + '/data/hmgapi'
if cmd == 'car':
    odd = sys.argv[5] if len(sys.argv) > 5 else None
    put(root + '/props.txt', 'ro.build.product=%s\nro.board.platform=tcc803x\npersist.kp.wifi_dongle=1\n' % PROD)
    subprocess.check_call([sys.executable, '-I', v1 + '/tools/maplib.py', 'expand', hd + '/maps', v1 + '/maps'])
    ids = []
    for f in sorted(os.listdir(v1 + '/core/hookpoints')):
        if f.endswith('.json'):
            ids += [p['id'] for p in json.load(open(v1 + '/core/hookpoints/' + f))['points']]
    put(hd + '/maps/points.txt', '\n'.join(ids) + '\n')
    put(root + '/system/onebin/cn7n_kr/featurexml.cfg', '/system/etc/permissions/handheld_core_hardware.xml\n')
    put(hd + '/installed.txt', 'version 1.1.0\nbuild 03e6f25 2026-11-28\n')
    for d in ('state', 'mods', 'settings', 'public'):
        os.makedirs(hd + '/' + d, exist_ok=True)
    put(hd + '/state/local-map.json', json.dumps(local_map(rep, True)))
    put(hd + '/state/map-check.json', json.dumps({'folder': 'local', 'files': rep['map_car']['files'], 'ok': True}))
    cache = {}
    for f, m in rep['map_car']['files'].items():
        if f == odd:
            m = '0' * 32
        p = root + f
        put(p, 'MOCKMD5 %s\n' % m)
        os.utime(p, (1700000000, 1700000000))
        cache[f] = {'key': '%d %d' % (os.path.getsize(p), 1700000000000), 'md5': m}
    put(hd + '/state/md5-cache.json', json.dumps(cache))
elif cmd == 'mapcar':
    shipped = os.path.isfile(hd + '/maps/hyundai/cn7n/kor/261103/car.json')
    if sys.argv[5] == '--write' and shipped:
        print('not written: HMG-API has a map for this car (hyundai/cn7n/kor/261103)')
    elif sys.argv[5] == '--write':
        put(hd + '/state/local-map.json', json.dumps(local_map(rep, True)))
        print("written: /data/hmgapi/state/local-map.json (this car's own map, status probed)")
    elif shipped:
        put(hd + '/state/local-map.json', json.dumps(local_map(rep, False)))
        print("local: 0 point(s) HMG-API's map lacks")
