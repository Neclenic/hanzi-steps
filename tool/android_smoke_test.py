"""Starts the app on an Android emulator (or a phone connected with a cable) and uses it.

    python3 tool/android_smoke_test.py app.apk screenshots/

It installs the APK, opens every tab, a lesson and the settings, switches the daily reminder on,
sends a test reminder, and closes and opens the app again. It saves a screenshot of each step, and
fails if the app stops, something is missing on the screen, or the app reports a problem.
With --voices it also downloads the natural voice. GitHub Actions runs it for every change.
"""
import argparse, os, re, subprocess, sys, time
import xml.etree.ElementTree as ET

APP = 'app.hanzisteps.hanzi_steps'
# What the app writes when something doesn't work (the internet may be missing here, that's fine).
PROBLEMS = re.compile(r'FATAL EXCEPTION|E/?\s*flutter|Reminders not available|Could not set reminders|Test notification failed|'
                      r'Notification permission failed|Recording failed|No voice packs|Voice download stopped|Speech unavailable')


def adb(*args, check=True, binary=False):
    r = subprocess.run(['adb', *args], capture_output=True, check=check)
    return r.stdout if binary else r.stdout.decode(errors='replace')


def stop(why):
    shot('problem')
    print(why)
    print('\n'.join(log().splitlines()[-60:]))
    sys.exit(1)


def log():
    return adb('logcat', '-d')


count = 0


def shot(name):
    global count
    count += 1
    open(f'{out}/{count:02d}-{name}.png', 'wb').write(adb('exec-out', 'screencap', '-p', binary=True))


def screen():
    """Everything with a text on the screen now: [(text, x, y)]."""
    for _ in range(5):
        adb('shell', 'uiautomator', 'dump', '/sdcard/ui.xml', check=False)
        xml = adb('exec-out', 'cat', '/sdcard/ui.xml', check=False)
        try:
            root = ET.fromstring(xml[xml.index('<?xml'):])
        except (ValueError, ET.ParseError):
            time.sleep(2)
            continue
        found = []
        for n in root.iter('node'):
            text = n.get('content-desc') or n.get('text') or n.get('hint') or ''
            x1, y1, x2, y2 = map(int, re.findall(r'-?\d+', n.get('bounds')))
            if text:
                found.append((text, (x1 + x2) // 2, (y1 + y2) // 2))
        return found
    return []


def find(text, seconds=20):
    """Waits until something on the screen contains [text] (a regular expression)."""
    end = time.time() + seconds
    while True:
        for t, x, y in screen():
            if re.search(text, t):
                return x, y
        if time.time() > end:
            return None


def tap(text, seconds=20):
    at = find(text, seconds)
    if not at:
        stop(f'"{text}" is not on the screen. There is: {[t for t, _, _ in screen()]}')
    adb('shell', 'input', 'tap', str(at[0]), str(at[1]))
    time.sleep(2)


def scroll_to(text):
    w, h = map(int, re.search(r'(\d+)x(\d+)', adb('shell', 'wm', 'size')).groups())
    for _ in range(10):
        at = find(text, 0)
        if at and at[1] < h * 0.88:
            return
        adb('shell', 'input', 'swipe', str(w // 2), str(h * 7 // 10), str(w // 2), str(h * 4 // 10), '500')
        time.sleep(1)
    stop(f'Scrolled, but "{text}" did not come')


def alive(when):
    if not adb('shell', 'pidof', APP, check=False).strip():
        stop(f'The app is not running ({when})')


def start():
    adb('shell', 'am', 'start', '-W', '-n', f'{APP}/.MainActivity')
    if not find('CONTINUE', 60):
        stop('The home screen did not appear')
    alive('after starting')


ap = argparse.ArgumentParser()
ap.add_argument('apk')
ap.add_argument('out')
ap.add_argument('--voices', action='store_true')
args = ap.parse_args()
out = args.out
os.makedirs(out, exist_ok=True)

adb('install', '-r', args.apk)
adb('logcat', '-c')
start()
shot('learn')

if args.voices:
    tap('^DOWNLOAD')
    shot('voices')
    end = time.time() + 240
    while find('Downloading the natural voice', 0) and time.time() < end:
        time.sleep(3)
    time.sleep(3)
    if find('natural voice', 0):
        stop('The voices did not arrive')
    shot('voices-done')

for tab in ('Practice', 'Read', 'Me', 'Learn'):
    tap(f'^{tab} ')
    shot(tab.lower())
    alive(tab)

if args.voices:
    # A syllable in the pinyin chart plays a downloaded recording.
    tap('^Practice ')
    tap('^Pinyin chart')
    shot('pinyin-chart')
    tap('^bā|^ba$|bā')
    time.sleep(3)
    shot('pinyin-tones')
    adb('shell', 'input', 'keyevent', 'BACK')
    adb('shell', 'input', 'keyevent', 'BACK')
    time.sleep(2)
    tap('^Learn ')

tap('CONTINUE$')
time.sleep(2)
shot('lesson')
alive('in a lesson')
adb('shell', 'am', 'force-stop', APP)

start()
tap('^Settings')
scroll_to('Daily reminder')
tap('Daily reminder')
if find('^Allow$', 5):
    shot('permission')
    tap('^Allow$')
scroll_to('Send a test reminder')
tap('Send a test reminder')
shot('reminder')
if APP not in adb('shell', 'dumpsys', 'notification', '--noredact'):
    stop('No notification arrived')
alive('after the reminder')

adb('shell', 'am', 'force-stop', APP)
start()
shot('again')

text = log()
open(f'{out}/log.txt', 'w').write(text)
problems = [l for l in text.splitlines() if PROBLEMS.search(l) and 'flutter' in l.lower() or 'FATAL EXCEPTION' in l]
if problems:
    print('The app reported problems:', *problems[:20], sep='\n')
    sys.exit(1)
print('The app starts and works.')
