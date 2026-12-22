"""Packs the recordings in assets/voice into a few files that phones download.

Run from the project folder after recording something new:

    python3 tool/make_voice_packs.py             puts new recordings into a new pack, and updates
                                                 assets/voice_packs.json (commit both)
    python3 tool/make_voice_packs.py --out DIR   also writes the packs themselves to DIR
    python3 tool/make_voice_packs.py --check     only checks that everything is up to date

Windows and Mac have the recordings inside the app. Phones would need a download three times as big
for that, so they get them from the "voices" release on GitHub instead. GitHub Actions puts the packs
there (.github/workflows/build.yml). lib/logic/voice_packs.dart downloads and unpacks them.

tool/voice_packs/01.txt, 02.txt … say which recordings go into which pack, in the order they are
downloaded: what a beginner hears first comes first. New recordings get a list of their own, so an
update downloads only those. tool/voice_packs/unused.txt lists recordings that nothing in the app plays
any more (sentences of the old HSK course); phones don't get them.

A pack is: the length of the index (4 bytes, big-endian), the index (one "name size" per line), and
then the recordings one after another, in the same order. Its file name contains the start of its
SHA-256, so a changed pack is a new file, and older versions of the app keep finding theirs.
"""
import argparse, glob, hashlib, json, os, struct, sys

VOICE, LISTS, MANIFEST = 'assets/voice', 'tool/voice_packs', 'assets/voice_packs.json'


def recordings():
    return {os.path.basename(f)[:-4]: os.path.getsize(f) for f in glob.glob(f'{VOICE}/*.mp3')}


def read_lists():
    out = []
    for f in sorted(glob.glob(f'{LISTS}/[0-9]*.txt')):
        out.append((os.path.basename(f)[:-4], open(f, encoding='utf-8').read().split()))
    return out


def build(names):
    data = [open(f'{VOICE}/{n}.mp3', 'rb').read() for n in names]
    index = '\n'.join(f'{n} {len(d)}' for n, d in zip(names, data)).encode()
    return struct.pack('>I', len(index)) + index + b''.join(data)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--out', help='write the packs to this folder')
    ap.add_argument('--check', action='store_true', help='fail if a recording is in no pack, or a pack is out of date')
    args = ap.parse_args()
    have, lists = recordings(), read_lists()
    unused = set(open(f'{LISTS}/unused.txt', encoding='utf-8').read().split())
    new = sorted(set(have) - unused - {n for _, names in lists for n in names})
    if args.check and new:
        sys.exit(f'{len(new)} recordings are in no pack. Run: python3 tool/make_voice_packs.py')
    if new:
        nr = f'{len(lists) + 1:02d}'
        open(f'{LISTS}/{nr}.txt', 'w', encoding='utf-8', newline='\n').write('\n'.join(new) + '\n')
        lists.append((nr, new))
    packs = []
    if args.out:
        os.makedirs(args.out, exist_ok=True)
    for nr, names in lists:
        gone = [n for n in names if n not in have]
        if gone:
            sys.exit(f'{LISTS}/{nr}.txt lists recordings that are not in {VOICE}: {gone[:5]}')
        data = build(names)
        sha = hashlib.sha256(data).hexdigest()
        file = f'voice-{nr}-{sha[:8]}.bin'
        packs.append({'file': file, 'bytes': len(data), 'sha256': sha, 'clips': len(names)})
        if args.out:
            open(f'{args.out}/{file}', 'wb').write(data)
        print(f'{file}  {len(data) / 1e6:5.1f} MB  {len(names):5d} recordings')
    text = json.dumps({'packs': packs}, ensure_ascii=False, indent=1) + '\n'
    if args.check:
        if not os.path.exists(MANIFEST) or open(MANIFEST, encoding='utf-8').read() != text:
            sys.exit(f'{MANIFEST} is out of date. Run: python3 tool/make_voice_packs.py')
        return
    open(MANIFEST, 'w', encoding='utf-8', newline='\n').write(text)


if __name__ == '__main__':
    main()
