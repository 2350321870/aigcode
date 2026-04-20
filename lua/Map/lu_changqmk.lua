MAPINFO={
name="桃源",
map="map001",
mapb="map001b",
mapa="map001a",
NPCMax=3,
MonMax=11,
markx= 280,
marky= 187,		
RoomID= "lu_changqmk",
reftype=0,--1植物矿物刷新、2boss、3植物+boss、0没有可不写
fight= 0,
AreaAndMusic = "1_10",--地图归属|地图音乐
diesend="sky",
stall= 1,
occupy= 0,
toworld= 0,
dieloss=0,
level=1,
isopen=1,
nozb=1,
firstmap="lu_changqmk",
nozb=1,
}
door(1,"lu_tyj","进入桃源径",580,206,82,168,1);
door(2,"lu_tyj","进入桃源径",580,236,82,168,1);
door(3,"lu_xuanya","万丈悬崖",352,482,140,220,2);
--door(3,"lu_tyjc","进入",580,286,82,168,1);
addnpc("jieyinxianzi",346,155);
addnpc("bingyu1",444,232);