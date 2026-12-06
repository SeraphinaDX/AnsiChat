-- modkick.lua: kick users who use transphobic slurs in channels you moderate.
-- You need channel op (or equivalent) for the KICK to succeed.

local ENABLED = true

local KICK_REASON = "Transphobic language is not allowed here."

-- Nicks that are never kicked (lower-case). Add trusted people or bots.
local EXEMPT = {
    -- ["somefriend"] = true,
}

-- Channels to watch, lower-case. Leave empty to watch every channel you are in.
local CHANNELS = {
    ["#librespeech"] = true,
}

-- Blocklist. Matched as whole words after normalisation, so "tr@nny" and
-- "TRANNY" are caught but a word that merely contains one is not.
-- Add plurals and variants explicitly. Edit freely.
local WORDS = {
    "words", "that",
    "are", "banned",
    "go", "here"
}

-- Common character substitutions used to dodge filters.
local LEET = { ["@"] = "a", ["0"] = "o", ["1"] = "i", ["3"] = "e", ["$"] = "s", ["5"] = "s" }

local function normalise(text)
text = text:lower()
text = text:gsub("[@01$35]", LEET)
text = text:gsub("[^%a]", " ")      -- everything else becomes a separator
return " " .. text .. " "
end

local function find_bad_word(text)
local clean = normalise(text)
for _, w in ipairs(WORDS) do
    if clean:find(" " .. w .. " ", 1, true) then
        return w
        end
        end
        return nil
        end

        local function is_channel(target)
        local c = target:sub(1, 1)
        return c == "#" or c == "&"
        end

        ansichat.on("privmsg", function(ev)
        if not ENABLED or not ev.text or not ev.target then return end
            if not is_channel(ev.target) then return end   -- ignore private messages

                local chan = ev.target:lower()
                if next(CHANNELS) ~= nil and not CHANNELS[chan] then return end

                    -- ev.source may be a bare nick or nick!user@host; keep just the nick.
                    local nick = (ev.source or ""):match("^[^!]+")
                    if not nick or nick == "" then return end
                        if nick:lower() == ansichat.nick(ev.server):lower() then return end
                            if EXEMPT[nick:lower()] then return end

                                -- CTCP ACTION (/me) arrives as a PRIVMSG wrapped in \001 characters.
                                local text = ev.text:gsub("\001ACTION ?", ""):gsub("\001", "")

                                if find_bad_word(text) then
                                    ansichat.raw("KICK " .. ev.target .. " " .. nick .. " :" .. KICK_REASON, ev.server)
                                    ansichat.print("modkick: kicked " .. nick .. " from " .. ev.target, ev.server, ev.target)
                                    end
                                    end)

        -- If the server refuses (you are not an op), say so.
        ansichat.on("482", function(ev)
        local chan = ev.params and ev.params[2] or "the channel"
        ansichat.print("modkick: cannot kick in " .. chan .. " (not a channel operator)", ev.server)
        end)

        -- /modkick on|off to toggle without reloading.
        ansichat.command("modkick", function(ctx)
        local arg = ctx.args:lower():match("^%s*(%a*)")
        if arg == "on" then
            ENABLED = true
            elseif arg == "off" then
                ENABLED = false
                else
                    ansichat.print("usage: /modkick on|off (currently " .. (ENABLED and "on" or "off") .. ")")
                    return
                    end
                    ansichat.print("modkick is now " .. (ENABLED and "on" or "off"))
                    end)
