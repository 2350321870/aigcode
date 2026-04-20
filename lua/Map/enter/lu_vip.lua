ans = {} 	
function OnEnter()
  ans.rtype = 1
    if (LuaCheckBuff("565")~=1 ) then
    LuaSay("提示:不是VIP用户不能进入VIP房间，要想成VIP请联系狐狸。")
    ans.rtype=0
    LuaOtherSendMenu()
    end
  return ans.rtype
end