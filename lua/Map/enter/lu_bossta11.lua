ans = {} 	
function OnEnter()
ans.rtype = 0
if(LuaQuery("level")>=80)then
if(LuaQueryTask("Tbossta")==10)then
    LuaNotice("玩家@3"..LuaQueryStr("name").."@0进入@3BOSS塔@011层,恐怖如斯")
	ans.rtype = 1
else
	LuaSay("你还没有消灭掉BOSS哦！你可以单挑BOSS！也可以组队，多人杀BOSS，只有最后一刀砍死BOSS的人才能进入下一关！")
end
else
	LuaSay("80级以上才能进入!")
end
LuaOtherSendMenu()
return ans.rtype
end