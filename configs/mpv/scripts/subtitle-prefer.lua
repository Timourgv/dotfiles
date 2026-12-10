-- subtitle-prefer.lua
--
-- Auto-select an English subtitle track on file load, avoiding SDH/HoH
-- variants when a plain English track exists.
--
-- Behavior:
--  * If an English, non-SDH track is already selected (manual choice or
--    watch-later restore), it is left untouched.
--  * Otherwise picks the best English track: non-forced, non-SDH preferred,
--    default-flagged preferred as a tiebreak, earlier tracks first.
--  * If the only English track is SDH, it is still selected (most useful);
--    set PREFER_SDH_OVER_NONE to false to skip those files instead.
--  * If no English track exists at all, mpv's own selection is left alone.

local mp = require 'mp'

local PREFER_SDH_OVER_NONE = true

local AVOID_PATTERNS = {
    "sdh",
    "hoh",
    "hearing impaired",
    "hearing%-impaired",
    "hard of hearing",
    "closed capt",
    "for the deaf",
}

local function title_penalty(title)
    if not title then return 0 end
    local t = title:lower()
    for _, p in ipairs(AVOID_PATTERNS) do
        if t:find(p) then return 1 end
    end
    return 0
end

local function is_english(lang)
    if not lang then return false end
    local l = lang:lower()
    return l == "en" or l == "eng" or l:sub(1, 3) == "en-"
end

local function pick_subtitle()
    local sid = mp.get_property_number("sid", 0)
    local tracks = mp.get_property_native("track-list") or {}
    local current = nil
    for _, t in ipairs(tracks) do
        if t.type == "sub" and t.id == sid then
            current = t
        end
    end

    local current_lang = current and (current.lang or current.language) or nil
    if current and is_english(current_lang) and title_penalty(current.title) == 0 then
        return -- already plain English: keep it
    end

    local best, best_score = nil, -math.huge
    for _, t in ipairs(tracks) do
        local lang = t.lang or t.language
        if t.type == "sub" and is_english(lang) and not t.forced then
            local score = 10 - 5 * title_penalty(t.title) - 0.01 * t.id
            if t.default then score = score + 1 end
            if score > best_score then
                best, best_score = t, score
            end
        end
    end

    if not best then return end

    -- best is only-SDH quality and user prefers leaving it alone
    if best_score < 6 and not PREFER_SDH_OVER_NONE then return end

    if current and current.id == best.id then return end

    mp.set_property("sid", best.id)
end

mp.register_event("file-loaded", pick_subtitle)
