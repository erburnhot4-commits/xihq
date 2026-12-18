--[[
* XIHQ - /xihq fps: the frame rate as it is, and what XIHQ's own part of each frame costs.
*
* A phone's screen shows a frame on each refresh or the next one: at 120 Hz the rates are 60, 40, 30, 24 (120 / 2, 3,
* 4, 5), so a cut that doesn't bring the frame under the next step changes nothing in the fps seen. What does change
* is XIHQ's own time: from the start of its d3d_present to its end, by a wall clock, with nothing added to it (unlike
* /xihq perf, which times every call). Read that figure before and after a change.
*
* One clock read at each end of the frame. Always on.
--]]

local M = { N = 240 };

local clock = os.clock;
do
    local ok, socket = pcall(require, 'socket');   -- (LuaSocket is loaded on XI on Anything: a wall clock to the microsecond)
    if ok and type(socket) == 'table' and type(socket.gettime) == 'function' then clock = socket.gettime; M.wall = true; end
end
M.clock = clock;

local gaps, costs, stamps = {}, {}, {};   -- rings: the time from the last frame, XIHQ's part, when
local n, t0, last = 0, nil, nil;

---XIHQ's d3d_present begins.
function M.begin()
    local now = clock();
    t0 = now;
    if last and now >= last then
        local i = n % M.N + 1;
        gaps[i], stamps[i] = now - last, now;
        n = n + 1;
    end
    last = now;
end

---XIHQ's d3d_present is done.
function M.finish()
    if not t0 or n == 0 then return; end
    costs[(n - 1) % M.N + 1] = clock() - t0;
end

local function percentile(list, p)
    table.sort(list);
    return list[math.max(1, math.min(#list, math.ceil(#list * p)))] or 0;
end

---{ frames, fps, gapAvg, gapP95, costAvg, costP95, costMax } (ms) over the last `seconds` (default 3).
function M.stats(seconds)
    seconds = seconds or 3;
    local count = math.min(n, M.N);
    if count < 2 then return nil; end
    local newest = stamps[(n - 1) % M.N + 1];
    local g, c, sumG, sumC = {}, {}, 0, 0;
    for k = 0, count - 1 do
        local i = (n - 1 - k) % M.N + 1;
        if newest - stamps[i] > seconds then break; end
        local gap, cost = gaps[i], costs[i];
        if gap then g[#g + 1] = gap; sumG = sumG + gap; end
        if cost then c[#c + 1] = cost; sumC = sumC + cost; end
    end
    if #g < 2 or #c < 2 then return nil; end
    local r = { frames = #g, fps = #g / sumG, gapAvg = sumG / #g * 1000, costAvg = sumC / #c * 1000 };
    r.gapP95 = percentile(g, 0.95) * 1000;
    r.costP95 = percentile(c, 0.95) * 1000;
    r.costMax = c[#c] * 1000;
    r.wall = M.wall == true;
    return r;
end

---One line for chat.
function M.line(seconds)
    local r = M.stats(seconds);
    if not r then return 'fps: not enough frames yet.'; end
    return ('fps %.1f | frame %.1f ms (p95 %.1f) | XIHQ %.2f ms (p95 %.2f, worst %.1f)%s'):format(
        r.fps, r.gapAvg, r.gapP95, r.costAvg, r.costP95, r.costMax, r.wall and '' or ' | CPU clock, not wall');
end

---LuaJIT's state, for chat: is its compiler on (Lua is several times slower with it off).
function M.jitLine()
    local ok, jit = pcall(require, 'jit');
    if not ok or type(jit) ~= 'table' then return 'jit: not available.'; end
    local okS, st = pcall(function () return { jit.status() }; end);
    local on = okS and st[1] == true;
    local feats = {};
    if okS then for i = 2, #st do feats[#feats + 1] = tostring(st[i]); end end
    return ('jit: %s (%s, %s/%s) %s'):format(on and 'ON' or 'OFF', tostring(jit.version), tostring(jit.os), tostring(jit.arch),
        table.concat(feats, ' '));
end

---Turns LuaJIT's compiler on or off (an A/B for the person at the phone); returns jitLine after.
function M.jit(on)
    local ok, jit = pcall(require, 'jit');
    if ok and type(jit) == 'table' then
        if on == true and jit.on then pcall(jit.on); pcall(jit.flush);
        elseif on == false and jit.off then pcall(jit.off); pcall(jit.flush); end
    end
    return M.jitLine();
end

return M;
