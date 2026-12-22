"""Makes assets/dict/components.txt: what each character is built from.

    python3 tool/make_components.py [dictionary.txt]

The data is dictionary.txt of Make Me a Hanzi (https://github.com/skishore/makemeahanzi), which comes
from Unihan and CJKlib and is under the GNU Lesser General Public License, version 3 or later. The
file made here stays under that licence (assets/licences/LGPL-3.txt). Without a path it is downloaded.

One line per character, sorted, with tabs between: the character, how its parts are arranged
(⿰女马: 女 on the left, 马 on the right), the kind (s: a sound part and a meaning part, i: an idea put
together from its parts, p: a picture), the meaning part, the sound part, a hint, and for parts that
are not words themselves, what they mean.
"""
import json, os, sys, urllib.request

URL = 'https://raw.githubusercontent.com/skishore/makemeahanzi/master/dictionary.txt'
OUT = 'assets/dict/components.txt'
KINDS = {'pictophonetic': 's', 'ideographic': 'i', 'pictographic': 'p'}

if len(sys.argv) > 1:
    raw = open(sys.argv[1], encoding='utf-8').read()
else:
    raw = urllib.request.urlopen(URL, timeout=60).read().decode('utf-8')
words = {l.split('\t')[0] for l in open('assets/dict/cedict.txt', encoding='utf-8')}

clean = lambda s: ' '.join((s or '').replace('\t', ' ').split())
rows = []
for line in raw.splitlines():
    if not line.strip():
        continue
    d = json.loads(line)
    c, e = d['character'], d.get('etymology') or {}
    if len(c) != 1:
        continue
    row = [c, d.get('decomposition', '？'), KINDS.get(e.get('type'), ''), clean(e.get('semantic')), clean(e.get('phonetic')),
           clean(e.get('hint')), '' if c in words else clean(d.get('definition'))]
    rows.append('\t'.join(row).rstrip('\t'))
rows.sort()
os.makedirs(os.path.dirname(OUT), exist_ok=True)
open(OUT, 'w', encoding='utf-8', newline='\n').write('\n'.join(rows) + '\n')
print(len(rows), 'characters,', os.path.getsize(OUT) // 1024, 'KB')
