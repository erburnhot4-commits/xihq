--[[
* XIHQ - which host this is running on.
*
* Windows Ashita (or Wine/Proton): the game's own x86 code runs, Windows APIs exist, and XIHQ may patch
* that code. XI on Anything (its addon host sets the `xi` global; Android, iOS, macOS, Linux, web): the
* game is recompiled native code over a guest copy of the x86 image. Guest data reads/writes and pattern
* scans work, but patched code bytes do nothing unless the host was built with a translated variant of
* that exact patch, and several Windows APIs (ShowCursor, VirtualAlloc, ...) do not exist. Features that
* need those turn off cleanly here instead of erroring one by one; menu hiding uses guest data instead
* (lib/nativehide).
--]]

local M = {};

local xi = rawget(_G, 'xi');
M.xiAnything = type(xi) == 'table';
M.build = M.xiAnything and xi.build or nil;   -- the game build, e.g. '2025-12-26'
M.os = (jit and jit.os) or nil;               -- 'Windows', 'Linux', 'OSX', ...
M.arch = (jit and jit.arch) or nil;           -- 'x86', 'x64', 'arm64', ...
M.android = M.xiAnything and M.os == 'Linux' and M.arch == 'arm64';

---True where XIHQ may patch the game's code and call Windows APIs as on Windows Ashita.
function M.windows() return not M.xiAnything; end

function M.describe()
    if not M.xiAnything then return 'Windows Ashita'; end
    return ('XI on Anything (%s/%s, game build %s)'):format(tostring(M.os), tostring(M.arch), tostring(M.build));
end

return M;
