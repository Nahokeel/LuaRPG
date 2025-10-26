-- main.lua
local ui = require("ui")
local combat = require("combat")

-- Game state
state, storyY = "title", 600
playerHP, playerMaxHP, playerDice = 15, 15, 1
currentArea, region = 1, "Kingdom"
message, enemyAlpha = "", 1

-- Globals
currentEnemy, currentEnemyKey, enemyHP = nil, nil, 0
combatLog, turn, phase, timer = {}, "player", "idle", 0
playerRoll, enemyRoll, rollDisplay, rollAlpha = 0, 0, "", 0
damagePopups, enemyFlash, shake = {}, 0, 0
enemyAttackOffset = 0

-- Admin tools
critAlways, dodgeAlways = false, false
debugHelp = false

-- Universal button
button = {
    x = 300,
    y = 500,
    w = 200,
    h = 50,
    text = "MOVE"
}

-- y/n
yesButton = { x = 220, y = 420, w = 160, h = 50, text = "YES" }
noButton  = { x = 420, y = 420, w = 160, h = 50, text = "NO" }

-- Assets
bgImages, enemySprites, regionMusic, enemyMusic, sfx = {}, {}, {}, {}, {}
diceSFX, victorySFX, playerAttackSFX, walkSFX, titleMusic, titleLogo = nil, nil, nil, nil, nil, nil

-- Tutorial text
tutorialMessage = [[
You are prepared for your journey, you are fully rested!

--- How to Play ---
• Click the MOVE button to advance through areas.
• You have 1 die to start, and your die are six-sided.
• Each area may have random events that affect your HP, Max HP, or Dice count.
• At Area 4 in each region, you’ll get a hint for the upcoming boss.
• At Area 5 in each region, you’ll face the previously mentioned boss.
• In combat: click FIGHT to roll your dice. Higher roll deals damage.
• In combat: You can also CRIT for double damage, you can also MISS for no damage! (Enemies too!)
• Survive each region and defeat the Overlord!
]]

-- Ending text
endingMessage = [[
With the Overlord defeated, peace returns to the land.

Made by Lee, Ko Han P. - 3CSC

--- THANK YOU FOR PLAYING ---
]]

-- Regions
regions = {
    Kingdom = {
        bg = "assets/bg/Kingdom.png",
        theme = "assets/music/Kingdom.ogg",
        enemy = "Knight"
    },
    Fields = {
        bg = "assets/bg/Fields.png",
        theme = "assets/music/Fields.ogg",
        enemy = "Slime"
    },
    Woods = {
        bg = "assets/bg/Forest.png",
        theme = "assets/music/Forest.ogg",
        enemy = "Goblin"
    },
    Mountains = {
        bg = "assets/bg/Mountains.png",
        theme = "assets/music/Mountains.ogg",
        enemy = "Samurai"
    },
    Wasteland = {
        bg = "assets/bg/Wasteland.png",
        theme = "assets/music/Wasteland.ogg",
        enemy = "DemonKing"
    }
}

-- Enemies
enemies = {
    Knight = {
        name = "Knight",
        hp = 10,
        dice = 1,
        diceMin = 1,
        diceMax = 6,
        sprite = "assets/sprites/Knight.png",
        attackSFX = "assets/sfx/KnightAttack.ogg",
        intro = "A rogue knight blocks your path!",
        dialogue = "The knight glares at you."
    },
    Slime = {
        name = "Slime Duo",
        hp = 18,
        dice = 2,
        diceMin = 2,
        diceMax = 3,
        sprite = "assets/sprites/Slime.png",
        attackSFX = "assets/sfx/SlimeAttack.ogg",
        intro = "Two slimes bounce into view!",
        dialogue = "The slimes jiggle menacingly."
    },
    Goblin = {
        name = "Goblin Trio",
        hp = 26,
        dice = 3,
        diceMin = 1,
        diceMax = 4,
        sprite = "assets/sprites/Goblin.png",
        attackSFX = "assets/sfx/GoblinAttack.ogg",
        intro = "A gang of goblins ambush you!",
        dialogue = "The goblins assume a formation."
    },
    DemonKing = {
        name = "Overlord",
        hp = 55,
        dice = 2,
        diceMin = 3,
        diceMax = 6,
        sprite = "assets/sprites/DemonKing.png",
        attackSFX = "assets/sfx/DemonKingAttack.ogg",
        intro = "The Overlord rises before you!",
        dialogue = "The Overlord laughs wickedly."
    },
    Samurai = {
        name = "Samurai",
        hp = 36,
        dice = 2,
        diceMin = 2,
        diceMax = 5,
        sprite = "assets/sprites/Samurai.png",
        attackSFX = "assets/sfx/SamuraiAttack.ogg",
        intro = "A lone samurai stands before you!",
        dialogue = "The samurai is observing you carefully."
    }
}

-- Love2D Load
function love.load()
    love.window.setTitle("LUA RPG")
    love.window.setMode(800, 600)
    math.randomseed(os.time())

    -- Regions & music
    for name, data in pairs(regions) do
        -- Load background image safely
        local okImg, img = pcall(love.graphics.newImage, data.bg)
        if okImg then
            bgImages[name] = img
        else
            bgImages[name] = nil
        end

        -- Load region music safely
        local okMusic, mus = pcall(love.audio.newSource, data.theme, "stream")
        if okMusic then
            regionMusic[name] = mus
            regionMusic[name]:setVolume(0.5)
        else
            regionMusic[name] = nil
        end
    end

    -- Enemies & SFX
    for name, data in pairs(enemies) do
        -- Load enemy sprite safely
        local okSprite, sprite = pcall(love.graphics.newImage, data.sprite)
        if okSprite then
            enemySprites[name] = sprite
        else
            enemySprites[name] = nil
        end
        if name == "DemonKing" then
            enemyMusic[name] = love.audio.newSource("assets/music/Final.ogg", "stream")
        else
            enemyMusic[name] = love.audio.newSource("assets/music/Fight.ogg", "stream")
        end
        enemyMusic[name]:setVolume(0.5)

        -- Load enemy SFX safely
        local okSfx, s = pcall(love.audio.newSource, data.attackSFX, "static")
        if okSfx then
            sfx[name] = s
            sfx[name]:setVolume(2.0)
        else
            sfx[name] = nil
        end
    end

    -- Player SFX
    playerAttackSFX = love.audio.newSource("assets/sfx/PlayerAttack.ogg", "static")
    playerAttackSFX:setVolume(2.0)
    diceSFX = love.audio.newSource("assets/sfx/DiceRoll.ogg", "static")
    victorySFX = love.audio.newSource("assets/sfx/Victory.ogg", "static")
    walkSFX = love.audio.newSource("assets/sfx/Walk.ogg", "static")
    walkSFX:setVolume(3.0)

    -- Title logo
    titleLogo = love.graphics.newImage("assets/bg/Logo.png")

    -- Title music
    titleMusic = love.audio.newSource("assets/music/Title.ogg", "stream")
    titleMusic:setLooping(true)

    playMusic(titleMusic)
end

-- Music helper
function playMusic(track)
    if titleMusic then
        titleMusic:stop()
    end
    for _, m in pairs(regionMusic) do
        m:stop()
    end
    for _, m in pairs(enemyMusic) do
        m:stop()
    end

    if track then
        track:setLooping(true)
        track:play()
    end
end

-- Spawn floating damage text
function spawnDamagePopup(text, x, y, color)
    table.insert(damagePopups, {
        text = tostring(text),
        x = x,
        y = y,
        color = color,
        alpha = 1
    })
end

-- Input
function love.keypressed(key)
    if state == "title" and key == "return" then
        state = "intro"
    elseif key == "f5" then
        critAlways = not critAlways
    elseif key == "f6" then
        dodgeAlways = not dodgeAlways
    elseif key == "f1" then
        debugHelp = not debugHelp
    elseif key == "f7" then
        -- Heal to full
        playerHP = playerMaxHP
    elseif key == "f8" then
        -- Add a die
        playerDice = playerDice + 1
    elseif key == "f9" then
        -- Boost max HP and heal
        playerMaxHP = playerMaxHP + 5
        playerHP = math.min(playerHP + 5, playerMaxHP)
    else
        combat.handleKey(key)
    end
end

function love.mousepressed(x, y, btn)
    combat.handleClick(x, y, btn)
end

-- Update
function love.update(dt)
    if state == "intro" and storyY > 250 then
        storyY = storyY - 40 * dt
    elseif state == "ending" and storyY > 200 then
        storyY = storyY - 20 * dt -- slower scroll
    end

    combat.update(dt)
end

-- Draw
function love.draw()
    -- Apply screen shake if active
    if shake > 0 then
        local dx = love.math.random(-5, 5)
        local dy = love.math.random(-5, 5)
        love.graphics.translate(dx, dy)
    end

    ui.drawBackground(region)
    ui.drawGame(state, storyY, message, region, currentArea, combatLog, rollDisplay, rollAlpha, damagePopups, enemyAlpha)

    -- Reset transformations
    love.graphics.origin()
end