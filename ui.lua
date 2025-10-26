local ui = {}

-- Draw background image
function ui.drawBackground(region)
    if bgImages[region] then
        love.graphics.draw(bgImages[region], 0, 0, 0, 800 / bgImages[region]:getWidth(),
            600 / bgImages[region]:getHeight())
    end
end

-- Draw button
function ui.drawButton()
    love.graphics.setColor(0, 0, 0, 0.6)
    love.graphics.rectangle("fill", button.x, button.y, button.w, button.h, 8, 8)

    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.rectangle("line", button.x, button.y, button.w, button.h, 8, 8)

    love.graphics.printf(button.text, button.x, button.y + 15, button.w, "center")
end

local function drawChoiceButtons()
    love.graphics.setColor(0, 0, 0, 0.6)
    love.graphics.rectangle("fill", yesButton.x, yesButton.y, yesButton.w, yesButton.h, 8, 8)
    love.graphics.rectangle("fill", noButton.x, noButton.y, noButton.w, noButton.h, 8, 8)

    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.rectangle("line", yesButton.x, yesButton.y, yesButton.w, yesButton.h, 8, 8)
    love.graphics.rectangle("line", noButton.x, noButton.y, noButton.w, noButton.h, 8, 8)

    love.graphics.printf(yesButton.text, yesButton.x, yesButton.y + 14, yesButton.w, "center")
    love.graphics.printf(noButton.text, noButton.x, noButton.y + 14, noButton.w, "center")
end

-- Player HP bar
function ui.drawPlayerHP()
    local barWidth, barX, barY = 200, 580, 20
    local hpPercent = math.max(playerHP / playerMaxHP, 0)

    -- Background
    love.graphics.setColor(0.3, 0.3, 0.3)
    love.graphics.rectangle("fill", barX, barY, barWidth, 15)

    -- HP fill
    love.graphics.setColor(0, 1, 0)
    love.graphics.rectangle("fill", barX, barY, barWidth * hpPercent, 15)

    -- Text: current / max
    local hpCurrent = tostring(playerHP or "?")
    local hpMax = tostring(playerMaxHP or "?")

    love.graphics.setColor(1, 1, 1)
    love.graphics.printf(hpCurrent, barX, barY - 20, barWidth / 3, "right", 0, 1.5, 1.5)
    love.graphics.printf("/", barX + barWidth / 3, barY - 20, barWidth / 3, "center", 0, 1.5, 1.5)

    love.graphics.setColor(1, 0, 0)
    love.graphics.printf(hpMax, barX + 2 * barWidth / 3, barY - 20, barWidth / 3, "left", 0, 1.5, 1.5)

    love.graphics.setColor(1, 1, 1, 1)
end

-- Enemy drawing + HP
function ui.drawEnemy(enemyKey, enemyAlpha, enemyHP)
    if not enemyKey or not enemySprites[enemyKey] then
        return
    end
    local sprite = enemySprites[enemyKey]

    -- Base scale per type
    local scale
    if enemyKey == "Slime" then
        scale = math.min(280 / sprite:getWidth(), 280 / sprite:getHeight())
    elseif enemyKey == "Goblin" then
        scale = math.min(280 / sprite:getWidth(), 280 / sprite:getHeight())
    elseif enemyKey == "DemonKing" then
        scale = math.min(500 / sprite:getWidth(), 500 / sprite:getHeight())
    else
        scale = math.min(350 / sprite:getWidth(), 350 / sprite:getHeight())
    end

    local x, y = (800 - sprite:getWidth() * scale) / 2, (600 - sprite:getHeight() * scale) / 2 + 50

    -- Idle animation
    local t = love.timer.getTime()
    local bob = math.sin(t * 2) * 5
    local pulse = 1 + math.sin(t * 2) * 0.05

    if enemyKey == "Slime" then
        scale = scale * pulse
    elseif enemyKey == "Goblin" then
        x = x + bob
    elseif enemyKey == "Samurai" then
        x = x + bob
    else
        y = y + bob
    end

    -- Attack lunge offset
    local drawX = x
    if enemyAttackOffset and enemyAttackOffset > 0 then
        drawX = drawX - enemyAttackOffset
    end

    -- Flash red when hit
    if enemyFlash > 0 then
        love.graphics.setColor(1, 0, 0, enemyAlpha)
    else
        love.graphics.setColor(1, 1, 1, enemyAlpha)
    end

    -- Draw enemy sprite(s)
    if enemyKey == "Slime" then
        love.graphics.draw(sprite, drawX - 80, y, 0, scale, scale)
        love.graphics.draw(sprite, drawX + 80, y, 0, scale, scale)
    elseif enemyKey == "Goblin" then
        love.graphics.draw(sprite, drawX - 120, y, 0, scale, scale)
        love.graphics.draw(sprite, drawX, y, 0, scale, scale)
        love.graphics.draw(sprite, drawX + 120, y, 0, scale, scale)
    else
        love.graphics.draw(sprite, drawX, y, 0, scale, scale)
    end

    -- Reset color
    love.graphics.setColor(1, 1, 1, 1)

    -- HP bar
    local barWidth, barY = 200, y - 80
    local maxHp = (currentEnemy and currentEnemy.hp) or 1
    if maxHp <= 0 then
        maxHp = 1
    end
    local hpPercent = math.max((enemyHP or 0) / maxHp, 0)

    love.graphics.setColor(0.3, 0.3, 0.3)
    love.graphics.rectangle("fill", x + (sprite:getWidth() * scale - barWidth) / 2, barY, barWidth, 15)

    love.graphics.setColor(1, 0, 0)
    love.graphics.rectangle("fill", x + (sprite:getWidth() * scale - barWidth) / 2, barY, barWidth * hpPercent, 15)

    local hpCurrent = tostring(enemyHP or "?")
    local hpMax = tostring(maxHp or "?")

    love.graphics.setColor(1, 1, 1)
    love.graphics.printf(hpCurrent, x + (sprite:getWidth() * scale - barWidth) / 2, barY - 20, barWidth / 3, "right", 0,
        1.3, 1.3)
    love.graphics.printf("/", x + (sprite:getWidth() * scale - barWidth) / 2 + barWidth / 3, barY - 20, barWidth / 3,
        "center", 0, 1.3, 1.3)

    love.graphics.setColor(1, 0, 0)
    love.graphics.printf(hpMax, x + (sprite:getWidth() * scale - barWidth) / 2 + 2 * barWidth / 3, barY - 20,
        barWidth / 3, "left", 0, 1.3, 1.3)

    love.graphics.setColor(1, 1, 1, 1)
end

-- Main game draw
function ui.drawGame(state, storyY, message, region, currentArea, combatLog, rollDisplay, rollAlpha, damagePopups,
    enemyAlpha)
    if state == "title" then
        -- Bobbing animation for title logo PNG
        if titleLogo then
            local t = love.timer.getTime()
            local bob = math.sin(t * 0.7) * 12 -- speed and amplitude
            local x = (800 - titleLogo:getWidth()) / 2
            local y = 120 + bob
            love.graphics.draw(titleLogo, x, y)
        end
        love.graphics.printf("Press ENTER to Start", 0, 350, 800, "center")

    elseif state == "intro" then
        love.graphics.printf(
            "The Overlord threatens the land...\nIt's up to you to stop him!\n(Press SPACE to continue)", 0, storyY,
            800, "center")

    elseif state == "game" then
        ui.drawPlayerHP()
        local infoText = "Region: " .. region .. " | Area: " .. currentArea
        local boxX, boxY, boxW, boxH = 40, 40, 260, 32
        love.graphics.setColor(0, 0, 0, 0.5)
        love.graphics.rectangle("fill", boxX, boxY, boxW, boxH, 8, 8)
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.printf(infoText, boxX + 10, boxY + 8, boxW - 20, "left")

        if message and message ~= "" then
            local boxX, boxY, boxW, boxH = 30, 100, 740, 180
            love.graphics.setColor(0, 0, 0, 0.6)
            love.graphics.rectangle("fill", boxX, boxY, boxW, boxH, 8, 8)
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.rectangle("line", boxX, boxY, boxW, boxH, 8, 8)
            love.graphics.printf(tostring(message), boxX + 10, boxY + 10, boxW - 20, "left")
        end

        ui.drawButton()

    elseif state == "decision" then
        ui.drawPlayerHP()
        local infoText = "Region: " .. region .. " | Area: " .. currentArea
        local boxX, boxY, boxW, boxH = 40, 40, 260, 32
        love.graphics.setColor(0, 0, 0, 0.5)
        love.graphics.rectangle("fill", boxX, boxY, boxW, boxH, 8, 8)
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.printf(infoText, boxX + 10, boxY + 8, boxW - 20, "left")

        local qx, qy, qw, qh = 60, 120, 680, 160
        love.graphics.setColor(0, 0, 0, 0.6)
        love.graphics.rectangle("fill", qx, qy, qw, qh, 8, 8)
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.rectangle("line", qx, qy, qw, qh, 8, 8)
        love.graphics.printf(tostring(message or ""), qx + 12, qy + 20, qw - 24, "center")

        drawChoiceButtons()

    elseif state == "dialogue" then
        local boxX, boxY, boxW, boxH = 100, 200, 600, 120
        love.graphics.setColor(0, 0, 0, 0.6)
        love.graphics.rectangle("fill", boxX, boxY, boxW, boxH, 8, 8)
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.rectangle("line", boxX, boxY, boxW, boxH, 8, 8)
        love.graphics.printf(tostring(message or ""), boxX + 10, boxY + 20, boxW - 20, "center")
        love.graphics.printf("(Press SPACE to continue...)", boxX, boxY + 70, boxW, "center")

    elseif state == "combat" or state == "victory" then
        ui.drawPlayerHP()
        ui.drawEnemy(currentEnemyKey, enemyAlpha, enemyHP)

        -- Combat log
        local logX, logY, logW, logH = 20, 60, 280, 100
        love.graphics.setColor(0, 0, 0, 0.6)
        love.graphics.rectangle("fill", logX, logY, logW, logH, 8, 8)
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.rectangle("line", logX, logY, logW, logH, 8, 8)

        local maxLines = 5
        local start = math.max(1, #combatLog - maxLines + 1)
        for i = start, #combatLog do
            love.graphics.printf(tostring(combatLog[i] or ""), logX + 10, logY + 5 + ((i - start) * 20), logW - 20,
                "left")
        end

        if rollAlpha > 0 then
            love.graphics.setColor(1, 1, 0, rollAlpha)
            love.graphics.printf(rollDisplay, 0, 200, 800, "center", 0, 3, 3)
            love.graphics.setColor(1, 1, 1, 1)
        end

        for _, p in ipairs(damagePopups) do
            love.graphics.setColor(p.color[1], p.color[2], p.color[3], p.alpha)
            love.graphics.printf(p.text, p.x, p.y, 100, "center", 0, 2.5, 2.5)
        end
        love.graphics.setColor(1, 1, 1, 1)

        ui.drawButton()

    elseif state == "gameover" then
        ui.drawPlayerHP()
        ui.drawEnemy(currentEnemyKey, enemyAlpha, enemyHP)

        local logX, logY, logW, logH = 20, 60, 280, 100
        love.graphics.setColor(0, 0, 0, 0.6)
        love.graphics.rectangle("fill", logX, logY, logW, logH, 8, 8)
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.rectangle("line", logX, logY, logW, logH, 8, 8)

        local maxLines = 5
        local start = math.max(1, #combatLog - maxLines + 1)
        for i = start, #combatLog do
            love.graphics.printf(tostring(combatLog[i] or ""), logX + 10, logY + 5 + ((i - start) * 20), logW - 20,
                "left")
        end

        for _, p in ipairs(damagePopups) do
            love.graphics.setColor(p.color[1], p.color[2], p.color[3], p.alpha)
            love.graphics.printf(p.text, p.x, p.y, 100, "center", 0, 2.5, 2.5)
        end
        love.graphics.setColor(1, 1, 1, 1)

        ui.drawButton()

    elseif state == "ending" then
        love.graphics.printf(endingMessage, 0, storyY, 800, "center")
        ui.drawButton()
    end

    -- Dice display
    if state ~= "title" and state ~= "intro" then
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.printf("Dice: " .. tostring(playerDice), 0, 580, 790, "right")

        -- Admin tools
        if debugHelp then
            local flags = {}
            if critAlways then
                table.insert(flags, "Always Crit ON")
            end
            if dodgeAlways then
                table.insert(flags, "Always Dodge ON")
            end
            if #flags > 0 then
                local label = table.concat(flags, " | ")
                love.graphics.setColor(1, 1, 0, 1)
                love.graphics.printf(label, 0, 560, 790, "right")
                love.graphics.setColor(1, 1, 1, 1)
            end
        end

        -- Help overlay
        if debugHelp then
            local lines = {"F1: Toggle help", "F5: Toggle Always Crit", "F6: Toggle Always Dodge", "F7: Heal to Full",
                           "F8: +1 Die", "F9: +5 Max HP, Heal 5"}
            local w, h = 260, 140
            local x, y = 20, 440
            love.graphics.setColor(0, 0, 0, 0.6)
            love.graphics.rectangle("fill", x, y, w, h, 8, 8)
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.rectangle("line", x, y, w, h, 8, 8)
            for i, t in ipairs(lines) do
                love.graphics.printf(t, x + 10, y + 10 + (i - 1) * 20, w - 20, "left")
            end
        end
    end
end

return ui
