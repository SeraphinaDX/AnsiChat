-- Tarot card reader for Copperline IRC client
-- Commands:
--   !tarot              - three-card spread (Past, Present, Future)
--   !tarot 1            - single random card
--   !tarot 3            - three random cards
--   !tarot spread       - three-card spread (Past, Present, Future)

local tarot_cards = {
    -- Major Arcana (0-21)
    "The Fool",
    "The Magician",
    "The High Priestess",
    "The Empress",
    "The Emperor",
    "The Hierophant",
    "The Lovers",
    "The Chariot",
    "Strength",
    "The Hermit",
    "Wheel of Fortune",
    "Justice",
    "The Hanged Man",
    "Death",
    "Temperance",
    "The Devil",
    "The Tower",
    "The Star",
    "The Moon",
    "The Sun",
    "Judgement",
    "The World",
    
    -- Minor Arcana - Wands (22-35)
    "Ace of Wands",
    "Two of Wands",
    "Three of Wands",
    "Four of Wands",
    "Five of Wands",
    "Six of Wands",
    "Seven of Wands",
    "Eight of Wands",
    "Nine of Wands",
    "Ten of Wands",
    "Page of Wands",
    "Knight of Wands",
    "Queen of Wands",
    "King of Wands",
    
    -- Minor Arcana - Cups (36-49)
    "Ace of Cups",
    "Two of Cups",
    "Three of Cups",
    "Four of Cups",
    "Five of Cups",
    "Six of Cups",
    "Seven of Cups",
    "Eight of Cups",
    "Nine of Cups",
    "Ten of Cups",
    "Page of Cups",
    "Knight of Cups",
    "Queen of Cups",
    "King of Cups",
    
    -- Minor Arcana - Swords (50-63)
    "Ace of Swords",
    "Two of Swords",
    "Three of Swords",
    "Four of Swords",
    "Five of Swords",
    "Six of Swords",
    "Seven of Swords",
    "Eight of Swords",
    "Nine of Swords",
    "Ten of Swords",
    "Page of Swords",
    "Knight of Swords",
    "Queen of Swords",
    "King of Swords",
    
    -- Minor Arcana - Pentacles (64-77)
    "Ace of Pentacles",
    "Two of Pentacles",
    "Three of Pentacles",
    "Four of Pentacles",
    "Five of Pentacles",
    "Six of Pentacles",
    "Seven of Pentacles",
    "Eight of Pentacles",
    "Nine of Pentacles",
    "Ten of Pentacles",
    "Page of Pentacles",
    "Knight of Pentacles",
    "Queen of Pentacles",
    "King of Pentacles",
}

local function draw_cards(count)
    local selected_cards = {}
    for i = 1, count do
        table.insert(selected_cards, tarot_cards[math.random(#tarot_cards)])
    end
    return selected_cards
end

local function handle_tarot_command(ev)
    local args = ev.text:match("^!tarot%s+(.+)$")
    local mode = args or "spread"
    
    local response = ""
    
    if mode == "spread" then
        -- Three-card spread: Past, Present, Future
        local cards = draw_cards(3)
        response = "Past: " .. cards[1] .. " | Present: " .. cards[2] .. " | Future: " .. cards[3]
    else
        -- Numeric mode
        local num_cards = tonumber(mode) or 1
        
        -- Validate card count
        if num_cards < 1 then
            num_cards = 1
        elseif num_cards > 50 then
            num_cards = 50
        end
        
        local cards = draw_cards(num_cards)
        response = table.concat(cards, " | ")
    end
    
    -- Send result to IRC
    copperline.message(ev.target, response, ev.server)
end

-- Hook into PRIVMSG events
copperline.on("privmsg", function(ev)
    if ev.text and ev.text:match("^!tarot") then
        handle_tarot_command(ev)
    end
end)

-- Print confirmation on startup
copperline.on("startup", function()
    copperline.print("tarot.lua loaded - use !tarot [number|spread]")
end)
