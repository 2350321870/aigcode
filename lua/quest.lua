quest = {}

quest.STATE_AVAILABLE = "available"
quest.STATE_ACTIVE = "active"
quest.STATE_COMPLETE = "complete"
quest.STATE_REWARDED = "rewarded"

quest.quests = {
    [1001] = {
        id = 1001,
        name = "新手村的危机",
        description = "村长说最近有怪物在附近出没，去消灭3只史莱姆吧。",
        npcId = "npc_1",
        type = "kill",
        requirements = {
            killMonsters = {
                { type = "slime", count = 3 }
            }
        },
        rewards = {
            exp = 100,
            gold = 50,
            items = {}
        },
        levelMin = 1,
        levelMax = 10,
        autoAccept = false,
        chainQuest = 1002
    },
    [1002] = {
        id = 1002,
        name = "野狼的威胁",
        description = "史莱姆的问题解决了，但野狼又开始出现了。去消灭2只野狼。",
        npcId = "npc_1",
        type = "kill",
        requirements = {
            killMonsters = {
                { type = "wolf", count = 2 }
            }
        },
        rewards = {
            exp = 200,
            gold = 100,
            items = {}
        },
        levelMin = 2,
        levelMax = 15,
        autoAccept = false,
        prerequisite = 1001
    },
    [2001] = {
        id = 2001,
        name = "收集草药",
        description = "商人需要一些草药来制作药水。去野外收集5株草药。",
        npcId = "npc_2",
        type = "collect",
        requirements = {
            collectItems = {
                { itemId = 1001, count = 5, name = "草药" }
            }
        },
        rewards = {
            exp = 150,
            gold = 80,
            items = {
                { itemId = 2001, count = 3, name = "小型生命药水" }
            }
        },
        levelMin = 1,
        levelMax = 20,
        autoAccept = false
    }
}

quest.playerQuests = {}

function quest.getQuest(questId)
    return quest.quests[questId]
end

function quest.canAcceptQuest(player, questId)
    local questData = quest.getQuest(questId)
    if not questData then
        return false, "任务不存在"
    end
    
    if player.level < questData.levelMin then
        return false, "等级不足，需要 " .. questData.levelMin .. " 级"
    end
    
    if questData.levelMax and player.level > questData.levelMax then
        return false, "等级过高"
    end
    
    if questData.prerequisite then
        local prereqState = quest.getQuestState(player, questData.prerequisite)
        if prereqState ~= quest.STATE_REWARDED then
            return false, "需要先完成前置任务"
        end
    end
    
    local currentState = quest.getQuestState(player, questId)
    if currentState == quest.STATE_ACTIVE then
        return false, "任务已接受"
    end
    if currentState == quest.STATE_REWARDED then
        return false, "任务已完成"
    end
    
    return true
end

function quest.acceptQuest(player, questId)
    local canAccept, reason = quest.canAcceptQuest(player, questId)
    if not canAccept then
        return false, reason
    end
    
    local questData = quest.getQuest(questId)
    
    if not quest.playerQuests[player.id] then
        quest.playerQuests[player.id] = {}
    end
    
    quest.playerQuests[player.id][questId] = {
        state = quest.STATE_ACTIVE,
        progress = {},
        acceptTime = os.time()
    }
    
    if questData.requirements.killMonsters then
        for _, req in ipairs(questData.requirements.killMonsters) do
            quest.playerQuests[player.id][questId].progress[req.type] = 0
        end
    end
    
    if questData.requirements.collectItems then
        for _, req in ipairs(questData.requirements.collectItems) do
            quest.playerQuests[player.id][questId].progress[req.itemId] = 0
        end
    end
    
    return true, "任务已接受：" .. questData.name
end

function quest.getQuestState(player, questId)
    if not quest.playerQuests[player.id] then
        return nil
    end
    local questState = quest.playerQuests[player.id][questId]
    return questState and questState.state or nil
end

function quest.updateQuestProgress(player, questId, progressType, progressKey, amount)
    if not quest.playerQuests[player.id] then
        return false
    end
    
    local questState = quest.playerQuests[player.id][questId]
    if not questState or questState.state ~= quest.STATE_ACTIVE then
        return false
    end
    
    local questData = quest.getQuest(questId)
    if not questData then
        return false
    end
    
    if progressType == "kill" then
        if questState.progress[progressKey] ~= nil then
            questState.progress[progressKey] = questState.progress[progressKey] + (amount or 1)
            
            if quest.isQuestComplete(player, questId) then
                questState.state = quest.STATE_COMPLETE
            end
            
            return true
        end
    elseif progressType == "collect" then
        if questState.progress[progressKey] ~= nil then
            questState.progress[progressKey] = questState.progress[progressKey] + (amount or 1)
            
            if quest.isQuestComplete(player, questId) then
                questState.state = quest.STATE_COMPLETE
            end
            
            return true
        end
    end
    
    return false
end

function quest.isQuestComplete(player, questId)
    local questState = quest.playerQuests[player.id] and quest.playerQuests[player.id][questId]
    if not questState then
        return false
    end
    
    local questData = quest.getQuest(questId)
    if not questData then
        return false
    end
    
    if questData.requirements.killMonsters then
        for _, req in ipairs(questData.requirements.killMonsters) do
            local current = questState.progress[req.type] or 0
            if current < req.count then
                return false
            end
        end
    end
    
    if questData.requirements.collectItems then
        for _, req in ipairs(questData.requirements.collectItems) do
            local current = questState.progress[req.itemId] or 0
            if current < req.count then
                return false
            end
        end
    end
    
    return true
end

function quest.getQuestProgress(player, questId)
    local questState = quest.playerQuests[player.id] and quest.playerQuests[player.id][questId]
    if not questState then
        return nil
    end
    
    local questData = quest.getQuest(questId)
    if not questData then
        return nil
    end
    
    local progress = {
        state = questState.state,
        requirements = {}
    }
    
    if questData.requirements.killMonsters then
        for _, req in ipairs(questData.requirements.killMonsters) do
            table.insert(progress.requirements, {
                type = "kill",
                name = req.type,
                current = questState.progress[req.type] or 0,
                required = req.count
            })
        end
    end
    
    if questData.requirements.collectItems then
        for _, req in ipairs(questData.requirements.collectItems) do
            table.insert(progress.requirements, {
                type = "collect",
                name = req.name,
                current = questState.progress[req.itemId] or 0,
                required = req.count
            })
        end
    end
    
    return progress
end

function quest.completeQuest(player, questId)
    local questState = quest.playerQuests[player.id] and quest.playerQuests[player.id][questId]
    if not questState or questState.state ~= quest.STATE_COMPLETE then
        return false, "任务未完成"
    end
    
    local questData = quest.getQuest(questId)
    if not questData then
        return false, "任务不存在"
    end
    
    if questData.rewards.exp then
        player.exp = player.exp + questData.rewards.exp
    end
    
    if questData.rewards.gold then
        player.gold = player.gold + questData.rewards.gold
    end
    
    questState.state = quest.STATE_REWARDED
    questState.completeTime = os.time()
    
    return true, {
        exp = questData.rewards.exp,
        gold = questData.rewards.gold,
        items = questData.rewards.items
    }
end

function quest.getAvailableQuests(player, npcId)
    local available = {}
    
    for questId, questData in pairs(quest.quests) do
        if questData.npcId == npcId then
            local canAccept, _ = quest.canAcceptQuest(player, questId)
            if canAccept then
                table.insert(available, questData)
            end
        end
    end
    
    return available
end

function quest.getActiveQuests(player)
    local active = {}
    
    if not quest.playerQuests[player.id] then
        return active
    end
    
    for questId, questState in pairs(quest.playerQuests[player.id]) do
        if questState.state == quest.STATE_ACTIVE or questState.state == quest.STATE_COMPLETE then
            local questData = quest.getQuest(questId)
            if questData then
                table.insert(active, {
                    quest = questData,
                    state = questState,
                    progress = quest.getQuestProgress(player, questId)
                })
            end
        end
    end
    
    return active
end

return quest
