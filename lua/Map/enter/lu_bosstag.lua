ans = {} 	
function OnEnter()
ans.rtype = 0
--LuaSay("提示：由于等级限制，目前只开放到70级boss，后续内容敬请期待！")

if(LuaQueryTask("Tbossta")==6)then
    LuaNotice("玩家@3"..LuaQueryStr("name").."@0进入@3BOSS塔@07层,恐怖如斯")
	ans.rtype = 1
else
	LuaSay("你还没有消灭掉BOSS哦！你可以单挑BOSS！也可以组队，多人杀BOSS，只有最后一刀砍死BOSS的人才能进入下一关！")
end
LuaOtherSendMenu()
return ans.rtype
end