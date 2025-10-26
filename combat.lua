local combat = {}

local function addLog(msg)
    table.insert(combatLog, 1, msg)
    if #combatLog > 5 then
        table.remove(combatLog)
    end
end

-- Weighted random scenario picker
local function pickRandomScenario(region)
    local pool = randomScenarios[region]

    local roll = math.random() * 100
    local cumulative = 0
    for _, s in ipairs(pool) do
        cumulative = cumulative + s.chance
        if roll <= cumulative then
            message = s.text
            s.effect()
            break
        end
    end
end

-- START of DECISION SCENARIOS
decisionScenarios = {
    Kingdom = {{
        text = "A beggar asks for a coin. Give one?",
        yes = function()
            message = "You did the right thing. +1 Max HP for kindness.";
            playerMaxHP = playerMaxHP + 1;
            playerHP = playerHP + 1
        end,
        no = function()
            message = "You turn away. -1 Max HP from guilt.";
            playerMaxHP = math.max(1, playerMaxHP - 1);
            playerHP = math.min(playerHP, playerMaxHP)
        end
    }, {
        text = "A shady thug offers 'protection'. Accept?",
        yes = function()
            message = "Mugged! Take damage equal to half your Max HP.";
            playerHP = playerHP - math.floor(playerMaxHP / 2)
        end,
        no = function()
            message = "Probably for the best. You refuse and walk away."
        end
    }, {
        text = "Vendor offers a weird selection of food. Try it?",
        yes = function()
            if math.random() < 0.5 then
                message = "Delicious! +3 Max HP.";
                playerMaxHP = playerMaxHP + 3;
                playerHP = playerHP + 3
            else
                message = "Bad batch! -2 Max HP.";
                playerMaxHP = math.max(1, playerMaxHP - 2);
                playerHP = math.min(playerHP, playerMaxHP)
            end
        end,
        no = function()
            message = "Nope. You don't risk it."
        end
    }, {
        text = "A magician offers to chant a spell; anything can happen. Accept?",
        yes = function()
            if math.random() < 0.8 then
                message = "Backfire! Lose half of your Max HP.";
                local loss = math.floor(playerMaxHP / 2);
                playerMaxHP = math.max(1, playerMaxHP - loss);
                playerHP = math.min(playerHP, playerMaxHP)
            else
                message = "You feel more agile than before. +1 Die!";
                playerDice = playerDice + 1
            end
        end,
        no = function()
            message = "I'm better off without it. You decline the offer."
        end
    }},
    Fields = {{
        text = "An injured traveler asks for help. Help?",
        yes = function()
            message = "+2 Max HP for compassion.";
            playerMaxHP = playerMaxHP + 2;
            playerHP = playerHP + 2
        end,
        no = function()
            message = "You pass by. -2 Max HP from guilt.";
            playerMaxHP = math.max(1, playerMaxHP - 2);
            playerHP = math.min(playerHP, playerMaxHP)
        end
    }, {
        text = "A party of beginners is headhunting for teammates. Join them?",
        yes = function()
            message = "They ditched you mid-battle! Take damage equal to half your Max HP.";
            playerHP = playerHP - math.floor(playerMaxHP / 2)
        end,
        no = function()
            message = "No honor among novices. You refuse and walk away."
        end
    }, {
        text = "There's a weird looking rock which emits a blue glow. Take it?",
        yes = function()
            if math.random() < 0.5 then
                message = "You feel restored! +4 Max HP.";
                playerMaxHP = playerMaxHP + 4;
                playerHP = playerHP + 4
            else
                message = "The glow was a laser! -3 Max HP.";
                playerMaxHP = math.max(1, playerMaxHP - 3);
                playerHP = math.min(playerHP, playerMaxHP)
            end
        end,
        no = function()
            message = "Blue light = bad. You don't risk it."
        end
    }, {
        text = "You witness a clumsy bard begging adventurers for her support. Take their support?",
        yes = function()
            if math.random() < 0.8 then
                message = "Oops! A miscast—you lose half of your Max HP.";
                local loss = math.floor(playerMaxHP / 2);
                playerMaxHP = math.max(1, playerMaxHP - loss);
                playerHP = math.min(playerHP, playerMaxHP)
            else
                message = "Turns out they're talented! +1 Die.";
                playerDice = playerDice + 1
            end
        end,
        no = function()
            message = "Looks sketchy. You decline the offer."
        end
    }},
    Woods = {{
        text = "A fairy is asking you to come with. Follow?",
        yes = function()
            message = "The trail leads to a bountiful tree! +3 Max HP.";
            playerMaxHP = playerMaxHP + 3;
            playerHP = playerHP + 3
        end,
        no = function()
            message = "Fairy dust lingers... You feel weaker. -3 Max HP.";
            playerMaxHP = math.max(1, playerMaxHP - 3);
            playerHP = math.min(playerHP, playerMaxHP)
        end
    }, {
        text = "An injured goblin asks for help. Help?",
        yes = function()
            message = "It was a setup! Take damage equal to half your Max HP.";
            playerHP = playerHP - math.floor(playerMaxHP / 2)
        end,
        no = function()
            message = "No chance, you ignored the goblins plea."
        end
    }, {
        text = "You know that white mushrooms are edible, red ones are not. This one is a red-spotted white mushroom. Eat it?",
        yes = function()
            if math.random() < 0.5 then
                message = "Surprisingly tasty! +5 Max HP.";
                playerMaxHP = playerMaxHP + 5;
                playerHP = playerHP + 5
            else
                message = "Uh-oh. -4 Max HP.";
                playerMaxHP = math.max(1, playerMaxHP - 4);
                playerHP = math.min(playerHP, playerMaxHP)
            end
        end,
        no = function()
            message = "I'd rather eat slimes. You disposed of them."
        end
    }, {
        text = "You find a mossy treasure chest. Open it?",
        yes = function()
            if math.random() < 0.8 then
                message = "Ow! It's a trap! You feel incredibly weak. Lose half of your Max HP.";
                local loss = math.floor(playerMaxHP / 2);
                playerMaxHP = math.max(1, playerMaxHP - loss);
                playerHP = math.min(playerHP, playerMaxHP)
            else
                message = "A shiny sword! It strikes twice—+1 Die.";
                playerDice = playerDice + 1
            end
        end,
        no = function()
            message = "Don't tempt me. You leave the chest alone."
        end
    }},
    Mountains = {{
        text = "A weary climber asks for water. Help?",
        yes = function()
            message = "Fresh from the forest. +4 Max HP for kindness.";
            playerMaxHP = playerMaxHP + 4;
            playerHP = playerHP + 4
        end,
        no = function()
            message = "It's you or me. -4 Max HP.";
            playerMaxHP = math.max(1, playerMaxHP - 4);
            playerHP = math.min(playerHP, playerMaxHP)
        end
    }, {
        text = "A blind mage sits by a cliff, with scrolls lying around. Take a scroll?",
        yes = function()
            message = "Don't. Ever. Steal. The mage senses your intent—your HP is set to 1.";
            playerHP = 1
        end,
        no = function()
            message = "Stealing is bad, you respect the mage's privacy."
        end
    }, {
        text = "There are floating rocks; you can increase your endurance by jumping between them. Try it?",
        yes = function()
            if math.random() < 0.5 then
                message = "Adrenaline pumps! +6 Max HP.";
                playerMaxHP = playerMaxHP + 6;
                playerHP = playerHP + 6
            else
                message = "You slip onto sharp stones. -5 Max HP.";
                playerMaxHP = math.max(1, playerMaxHP - 5);
                playerHP = math.min(playerHP, playerMaxHP)
            end
        end,
        no = function()
            message = "You don't risk it."
        end
    }, {
        text = "A veteran claims he lived in the mountains for decades and once sparred with the Demon King. He offers to train you. Accept?",
        yes = function()
            if math.random() < 0.8 then
                message = "Too intense! Your Max HP is set to 1.";
                playerMaxHP = 1
                playerHP = math.min(playerHP, playerMaxHP)
            else
                message = "The veteran praises you—+2 Dice!";
                playerDice = playerDice + 2
            end
        end,
        no = function()
            message = "You decline the unknown."
        end
    }},
    Wasteland = { -- No decisions in wasteland
    }
}
-- END of DECISION SCENARIOS

-- START of RANDOM SCENARIOS
randomScenarios = {
    Kingdom = {{
        text = "The streets are empty, nothing happened during your stroll.",
        chance = 30,
        effect = function()
        end
    }, {
        text = "You admired the busy streets and feel energized! Max HP +2.",
        chance = 20,
        effect = function()
            playerMaxHP = playerMaxHP + 2;
            playerHP = playerHP + 2
        end
    }, {
        text = "You eat from the street vendors and recover half your max HP.",
        chance = 20,
        effect = function()
            playerHP = math.min(playerHP + math.floor(playerMaxHP / 2), playerMaxHP)
        end
    }, {
        text = "You eat from the street vendors, but it doesn't sit well... You take damage equal to a quarter of your max HP.",
        chance = 12.5,
        effect = function()
            playerHP = playerHP - math.floor(playerMaxHP / 4)
        end
    }, {
        text = "You wander into a sketchy part of the city and feel demotivated. Max HP -2.",
        chance = 12.5,
        effect = function()
            playerMaxHP = math.max(1, playerMaxHP - 2);
            playerHP = math.min(playerHP, playerMaxHP)
        end
    }, {
        text = "A wandering swordsman teaches you new blade techniques. +1 die.",
        chance = 5,
        effect = function()
            playerDice = playerDice + 1
        end
    }},
    Fields = {{
        text = "A gentle breeze is the only excitement, nothing else happens.",
        chance = 25,
        effect = function()
        end
    }, {
        text = "The fresh field air invigorates you! Max HP +3.",
        chance = 25,
        effect = function()
            playerMaxHP = playerMaxHP + 3;
            playerHP = playerHP + 3
        end
    }, {
        text = "A fellow adventurer shares bread with you. Recover half your max HP.",
        chance = 25,
        effect = function()
            playerHP = math.min(playerHP + math.floor(playerMaxHP / 2), playerMaxHP)
        end
    }, {
        text = "You trip on a pebble and take damage equal to a quarter of your max HP.",
        chance = 10,
        effect = function()
            playerHP = playerHP - math.floor(playerMaxHP / 4)
        end
    }, {
        text = "You step on a baby slime and feel demotivated. Max HP -2.",
        chance = 10,
        effect = function()
            playerMaxHP = math.max(1, playerMaxHP - 2);
            playerHP = math.min(playerHP, playerMaxHP)
        end
    }, {
        text = "You find a scroll of techniques, +1 die.",
        chance = 5,
        effect = function()
            playerDice = playerDice + 1
        end
    }},
    Woods = {{
        text = "You wander the woods aimlessly, nothing happens.",
        chance = 20,
        effect = function()
        end
    }, {
        text = "You catch a wild boar—good protein! Recover half your HP.",
        chance = 25,
        effect = function()
            playerHP = math.min(playerHP + math.floor(playerMaxHP / 2), playerMaxHP)
        end
    }, {
        text = "You find a warm waterfall and take a quick dip. Max HP +5.",
        chance = 25,
        effect = function()
            playerMaxHP = playerMaxHP + 5;
            playerHP = playerHP + 5
        end
    }, {
        text = "A local tribe trains you in the ways of the forest. +1 die.",
        chance = 10,
        effect = function()
            playerDice = playerDice + 1
        end
    }, {
        text = "You find white mushrooms—could use some seasoning, but you feel fully healed.",
        chance = 10,
        effect = function()
            playerHP = playerMaxHP
        end
    }, {
        text = "Red mushrooms poison you! Lose a quarter of your max HP and half your current HP.",
        chance = 10,
        effect = function()
            playerMaxHP = math.max(1, playerMaxHP - math.floor(playerMaxHP / 4));
            playerHP = math.max(1, playerHP - math.floor(playerHP / 2))
        end
    }},
    Mountains = {{
        text = "You hike in silence along a narrow ridge. Nothing happens.",
        chance = 20,
        effect = function()
        end
    }, {
        text = "A steaming hot spring restores you. Recover half your HP.",
        chance = 25,
        effect = function()
            playerHP = math.min(playerHP + math.floor(playerMaxHP / 2), playerMaxHP)
        end
    }, {
        text = "You practice breathing in the thin air. Max HP +6.",
        chance = 20,
        effect = function()
            playerMaxHP = playerMaxHP + 6;
            playerHP = playerHP + 6
        end
    }, {
        text = "A mountain hermit teaches you focus. +1 die.",
        chance = 10,
        effect = function()
            playerDice = playerDice + 1
        end
    }, {
        text = "Loose gravel sends you tumbling. Take damage equal to a quarter of your max HP.",
        chance = 15,
        effect = function()
            playerHP = playerHP - math.floor(playerMaxHP / 4)
        end
    }, {
        text = "Harsh winds wear you down. Max HP -3.",
        chance = 10,
        effect = function()
            playerMaxHP = math.max(1, playerMaxHP - 3);
            playerHP = math.min(playerHP, playerMaxHP)
        end
    }},
    Wasteland = {{
        text = "While walking the barren lands, you steel yourself for the final battle. Recover half your HP.",
        chance = 60,
        effect = function()
            playerHP = math.min(playerHP + math.floor(playerMaxHP / 2), playerMaxHP)
        end
    }, {
        text = "You find armor and abandoned supplies from fallen warriors. Max HP +5, then recover half your HP.",
        chance = 20,
        effect = function()
            playerMaxHP = playerMaxHP + 5
            playerHP = math.min(playerHP + math.floor(playerMaxHP / 2), playerMaxHP)
        end
    }, {
        text = "You see warnings carved into the castle walls—hints about the Overlord’s weakness. +1 die.",
        chance = 20,
        effect = function()
            playerDice = playerDice + 1
        end
    }}
}
-- END of RANDOM SCENARIOS

-- Handle keypresses
function combat.handleKey(key)
    if state == "title" and key == "return" then
        state = "intro"

    elseif state == "intro" and key == "space" then
        state = "game"
        currentArea = 1
        region = "Kingdom"
        playerDice, diceMin = 1, 1
        playerHP = playerMaxHP
        message = tutorialMessage
        button.text = "MOVE"
        playMusic(regionMusic[region])

    elseif state == "dialogue" and key == "space" then
        if currentEnemy and message == currentEnemy.intro then
            addLog(currentEnemy.dialogue)
            state = "combat"
            button.text = "FIGHT"
            playMusic(enemyMusic[currentEnemyKey])
        end

    elseif state == "victory" and key == "space" then
        combat.advanceRegion()
    end
end

-- Handle mouse clicks
function combat.handleClick(x, y, btn)
    if btn ~= 1 then
        return
    end
    -- Choice buttons take precedence in decision state
    if state == "decision" then
        if x >= yesButton.x and x <= yesButton.x + yesButton.w and y >= yesButton.y and y <= yesButton.y + yesButton.h then
            currentDecision.yes()
            state = "game"
            button.text = "MOVE"
            currentDecision = nil
            return
        elseif x >= noButton.x and x <= noButton.x + noButton.w and y >= noButton.y and y <= noButton.y + noButton.h then
            currentDecision.no()
            state = "game"
            button.text = "MOVE"
            currentDecision = nil
            return
        end
    end

    if x < button.x or x > button.x + button.w or y < button.y or y > button.y + button.h then
        return
    end

    if state == "game" then
        if walkSFX then
            love.audio.play(walkSFX)
        end
        combat.nextArea()

    elseif state == "combat" and phase == "idle" then
        combat.startCombatTurn()

    elseif state == "victory" then
        combat.advanceRegion()

    elseif state == "gameover" or state == "ending" then
        -- Reset to title
        state, region, currentArea = "title", "Kingdom", 1
        playerMaxHP, playerHP, playerDice, diceMin = 15, 15, 1, 1
        message, button.text = "", "MOVE"
        playMusic(titleMusic)
    end
end

-- Advance to next region after victory
function combat.advanceRegion()
    victorySFX:stop()

    if region == "Kingdom" then
        region, diceMin = "Fields", 2
    elseif region == "Fields" then
        region, diceMin = "Woods", 2
    elseif region == "Woods" then
        region, diceMin = "Mountains", 3
    elseif region == "Mountains" then
        region, diceMin = "Wasteland", 3
    elseif region == "Wasteland" then
        -- Final victory scroll
        state, storyY, button.text, currentEnemy = "ending", 600, "MENU", nil
        playerMaxHP, playerHP, playerDice, diceMin = 15, 15, 1, 1
        message = ""
        playMusic(titleMusic)
        return
    end

    currentArea = 1
    if region == "Fields" then
        message =
            "The fields are where adventurers take their first steps!\nYou take a short break and heal for half your Max HP.\nYour minimum roll is now 2."
        playerHP = math.min(playerHP + math.floor(playerMaxHP / 2), playerMaxHP)
    elseif region == "Woods" then
        message = "The new terrain is a refreshing scene. You feel pumped!\nHeal for full HP."
        playerHP = playerMaxHP
    elseif region == "Mountains" then
        message =
            "The air is thin and cold. Training here is harsh but rewarding. Heal for half your Max HP.\nYour minimum roll is now 3."
        playerHP = math.min(playerHP + math.floor(playerMaxHP / 2), playerMaxHP)
    elseif region == "Wasteland" then
        message =
            "These lands are where the Overlord resides... you can’t afford mistakes."
    end

    state, button.text, currentEnemy = "game", "MOVE", nil
    playMusic(regionMusic[region])
end

-- Move deeper into area
function combat.nextArea()
    if currentArea == 4 then
        currentArea = 5
        if region == "Kingdom" then
            message =
                "You heard gossip about a rogue knight who betrayed the kingdom...\nIncoming boss will roll 1 die (1–6)."
        elseif region == "Fields" then
            message =
                "You remember that slimes are common around these parts...\nIncoming boss will roll 2 dice (2–3 each)."
        elseif region == "Woods" then
            message =
                "A friendly tribe warns you about goblins in packs...\nIncoming boss will roll 3 dice (1–4 each)."
        elseif region == "Mountains" then
            message = "A lone samurai is said to block anyone who dares enter the Wasteland...\nIncoming boss will roll 2 dice (2–5 each)."
        elseif region == "Wasteland" then
            message =
                "You vividly remember your studies about the Overlord...\nIncoming boss will roll 2 dice (3–6 each)."
        end
        return
    end

    if currentArea == 5 then
        combat.startFight(regions[region].enemy)
        return
    end

    currentArea = currentArea + 1
    if currentArea > 1 and currentArea < 5 then
        -- 50% chance: decision vs random, except Wasteland (always random)
        if region ~= "Wasteland" and math.random() < 0.5 then
            local pool = decisionScenarios[region]
            currentDecision = pool[math.random(1, #pool)]
            message = currentDecision.text
            state = "decision"
            button.text = "CHOOSE"
        else
            pickRandomScenario(region)
        end
    end
end

-- Start fight with enemy
function combat.startFight(enemyKey)
    state = "dialogue"
    currentEnemyKey = enemyKey
    currentEnemy = enemies[enemyKey]
    enemyHP = currentEnemy.hp
    message, button.text = currentEnemy.intro, "Continue"
    turn, phase, combatLog, enemyAlpha = "player", "idle", {}, 1
end

-- Player/enemy turn start
function combat.startCombatTurn()
    if turn == "player" then
        phase, timer, playerRoll = "roll", 0.5, 0
        love.audio.play(diceSFX)
        local minDie = diceMin or 1
        for i = 1, playerDice do
            playerRoll = playerRoll + math.random(minDie, 6)
        end
        rollDisplay, rollAlpha = tostring(playerRoll) .. (playerRoll >= 10 and "!!!" or "!"), 1

    elseif turn == "enemy" then
        phase, timer, enemyRoll = "roll", 0.5, 0
        love.audio.play(diceSFX)
        for i = 1, currentEnemy.dice do
            enemyRoll = enemyRoll + math.random(currentEnemy.diceMin, currentEnemy.diceMax)
        end
        rollDisplay, rollAlpha = tostring(enemyRoll) .. (enemyRoll >= 10 and "!!!" or "!"), 1
    end
end

-- Update combat logic
function combat.update(dt)
    if state == "combat" and phase ~= "idle" then
        timer = timer - dt
        if timer <= 0 then
            if phase == "roll" then
                -- === Player's turn ===
                if turn == "player" then
                    local damage = playerRoll
                    local critChance, missChance = 0.04, 0.02
                    local r = math.random()

                    if critAlways then
                        damage = damage * 2
                        addLog("CRIT! " .. currentEnemy.name .. " took " .. damage .. " damage!")
                        shake = 0.3
                    elseif r < missChance then
                        damage = 0
                        addLog("MISS! " .. currentEnemy.name .. " took no damage!")
                    elseif r < missChance + critChance then
                        damage = damage * 2
                        addLog("CRIT! " .. currentEnemy.name .. " took " .. damage .. " damage!")
                        shake = 0.3
                    else
                        addLog("You rolled " .. playerRoll .. "! " .. currentEnemy.name .. " took " .. damage ..
                                   " damage!")
                    end

                    enemyHP = enemyHP - damage
                    if damage > 0 then
                        love.audio.play(playerAttackSFX)
                        spawnDamagePopup(damage, 400, 200, {1, 0, 0})
                    end
                    enemyFlash = 0.2

                    if enemyHP <= 0 then
                        addLog(currentEnemy.name .. " has fallen!")
                        state, enemyAlpha, button.text = "victory", 1, "Continue"
                        message = ""
                        love.audio.stop(enemyMusic[currentEnemyKey])
                        love.audio.play(victorySFX)
                        return
                    end

                    turn, phase, timer = "enemy", "auto", 1

                    -- === Enemy's turn ===
                elseif turn == "enemy" then
                    local damage = enemyRoll
                    local critChance, missChance = 0.04, 0.02
                    local r = math.random()

                    if dodgeAlways then
                        damage = 0
                        addLog("MISS! You took no damage!")
                    elseif r < missChance then
                        damage = 0
                        addLog("MISS! You took no damage!")
                    elseif r < missChance + critChance then
                        damage = damage * 2
                        addLog("CRIT! You took " .. damage .. " damage!")
                        shake = 0.3
                    else
                        addLog(currentEnemy.name .. " rolled " .. enemyRoll .. "! You took " .. damage .. " damage!")
                    end

                    playerHP = playerHP - damage
                    if damage > 0 then
                        love.audio.play(sfx[currentEnemyKey])
                        spawnDamagePopup(damage, 650, 40, {0, 0, 1})
                    end
                    enemyAttackOffset = 20

                    if playerHP <= 0 then
                        addLog("You have fallen...")
                        state, button.text, message = "gameover", "Restart", ""
                        return
                    end

                    turn, phase = "player", "idle"
                end

            elseif phase == "auto" then
                combat.startCombatTurn()
            end
        end

    elseif state == "victory" and enemyAlpha > 0 then
        enemyAlpha = enemyAlpha - dt * 0.5
        if enemyAlpha < 0 then
            enemyAlpha = 0
        end
    end

    if rollAlpha > 0 then
        rollAlpha = rollAlpha - dt * 0.5
        if rollAlpha < 0 then
            rollAlpha = 0
        end
    end

    for i = #damagePopups, 1, -1 do
        local p = damagePopups[i]
        p.y = p.y - dt * 30
        p.alpha = p.alpha - dt
        if p.alpha <= 0 then
            table.remove(damagePopups, i)
        end
    end

    if enemyFlash > 0 then
        enemyFlash = enemyFlash - dt
    end
    if shake > 0 then
        shake = shake - dt
    end

    if enemyAttackOffset and enemyAttackOffset > 0 then
        enemyAttackOffset = enemyAttackOffset - dt * 60
        if enemyAttackOffset < 0 then
            enemyAttackOffset = 0
        end
    end
end

return combat
