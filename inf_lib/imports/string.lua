-- lib.string.random(pattern, length)
--   1 digit, A uppercase letter, a lowercase letter, . any letter or digit,
--   ^x literal x, [abc] one of a, b, c. Anything else is literal.
--   With length, the pattern repeats until that many characters are produced.
local S = {}

local DIGITS, UPPER, LOWER = '0123456789', 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'abcdefghijklmnopqrstuvwxyz'
local ALNUM = DIGITS .. UPPER .. LOWER

math.randomseed(IsDuplicityVersion() and os.time() or GetGameTimer())

local function pick(set)
    local i = math.random(1, #set)
    return set:sub(i, i)
end

function S.random(pattern, length)
    local tokens, i = {}, 1
    while i <= #pattern do
        local c = pattern:sub(i, i)
        if c == '^' then
            tokens[#tokens + 1] = { lit = pattern:sub(i + 1, i + 1) }
            i = i + 2
        elseif c == '[' and pattern:find(']', i + 1, true) then
            local close = pattern:find(']', i + 1, true)
            tokens[#tokens + 1] = { set = pattern:sub(i + 1, close - 1) }
            i = close + 1
        else
            tokens[#tokens + 1] = { t = c }
            i = i + 1
        end
    end
    if #tokens == 0 then return '' end

    local out = {}
    for n = 1, length or #tokens do
        local tok = tokens[((n - 1) % #tokens) + 1]
        local ch
        if tok.lit then ch = tok.lit
        elseif tok.set then ch = tok.set ~= '' and pick(tok.set) or ''
        elseif tok.t == '1' then ch = pick(DIGITS)
        elseif tok.t == 'A' then ch = pick(UPPER)
        elseif tok.t == 'a' then ch = pick(LOWER)
        elseif tok.t == '.' then ch = pick(ALNUM)
        else ch = tok.t end
        out[#out + 1] = ch
    end
    return table.concat(out)
end

return S
