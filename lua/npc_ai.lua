npc_ai = {}

npc_ai.STATE_IDLE = "idle"
npc_ai.STATE_PATROL = "patrol"
npc_ai.STATE_CHASE = "chase"
npc_ai.STATE_ATTACK = "attack"
npc_ai.STATE_RETURN = "return"
npc_ai.STATE_DEAD = "dead"

npc_ai.AGGRO_RANGE = 200
npc_ai.ATTACK_RANGE = 60
npc_ai.PATROL_RADIUS = 100
npc_ai.PATROL_INTERVAL = 3000
npc_ai.ATTACK_COOLDOWN = 1500
npc_ai.RETURN_SPEED = 120

function npc_ai.initMonster(monster, spawnX, spawnY)
    monster.state = npc_ai.STATE_IDLE
    monster.spawnX = spawnX
    monster.spawnY = spawnY
    monster.target = nil
    monster.attackCooldown = 0
    monster.patrolTimer = 0
    monster.patrolTargetX = spawnX
    monster.patrolTargetY = spawnY
    monster.aggroList = {}
end

function npc_ai.updateMonster(monster, player, deltaTime)
    if monster.state == npc_ai.STATE_DEAD then
        return
    end
    
    if monster.attackCooldown > 0 then
        monster.attackCooldown = monster.attackCooldown - deltaTime
    end
    
    local distanceToPlayer = npc_ai.getDistance(
        monster.x, monster.y,
        player.x, player.y
    )
    
    if monster.state == npc_ai.STATE_IDLE or monster.state == npc_ai.STATE_PATROL then
        if distanceToPlayer < npc_ai.AGGRO_RANGE then
            npc_ai.startChase(monster, player)
        else
            npc_ai.patrolBehavior(monster, deltaTime)
        end
    elseif monster.state == npc_ai.STATE_CHASE then
        if distanceToPlayer < npc_ai.ATTACK_RANGE then
            npc_ai.startAttack(monster)
        elseif distanceToPlayer > npc_ai.AGGRO_RANGE * 1.5 then
            npc_ai.returnToSpawn(monster)
        else
            npc_ai.moveTowardsTarget(monster, player.x, player.y)
        end
    elseif monster.state == npc_ai.STATE_ATTACK then
        if distanceToPlayer > npc_ai.ATTACK_RANGE then
            npc_ai.startChase(monster, player)
        else
            if monster.attackCooldown <= 0 then
                npc_ai.performAttack(monster, player)
                monster.attackCooldown = npc_ai.ATTACK_COOLDOWN
            end
        end
    elseif monster.state == npc_ai.STATE_RETURN then
        local distanceToSpawn = npc_ai.getDistance(
            monster.x, monster.y,
            monster.spawnX, monster.spawnY
        )
        
        if distanceToSpawn < 20 then
            monster.state = npc_ai.STATE_IDLE
            monster.x = monster.spawnX
            monster.y = monster.spawnY
            monster.hp = monster.maxHp
        else
            npc_ai.moveTowardsTarget(monster, monster.spawnX, monster.spawnY, npc_ai.RETURN_SPEED)
        end
    end
end

function npc_ai.patrolBehavior(monster, deltaTime)
    if monster.patrolTimer <= 0 then
        local angle = math.random() * math.pi * 2
        local radius = math.random() * npc_ai.PATROL_RADIUS
        monster.patrolTargetX = monster.spawnX + math.cos(angle) * radius
        monster.patrolTargetY = monster.spawnY + math.sin(angle) * radius
        monster.patrolTimer = npc_ai.PATROL_INTERVAL
        monster.state = npc_ai.STATE_PATROL
    else
        monster.patrolTimer = monster.patrolTimer - deltaTime
    end
    
    local distanceToPatrol = npc_ai.getDistance(
        monster.x, monster.y,
        monster.patrolTargetX, monster.patrolTargetY
    )
    
    if distanceToPatrol > 10 then
        npc_ai.moveTowardsTarget(monster, monster.patrolTargetX, monster.patrolTargetY, monster.speed * 0.5)
    end
end

function npc_ai.startChase(monster, target)
    monster.state = npc_ai.STATE_CHASE
    monster.target = target
    npc_ai.addAggro(monster, target)
end

function npc_ai.startAttack(monster)
    monster.state = npc_ai.STATE_ATTACK
end

function npc_ai.returnToSpawn(monster)
    monster.state = npc_ai.STATE_RETURN
    monster.target = nil
    npc_ai.clearAggro(monster)
end

function npc_ai.performAttack(monster, target)
    local damage = monster.atk - target.def * 0.3
    damage = math.max(1, math.floor(damage + math.random(-3, 3)))
    return damage
end

function npc_ai.moveTowardsTarget(monster, targetX, targetY, speed)
    local spd = speed or monster.speed
    local angle = math.atan2(targetY - monster.y, targetX - monster.x)
    
    monster.velocityX = math.cos(angle) * spd
    monster.velocityY = math.sin(angle) * spd
end

function npc_ai.getDistance(x1, y1, x2, y2)
    local dx = x2 - x1
    local dy = y2 - y1
    return math.sqrt(dx * dx + dy * dy)
end

function npc_ai.addAggro(monster, target)
    if not monster.aggroList[target.id] then
        monster.aggroList[target.id] = {
            target = target,
            aggro = 0
        }
    end
    monster.aggroList[target.id].aggro = monster.aggroList[target.id].aggro + 100
end

function npc_ai.clearAggro(monster)
    monster.aggroList = {}
end

function npc_ai.npcInteract(npc, player)
    local dialogue = npc.dialogue or "你好，冒险者！"
    return {
        npcId = npc.id,
        npcName = npc.name,
        dialogue = dialogue,
        options = npc.options or {}
    }
end

function npc_ai.npcUpdate(npc, player, deltaTime)
    local distance = npc_ai.getDistance(npc.x, npc.y, player.x, player.y)
    
    npc.canInteract = distance < 80
    npc.isNearPlayer = distance < 150
    
    if npc.canInteract then
        if not npc.interactionHint then
            npc.interactionHint = true
        end
    else
        npc.interactionHint = false
    end
end

return npc_ai
