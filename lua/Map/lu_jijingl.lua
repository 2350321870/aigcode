MAPINFO={
name="寂静岭",
map="map073",
mapa="map073a",
MonMax=15,
markx= 54,		
marky= 265,		
RoomID= "lu_jijingl",
fight= 0,
nozb=1,
diesend="lu_jkc",
stall= 0,
occupy= 0,
toworld= 0,
dieloss= 1,
level=3,
isopen=1,
firstmap="lu_jijingl",
maptype = 3,
diebackmap = "lu_jkc",
keeptime = 40, --副本开启时间
hinttime=20,   --离副本的关闭时间，达到这个时间后，进入新副本
mancnt = 40,
nozb=1,
}
door(1,"lu_jkc","离开副本",39,274,220,200,3);
door(2,"lu_jijingler","寂静岭2层", 616, 184,44,156,1);
addxtarp(1,110,300,18,1,"mon_115:7","2941","54,206 90,147 183,177 162,156 264,114");
addxspace(2,301,310);
addxtarp(3,311,570,18,1,"mon_115:7","2941","331,128 376,102 470,140 548,122 555,212");