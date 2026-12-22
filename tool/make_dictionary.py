"""Makes assets/dict/cedict.txt, the offline dictionary behind the word popup, from CC-CEDICT.

Run from the project folder:  python3 tool/make_dictionary.py [cedict_ts.u8 or .gz] [jieba dict.txt]
Without files it downloads the current CC-CEDICT from mdbg.net and jieba's word list from GitHub.
jieba (MIT licence) tells how often each word is used; the app splits texts into words with that.

One line per entry, sorted by its UTF-8 bytes so the app can search it without unpacking anything
(lib/logic/dictionary.dart):
  simplified <tab> how often it is used (empty if unknown) <tab> traditional (empty if the same) <tab> pinyin with tone marks <tab> meaning/meaning/…
A traditional form that is written differently gets a line pointing to the simplified one:
  traditional <tab> >simplified
"""
import gzip, re, sys, urllib.request

URL = 'https://www.mdbg.net/chinese/export/cedict/cedict_1_0_ts_utf-8_mdbg.txt.gz'
JIEBA = 'https://raw.githubusercontent.com/fxsjy/jieba/master/jieba/dict.txt'
OUT = 'assets/dict/cedict.txt'
MARKS = {'a': 'āáǎà', 'e': 'ēéěè', 'i': 'īíǐì', 'o': 'ōóǒò', 'u': 'ūúǔù', 'ü': 'ǖǘǚǜ',
         'A': 'ĀÁǍÀ', 'E': 'ĒÉĚÈ', 'I': 'ĪÍǏÌ', 'O': 'ŌÓǑÒ', 'U': 'ŪÚǓÙ', 'Ü': 'ǕǗǙǛ', 'm': ['m̄', 'ḿ', 'm̌', 'm̀'],
         'n': ['n̄', 'ń', 'ň', 'ǹ']}


def syllable(s):
    """ni3 -> nǐ, lu:4 -> lǜ, de5 -> de."""
    m = re.fullmatch(r'([A-Za-z:]+)([1-5])', s)
    if not m:
        return s
    t, tone = m[1].replace('u:', 'ü').replace('U:', 'Ü').replace('v', 'ü'), int(m[2])
    if tone == 5:
        return t
    low = t.lower()
    # The mark goes on a or e, on the o of ou, or else on the last vowel.
    i = next((low.index(v) for v in ('a', 'e', 'ou') if v in low), None)
    if i is None:
        vowels = [k for k, c in enumerate(low) if c in 'iouü']
        i = vowels[-1] if vowels else 0
    return t[:i] + MARKS[t[i]][tone - 1] + t[i + 1:] if t[i] in MARKS else t


def pinyin(p, joined=True):
    """Joins the syllables of a word (lǎoshī, nǚ'ér); longer sayings keep their spaces."""
    p = re.sub(r'(?<=[a-zA-Z:][1-5])(?=[A-Za-z])', ' ', p)  # shi2ke4
    parts = [syllable(s) for s in p.split()]
    if not joined or len(parts) > 4 or any(not re.search(r'[A-Za-z]', s) for s in p.split()):
        return re.sub(r' r\b', 'r', re.sub(r' ([,·])', r'\1', ' '.join(parts)))
    out = ''
    for s, raw in zip(parts, p.split()):
        if raw == 'r5':
            out += 'r'
        elif out and s[:1].isupper():
            out += ' ' + s  # Běijīng Dàxué
        elif out and raw[0].lower() in 'aeo':
            out += "'" + s
        else:
            out += s
    return out


def tidy(d):
    """References inside a meaning: 個|个[ge4] -> 个 (gè)."""
    d = re.sub(r'([^\s\[\]|,;()/:]+)\|([^\s\[\]|,;()/:]+)', r'\2', d)
    # Two readings in one reference, as in [yi1mo2-yi1yang4].
    read = lambda m: ' (' + '-'.join(pinyin(x) for x in m[1].split('-')) + ')'
    return re.sub(r' *\[([^\]]+)\]', read, d).replace('\t', ' ').strip()


def main():
    def get(arg, url):
        return open(sys.argv[arg], 'rb').read() if len(sys.argv) > arg else urllib.request.urlopen(url, timeout=60).read()

    raw = get(1, URL)
    used = dict(l.split(' ')[:2] for l in get(2, JIEBA).decode('utf-8').splitlines() if l)
    text = (gzip.decompress(raw) if raw[:2] == b'\x1f\x8b' else raw).decode('utf-8')
    date = re.search(r'#! date=(\S+)', text)[1][:10]
    lines, point = set(), set()
    for l in text.splitlines():
        m = re.fullmatch(r'(\S+) (\S+) \[([^\]]*)\] /(.*)/', l.strip())
        if not m or l.startswith('#'):
            continue
        trad, simp, py, defs = m.groups()
        defs = '/'.join(t for t in (tidy(d) for d in defs.split('/')) if t)
        lines.add(f"{simp}\t{used.get(simp, '')}\t{trad if trad != simp else ''}\t{pinyin(py)}\t{defs}")
        if trad != simp:
            point.add(f'{trad}\t>{simp}')
    out = sorted(l.encode() for l in lines | point)
    head = f'# CC-CEDICT {date}, https://cc-cedict.org, CC BY-SA 4.0. Word frequencies: jieba (MIT). Reformatted by tool/make_dictionary.py.\n'
    with open(OUT, 'wb') as f:
        f.write(head.encode() + b'\n'.join(out) + b'\n')
    print(f'{len(lines)} entries, {len(point)} traditional forms, CC-CEDICT {date}')


if __name__ == '__main__':
    main()
