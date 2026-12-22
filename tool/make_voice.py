"""Makes the natural-voice recordings in assets/voice with Azure neural text-to-speech.

Run from the project folder:  python3 tool/make_voice.py
It finds the Chinese text in lib/ (every all-Chinese string, plus the "all four tones" lines of the
pinyin chart), records each one that has no recording yet, and rewrites assets/voice/index.txt.
Text the app builds while running (a whole story, 一本书, …) is listed by test/spoken_texts.dart:
when test/voice_coverage_test.dart finds some without a recording, it writes them to
build/voice_missing.txt (pass it with --extra) and missing number pieces to build/voice_pieces.txt
(pass it with --pieces). Text listed in tool/voice_pending.txt has been accepted as waiting for a
recording; it is always recorded here and then taken off that list.

It needs network access to <region>.api.cognitive.microsoft.com and <region>.tts.speech.microsoft.com.
Give it your Azure Speech key in the AZURE_SPEECH_KEY environment variable (and the region in
AZURE_SPEECH_REGION if it isn't swedencentral). On Windows, in PowerShell:
    $env:AZURE_SPEECH_KEY = "your key";  python tool/make_voice.py
Without the variable, the key must be added to the requests on the way (e.g. a network secret of a
cloud environment). The key is never stored in the project. ffmpeg must be installed (winget install ffmpeg).

Tone recordings (py-<syllable><tone>.mp3, e.g. py-bei1) say one syllable in one exact tone. They are
recorded with the tone forced, because a character with two readings (背 bēi / bèi) is otherwise read
in its most common one. They are made for every character in the pinyin chart and every tone-drill
syllable in lib/data/hsk1.dart.
"""
import argparse, glob, hashlib, html, os, re, shutil, subprocess, time, unicodedata, urllib.error, urllib.request

REGION = os.environ.get('AZURE_SPEECH_REGION', 'swedencentral')
KEY = os.environ.get('AZURE_SPEECH_KEY')
VOICE = 'zh-CN-XiaoxiaoNeural'
FORMAT = 'audio-24khz-48kbitrate-mono-mp3'
OUT = 'assets/voice'

# Text that is waiting for a recording: the app reads it with the computer's voice until then.
PENDING = 'tool/voice_pending.txt'

CJK = re.compile(r'[一-鿿]')
ONLY_CHINESE = re.compile(r'^[一-鿿　-〿＀-￯‘’“” …·—\-]+$')
# Listening clips (lib/data/listening.dart): speaker A is a woman, B a man.
VOICES = {'A': 'zh-CN-XiaoxiaoNeural', 'B': 'zh-CN-YunxiNeural'}


def clip_name(text):
    """Must match clipName() in lib/logic/speech.dart."""
    return hashlib.sha1(re.sub(r'\s', '', text).encode()).hexdigest()[:12]


def find_texts(extra=None, waiting=False):
    texts = set()
    for f in [] if waiting else glob.glob('lib/**/*.dart', recursive=True):
        if f.endswith('hsk_levels.dart'):
            continue  # word lists, not text to read aloud
        src = open(f, encoding='utf-8').read()
        for m in re.finditer(r"'((?:[^'\\\n]|\\.)*)'|\"((?:[^\"\\\n]|\\.)*)\"", src):
            t = m.group(1) or m.group(2) or ''
            if '$' not in t and CJK.search(t) and ONLY_CHINESE.match(t):
                texts.add(t)
    chart = '' if waiting else open('lib/data/pinyin_chart.dart', encoding='utf-8').read()
    for m in re.finditer(r"^  '(\w+)': \[(.*)\],$", chart, re.M):
        texts.add('，'.join(re.findall(r"\('(.)',", m.group(2))))
    for f in (extra, PENDING):
        if f and os.path.exists(f):
            texts.update(l.strip() for l in open(f, encoding='utf-8') if CJK.search(l))
    return sorted({re.sub(r'\s', '', t) for t in texts})


class Azure:
    def __init__(self):
        self.token, self.at = None, 0

    def _token(self):
        if not self.token or time.time() - self.at > 480:
            req = urllib.request.Request(f'https://{REGION}.api.cognitive.microsoft.com/sts/v1.0/issueToken',
                                         data=b'', method='POST',
                                         headers={'Ocp-Apim-Subscription-Key': KEY} if KEY else {})
            self.token, self.at = urllib.request.urlopen(req, timeout=30).read().decode(), time.time()
        return self.token

    def record(self, text=None, ssml=None):
        ssml = ssml or f"<speak version='1.0' xml:lang='zh-CN'><voice name='{VOICE}'>{html.escape(text)}</voice></speak>"
        for attempt in range(8):
            try:
                req = urllib.request.Request(
                    f'https://{REGION}.tts.speech.microsoft.com/cognitiveservices/v1', data=ssml.encode(),
                    method='POST', headers={'Authorization': 'Bearer ' + self._token(),
                                            'Content-Type': 'application/ssml+xml',
                                            'X-Microsoft-OutputFormat': FORMAT, 'User-Agent': 'hanzi-steps'})
                return urllib.request.urlopen(req, timeout=60).read()
            except urllib.error.HTTPError as e:
                if e.code == 400:
                    raise RuntimeError(f'Azure refused the request (bad SSML?): {e.read()[:300]!r}')
                if e.code == 401:
                    self.token = None
                wait = int(e.headers.get('Retry-After') or 0) or min(60, 2 ** attempt)
                print(f'HTTP {e.code}, waiting {wait}s', flush=True)
                time.sleep(wait)
            except OSError as e:
                print('Network error:', e, flush=True)
                time.sleep(5)
        raise RuntimeError(f'Could not record {text}')


def find_listening():
    """The listening clips in lib/data/listening.dart, as (id, [(speaker, text)])."""
    src = open('lib/data/listening.dart', encoding='utf-8').read()
    out = []
    for part in re.split(r"\n  ListenClip\(", src)[1:]:
        cid = re.match(r"'([\w-]+)'", part).group(1)
        out.append((cid, re.findall(r"_L\('([AB])', '([^']+)'", part)))
    return out


def piece_ssml(text):
    """A short piece for reading numbers, with almost no silence around it so pieces join up."""
    return ("<speak version='1.0' xmlns='http://www.w3.org/2001/10/synthesis' "
            "xmlns:mstts='https://www.w3.org/2001/mstts' xml:lang='zh-CN'>"
            f"<voice name='{VOICE}'><mstts:silence type='Leading-exact' value='0ms'/>"
            f"<mstts:silence type='Tailing-exact' value='60ms'/>{html.escape(text)}</voice></speak>")


def marks_to_letters(marked):
    """mǎ -> ma, lǜ -> lv: the letters of a syllable, as the pinyin chart writes them."""
    plain = unicodedata.normalize('NFD', marked.lower()).replace('u\u0308', 'v')
    return ''.join(c for c in plain if not unicodedata.combining(c))


def find_tone_clips():
    """{(syllable, tone): character} for every pinyin-chart cell and tone-drill syllable."""
    out = {}
    chart = open('lib/data/pinyin_chart.dart', encoding='utf-8').read()
    for syl, body in re.findall(r"^  '(\w+)': \[(.*)\],$", chart, re.M):
        for tone, cell in enumerate(re.findall(r"\('(.)', '(?:[^'\\]|\\.)*'\)|null", body), 1):
            if cell:
                out[(syl, tone)] = cell
    course = open('lib/data/hsk1.dart', encoding='utf-8').read()
    for marked, tone, char in re.findall(r"ToneSyllable\('([^']+)', (\d), hanzi: '(.)'", course):
        out.setdefault((marks_to_letters(marked), int(tone)), char)
    return out


def tone_clip_name(syl, tone):
    """Must match toneClip() in lib/logic/speech.dart."""
    return f'py-{syl}{tone}'


def tone_ssml(char, syl, tone):
    """One syllable in one forced tone, a little slower than normal so the tone shape is clear.
    Azure writes ü as v (nv 3) but üe as ue (lue 4); the chart writes lve / nve."""
    ph = re.sub(r'^([ln])ve$', r'\1ue', syl)
    return ("<speak version='1.0' xmlns='http://www.w3.org/2001/10/synthesis' xml:lang='zh-CN'>"
            f"<voice name='{VOICE}'><prosody rate='-25%'>"
            f"<phoneme alphabet='sapi' ph='{ph} {tone}'>{html.escape(char)}</phoneme>"
            "</prosody></voice></speak>")


def trim(path_in, path_out, tail_ms=150):
    """Cuts the silence Azure adds before and after a short clip, keeping a short pause at the end."""
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'mp3', '-i', path_in, '-af',
                    'silenceremove=start_periods=1:start_threshold=-50dB,'
                    'areverse,silenceremove=start_periods=1:start_threshold=-50dB,areverse,'
                    f'apad=pad_dur={tail_ms / 1000}',
                    '-b:a', '48k', '-ac', '1', '-ar', '24000', '-f', 'mp3', path_out], check=True)


def listening_ssml(lines):
    parts = [f"<voice name='{VOICES[s]}'>{html.escape(t)}<break time='350ms'/></voice>" for s, t in lines]
    return "<speak version='1.0' xml:lang='zh-CN'>" + ''.join(parts) + '</speak>'


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--extra', help='a file with more text to record, one per line')
    ap.add_argument('--pieces', help='a file of number pieces (see splitIntoPieces in lib/logic/speech.dart)')
    ap.add_argument('--waiting', action='store_true',
                    help='only what the app is known to read aloud: the waiting list and --extra, not every text in lib/')
    ap.add_argument('--list', action='store_true', help='only show what would be recorded')
    ap.add_argument('--redo-tones', action='store_true', help='record the tone recordings again')
    args = ap.parse_args()
    texts = find_texts(args.extra, args.waiting)
    os.makedirs(OUT, exist_ok=True)
    todo = [t for t in texts if not os.path.exists(f'{OUT}/{clip_name(t)}.mp3')]
    tones = find_tone_clips()
    tone_todo = [k for k in sorted(tones) if args.redo_tones or not os.path.exists(f'{OUT}/{tone_clip_name(*k)}.mp3')]
    print(f'{len(texts)} texts, {len(todo)} to record; {len(tones)} tone recordings, {len(tone_todo)} to record',
          flush=True)
    if args.list:
        print('\n'.join(todo + [f'{tone_clip_name(*k)} ({tones[k]})' for k in tone_todo]))
        return
    if (tone_todo or args.pieces) and not shutil.which('ffmpeg'):
        raise SystemExit('ffmpeg is needed to trim short recordings. On Windows: winget install ffmpeg')
    azure = Azure()
    # Tone recordings: one syllable in one forced tone, with the silence around it cut off.
    for i, (syl, tone) in enumerate(tone_todo, 1):
        path = f'{OUT}/{tone_clip_name(syl, tone)}.mp3'
        open(path + '.tmp', 'wb').write(azure.record(ssml=tone_ssml(tones[(syl, tone)], syl, tone)))
        trim(path + '.tmp', path + '.cut')
        os.remove(path + '.tmp')
        os.replace(path + '.cut', path)
        if i % 100 == 0:
            print(f'{i} of {len(tone_todo)} tone recordings', flush=True)
    # Listening clips are recorded whole, at natural speed, with a voice for each speaker.
    for cid, lines in find_listening():
        path = f'{OUT}/listen-{cid}.mp3'
        if not os.path.exists(path):
            open(path + '.tmp', 'wb').write(azure.record(ssml=listening_ssml(lines)))
            os.replace(path + '.tmp', path)
            print('Recorded listening clip', cid, flush=True)
    # Number pieces are saved as n-<name>.mp3, apart from whole recordings of the same text.
    if args.pieces:
        pieces = [l.strip() for l in open(args.pieces, encoding='utf-8') if CJK.search(l)]
        for p in pieces:
            path = f'{OUT}/n-{clip_name(p)}.mp3'
            if not os.path.exists(path):
                open(path + '.tmp', 'wb').write(azure.record(ssml=piece_ssml(p)))
                # Azure pads short audio with silence at the end; cut it off (needs ffmpeg).
                subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'mp3', '-i', path + '.tmp', '-af',
                                'areverse,silenceremove=start_periods=1:start_threshold=-50dB:start_silence=0.06,areverse',
                                '-b:a', '48k', '-ac', '1', '-ar', '24000', '-f', 'mp3', path + '.cut'], check=True)
                os.remove(path + '.tmp')
                os.replace(path + '.cut', path)
        print(f'{len(pieces)} number pieces ready', flush=True)
    for i, t in enumerate(todo, 1):
        data = azure.record(t)
        path = f'{OUT}/{clip_name(t)}.mp3'
        open(path + '.tmp', 'wb').write(data)
        os.replace(path + '.tmp', path)
        if i % 100 == 0:
            print(f'{i} of {len(todo)}', flush=True)
    # The index lists every recording in the folder, so the app knows what it can play.
    names = sorted(f[:-4] for f in os.listdir(OUT) if f.endswith('.mp3'))
    open(f'{OUT}/index.txt', 'w').write('\n'.join(names) + '\n')
    if os.path.exists(PENDING):
        waiting = [l for l in open(PENDING, encoding='utf-8').read().splitlines() if l and clip_name(l) not in names]
        open(PENDING, 'w', encoding='utf-8').write(''.join(f'{l}\n' for l in waiting))
    print(f'Done: {len(names)} recordings', flush=True)


if __name__ == '__main__':
    main()
