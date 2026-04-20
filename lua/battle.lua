battle = {}

battle.CRIT_RATE = 0.15
battle.CRIT_MULTIPLIER = 2.0
battle.DODGE_RATE_BASE = 0.05

function battle.calcDamage(attackerAtk, defenderDef, isSkill, skillDamage)
    local baseDamage = attackerAtk
    
    if isSkill and skillDamage then
        baseDamage = skillDamage
    end
    
    local defense = defenderDef * 0.5
    local damage = math.max(1, baseDamage - defense)
    
    damage = damage + math.random(-3, 3)
    
    return math.floor(damage)
end

function battle.isCritical()
    return math.random() < battle.CRIT_RATE
end

function battle.isDodge(defenderAgi)
    local dodgeRate = battle.DODGE_RATE_BASE + (defenderAgi * 0.001)
    return math.random() < math.min(dodgeRate, 0.5)
end

function battle.calcFinalDamage(attackerAtk, defenderDef, attackerCrit, defenderAgi, isSkill, skillDamage)
    if battle.isDodge(defenderAgi) then
        return {
            damage = 0,
            isCrit = false,
            isDodge = true,
            message = "闪避"
        }
    end
    
    local damage = battle.calcDamage(attackerAtk, defenderDef, isSkill, skillDamage)
    
    local isCrit = battle.isCritical()
    if isCrit then
        damage = math.floor(damage * battle.CRIT_MULTIPLIER)
    end
    
    return {
        damage = damage,
        isCrit = isCrit,
        isDodge = false,
        message = isCrit and "暴击" or ""
    }
end

function battle.applyDamage(target, damage)
    target.hp = target.hp - damage
    if target.hp < 0 then target.hp = 0 end
    
    if target.hp <= 0 then
        target.isDead = true
        return true
    end
    
    return false
end

function battle.healTarget(target, healAmount)
    target.hp = target.hp + healAmount
    if target.hp > target.maxHp then
        target.hp = target.maxHp
    end
end

function battle.calcExpGain(monsterLevel, playerLevel)
    local baseExp = monsterLevel * 20
    local levelDiff = monsterLevel - playerLevel
    
    local multiplier = 1.0
    if levelDiff > 5 then
        multiplier = 1.5
    elseif levelDiff < -5 then
        multiplier = 0.5
    end
    
    return math.floor(baseExp * multiplier)
end

function battle.calcGoldDrop(monsterLevel)
    local baseGold = monsterLevel * 10
    local variance = math.random(0, baseGold * 0.3)
    return math.floor(baseGold + variance)
end

return battle
