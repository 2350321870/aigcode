config = {}

config.game = {
    name = "2D即时战斗RPG",
    version = "1.0.0",
    maxLevel = 100,
    baseExpPerLevel = 100,
    expMultiplier = 1.5
}

config.player = {
    baseStats = {
        level = 1,
        hp = 100,
        mp = 50,
        atk = 15,
        def = 5,
        wis = 10,
        agi = 10,
        speed = 200
    },
    levelUpStats = {
        hp = 20,
        mp = 10,
        atk = 3,
        def = 1,
        wis = 2,
        agi = 1
    }
}

config.classes = {
    warrior = {
        name = "战士",
        baseStats = {
            hp = 120,
            mp = 30,
            atk = 20,
            def = 10,
            wis = 5,
            agi = 8
        },
        levelUpStats = {
            hp = 25,
            mp = 5,
            atk = 5,
            def = 3,
            wis = 1,
            agi = 1
        },
        skills = {101, 104}
    },
    mage = {
        name = "法师",
        baseStats = {
            hp = 70,
            mp = 100,
            atk = 10,
            def = 3,
            wis = 25,
            agi = 12
        },
        levelUpStats = {
            hp = 15,
            mp = 20,
            atk = 2,
            def = 1,
            wis = 6,
            agi = 2
        },
        skills = {101, 102, 103, 105}
    },
    archer = {
        name = "弓箭手",
        baseStats = {
            hp = 85,
            mp = 60,
            atk = 18,
            def = 5,
            wis = 12,
            agi = 20
        },
        levelUpStats = {
            hp = 18,
            mp = 10,
            atk = 4,
            def = 2,
            wis = 2,
            agi = 4
        },
        skills = {101, 102}
    }
}

config.monsters = {
    slime = {
        name = "史莱姆",
        baseStats = {
            hp = 50,
            mp = 0,
            atk = 8,
            def = 2,
            wis = 0,
            agi = 5,
            speed = 80
        },
        exp = 20,
        gold = 10,
        levelRange = {1, 5}
    },
    wolf = {
        name = "野狼",
        baseStats = {
            hp = 80,
            mp = 0,
            atk = 15,
            def = 5,
            wis = 0,
            agi = 12,
            speed = 100
        },
        exp = 40,
        gold = 20,
        levelRange = {3, 8}
    },
    goblin = {
        name = "哥布林",
        baseStats = {
            hp = 60,
            mp = 10,
            atk = 12,
            def = 4,
            wis = 5,
            agi = 10,
            speed = 90
        },
        exp = 30,
        gold = 15,
        levelRange = {2, 6}
    },
    skeleton = {
        name = "骷髅兵",
        baseStats = {
            hp = 100,
            mp = 20,
            atk = 20,
            def = 8,
            wis = 8,
            agi = 8,
            speed = 85
        },
        exp = 60,
        gold = 30,
        levelRange = {5, 10}
    }
}

config.items = {
    [1001] = {
        id = 1001,
        name = "草药",
        type = "material",
        description = "常见的草药，可以用于制作药水",
        stackable = true,
        maxStack = 99,
        sellPrice = 5
    },
    [2001] = {
        id = 2001,
        name = "小型生命药水",
        type = "consumable",
        description = "恢复30点生命值",
        stackable = true,
        maxStack = 99,
        effect = {
            type = "heal",
            value = 30,
            stat = "hp"
        },
        sellPrice = 20,
        buyPrice = 50
    },
    [2002] = {
        id = 2002,
        name = "小型魔法药水",
        type = "consumable",
        description = "恢复20点魔法值",
        stackable = true,
        maxStack = 99,
        effect = {
            type = "restore",
            value = 20,
            stat = "mp"
        },
        sellPrice = 25,
        buyPrice = 60
    },
    [3001] = {
        id = 3001,
        name = "铁剑",
        type = "weapon",
        subType = "sword",
        description = "普通的铁剑，适合新手使用",
        stats = {
            atk = 10
        },
        levelReq = 1,
        sellPrice = 50,
        buyPrice = 200
    },
    [3002] = {
        id = 3002,
        name = "皮甲",
        type = "armor",
        subType = "body",
        description = "简单的皮甲，提供基础防护",
        stats = {
            def = 5,
            hp = 20
        },
        levelReq = 1,
        sellPrice = 40,
        buyPrice = 150
    }
}

config.expTable = {}
for level = 1, config.game.maxLevel do
    config.expTable[level] = math.floor(
        config.game.baseExpPerLevel * 
        math.pow(config.game.expMultiplier, level - 1)
    )
end

config.getExpForLevel = function(level)
    return config.expTable[level] or 0
end

config.calculateStatsForLevel = function(baseStats, levelUpStats, level)
    local stats = {}
    for key, value in pairs(baseStats) do
        stats[key] = value + (levelUpStats[key] or 0) * (level - 1)
    end
    return stats
end

config.getMonsterStats = function(monsterType, level)
    local base = config.monsters[monsterType]
    if not base then
        return nil
    end
    
    local levelMod = 1 + (level - 1) * 0.1
    
    local stats = {
        name = base.name,
        level = level,
        hp = math.floor(base.baseStats.hp * levelMod),
        maxHp = math.floor(base.baseStats.hp * levelMod),
        mp = math.floor(base.baseStats.mp * levelMod),
        maxMp = math.floor(base.baseStats.mp * levelMod),
        atk = math.floor(base.baseStats.atk * levelMod),
        def = math.floor(base.baseStats.def * levelMod),
        wis = math.floor(base.baseStats.wis * levelMod),
        agi = math.floor(base.baseStats.agi * levelMod),
        speed = base.baseStats.speed,
        exp = math.floor(base.exp * levelMod),
        gold = math.floor(base.gold * levelMod)
    }
    
    return stats
end

return config
