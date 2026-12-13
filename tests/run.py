"""Runs menu.lua against a made-up game (no game needed). Uses any Lua 5.3/5.4 dll, e.g. the one that comes with Cheat Engine."""
import ctypes as C, os, sys
here = os.path.dirname(os.path.abspath(__file__))
dll = os.environ.get('LUA_DLL', r'C:\Program Files\Cheat Engine\lua53-64.dll')
L, V = C.CDLL(dll), C.c_void_p
L.luaL_newstate.restype = V; L.luaL_openlibs.argtypes = [V]; L.luaL_loadstring.argtypes = [V, C.c_char_p]
L.lua_pcallk.argtypes = [V, C.c_int, C.c_int, C.c_int, C.c_ssize_t, V]; L.lua_tolstring.argtypes = [V, C.c_int, V]; L.lua_tolstring.restype = C.c_char_p


def run(test):
    path = lambda *p: os.path.join(here, *p).replace('\\', '/')
    code = f'SCRIPT="{path("..", "menu", "menu.lua")}"; LOADER="{path("..", "menu", "main.lua")}"; local ok,e=xpcall(function() dofile("{path(test)}") end, debug.traceback); return ok and "PASS "..tostring(RESULT) or tostring(e)'
    l = L.luaL_newstate(); L.luaL_openlibs(l)
    if L.luaL_loadstring(l, code.encode()) == 0: L.lua_pcallk(l, 0, 1, 0, 0, None)
    return (L.lua_tolstring(l, -1, None) or b'?').decode('utf8', 'replace')


if __name__ == '__main__':
    bad = 0
    for t in sorted(f for f in os.listdir(here) if f.endswith('.lua')):
        r = run(t); good = r.startswith('PASS'); bad += not good
        print(('ok    ' if good else 'FAIL  ') + t, '' if good else '\n' + r)
    sys.exit(bad)
