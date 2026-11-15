#!/usr/bin/env bash
# Verify pixels and desktop association exported by real packaged X11 windows.
set -euo pipefail
IMAGE="$(realpath "${1:?AppImage}")"
OUT="$(realpath -m "${2:?evidence directory}")"
mkdir -p "$OUT"
PROFILE="$(mktemp -d)"
trap 'rm -rf "$PROFILE"' EXIT
export IMAGE OUT HOME="$PROFILE" XDG_DATA_HOME="$PROFILE/data" XDG_CONFIG_HOME="$PROFILE/config"
export LANG=C.UTF-8 QT_QPA_PLATFORM=xcb
# The embedded fallback must work even without a configured host icon theme.
export XDG_DATA_DIRS="$PROFILE/empty"
xvfb-run -a -s '-screen 0 1600x1000x24' python3 - <<'CHECK'
import os, re, subprocess, time
from pathlib import Path
image=os.environ['IMAGE'];out=Path(os.environ['OUT'])
base=[image,'--appimage-extract-and-run','--7zqt-exec']
for name,args,wmclass in [
    ('file-manager',['7zqt_fm'],'7zqt_fm'),
    ('installer',['7zqt','--7zqt-install-prompt',str(out/'managed.AppImage')],'7zqt'),
    ('compression',['7zqt','a','-ad',str(out/'sample.7z'),'/etc/hostname'],'7zqt'),
]:
    with (out/(name+'.log')).open('w') as log:
        process=subprocess.Popen(base+args,stdout=log,stderr=log)
        try:
            window=None
            for _ in range(100):
                found=subprocess.run(['xdotool','search','--onlyvisible','--class','^'+wmclass+'$'],capture_output=True,text=True)
                if found.returncode==0:
                    window=found.stdout.splitlines()[0];break
                if process.poll() is not None:raise RuntimeError(name+' exited before showing a window')
                time.sleep(.1)
            assert window,name+' window missing'
            identity=subprocess.check_output(['xprop','-id',window,'WM_CLASS','_KDE_NET_WM_DESKTOP_FILE'],text=True)
            icon=subprocess.check_output(['xprop','-len','2000000','-id',window,'-f','_NET_WM_ICON','32c','_NET_WM_ICON'],text=True)
            (out/(name+'-identity.txt')).write_text(identity)
            assert 'org.7zqt.linux' in identity,identity
            assert '_NET_WM_ICON(CARDINAL)' in icon and 'not found' not in icon,name+' exports no window icon'
            pixels=[int(n) for n in re.findall(r'\d+',icon.split('=',1)[1])]
            assert len(pixels)>2 and pixels[0]>0 and pixels[1]>0,name+' exports no raster pixels'
            assert len(pixels)>=2+pixels[0]*pixels[1],name+' truncated icon pixels'
            assert any(value >> 24 for value in pixels[2:]),name+' fully transparent icon'
            (out/(name+'-icon.txt')).write_text(str(pixels[0])+'x'+str(pixels[1])+' ARGB, nontransparent pixels verified\n')
            print('PASS '+name+': window icon pixels and org.7zqt.linux desktop association',flush=True)
        finally:
            process.terminate()
            try:process.wait(timeout=10)
            except subprocess.TimeoutExpired:process.kill();process.wait()
CHECK
