"""Runs the real setup and updater on pretend game folders, with a pretend GitHub. Run build.py first."""
import ctypes, hashlib, os, re, shutil, socket, subprocess, sys, tempfile, threading, time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
EXE = os.path.join(ROOT, 'dist', 'OAR-Cheat-Menu-Setup.exe')
TMP = tempfile.mkdtemp(prefix='oar menu test ')
REL = os.path.join(TMP, 'releases')
ENV = dict(os.environ, OAR_MENU_TEST_RELEASES='file:///' + REL.replace('\\', '/'))
MOD = 'ue4ss/Mods/OARCheatMenu'
sha = lambda b: hashlib.sha256(b).hexdigest()


def run(a, g):
    r = subprocess.run([EXE, a, g], capture_output=True, text=True, env=ENV); return r.returncode, r.stdout.strip()


def game(name):
    g = os.path.join(TMP, name); b = os.path.join(g, 'OAR', 'Binaries', 'Win64'); os.makedirs(b)
    for f in ('OAR-Win64-Shipping.exe', 'tbb12.dll'): open(os.path.join(b, f), 'wb').write(b'x')
    return g, b


def put(*p, data='x'):
    f = os.path.join(*p); os.makedirs(os.path.dirname(f), exist_ok=True); open(f, 'wb').write(data if isinstance(data, bytes) else data.encode())


raw = lambda *p: open(os.path.join(*p), 'rb').read()
read = lambda *p: raw(*p).decode()
has = lambda *p: os.path.exists(os.path.join(*p))
tree = lambda d: sorted(os.path.relpath(os.path.join(a, f), d) for a, _, fs in os.walk(d) for f in fs)
ver = lambda b: re.search(r'^local VERSION = "(.*?)"', read(b, MOD, 'Scripts/menu.lua'), re.M).group(1)
DIST = {n: raw(ROOT, 'dist', n) for n in ('menu.lua', 'main.lua', 'Updater.exe')}
NOW = re.search(rb'^local VERSION = "(.*?)"', DIST['menu.lua'], re.M).group(1).decode()
NEXT = '.'.join(NOW.split('.')[:2] + [str(int(NOW.split('.')[2]) + 1)])


def release(v, main=None, damage=None, lie=False):
    """a pretend GitHub release"""
    shutil.rmtree(REL, ignore_errors=True)
    f = dict(DIST); f['menu.lua'] = f['menu.lua'].replace(f'VERSION = "{NOW}"'.encode(), f'VERSION = "{NOW if lie else v}"'.encode())
    if main: f['main.lua'] = main
    put(REL, 'latest/download/version.txt', data=f'version = {v}\n' + ''.join(f'{n} = {sha(d)}\n' for n, d in f.items()))
    for n, d in f.items(): put(REL, 'download', 'v' + v, n, data=d[:-5] if n == damage else d)


def update(b):
    subprocess.run([os.path.join(b, MOD, 'Updater.exe')], env=ENV, cwd=TMP, timeout=60); return read(b, MOD, 'Scripts/update.txt').strip()


class held:
    """another program has the file open without letting anyone replace it, like a virus scanner does"""
    def __init__(self, path, seconds=None): self.path, self.seconds = path, seconds
    def __enter__(self):
        k = ctypes.windll.kernel32; k.CreateFileW.restype = ctypes.c_void_p; k.CloseHandle.argtypes = [ctypes.c_void_p]
        os.makedirs(os.path.dirname(self.path), exist_ok=True)
        self.h = k.CreateFileW(self.path, 0x80000000, 3, None, 4, 0, None); assert self.h not in (None, ctypes.c_void_p(-1).value)
        if self.seconds: threading.Timer(self.seconds, self.close).start()
        return self
    def close(self):
        h, self.h = self.h, None
        if h: ctypes.windll.kernel32.CloseHandle(h)
    def __exit__(self, *a): self.close()


try:
    # ---- setup, no internet
    g, b = game('clean'); before = tree(g)
    c, m = run('/install', g); assert c == 0 and f'Version {NOW} is installed' in m and 'press Insert' in m and "couldn't check GitHub" in m, (c, m)
    for f in ('dwmapi.dll', 'ue4ss/UE4SS.dll', MOD + '/Scripts/main.lua', MOD + '/Scripts/menu.lua', MOD + '/Updater.exe'): assert has(b, f), f
    put(b, MOD, 'Scripts/settings.txt', data='accent = 5\n'); put(b, 'ue4ss/UE4SS.log')
    c, m = run('/install', g); assert c == 0 and 'settings were kept' in m and read(b, MOD, 'Scripts/settings.txt') == 'accent = 5\n' and read(b, 'ue4ss/Mods/mods.txt').count('OARCheatMenu') == 1
    # ---- setup picks up a newer release, and an old setup never puts an older menu back
    release(NEXT); c, m = run('/install', g); assert c == 0 and ver(b) == NEXT and 'GitHub' not in m, m
    release(NOW); c, m = run('/install', g); assert ver(b) == NEXT, 'went back to an older version'
    c, m = run('/remove', g); assert c == 0 and 'back to normal' in m and tree(g) == before, (m, set(tree(g)) ^ set(before))
    print('ok    setup: install, keep settings, newest version, remove leaves no trace')

    # ---- updater
    g, b = game('updates'); shutil.rmtree(REL, ignore_errors=True); run('/install', g); old = raw(b, MOD, 'Scripts/menu.lua')
    assert update(b).startswith('failed = ') and raw(b, MOD, 'Scripts/menu.lua') == old
    release(NOW); assert update(b) == 'version = ' + NOW and not has(b, MOD, 'Scripts/menu.previous.lua')
    for bad in (dict(damage='menu.lua'), dict(damage='main.lua', main=b'-- new loader'), dict(lie=True)):
        release(NEXT, **bad); keep = {f: raw(b, MOD, f) for f in tree(os.path.join(b, MOD)) if not f.endswith('update.txt')}
        assert update(b).startswith('failed = '), bad
        assert {f: raw(b, MOD, f) for f in tree(os.path.join(b, MOD)) if not f.endswith('update.txt')} == keep, f'changed files after a bad download {bad}'
    put(REL, 'latest/download/version.txt', data='<html>something else</html>'); assert update(b).startswith('failed = ') and ver(b) == NOW
    put(b, MOD, 'Scripts/settings.txt', data='accent = 5\nautoUpdate = false\n'); release(NEXT); assert update(b) == 'off' and ver(b) == NOW
    put(b, MOD, 'Scripts/settings.txt', data='accent = 5\nautoUpdate = true\n')
    release(NEXT, main=b'-- new loader'); assert update(b) == 'version = ' + NEXT and ver(b) == NEXT
    assert raw(b, MOD, 'Scripts/menu.previous.lua') == old and read(b, MOD, 'Scripts/main.lua') == '-- new loader' and 'accent = 5' in read(b, MOD, 'Scripts/settings.txt')
    put(b, MOD, 'Updater.exe', data=DIST['Updater.exe'] + b'older build'); release(NEXT[:-1] + str(int(NEXT[-1]) + 1)); update(b) # it replaces itself while running
    assert raw(b, MOD, 'Updater.exe') == DIST['Updater.exe'] and has(b, MOD, 'Updater.exe.old'); update(b); assert not has(b, MOD, 'Updater.exe.old')
    assert not [f for f in tree(g) if f.endswith('.new')]
    print('ok    updater: no internet, damaged files, switched off, real update, replaces itself')

    # ---- a virus scanner holds on to files
    n = lambda k: '.'.join(NOW.split('.')[:2] + [str(int(NOW.split('.')[2]) + k)])
    g, b = game('scanner'); shutil.rmtree(REL, ignore_errors=True); run('/install', g)
    for f in ('Scripts/main.lua', 'Updater.exe', 'Scripts/menu.lua'): # for good: nothing may change or go missing
        put(b, MOD, 'Updater.exe', data=DIST['Updater.exe'] + b'older build'); release(n(1), main=b'-- new loader')
        keep = {x: raw(b, MOD, x) for x in tree(os.path.join(b, MOD)) if not x.endswith(('update.txt', '.new', '.previous.lua'))}
        with held(os.path.join(b, MOD, f + '.new')): assert update(b).startswith('failed = '), f
        assert {x: raw(b, MOD, x) for x in tree(os.path.join(b, MOD)) if not x.endswith(('update.txt', '.new', '.previous.lua'))} == keep, f'{f} locked: something changed or went missing'
    with held(os.path.join(b, MOD, 'Scripts/main.lua.new'), 1): assert update(b) == 'version = ' + n(1), 'should just wait for it'
    assert raw(b, MOD, 'Updater.exe') == DIST['Updater.exe'] and read(b, MOD, 'Scripts/main.lua') == '-- new loader'
    # parts that went missing come back, even when the menu itself is the newest already
    os.remove(os.path.join(b, MOD, 'Updater.exe')); c, m = run('/install', g); assert ver(b) == n(1) and raw(b, MOD, 'Updater.exe') == DIST['Updater.exe']
    os.remove(os.path.join(b, MOD, 'Scripts/main.lua')); shutil.rmtree(REL, ignore_errors=True); run('/install', g); assert has(b, MOD, 'Scripts/main.lua') and ver(b) == n(1)
    # two broken releases in a row: the one to fall back on is still the one that worked
    g, b = game('broken twice'); run('/install', g); good = raw(b, MOD, 'Scripts/menu.lua'); put(b, MOD, 'Scripts/works.txt', data=NOW)
    release(n(1)); update(b); release(n(2)); update(b); assert ver(b) == n(2) and raw(b, MOD, 'Scripts/menu.previous.lua') == good
    put(b, MOD, 'Scripts/works.txt', data=n(2)); release(n(3)); update(b); assert b'VERSION = "' + n(2).encode() + b'"' in raw(b, MOD, 'Scripts/menu.previous.lua')
    print('ok    locked files, missing parts, and the version to fall back on')

    # ---- half an installation can always be repaired or removed
    shutil.rmtree(REL, ignore_errors=True)
    g, b = game('interrupted'); before = tree(g)
    with held(os.path.join(b, 'ue4ss/UE4SS-settings.ini.new')): c, m = run('/install', g); assert c == 1 and not has(b, 'dwmapi.dll')
    c, m = run('/install', g); assert c == 0 and has(b, 'ue4ss/UE4SS-settings.ini') and has(b, 'ue4ss/Mods/shared/UEHelpers/UEHelpers.lua') and has(b, 'dwmapi.dll')
    os.remove(os.path.join(b, 'dwmapi.dll')); put(b, 'ue4ss/UE4SS.log')
    with held(os.path.join(b, 'ue4ss/UE4SS.log')): c, m = run('/remove', g); assert c == 1, m
    c, m = run('/remove', g); assert c == 0 and 'back to normal' in m and [f for f in tree(g) if not f.endswith('.new')] == before, (m, tree(g))
    # UE4SS.dll went missing, but there are other mods and changed settings
    g, b = game('lost dll'); run('/install', g); put(b, 'ue4ss/UE4SS-settings.ini', data='mine'); put(b, 'ue4ss/Mods/CoolMod/Scripts/main.lua'); put(b, 'ue4ss/Mods/mods.txt', data='OARCheatMenu : 1\r\nCoolMod : 1\r\n'); os.remove(os.path.join(b, 'ue4ss/UE4SS.dll'))
    c, m = run('/install', g); assert c == 0 and has(b, 'ue4ss/UE4SS.dll') and read(b, 'ue4ss/UE4SS-settings.ini') == 'mine' and read(b, 'ue4ss/Mods/mods.txt') == 'OARCheatMenu : 1\r\nCoolMod : 1\r\n'
    # files people add themselves are never deleted, wherever they are
    for extra in ('ue4ss/Mods/Keybinds/Scripts/main.lua', 'ue4ss/Mods/shared/mylib/mylib.lua', 'ue4ss/MyNotes/x.txt'):
        g, b = game('own file ' + extra.split('/')[2]); run('/install', g); put(b, extra, data='precious'); c, m = run('/remove', g)
        assert c == 0 and read(b, extra) == 'precious' and has(b, 'ue4ss/UE4SS.dll') and 'other mods or files' in m and not has(b, MOD), extra
        os.remove(os.path.join(b, extra)); c, m = run('/remove', g); assert 'back to normal' in m and len(tree(g)) == 2, (m, tree(g))
    # their UE4SS, switched off: the dwmapi.dll we add goes away again
    g, b = game('theirs switched off'); put(b, 'ue4ss/UE4SS.dll', data='theirs'); put(b, 'ue4ss/Mods/mods.txt', data='CoolMod : 1\r\n'); before = {f: raw(g, f) for f in tree(g)}
    run('/install', g); assert has(b, 'dwmapi.dll') and raw(b, 'ue4ss/UE4SS.dll') == b'theirs' and not has(b, 'ue4ss/UE4SS-settings.ini'); run('/remove', g); assert {f: raw(g, f) for f in tree(g)} == before
    # a mod list in some other alphabet keeps every byte
    for text in (b'; gr\xfc\xdfe\r\nM\xfcllerMod : 1\r\n', b'\xef\xbb\xbfCoolMod : 1\n', b'CoolMod : 1\nOARCheatMenu : 0\nOther : 0', b'OARCheatMenu:0\r\nX : 1\r\noarcheatmenu : 1\r\n'):
        g, b = game('list ' + sha(text)[:6]); put(b, 'dwmapi.dll', data='t'); put(b, 'ue4ss/UE4SS.dll', data='t'); put(b, 'ue4ss/Mods/mods.txt', data=text)
        run('/install', g); now = raw(b, 'ue4ss/Mods/mods.txt'); assert len(re.findall(rb'(?im)^oarcheatmenu', now.replace(b'\xef\xbb\xbf', b''))) == 1 and b'OARCheatMenu : 1' in now, now
        run('/remove', g); assert raw(b, 'ue4ss/Mods/mods.txt') == re.sub(rb'(?im)^oarcheatmenu.*\r?\n', b'', text), raw(b, 'ue4ss/Mods/mods.txt')
    print('ok    repair and remove after trouble, own files and lists untouched')

    # ---- GitHub never answers: the setup gives up in time
    with socket.socket() as s:
        s.bind(('127.0.0.1', 0)); s.listen(5); ENV['OAR_MENU_TEST_RELEASES'] = f'http://127.0.0.1:{s.getsockname()[1]}'
        g, b = game('slow'); t = time.time(); c, m = run('/install', g); assert c == 0 and "couldn't check GitHub" in m and time.time() - t < 25, time.time() - t
    ENV['OAR_MENU_TEST_RELEASES'] = 'file:///' + REL.replace('\\', '/')
    print('ok    no answer from GitHub')

    # ---- other people's mods
    shutil.rmtree(REL, ignore_errors=True)
    g, b = game('own ue4ss')
    for f, d in {'dwmapi.dll': 'theirs', 'ue4ss/UE4SS.dll': 'theirs', 'ue4ss/UE4SS-settings.ini': 'theirs', 'ue4ss/Mods/CoolMod/Scripts/main.lua': 'cool', 'ue4ss/Mods/mods.txt': '; note\r\nCoolMod : 1\r\nKeybinds : 0\r\n'}.items(): put(b, f, data=d)
    before = {f: raw(g, f) for f in tree(g)}
    c, m = run('/install', g); assert c == 0 and all(raw(g, f) == d for f, d in before.items() if not f.endswith('mods.txt')) and read(b, 'ue4ss/Mods/mods.txt') == 'OARCheatMenu : 1\r\n; note\r\nCoolMod : 1\r\nKeybinds : 0\r\n'
    c, m = run('/remove', g); assert c == 0 and 'stays' in m and {f: raw(g, f) for f in tree(g)} == before
    g, b = game('mods added later'); run('/install', g); put(b, 'ue4ss/Mods/CoolMod/Scripts/main.lua'); c, m = run('/remove', g); assert 'other mods' in m and has(b, 'ue4ss/UE4SS.dll') and has(b, 'dwmapi.dll') and not has(b, MOD)
    g, b = game('switched off'); run('/install', g); put(b, 'ue4ss/Mods/mods.txt', data='OARCheatMenu : 0\r\n'); os.rename(os.path.join(b, 'dwmapi.dll'), os.path.join(b, 'dwmapi.dll.off')); run('/install', g); assert has(b, 'dwmapi.dll') and 'OARCheatMenu : 1' in read(b, 'ue4ss/Mods/mods.txt')
    for name, files, want in [('foreign proxy', {'dwmapi.dll': 'something else'}, 'Another mod'), ('old ue4ss', {'UE4SS.dll': 'v3', 'dwmapi.dll': 'v3'}, 'old version')]:
        g, b = game(name)
        for f, d in files.items(): put(b, f, data=d)
        before = tree(g); c, m = run('/install', g); assert c == 1 and want in m and tree(g) == before, (c, m)
    d = os.path.join(TMP, 'not a game'); os.makedirs(d)
    for bad in (d, os.path.join(TMP, 'missing'), 'C:\\<bad>|path'): c, m = run('/install', bad); assert c == 1 and "isn't the One-armed robber folder" in m, (bad, c, m)
    assert tree(d) == []
    print("ok    other people's mods stay as they are, wrong folders are refused")
finally:
    shutil.rmtree(TMP, ignore_errors=True)
