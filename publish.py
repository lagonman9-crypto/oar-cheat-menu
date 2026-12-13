"""Puts a new version on GitHub. Everyone's menu picks it up the next time they start the game.

    python publish.py 1.0.1 "What changed, in a sentence or two"

Nothing is uploaded unless every test passes.
"""
import hashlib, json, os, re, subprocess, sys, time, urllib.request

import build

ROOT = build.ROOT
REPO = 'lagonman9-crypto/oar-cheat-menu'
CREDIT = 'Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>'


def run(*a, quiet=False):
    r = subprocess.run(a, cwd=ROOT, capture_output=True, text=True, encoding='utf-8')
    if r.returncode: sys.exit(f'{" ".join(a[:3])} failed:\n{r.stdout}{r.stderr}')
    if not quiet and r.stdout.strip(): print(r.stdout.strip())
    return r.stdout.strip()


if len(sys.argv) != 3 or not re.fullmatch(r'\d+\.\d+\.\d+', sys.argv[1]): sys.exit(__doc__)
new, notes = sys.argv[1:]
tags = run('gh', 'release', 'list', '-R', REPO, '--json', 'tagName', '--jq', '.[].tagName', quiet=True).split()
num = lambda v: tuple(int(x) for x in v.lstrip('v').split('.'))
if tags and num(new) <= max(map(num, tags)): sys.exit(f'{new} has to be newer than {max(tags, key=num)}')

menu = build.at('menu', 'menu.lua')
s = open(menu, encoding='utf-8').read()
s = re.sub(r'^local VERSION = ".*?"', f'local VERSION = "{new}"', s, count=1, flags=re.M)
open(menu, 'w', encoding='utf-8', newline='\n').write(s)

run(sys.executable, 'tests/run.py')
assert build.build() == new
run(sys.executable, 'tests/installer_test.py')

# nothing personal in what goes public
me = os.environ.get('USERNAME', '').lower()
for base, _, files in os.walk(ROOT):
    if any(x in base for x in ('.git', 'vendor', '__pycache__')): continue
    for f in files:
        data = open(os.path.join(base, f), 'rb').read().lower()
        for bad in ([me] if len(me) > 3 else []) + ['c:' + '\\users\\', '@' + 'gmail.', '@' + 'outlook.', '@' + 'hotmail.']:
            if bad.encode() in data or bad.encode('utf-16-le') in data: sys.exit(f'{f} contains "{bad}", not publishing')

# commits carry a name and an address too: use GitHub's private one
user = json.loads(run('gh', 'api', 'user', quiet=True))
run('git', 'add', '-A')
if run('git', 'status', '--porcelain', quiet=True):
    run('git', '-c', 'user.name=' + user['login'], '-c', f"user.email={user['id']}+{user['login']}@users.noreply.github.com", 'commit', '-m', f'Version {new}\n\n{notes}\n\n{CREDIT}', quiet=True)
for who in set(run('git', 'log', '--format=%ae%n%ce', quiet=True).split()):
    if not who.endswith('@users.noreply.github.com'): sys.exit('a commit has a real e-mail address in it, not publishing')
run('git', 'push', '-u', 'origin', 'main', quiet=True)
run('gh', 'release', 'create', 'v' + new, '-R', REPO, '--title', new, '--notes', notes, *[build.at('dist', n) for n in ('OAR-Cheat-Menu-Setup.exe', 'menu.lua', 'main.lua', 'Updater.exe', 'version.txt')])

# look at it the way everyone's updater will: what everyone else gets has to match what was built
base = f'https://github.com/{REPO}/releases'
get = lambda u: urllib.request.urlopen(urllib.request.Request(u, headers={'User-Agent': 'oar-cheat-menu'}), timeout=30).read()
for attempt in range(10):
    try: info = dict(l.split(' = ') for l in get(base + '/latest/download/version.txt').decode().split('\n') if l)
    except OSError: info = {}
    if info.get('version') == new: break
    time.sleep(3)
else: sys.exit('the release is up, but GitHub doesn\'t show it as the latest one yet')
for n in ('menu.lua', 'main.lua', 'Updater.exe'):
    if hashlib.sha256(get(f'{base}/download/v{new}/{n}')).hexdigest() != info[n]: sys.exit(f'{n} on GitHub is not what was built')
print('checked: updaters will get version', new)
