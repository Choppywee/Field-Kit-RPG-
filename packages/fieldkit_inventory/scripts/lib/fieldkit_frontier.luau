-- Generate a local hunt anywhere the runner exposes walkable terrain.
local M={}
function M.find(call,p,c,seed,blocked)
    for i=1,4 do
        local a=(seed+i)*2.399963
        local d=math.max(c.frActivation+32,math.min(240,c.frSeparation))+i*8
        local x,y=p.x+d*math.cos(a),p.y+d*math.sin(a)
        local ok,z=call("PATH::GET_APPROX_HEIGHT_FOR_POINT","f32,f32->f32",x,y)
        if ok and type(z)=="number" and math.abs(p.z-z)<45 then
            local yes,u,v,w=call("PATH::_FIND_CLOSEST_NAVMESH_POINT","v3,f32,i32->v3",x,y,z,7,0)
            if yes and type(u)=="number" and type(v)=="number" and type(w)=="number" and (x-u)^2+(y-v)^2+(z-w)^2<49 then
                local q={x=u,y=v,z=w,kind="Wild Rift",id=900000000+seed%99999999}
                if not blocked or not blocked(q) then return q end
            end
        end
    end
end
local colors={{.42,1,.62},{.34,.83,1},{.77,.55,1},{1,.49,.21},{1,.23,.37},{1,.35,.83}}
function M.draw(b,clock,rect,txt)
    local t=clock-b.at
    if t<0 or t>=b.life then return end
    local f=math.min(1,t*5,(b.life-t)*2)
    local col=colors[b.s.difficulty] or {.95,.83,.52}
    local function tint(a) return {col[1],col[2],col[3],a*f} end
    local y=226-9*(1-f)
    rect(456,y,688,114,{.018,.033,.042,.72*f},9)
    for i=0,15 do
        for _,sign in ipairs({-1,1}) do
            local x=800+sign*(i+.5)*21-10.5
            rect(x,y,21,2,tint(1-i/16))
            rect(x,y+2,21,110,tint(.09*(1-i/16)))
        end
    end
    for _,x in ipairs({485,1115}) do
        for i=-8,8 do rect(x-8+math.abs(i),y+54+i,17-2*math.abs(i),1,tint(.92)) end
    end
    txt(800,y+12,"F R A C T U R E    /    "..string.upper(b.s.difficultyName),14,tint(1),true,1)
    txt(800,y+35,b.title,29,{.97,.99,1,f},true,1)
    txt(800,y+81,b.details,15,tint(1),true,1)
end
return M
