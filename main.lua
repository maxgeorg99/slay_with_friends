-- main.lua
-- Simple Slay-the-Spire-like prototype structure with character selection
unpack = unpack or table.unpack
math.randomseed(os.time())

local state = "splash"
local splashTimer = 2 -- seconds
local logo

-- CHARACTER SELECTION
local selectedCharacter = nil
local characterSelectY = 0 -- for animation
local currentCharacterIndex = 1 -- for cycling through characters

-- SHOP STATE
local shopCards = {}
local shopCardWidth, shopCardHeight = 120, 180
local selectedShopCard = nil

-- REWARD STATE
local rewardCards = {}
local selectedRewardCard = nil

-- CHARACTERS DATA
local characters = {
    fighter = {
        name = "Til the Fighter",
        description = "A brave warrior with combat experience. Strong attacks and solid defense.",
        hp = 70,
        maxHp = 70,
        gold = 100,
        sprite = "player_fighter",
        startingDeck = {
            {card = "strike", count = 5},
            {card = "defend", count = 4},
            {card = "heavy_blow", count = 1}
        }
    },
    rogue = {
        name = "Marc the Rogue",
        description = "A nimble assassin who strikes from the shadows. Fast attacks and poison abilities.",
        hp = 50,
        maxHp = 50,
        gold = 120,
        sprite = "player_rogue",
        startingDeck = {
            {card = "quick_strike", count = 4},
            {card = "dodge", count = 3},
            {card = "poison_blade", count = 2},
            {card = "shadow_step", count = 1}
        }
    },
    mage = {
        name = "Max the Mage",
        description = "A powerful spellcaster wielding elemental magic. High damage spells and magical shields.",
        hp = 45,
        maxHp = 45,
        gold = 110,
        sprite = "player_mage",
        startingDeck = {
            {card = "magic_missile", count = 4},
            {card = "mana_shield", count = 3},
            {card = "fireball", count = 2},
            {card = "arcane_intellect", count = 1}
        }
    },
    healer = {
        name = "Chris the Healer",
        description = "A holy warrior who channels divine power. Healing abilities and radiant damage.",
        hp = 60,
        maxHp = 60,
        gold = 90,
        sprite = "player_healer",
        startingDeck = {
            {card = "holy_strike", count = 4},
            {card = "blessing", count = 3},
            {card = "heal", count = 2},
            {card = "divine_protection", count = 1}
        }
    }
}

-- Get character keys in order
local characterKeys = {"fighter", "rogue", "mage", "healer"}

-- LEVEL / MAP SELECTION
local selectedNode = nil
local map = {}
local nodeRadius = 28
local hoverNode = nil

-- GAME STATE
game = {
    player = { hp = 50, maxHp = 50, energy = 3, gold = 100, deck = {}, hand = {}, discard = {}, drawPile = {} },
    enemy  = { hp = 30, maxHp = 30, intent = "attack" }
}

-- EXPANDED CARDS LIBRARY
cards = {
    -- Fighter cards
    strike = { name="Strike", cost=1, type="attack", damage=6, icon="sword", price=15, rarity="common", description="Deal 6 damage" },
    defend = { name="Defend", cost=1, type="skill", block=5, icon="shield", price=15, rarity="common", description="Gain 5 block" },
    heavy_blow = { name="Heavy Blow", cost=2, type="attack", damage=14, icon="sword", price=25, rarity="common", description="Deal 14 damage" },
    
    -- Rogue cards
    quick_strike = { name="Quick Strike", cost=1, type="attack", damage=4, icon="dagger", price=12, rarity="common", description="Deal 4 damage. Draw 1 card." },
    dodge = { name="Dodge", cost=1, type="skill", block=4, icon="dagger", price=14, rarity="common", description="Gain 4 block. Draw 1 card." },
    poison_blade = { name="Poison Blade", cost=1, type="attack", damage=3, icon="dagger", price=20, rarity="common", description="Deal 3 damage. Apply 2 poison." },
    shadow_step = { name="Shadow Step", cost=0, type="skill", block=3, icon="dagger", price=18, rarity="common", description="Gain 3 block. Draw 2 cards." },
    
    -- Mage cards
    magic_missile = { name="Magic Missile", cost=1, type="attack", damage=5, icon="magic", price=16, rarity="common", description="Deal 5 magic damage" },
    mana_shield = { name="Mana Shield", cost=1, type="skill", block=6, icon="magic", price=16, rarity="common", description="Gain 6 block" },
    fireball = { name="Fireball", cost=2, type="attack", damage=12, icon="magic", price=28, rarity="common", description="Deal 12 fire damage" },
    arcane_intellect = { name="Arcane Intellect", cost=1, type="skill", effect="draw", icon="magic", price=22, rarity="common", description="Draw 3 cards" },
    
    -- Healer cards
    holy_strike = { name="Holy Strike", cost=1, type="attack", damage=5, icon="holy", price=15, rarity="common", description="Deal 5 holy damage" },
    blessing = { name="Blessing", cost=1, type="skill", block=4, heal=2, icon="holy", price=20, rarity="common", description="Gain 4 block. Heal 2 HP." },
    heal = { name="Heal", cost=1, type="skill", heal=8, icon="holy", price=25, rarity="common", description="Restore 8 HP" },
    divine_protection = { name="Divine Protection", cost=2, type="skill", block=10, icon="holy", price=30, rarity="common", description="Gain 10 block" },
    
    -- Shop cards (placeholders)
    heavy_strike = { name="Heavy Strike", cost=2, type="attack", damage=14, icon="sword", price=30, rarity="common", description="Deal 14 damage" },
    shield_bash = { name="Shield Bash", cost=1, type="attack", damage=5, block=3, icon="shield", price=25, rarity="common", description="Deal 5 damage and gain 3 block" },
    power_up = { name="Power Up", cost=1, type="skill", effect="draw", icon="shield", price=35, rarity="uncommon", description="Draw 2 cards" },
    fire_ball = { name="Fire Ball", cost=2, type="attack", damage=12, icon="sword", price=40, rarity="uncommon", description="Deal 12 damage" },
    heal_potion = { name="Heal Potion", cost=0, type="skill", heal=15, icon="shield", price=50, rarity="uncommon", description="Restore 15 HP" },
    iron_will = { name="Iron Will", cost=1, type="skill", block=8, icon="shield", price=45, rarity="uncommon", description="Gain 8 block" },
    
    -- Reward cards (placeholders)
    sword_mastery = { name="Sword Mastery", cost=0, type="skill", effect="permanent", icon="sword", rarity="rare", description="All attacks deal +2 damage (permanent)" },
    armor_upgrade = { name="Armor Upgrade", cost=0, type="skill", effect="permanent", icon="shield", rarity="rare", description="Start each combat with 5 block" },
    energy_boost = { name="Energy Boost", cost=0, type="skill", effect="permanent", icon="sword", rarity="rare", description="Start each combat with +1 energy" }
}

-- Initialize player with selected character
function initializePlayer(characterKey)
    local character = characters[characterKey]
    game.player.hp = character.hp
    game.player.maxHp = character.maxHp
    game.player.energy = 3
    game.player.gold = character.gold
    game.player.deck = {}
    game.player.hand = {}
    game.player.discard = {}
    game.player.drawPile = {}
    
    -- Build deck from character's starting deck
    for _, deckCard in ipairs(character.startingDeck) do
        for i = 1, deckCard.count do
            table.insert(game.player.deck, cards[deckCard.card])
        end
    end
    
    -- Setup draw pile and draw initial hand
    game.player.drawPile = {unpack(game.player.deck)}
    shuffle(game.player.drawPile)
    drawCards(5)
end

-- Shuffle deck
function shuffle(t)
    for i = #t, 2, -1 do
        local j = math.random(i)
        t[i], t[j] = t[j], t[i]
    end
end

-- Draw cards
function drawCards(n)
    for i = 1, n do
        if #game.player.drawPile == 0 then
            if #game.player.discard == 0 then break end -- no more cards
            game.player.drawPile = game.player.discard
            game.player.discard = {}
            shuffle(game.player.drawPile)
        end
        local card = table.remove(game.player.drawPile)
        if card then table.insert(game.player.hand, card) end
    end
end

-- Play card
function playCard(cardIndex)
    local card = game.player.hand[cardIndex]
    if not card or card.cost > game.player.energy then return end
    game.player.energy = game.player.energy - card.cost
    
    if card.type == "attack" then
        game.enemy.hp = game.enemy.hp - (card.damage or 0)
    elseif card.type == "skill" then
        if card.block then
            game.player.block = (game.player.block or 0) + card.block
        end
        if card.heal then
            game.player.hp = math.min(game.player.maxHp, game.player.hp + card.heal)
        end
        if card.effect == "draw" then
            local drawAmount = 2
            if card.name == "Arcane Intellect" then drawAmount = 3 end
            if card.name == "Quick Strike" or card.name == "Dodge" then drawAmount = 1 end
            if card.name == "Shadow Step" then drawAmount = 2 end
            drawCards(drawAmount)
        end
    end
    
    -- Special card effects
    if card.name == "Quick Strike" or card.name == "Dodge" then
        drawCards(1)
    elseif card.name == "Shadow Step" then
        drawCards(2)
    end
    
    table.insert(game.player.discard, card)
    table.remove(game.player.hand, cardIndex)
end

-- Enemy turn
function enemyTurn()
    if game.enemy.intent == "attack" then
        local dmg = 8
        local block = game.player.block or 0
        local net = math.max(0, dmg - block)
        game.player.hp = game.player.hp - net
    end
    game.player.block = 0
    game.player.energy = 3
    drawCards(5)
end

-- Generate shop cards
function generateShopCards()
    shopCards = {}
    local availableCards = {"heavy_strike", "shield_bash", "power_up", "fire_ball", "heal_potion", "iron_will"}
    
    -- Shuffle and take 6 cards
    shuffle(availableCards)
    for i = 1, math.min(6, #availableCards) do
        table.insert(shopCards, {
            card = cards[availableCards[i]],
            sold = false
        })
    end
end

-- Generate reward cards
function generateRewardCards()
    rewardCards = {}
    local availableRewards = {"sword_mastery", "armor_upgrade", "energy_boost"}
    
    -- Shuffle and take 3 cards
    shuffle(availableRewards)
    for i = 1, math.min(3, #availableRewards) do
        table.insert(rewardCards, cards[availableRewards[i]])
    end
end

-- Buy shop card
function buyShopCard(index)
    local shopItem = shopCards[index]
    if shopItem and not shopItem.sold and game.player.gold >= shopItem.card.price then
        game.player.gold = game.player.gold - shopItem.card.price
        table.insert(game.player.deck, shopItem.card)
        shopItem.sold = true
        return true
    end
    return false
end

-- Take reward card
function takeRewardCard(index)
    local card = rewardCards[index]
    if card then
        table.insert(game.player.deck, card)
        selectedRewardCard = index
        return true
    end
    return false
end

function love.keypressed(key)
    if state == "character_select" then
        if key == "left" or key == "a" then
            currentCharacterIndex = currentCharacterIndex - 1
            if currentCharacterIndex < 1 then
                currentCharacterIndex = #characterKeys
            end
        elseif key == "right" or key == "d" then
            currentCharacterIndex = currentCharacterIndex + 1
            if currentCharacterIndex > #characterKeys then
                currentCharacterIndex = 1
            end
        elseif key == "return" or key == "space" then
            selectedCharacter = characterKeys[currentCharacterIndex]
            initializePlayer(selectedCharacter)
            createMap()
            state = "level_select"
        elseif key == "1" then
            selectedCharacter = "fighter"
            initializePlayer(selectedCharacter)
            createMap()
            state = "level_select"
        elseif key == "2" then
            selectedCharacter = "rogue"
            initializePlayer(selectedCharacter)
            createMap()
            state = "level_select"
        elseif key == "3" then
            selectedCharacter = "mage"
            initializePlayer(selectedCharacter)
            createMap()
            state = "level_select"
        elseif key == "4" then
            selectedCharacter = "healer"
            initializePlayer(selectedCharacter)
            createMap()
            state = "level_select"
        end
    elseif state == "shop" then
        if key == "return" or key == "escape" then
            state = "level_select"
        end
    elseif state == "reward" then
        if key == "return" or key == "escape" then
            if selectedRewardCard then
                state = "level_select"
            end
        end
    elseif state == "game" then
        if game.player.hp <= 0 then
            -- Game over state - handle restart
            if key == "r" then
                -- Restart game
                selectedCharacter = nil
                selectedNode = nil
                selectedShopCard = nil
                selectedRewardCard = nil
                shopCards = {}
                rewardCards = {}
                draggingCard = nil
                currentCharacterIndex = 1
                state = "character_select"
            end
        else
            -- Normal game state
            if key == "space" then 
                enemyTurn() 
            end
        end
    end
end

-- Somewhere global
cardWidth, cardHeight = 100, 150
handY = 400
draggingCard = nil
playZone = {x=100, y=100, w=600, h=300} -- enemy hitbox area

-- Calculate hand positions
function cardPosition(i)
    local startX = 200
    return startX + (i-1)*(cardWidth+20), handY
end

-- Calculate shop card positions
function shopCardPosition(i)
    local cols = 3
    local row = math.floor((i-1) / cols)
    local col = (i-1) % cols
    local startX = 100
    local startY = 150
    return startX + col * (shopCardWidth + 20), startY + row * (shopCardHeight + 30)
end

-- Calculate reward card positions
function rewardCardPosition(i)
    local startX = 150
    local startY = 200
    return startX + (i-1) * (shopCardWidth + 30), startY
end

-- Check if mouse inside rect
function insideRect(mx, my, x, y, w, h)
    return mx >= x and mx <= x+w and my >= y and my <= y+h
end

-- Draw one card
function drawCard(card, x, y, isDragging, isSold)
    if isSold then
        love.graphics.setColor(0.3, 0.3, 0.3, 0.5)
    else
        love.graphics.setColor(1,1,1)
    end
    love.graphics.rectangle("line", x, y, cardWidth, cardHeight)
    
    if isSold then
        love.graphics.setColor(0.1, 0.1, 0.1, 0.3)
    else
        love.graphics.setColor(1,1,1,0.1)
    end
    love.graphics.rectangle("fill", x, y, cardWidth, cardHeight)
    
    if isSold then
        love.graphics.setColor(0.5, 0.5, 0.5)
    else
        love.graphics.setColor(1,1,1)
    end

    -- Draw icon at the top center of the card
    if card.icon and sprites[card.icon] and not isSold then
        local icon = sprites[card.icon]
        local scale = 0.5
        local iw, ih = icon:getWidth(), icon:getHeight()
        local iconX = x + (cardWidth - iw * scale) / 2
        local iconY = y + 5
        love.graphics.draw(icon, iconX, iconY, 0, scale, scale)
    end

    -- Draw text below the icon
    local textY = y + 60
    love.graphics.print(card.name, x+5, textY)
    love.graphics.print("Cost: "..card.cost, x+5, textY + 15)
    if card.damage then
        love.graphics.print("DMG: "..card.damage, x+5, textY + 30)
    end
    if card.block then
        love.graphics.print("Block: "..card.block, x+5, textY + 45)
    end
    if card.heal then
        love.graphics.print("Heal: "..card.heal, x+5, textY + 60)
    end

    if isSold then
        love.graphics.setColor(1, 0, 0)
        love.graphics.printf("SOLD", x, y + cardHeight/2 - 10, cardWidth, "center")
    end

    if isDragging then
        love.graphics.setColor(1,0,0) -- highlight border
        love.graphics.rectangle("line", x-2, y-2, cardWidth+4, cardHeight+4)
        love.graphics.setColor(1,1,1)
    end
end

-- Draw shop card (larger)
function drawShopCard(card, x, y, isSold, isSelected)
    if isSold then
        love.graphics.setColor(0.3, 0.3, 0.3, 0.5)
    else
        love.graphics.setColor(1,1,1)
    end
    
    if isSelected then
        love.graphics.setColor(1, 1, 0) -- yellow highlight
        love.graphics.rectangle("line", x-3, y-3, shopCardWidth+6, shopCardHeight+6)
    end
    
    if isSold then
        love.graphics.setColor(0.3, 0.3, 0.3)
    else
        love.graphics.setColor(1,1,1)
    end
    love.graphics.rectangle("line", x, y, shopCardWidth, shopCardHeight)
    
    if isSold then
        love.graphics.setColor(0.1, 0.1, 0.1, 0.3)
    else
        love.graphics.setColor(1,1,1,0.1)
    end
    love.graphics.rectangle("fill", x, y, shopCardWidth, shopCardHeight)
    
    if isSold then
        love.graphics.setColor(0.5, 0.5, 0.5)
    else
        love.graphics.setColor(1,1,1)
    end

    -- Draw icon
    if card.icon and sprites[card.icon] and not isSold then
        local icon = sprites[card.icon]
        local scale = 0.6
        local iw, ih = icon:getWidth(), icon:getHeight()
        local iconX = x + (shopCardWidth - iw * scale) / 2
        local iconY = y + 5
        love.graphics.draw(icon, iconX, iconY, 0, scale, scale)
    end

    -- Draw text
    local textY = y + 70
    love.graphics.print(card.name, x+5, textY)
    love.graphics.print("Cost: "..card.cost, x+5, textY + 15)
    if card.price then
        love.graphics.setColor(1, 1, 0) -- gold color
        love.graphics.print("Price: "..card.price, x+5, textY + 30)
        love.graphics.setColor(1, 1, 1)
    end
    
    if card.damage then
        love.graphics.print("DMG: "..card.damage, x+5, textY + 45)
    end
    if card.block then
        love.graphics.print("Block: "..card.block, x+5, textY + 60)
    end
    if card.heal then
        love.graphics.print("Heal: "..card.heal, x+5, textY + 75)
    end

    -- Description (small font)
    if card.description then
        local font = love.graphics.getFont()
        local fontSize = font:getHeight()
        local _, wrappedText = font:getWrap(card.description, shopCardWidth - 10)
        for i, line in ipairs(wrappedText) do
            if i <= 2 then -- max 2 lines
                love.graphics.print(line, x+5, textY + 90 + (i-1) * 12)
            end
        end
    end

    if isSold then
        love.graphics.setColor(1, 0, 0)
        love.graphics.printf("SOLD", x, y + shopCardHeight/2 - 10, shopCardWidth, "center")
    end
end

-- Draw character selection screen
function drawCharacterSelect()
    love.graphics.setColor(0.1, 0.1, 0.15) -- dark background
    love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
    
    -- Title
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("SELECT YOUR CHARACTER", 0, 50 + characterSelectY, love.graphics.getWidth(), "center")
    
    -- Character indicators
    local indicatorY = 120 + characterSelectY
    love.graphics.setColor(0.6, 0.6, 0.6)
    love.graphics.printf("◀  " .. currentCharacterIndex .. " / " .. #characterKeys .. "  ▶", 0, indicatorY, love.graphics.getWidth(), "center")
    
    -- Current character
    local characterKey = characterKeys[currentCharacterIndex]
    local character = characters[characterKey]
    
    -- Character card
    local cardX = love.graphics.getWidth() / 2 - 180
    local cardY = 160 + characterSelectY
    local cardW, cardH = 360, 280
    
    -- Card background
    love.graphics.setColor(0.2, 0.15, 0.3)
    love.graphics.rectangle("fill", cardX, cardY, cardW, cardH, 10, 10)
    love.graphics.setColor(1, 1, 1)
    love.graphics.rectangle("line", cardX, cardY, cardW, cardH, 10, 10)
    
    -- Character sprite (if available)
    local spriteKey = character.sprite or "player"
    if sprites[spriteKey] then
        local scale = 1.5
        local sprite = sprites[spriteKey]
        local spriteX = cardX + 30
        local spriteY = cardY + 40
        love.graphics.setColor(1, 1, 1)
        love.graphics.draw(sprite, spriteX, spriteY, 0, scale, scale)
    end
    
    -- Character info
    love.graphics.setColor(1, 1, 1)
    love.graphics.print(character.name, cardX + 20, cardY + 20)
    love.graphics.print("HP: " .. character.hp .. "/" .. character.maxHp, cardX + 200, cardY + 40)
    love.graphics.print("Starting Gold: " .. character.gold, cardX + 200, cardY + 60)
    
    -- Starting deck preview
    love.graphics.print("Starting Deck:", cardX + 200, cardY + 90)
    local deckY = cardY + 110
    for i, deckCard in ipairs(character.startingDeck) do
        local cardInfo = cards[deckCard.card]
        if cardInfo then
            love.graphics.print("• " .. cardInfo.name .. " x" .. deckCard.count, cardX + 210, deckY + (i-1) * 15)
        end
    end
    
    -- Description (word wrap)
    local font = love.graphics.getFont()
    local _, wrappedText = font:getWrap(character.description, cardW - 40)
    for i, line in ipairs(wrappedText) do
        if i <= 3 then -- max 3 lines
            love.graphics.print(line, cardX + 20, cardY + 200 + (i-1) * 18)
        end
    end
    
    -- Instructions
    love.graphics.setColor(0.8, 0.8, 0.8)
    love.graphics.printf("← → or A/D to change character", 0, cardY + cardH + 30, love.graphics.getWidth(), "center")
    love.graphics.printf("ENTER or SPACE to select  |  1-4 for quick select", 0, cardY + cardH + 50, love.graphics.getWidth(), "center")
    
    -- Quick select numbers
    love.graphics.setColor(0.6, 0.6, 0.6)
    local quickSelectY = cardY + cardH + 80
    for i, key in ipairs(characterKeys) do
        local char = characters[key]
        local color = (i == currentCharacterIndex) and {1, 1, 0} or {0.6, 0.6, 0.6}
        love.graphics.setColor(color)
        love.graphics.print(i .. ": " .. char.name, 50 + (i-1) * 180, quickSelectY)
    end
end

-- Draw shop screen
function drawShop()
    love.graphics.setColor(0.1, 0.1, 0.15) -- dark blue background
    love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
    
    -- Title
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("MERCHANT SHOP", 0, 20, love.graphics.getWidth(), "center")
    love.graphics.printf("Click on cards to purchase them", 0, 45, love.graphics.getWidth(), "center")
    
    -- Player gold
    love.graphics.setColor(1, 1, 0)
    love.graphics.print("Gold: " .. game.player.gold, 20, 80)
    
    -- Shop cards
    for i, shopItem in ipairs(shopCards) do
        local x, y = shopCardPosition(i)
        local isSelected = (selectedShopCard == i)
        drawShopCard(shopItem.card, x, y, shopItem.sold, isSelected)
    end
    
    -- Instructions
    love.graphics.setColor(0.8, 0.8, 0.8)
    love.graphics.printf("Press [ESC] or [ENTER] to leave shop", 0, love.graphics.getHeight() - 30, love.graphics.getWidth(), "center")
end

-- Draw reward screen
function drawReward()
    love.graphics.setColor(0.1, 0.15, 0.1) -- dark green background
    love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
    
    -- Title
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("CHOOSE YOUR REWARD", 0, 50, love.graphics.getWidth(), "center")
    love.graphics.printf("Click on a card to add it to your deck", 0, 75, love.graphics.getWidth(), "center")
    
    -- Reward cards
    for i, card in ipairs(rewardCards) do
        local x, y = rewardCardPosition(i)
        local isSelected = (selectedRewardCard == i)
        drawShopCard(card, x, y, false, isSelected)
    end
    
    -- Instructions
    love.graphics.setColor(0.8, 0.8, 0.8)
    if selectedRewardCard then
        love.graphics.printf("Press [ESC] or [ENTER] to continue", 0, love.graphics.getHeight() - 30, love.graphics.getWidth(), "center")
    else
        love.graphics.printf("Select a reward card", 0, love.graphics.getHeight() - 30, love.graphics.getWidth(), "center")
    end
end

function love.mousepressed(mx, my, button)
    if button ~= 1 then return end

    if state == "character_select" then
        -- character card area
        local cardX = love.graphics.getWidth() / 2 - 180
        local cardY = 160 + characterSelectY
        local cardW, cardH = 360, 280
        if insideRect(mx, my, cardX, cardY, cardW, cardH) then
            selectedCharacter = characterKeys[currentCharacterIndex]
            initializePlayer(selectedCharacter)
            createMap()
            state = "level_select"
            return
        end
        
        -- Left/right arrows for character selection (visual click areas)
        local arrowY = 120 + characterSelectY
        local leftArrowX = love.graphics.getWidth() / 2 - 100
        local rightArrowX = love.graphics.getWidth() / 2 + 80
        if insideRect(mx, my, leftArrowX - 20, arrowY - 10, 40, 20) then
            currentCharacterIndex = currentCharacterIndex - 1
            if currentCharacterIndex < 1 then
                currentCharacterIndex = #characterKeys
            end
            return
        elseif insideRect(mx, my, rightArrowX - 20, arrowY - 10, 40, 20) then
            currentCharacterIndex = currentCharacterIndex + 1
            if currentCharacterIndex > #characterKeys then
                currentCharacterIndex = 1
            end
            return
        end
    elseif state == "level_select" then
        -- click on nodes
        for _, node in ipairs(map) do
            local dx = mx - node.x
            local dy = my - node.y
            if math.sqrt(dx*dx + dy*dy) <= nodeRadius + 6 then
                selectedNode = node.index
                if node.type == "monster" then
                    game.enemy = { hp = 30 + node.index * 5, maxHp = 30 + node.index * 5, block = 0, intent = "attack" }
                    state = "game"
                    return
                elseif node.type == "shop" then
                    generateShopCards()
                    state = "shop"
                    return
                elseif node.type == "elite" then
                    game.enemy = { hp = 60 + node.index * 8, maxHp = 60 + node.index * 8, block = 0, intent = "attack" }
                    state = "game"
                    return
                end
            end
        end
    elseif state == "shop" then
        -- click on shop cards
        for i, shopItem in ipairs(shopCards) do
            local x, y = shopCardPosition(i)
            if insideRect(mx, my, x, y, shopCardWidth, shopCardHeight) then
                if not shopItem.sold then
                    selectedShopCard = i
                    if buyShopCard(i) then
                        -- Purchase successful
                    else
                        -- Not enough gold - could add feedback here
                    end
                end
                return
            end
        end
    elseif state == "reward" then
        -- click on reward cards
        for i, card in ipairs(rewardCards) do
            local x, y = rewardCardPosition(i)
            if insideRect(mx, my, x, y, shopCardWidth, shopCardHeight) then
                takeRewardCard(i)
                return
            end
        end
    elseif state == "game" then
        -- card drag code
        for i, card in ipairs(game.player.hand) do
            local x, y = cardPosition(i)
            if insideRect(mx, my, x, y, cardWidth, cardHeight) then
                draggingCard = {
                    index = i,
                    offsetX = mx - x,
                    offsetY = my - y
                }
                break
            end
        end
    end
end

-- Mouse released
function love.mousereleased(mx, my, button)
    if button == 1 and draggingCard then
        local card = game.player.hand[draggingCard.index]
        -- check drop in play zone
        if insideRect(mx, my, playZone.x, playZone.y, playZone.w, playZone.h) then
            playCard(draggingCard.index) -- play card!
        end
        draggingCard = nil
    end
end

-- LOVE2D CALLBACKS
function love.load()
    logo = love.graphics.newImage("assets/logo.png")
    sprites = {
        shop = love.graphics.newImage("assets/shop.png"),
        player = love.graphics.newImage("assets/player.png"),
        enemy  = love.graphics.newImage("assets/monster_orc.png"),
        sword  = love.graphics.newImage("assets/card_sword.png"),
        shield = love.graphics.newImage("assets/card_shield.png"),
        
        -- Character sprites
        player_fighter = love.graphics.newImage("assets/player_fighter.png"),
        player_rogue = love.graphics.newImage("assets/player_rogue.png"),
        player_mage = love.graphics.newImage("assets/player_mage.png"),
        player_healer = love.graphics.newImage("assets/player_healer.png"),
        
        -- New card icons
        dagger = love.graphics.newImage("assets/card_dagger.png"),
        magic = love.graphics.newImage("assets/card_magic.png"),
        holy = love.graphics.newImage("assets/card_holy.png"),
    }
end

function love.update(dt)
    if state == "splash" then
        splashTimer = splashTimer - dt
        if splashTimer <= 0 then
            state = "character_select"
        end
    elseif state == "character_select" then
        -- Simple animation for character select screen
        characterSelectY = math.sin(love.timer.getTime() * 2) * 5
    end
end

-- === Map creation & drawing ===
function createMap()
    map = {}
    local w, h = love.graphics.getWidth(), love.graphics.getHeight()
    local rowY = h / 2
    local nodesCount = 6
    local padding = 100
    local usableW = w - padding*2
    for i = 1, nodesCount do
        local t = (i - 1) / (nodesCount - 1)
        local x = padding + t * usableW
        local y = rowY + ( (i % 2 == 0) and -20 or 20 ) -- slight zig-zag
        local ntype = "monster"
        if i == 2 then ntype = "shop" end
        if i == nodesCount then ntype = "elite" end
        table.insert(map, {x = x, y = y, type = ntype, index = i})
    end
end

-- draw dotted line between two points
function drawDottedLine(x1, y1, x2, y2, spacing)
    spacing = spacing or 18
    local dx = x2 - x1
    local dy = y2 - y1
    local dist = math.sqrt(dx*dx + dy*dy)
    local steps = math.floor(dist / spacing)
    for i = 0, steps do
        local t = i / steps
        local px = x1 + dx * t
        local py = y1 + dy * t
        love.graphics.circle("fill", px, py, 3)
    end
end

function drawMap()
    love.graphics.setColor(0.06, 0.06, 0.08)
    love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())

    -- title
    love.graphics.setColor(1,1,1)
    love.graphics.printf("SELECT YOUR PATH", 0, 40, love.graphics.getWidth(), "center")
    love.graphics.printf("Click a node to travel to it (monster/shop/elite).", 0, 64, love.graphics.getWidth(), "center")

    -- Player stats
    love.graphics.setColor(1, 1, 0)
    love.graphics.print("Gold: " .. game.player.gold, 20, 20)
    love.graphics.setColor(1, 0.5, 0.5)
    love.graphics.print("HP: " .. game.player.hp .. "/" .. game.player.maxHp, 20, 40)

    -- Current character info
    if selectedCharacter then
        local character = characters[selectedCharacter]
        love.graphics.setColor(0.8, 0.8, 1)
        love.graphics.print("Playing as: " .. character.name, 20, 60)
    end

    -- draw dotted lines
    for i = 1, #map-1 do
        local a, b = map[i], map[i+1]
        love.graphics.setColor(0.8, 0.8, 0.8, 0.85)
        drawDottedLine(a.x, a.y, b.x, b.y, 18)
    end

    -- draw nodes
    for _, node in ipairs(map) do
        local x, y = node.x, node.y
        local hovered = (hoverNode == node.index)
        local selected = (selectedNode == node.index)

        -- base circle
        if node.type == "shop" then
            love.graphics.setColor(0.85, 0.7, 0.15) -- goldish
        elseif node.type == "elite" then
            love.graphics.setColor(0.8, 0.2, 0.2)
        else
            love.graphics.setColor(0.9, 0.2, 0.2) -- monster red
        end
        love.graphics.circle("fill", x, y, nodeRadius + (hovered and 6 or 0))

        -- icon (if we have sprites)
        if node.type == "monster" then
            if sprites.enemy then
                local scale = (nodeRadius*2) / sprites.enemy:getHeight() * 0.6
                love.graphics.setColor(1,1,1)
                love.graphics.draw(sprites.enemy, x - (sprites.enemy:getWidth()*scale)/2, y - (sprites.enemy:getHeight()*scale)/2, 0, scale, scale)
            else
                love.graphics.setColor(1,1,1)
                love.graphics.print("M", x-6, y-6)
            end
        elseif node.type == "shop" then
            if sprites.shop then
                local scale = (nodeRadius*2) / sprites.shop:getHeight() * 0.6
                love.graphics.setColor(1,1,1)
                love.graphics.draw(sprites.shop, x - (sprites.shop:getWidth()*scale)/2, y - (sprites.shop:getHeight()*scale)/2, 0, scale, scale)
            else
                love.graphics.setColor(0.2,0.1,0)
                love.graphics.rectangle("fill", x-8, y-8, 16, 16)
            end
        elseif node.type == "elite" then
            love.graphics.setColor(1,1,1)
            love.graphics.print("E", x-6, y-6)
        end

        -- outline
        love.graphics.setColor(0,0,0)
        love.graphics.circle("line", x, y, nodeRadius + (hovered and 6 or 0))

        -- highlight selected
        if selected then
            love.graphics.setColor(1,1,0)
            love.graphics.circle("line", x, y, nodeRadius + 8)
        end

        -- small label
        love.graphics.setColor(1,1,1)
        love.graphics.print(node.index, x - 4, y + nodeRadius + 6)
    end

    -- If a node is hovered show details
    if hoverNode then
        local n = map[hoverNode]
        if n then
            love.graphics.setColor(1,1,1)
            love.graphics.printf("Node " .. n.index .. " - " .. n.type, 10, love.graphics.getHeight() - 80, love.graphics.getWidth(), "left")
            love.graphics.printf("Click to travel here and start the encounter.", 10, love.graphics.getHeight() - 60, love.graphics.getWidth(), "left")
        end
    end
end

-- Draw everything
function love.draw()
    if state == "splash" then
        local scale = math.min(
            love.graphics.getWidth() / logo:getWidth(),
            love.graphics.getHeight() / logo:getHeight()
        )
        local x = (love.graphics.getWidth() - logo:getWidth() * scale) / 2
        local y = (love.graphics.getHeight() - logo:getHeight() * scale) / 2
        love.graphics.draw(logo, x, y, 0, scale, scale)

    elseif state == "character_select" then
        drawCharacterSelect()
    elseif state == "level_select" then
        drawMap()
    elseif state == "shop" then
        drawShop()
    elseif state == "reward" then
        drawReward()
    elseif state == "game" then
        if game.enemy.hp <= 0 then
            -- Enemy defeated, show reward screen
            if #rewardCards == 0 then
                generateRewardCards()
            end
            state = "reward"
            return
        end
        
        if game.player.hp <= 0 then
            love.graphics.setColor(1, 0, 0) -- red
            love.graphics.printf("GAME OVER!", 0, love.graphics.getHeight()/2 - 60, love.graphics.getWidth(), "center")
            love.graphics.setColor(1, 1, 1)
            love.graphics.printf("You have been defeated in battle.", 0, love.graphics.getHeight()/2 - 20, love.graphics.getWidth(), "center")
            love.graphics.setColor(0.8, 0.8, 0.8)
            love.graphics.printf("Press [R] to restart game", 0, love.graphics.getHeight()/2 + 20, love.graphics.getWidth(), "center")
            return
        end
        
        -- UI info
        love.graphics.print("Player HP: "..game.player.hp.."/"..game.player.maxHp, 20, 20)
        love.graphics.print("Enemy HP: "..game.enemy.hp.."/"..game.enemy.maxHp, 20, 50)
        love.graphics.print("Energy: "..game.player.energy, 20, 80)
        love.graphics.setColor(1, 1, 0)
        love.graphics.print("Gold: "..game.player.gold, 20, 110)
        
        -- Show current character
        if selectedCharacter then
            local character = characters[selectedCharacter]
            love.graphics.setColor(0.8, 0.8, 1)
            love.graphics.print("Character: " .. character.name, 20, 140)
        end
        love.graphics.setColor(1, 1, 1)

        -- === Player ===
        local px, py = 150, 350
        -- Use character-specific sprite
        local playerSprite = sprites.player
        if selectedCharacter and characters[selectedCharacter].sprite and sprites[characters[selectedCharacter].sprite] then
            playerSprite = sprites[characters[selectedCharacter].sprite]
        end
        love.graphics.draw(playerSprite, px, py, 0, -1, 1) -- mirrored
        
        -- Player block (drawn above HP if > 0)
        if game.player.block and game.player.block > 0 then
            love.graphics.setColor(0.3, 0.6, 1) -- blue
            love.graphics.printf("Block: "..game.player.block, px - 50, py - 45, 100, "center")
        end

        -- Player HP
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf(game.player.hp.."/"..game.player.maxHp, px - 50, py - 30, 100, "center")

        -- === Enemy ===
        local ex, ey = 500, 100
        love.graphics.draw(sprites.enemy, ex, ey, 0, 2, 2)
        -- Draw enemy HP above sprite
        love.graphics.setColor(1, 0, 0) -- red for enemy HP
        love.graphics.printf(game.enemy.hp.."/"..game.enemy.maxHp, ex, ey - 30, 100, "center")
        love.graphics.setColor(1, 1, 1)

        -- === Hand ===
        for i, card in ipairs(game.player.hand) do
            local x, y = cardPosition(i)
            if draggingCard and draggingCard.index == i then
                -- Dragged card follows mouse
                drawCard(card, love.mouse.getX() - draggingCard.offsetX,
                               love.mouse.getY() - draggingCard.offsetY, true)
            else
                drawCard(card, x, y, false)
            end
        end
        
        -- Instructions
        love.graphics.setColor(0.8, 0.8, 0.8)
        love.graphics.print("Press SPACE for enemy turn", 20, love.graphics.getHeight() - 40)
    end
end