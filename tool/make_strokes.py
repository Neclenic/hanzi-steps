"""Adds stroke data for characters the app needs to assets/strokes/strokes.json.

Run from the project folder:  python3 tool/make_strokes.py [file or folder ...]
With no arguments it scans lib/data/geography/. Every Chinese character in the scanned Dart files
that has no stroke data yet is added, so it can be written in the handwriting box.

The data comes from Make Me a Hanzi (github.com/skishore/makemeahanzi, Arphic Public License,
see assets/licences/ARPHICPL.TXT), the same source as the existing entries, in the same format:
{"s": stroke outlines as SVG paths, "m": stroke centre lines}.
"""
import json, os, re, sys, urllib.request

SOURCE = 'https://raw.githubusercontent.com/skishore/makemeahanzi/master/graphics.txt'
CACHE = os.path.join(os.path.dirname(__file__), '.natural_earth', 'graphics.txt')
OUT = 'assets/strokes/strokes.json'


def wanted(paths):
    chars = set()
    for root in paths:
        files = [root] if os.path.isfile(root) else [
            os.path.join(d, f) for d, _, fs in os.walk(root) for f in fs if f.endswith('.dart')]
        for f in files:
            chars |= set(re.findall(r'[\u4e00-\u9fff]', open(f, encoding='utf-8').read()))
    return chars


def main():
    paths = sys.argv[1:] or ['lib/data/geography']
    with open(OUT, encoding='utf-8') as f:
        data = json.load(f)
    need = sorted(c for c in wanted(paths) if c not in data)
    if not need:
        print('every character already has stroke data')
        return
    if not os.path.exists(CACHE):
        os.makedirs(os.path.dirname(CACHE), exist_ok=True)
        print('downloading Make Me a Hanzi graphics.txt', flush=True)
        urllib.request.urlretrieve(SOURCE, CACHE)
    source = {}
    with open(CACHE, encoding='utf-8') as f:
        for line in f:
            d = json.loads(line)
            source[d['character']] = d
    missing = [c for c in need if c not in source]
    for c in need:
        if c in source:
            data[c] = {'s': source[c]['strokes'], 'm': source[c]['medians']}
    with open(OUT, 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, separators=(',', ':'))
    print(f'added {len(need) - len(missing)} characters; {len(data)} in total')
    if missing:
        print('no stroke data in Make Me a Hanzi for:', ''.join(missing))


if __name__ == '__main__':
    main()
