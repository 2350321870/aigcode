ans = {} 	
function OnEnter()
ans.rtype = 0
if(LuaQuery("level")>=90)then
if(LuaQueryTask("Tbossta")==15)then
    LuaNotice("玩家@3"..LuaQueryStr("name").."@0进入@3BOSS塔@016层,恐怖如斯")
	ans.rtype = 1
else
	LuaSay("你还没有消灭掉BOSS哦！你可以单挑BOSS！也可以组队，多人杀BOSS，只有最后一刀砍死BOSS的人才能进入下一关！")
end
else
	LuaSay("90级以上才能进入!")
end
LuaOtherSendMenu()
return ans.rtype
end