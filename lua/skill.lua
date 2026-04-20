skill = {}

skill.skills = {
    [101] = {
        id = 101,
        name = "普通攻击",
        type = "attack",
        damage = 20,
        cooldown = 1000,
        mpCost = 0,
        range = 80,
        aoe = false,
        description = "基础物理攻击"
    },
    [102] = {
        id = 102,
        name = "火球术",
        type = "magic",
        damage = 50,
        cooldown = 3000,
        mpCost = 10,
        range = 150,
        aoe = false,
        description = "发射一个火球造成魔法伤害"
    },
    [103] = {
        id = 103,
        name = "治愈术",
        type = "heal",
        heal = 30,
        cooldown = 5000,
        mpCost = 15,
        range = 0,
        aoe = false,
        targetSelf = true,
        description = "恢复自身生命值"
    },
    [104] = {
        id = 104,
        name = "旋风斩",
        type = "attack",
        damage = 40,
        cooldown = 4000,
        mpCost = 20,
        range = 100,
        aoe = true,
        aoeRadius = 80,
        description = "对周围敌人造成范围伤害"
    },
    [105] = {
        id = 105,
        name = "冰冻术",
        type = "magic",
        damage = 30,
        cooldown = 6000,
        mpCost = 25,
        range = 120,
        aoe = false,
        effect = "freeze",
        effectDuration = 2000,
        description = "造成伤害并冻结目标"
    }
}

function skill.getSkill(skillId)
    return skill.skills[skillId]
end

function skill.canUse(player, skillId)
    local skillData = skill.getSkill(skillId)
    if not skillData then
        return false, "技能不存在"
    end
    
    if player.cooldowns and player.cooldowns[skillId] and player.cooldowns[skillId] > 0 then
        return false, "技能冷却中"
    end
    
    if skillData.mpCost and player.mp < skillData.mpCost then
        return false, "MP不足"
    end
    
    return true
end

function skill.use(player, skillId, target)
    local canUse, reason = skill.canUse(player, skillId)
    if not canUse then
        return false, reason
    end
    
    local skillData = skill.getSkill(skillId)
    
    if skillData.mpCost then
        player.mp = player.mp - skillData.mpCost
    end
    
    if not player.cooldowns then
        player.cooldowns = {}
    end
    player.cooldowns[skillId] = skillData.cooldown
    
    return true, skillData
end

function skill.calculateDamage(player, skillId, target)
    local skillData = skill.getSkill(skillId)
    if not skillData then
        return 0
    end
    
    local baseDamage = skillData.damage or 0
    
    if skillData.type == "attack" then
        baseDamage = baseDamage + player.atk * 0.5
    elseif skillData.type == "magic" then
        baseDamage = baseDamage + player.wis * 0.8
    end
    
    local defense = target.def * 0.3
    local finalDamage = math.max(1, baseDamage - defense)
    
    return math.floor(finalDamage)
end

function skill.applyHeal(player, skillId)
    local skillData = skill.getSkill(skillId)
    if not skillData or not skillData.heal then
        return 0
    end
    
    local healAmount = skillData.heal
    
    if player.wis then
        healAmount = healAmount + player.wis * 0.3
    end
    
    return math.floor(healAmount)
end

function skill.updateCooldowns(player, deltaTime)
    if not player.cooldowns then
        return
    end
    
    for skillId, cooldown in pairs(player.cooldowns) do
        if cooldown > 0 then
            player.cooldowns[skillId] = cooldown - deltaTime
            if player.cooldowns[skillId] < 0 then
                player.cooldowns[skillId] = 0
            end
        end
    end
end

function skill.getCooldown(player, skillId)
    if not player.cooldowns then
        return 0
    end
    return player.cooldowns[skillId] or 0
end

return skill
