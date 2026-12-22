#!/bin/bash
# Installs an APK on a running Android emulator or phone, starts it, taps through the main screens
# and saves a screenshot of each. Fails if the app crashes, reports an error or doesn't start.
#
#   tool/android_smoke_test.sh app.apk screenshots/
#
# GitHub Actions runs it for every change (.github/workflows/build.yml).
set -euo pipefail
apk=$1 out=$2 app=app.hanzisteps.hanzi_steps
mkdir -p "$out"

shot() { adb exec-out screencap -p > "$out/$1.png"; }
# Taps a point given in percent of the screen, so it doesn't matter how large the screen is.
size=$(adb shell wm size | grep -oE '[0-9]+x[0-9]+' | tail -1)
tap() { adb shell input tap $(( ${size%x*} * $1 / 100 )) $(( ${size#*x} * $2 / 100 )); sleep 4; }
alive() { adb shell pidof $app > /dev/null || { echo "The app is not running ($1)"; adb logcat -d | tail -80; exit 1; }; }

adb install -r "$apk"
adb logcat -c
adb shell am start -W -n $app/.MainActivity
sleep 20
alive "after starting"
shot 1-learn
tap 37 95; shot 2-practice
tap 62 95; shot 3-read
tap 87 95; shot 4-me
tap 12 95
adb shell input swipe $(( ${size%x*} / 2 )) $(( ${size#*x} * 7 / 10 )) $(( ${size%x*} / 2 )) $(( ${size#*x} * 3 / 10 )) 400; sleep 3; shot 5-learn-scrolled
tap 94 7; shot 6-settings
alive "after tapping around"

# Closing and opening it again: the saved progress has to open.
adb shell am force-stop $app
adb shell am start -W -n $app/.MainActivity
sleep 12
alive "after starting again"
shot 7-again

adb logcat -d > "$out/log.txt"
if grep -E "FATAL EXCEPTION|E/flutter|E flutter" "$out/log.txt"; then
  echo "The app reported errors (above)."
  exit 1
fi
echo "The app starts and runs."
