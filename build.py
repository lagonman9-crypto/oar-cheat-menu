"""Builds everything into dist/. Needs Windows and vendor/ (dwmapi.dll + ue4ss/ from UE4SS v4.0.0, see README)."""
import hashlib, os, re, shutil, subprocess, sys, zipfile

ROOT = os.path.dirname(os.path.abspath(__file__))
CSC = r'C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe'
UE4SS = ['dwmapi.dll', 'ue4ss/UE4SS.dll', 'ue4ss/UE4SS-settings.ini', 'ue4ss/LICENSE', 'ue4ss/UE4SS_SDK_Backends/UE4SS.json', 'ue4ss/Mods/shared/UEHelpers/UEHelpers.lua']
at = lambda *p: os.path.join(ROOT, *p)
sha = lambda p: hashlib.sha256(open(p, 'rb').read()).hexdigest()


def version():
    return re.search(r'^local VERSION = "(\d+\.\d+\.\d+)"', open(at('menu', 'menu.lua'), encoding='utf-8').read(), re.M).group(1)


def compile_cs(out, sources, *extra):
    r = subprocess.run([CSC, '/nologo', '/target:winexe', '/platform:anycpu', '/optimize+', '/warn:4', '/out:' + out, *extra, *[at('installer', s) for s in sources]], capture_output=True, text=True)
    if r.returncode or 'warning' in r.stdout: sys.exit('compile failed:\n' + r.stdout)


def build():
    os.makedirs(at('dist'), exist_ok=True)
    dist = lambda n: at('dist', n)
    for n in ('menu.lua', 'main.lua'): shutil.copy(at('menu', n), dist(n))
    # the compiler never makes the same file twice, so only rebuild the updater when its code changed
    # (otherwise everybody would download it again with every release)
    stamp, want = at('installer', 'updater.stamp'), hashlib.sha256(b''.join(open(at('installer', n), 'rb').read().replace(b'\r\n', b'\n') for n in ('Updater.cs', 'Online.cs'))).hexdigest()
    prebuilt = at('installer', 'Updater.exe')
    if not os.path.exists(prebuilt) or not os.path.exists(stamp) or open(stamp).read() != want:
        compile_cs(prebuilt, ['Updater.cs', 'Online.cs']); open(stamp, 'w').write(want)
    shutil.copy(prebuilt, dist('Updater.exe'))
    open(dist('version.txt'), 'w', newline='\n').write(f'version = {version()}\n' + ''.join(f'{n} = {sha(dist(n))}\n' for n in ('menu.lua', 'main.lua', 'Updater.exe')))
    payload = dist('payload.zip')
    with zipfile.ZipFile(payload, 'w', zipfile.ZIP_DEFLATED) as z:
        for k in UE4SS: z.write(at('vendor', k), k)
        for n in ('menu.lua', 'main.lua'): z.write(dist(n), 'ue4ss/Mods/OARCheatMenu/Scripts/' + n)
        z.write(dist('Updater.exe'), 'ue4ss/Mods/OARCheatMenu/Updater.exe')
        z.writestr('ue4ss/Mods/mods.txt', 'OARCheatMenu : 1\r\n')
    compile_cs(dist('OAR-Cheat-Menu-Setup.exe'), ['Setup.cs', 'Online.cs'], '/resource:' + payload + ',payload.zip', '/r:System.Windows.Forms.dll', '/r:System.Drawing.dll', '/r:System.IO.Compression.dll')
    os.remove(payload)
    return version()


if __name__ == '__main__':
    print('built version', build())
