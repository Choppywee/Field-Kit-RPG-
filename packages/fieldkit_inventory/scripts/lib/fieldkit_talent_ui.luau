-- Original tactical talent tree. Rendering through FieldKit's scaled HUD.
local U={}
local COLORS={bg={.03,.045,.046,.98},panel={.063,.084,.086,1},card={.095,.124,.126,1},dim={.073,.091,.095,1},
    selected={.143,.200,.235,1},border={.19,.25,.26,1},text={.92,.96,.95,1},muted={.57,.67,.68,1},
    blue={.61,.75,.98,1},green={.68,.84,.49,1},gold={1,.78,.38,1},purple={.73,.52,.95,1},red={.96,.39,.45,1},locked={.49,.56,.59,1}}
local function value(d,q)
    local n=d.maxEffect*q/d.maxRank
    if d.effect=="carry" then return string.format("+%.1f kg",n/1000)
    elseif d.effect=="ammoReserve" or d.effect=="quantityLoot" then return string.format("+%.0f units",n)
    elseif d.effect=="pickupReach" or d.effect=="jump" or d.effect=="focus" then return string.format("+%.2f",n)
    else return string.format("%.1f%%",n*100) end
end
local function wrap(s,n)
    local out,line={},""
    for word in tostring(s):gmatch("%S+") do
        if #line+#word+1>n and #line>0 then out[#out+1]=line;line=word else line=line=="" and word or line.." "..word end
    end
    if #line>0 then out[#out+1]=line end;return out
end
function U.new(R)
    local t={open=false,cat=1,index=1,filter=1,search="",searching=false,confirm=nil,filters={"All","Available","Purchased","Mastered","Active"}}
    function t:categories()
        local rows={}
        for _,c in ipairs(R.categories) do if #(R.byCategory[c] or {})>0 then rows[#rows+1]=c end end
        return rows
    end
    function t:items(s,level,modules)
        local cats=self:categories();local src=R.byCategory[cats[self.cat]] or {}
        local rows={}
        for _,d in ipairs(src) do
            local rank=R:rank(s,d.id);local yes=R:evaluate(s,d.id,level,modules)
            if (self.search=="" or string.find(d.name:lower(),self.search:lower(),1,true)) and
                (self.filter==1 or self.filter==2 and yes or self.filter==3 and rank>0 or self.filter==4 and rank>=d.maxRank or self.filter==5 and d.type=="Active") then rows[#rows+1]=d end
        end
        table.sort(rows,function(a,b) if a.level==b.level then return a.id<b.id end;return a.level<b.level end)
        self.index=math.max(1,math.min(self.index,#rows));return rows
    end
    function t:start() self.open=true;self.confirm=nil;self.searching=false;self.cat=math.max(1,self.cat);self.index=1 end
    function t:close() self.open=false;self.confirm=nil;self.searching=false end
    function t:input(s,level,modules,key,bind,pad,actions)
        if not self.open then return end
        if self.searching then
            if key("ESCAPE") or key("ENTER") or pad("B") or pad("A") then self.searching=false
            elseif key("BACKSPACE") then self.search=self.search:sub(1,-2);self.index=1
            else
                for k=65,90 do if key(string.char(k)) and #self.search<24 then self.search=self.search..string.char(k);self.index=1 end end
                if key("SPACE") and #self.search<24 then self.search=self.search.." ";self.index=1 end
            end
            return
        end
        if bind("back") or key("BACKSPACE") then self:close();return end
        local cats=self:categories()
        if #cats==0 then return end
        local rows=self:items(s,level,modules)
        if bind("prev") then self.cat=(self.cat-2)%#cats+1;self.index=1;self.confirm=nil
        elseif bind("next") then self.cat=self.cat%#cats+1;self.index=1;self.confirm=nil
        elseif bind("left") then self.index=math.max(1,self.index-1);self.confirm=nil
        elseif bind("right") then self.index=math.min(math.max(1,#rows),self.index+1);self.confirm=nil
        elseif bind("up") then self.index=math.max(1,self.index-4);self.confirm=nil
        elseif bind("down") then self.index=math.min(math.max(1,#rows),self.index+4);self.confirm=nil
        elseif bind("pageup") then self.index=math.max(1,self.index-16);self.confirm=nil
        elseif bind("pagedown") then self.index=math.min(math.max(1,#rows),self.index+16);self.confirm=nil
        elseif bind("search") then self.searching=true;self.search="";self.index=1;self.confirm=nil
        elseif bind("talentFilter") then self.filter=self.filter%#self.filters+1;self.index=1;self.confirm=nil
        elseif bind("talentRespec") then
            if self.confirm=="respec" then self.confirm=nil;actions.respec() else self.confirm="respec" end
        elseif bind("talentPrestige") then
            if self.confirm=="prestige" then self.confirm=nil;actions.prestige() else self.confirm="prestige" end
        elseif bind("confirm") then
            local d=rows[self.index];self.confirm=nil
            if d then actions.purchase(d.id) end
        end
    end
    function t:render(ctx,s,level,xp,into,required,name,modules)
        local rect,txt,line,draw,img=ctx.rect,ctx.txt,ctx.line,ctx.draw,ctx.image
        local c=COLORS
        local function label(x,y,str,size,color,width,bold,align)
            str=tostring(str)
            size=ctx.fit and ctx.fit(str,size,width) or math.min(size,width/math.max(1,#str*.66))
            txt(x,y,str,size,color,bold,align)
        end
        local function pips(x,y,w,h,rank,max,color)
            local gap=3
            local seg=(w-gap*(max-1))/max
            for k=1,max do rect(x+(k-1)*(seg+gap),y,seg,h,k<=rank and color or c.border,2) end
        end
        local function tierColor(d)
            return d.tier=="Ascendant" and c.gold or d.tier=="Mythic" and c.red or d.tier=="Legendary" and c.purple or c.border
        end
        rect(52,69,1496,791,c.bg,10);rect(52,69,1496,3,c.blue)
        label(72,86,"FIELDKIT / TALENT TREE",18,c.blue,780,true)
        label(72,113,name:upper().."  /  LEVEL "..level.."  /  "..R:title(s,level),27,c.text,990,true)
        rect(72,154,710,7,c.border,3)
        local progress=required==0 and 1 or math.max(0,math.min(1,into/required))
        if progress>0 then rect(72,154,710*progress,7,c.green,3) end
        label(798,147,required==0 and "MAX LEVEL" or (into.." / "..required.." XP"),14,c.muted,282,true)
        rect(1110,85,418,85,c.panel,7)
        label(1125,96,"TALENT POINTS",13,c.blue,248,true)
        label(1125,116,R:points(s),34,c.green,190,true)
        label(1512,101,"PRESTIGE "..s.prestige.." / "..(R.config.prestigeMax or 10),14,c.muted,212,true,2)
        label(1512,136,"SPENT "..R:spent(s),15,c.text,212,true,2)
        local categories=self:categories()
        rect(72,185,236,591,c.panel,7)
        rect(320,185,828,591,c.panel,7)
        rect(1160,185,368,591,c.panel,7)
        label(86,197,"BRANCHES",15,c.muted,208,true)
        for i,cat in ipairs(categories) do
            local y=224+(i-1)*36;local defs=R.byCategory[cat] or {};local owned=0
            for _,d in ipairs(defs) do if R:rank(s,d.id)>0 then owned=owned+1 end end
            local selected=i==self.cat
            rect(82,y,216,32,selected and c.selected or c.dim,4)
            if selected then rect(82,y,3,32,c.blue,2) end
            label(92,y+4,cat:upper(),14,selected and c.blue or c.text,140,true)
            label(288,y+4,owned.."/"..#defs,12,c.muted,46,true,2)
            rect(92,y+23,196,3,c.border,1)
            if owned>0 then rect(92,y+23,196*owned/#defs,3,c.green,1) end
        end
        if #categories==0 then label(86,237,"No enabled talents",15,c.muted,208,false);return end
        local rows=self:items(s,level,modules);local page=math.floor((self.index-1)/16)
        label(332,196,categories[self.cat]:upper(),23,c.text,650,true)
        label(1136,200,"PAGE "..(page+1).."/"..math.max(1,math.ceil(#rows/16)),13,c.muted,136,true,2)
        for i,filter in ipairs(self.filters) do
            local x=332+(i-1)*99
            rect(x,229,92,25,i==self.filter and c.selected or c.dim,4)
            label(x+46,235,filter:upper(),12,i==self.filter and c.blue or c.muted,82,true,1)
        end
        rect(838,229,298,25,c.dim,4)
        label(848,235,self.searching and ("SEARCH > "..self.search.."_") or (self.search~="" and ('FILTER: "'..self.search..'"') or "/  SEARCH"),12,self.searching and c.blue or c.muted,278,true)
        local positions={}
        for i=page*16+1,math.min(#rows,page*16+16) do
            local j=i-page*16-1
            positions[rows[i].id]={x=332+(j%4)*204,y=267+math.floor(j/4)*126,w=192,h=116}
        end
        -- Only real prerequisites; routes run through tile gutters. Off-page
        -- prerequisites remain visible by name and status in the inspector.
        for i=page*16+1,math.min(#rows,page*16+16) do
            local d=rows[i];local p=positions[d.id]
            for _,id in ipairs(d.prerequisites) do
                local q=positions[id]
                if q then
                    local color=R:rank(s,id)>0 and c.green or c.border
                    if q.y==p.y then
                        local a,b=q.x<p.x and q or p,q.x<p.x and p or q
                        draw(a.x+a.w,a.y+58,b.x,b.y+58,color,2)
                    else
                        local a,b=q.y<p.y and q or p,q.y<p.y and p or q
                        local ax,bx=a.x+a.w/2,b.x+b.w/2
                        local y=a.y+a.h+5
                        draw(ax,a.y+a.h,ax,y,color,2)
                        draw(ax,y,bx,y,color,2)
                        draw(bx,y,bx,b.y,color,2)
                    end
                end
            end
        end
        for i=page*16+1,math.min(#rows,page*16+16) do
            local d=rows[i];local p=positions[d.id];local rank=R:rank(s,d.id);local available=R:evaluate(s,d.id,level,modules)
            local mastered=rank>=d.maxRank
            local color=mastered and c.gold or rank>0 and c.green or available and c.blue or c.locked
            local selected=i==self.index
            rect(p.x,p.y,p.w,p.h,selected and c.blue or c.border,7)
            rect(p.x+(selected and 2 or 1),p.y+(selected and 2 or 1),p.w-(selected and 4 or 2),p.h-(selected and 4 or 2),selected and c.selected or (rank>0 or available) and c.card or c.dim,6)
            rect(p.x+9,p.y+7,26,3,tierColor(d),1)
            label(p.x+9,p.y+15,d.name,15,selected and c.text or color,174,true)
            rect(p.x+9,p.y+39,48,48,c.bg,5)
            if not img(d.icon,p.x+10,p.y+40,46) then label(p.x+33,p.y+53,d.icon:upper(),11,color,44,true,1) end
            label(p.x+65,p.y+40,mastered and "MASTERED" or available and (rank>0 and "UPGRADE" or "AVAILABLE") or "LOCKED",12,mastered and c.gold or available and c.blue or c.locked,118,true)
            label(p.x+65,p.y+57,mastered and "MAXIMUM RANK" or ("LV "..d.rankLevels[math.min(rank+1,d.maxRank)]),11,c.muted,118,true)
            label(p.x+65,p.y+72,d.tier:upper(),11,c.muted,118,true)
            pips(p.x+9,p.y+98,133,7,rank,d.maxRank,color)
            label(p.x+183,p.y+94,rank.."/"..d.maxRank,12,color,39,true,2)
        end
        if #rows==0 then label(734,451,"No talents match this filter",20,c.muted,780,true,1) end
        local d=rows[self.index]
        if d then
            local rank=R:rank(s,d.id);local yes,reason=R:evaluate(s,d.id,level,modules)
            local mastered=rank>=d.maxRank
            rect(1173,198,72,72,c.bg,7);img(d.icon,1175,200,68)
            label(1256,198,d.name,23,c.blue,259,true)
            label(1256,230,d.tier:upper().." / "..d.type:upper(),13,c.muted,259,true)
            label(1256,249,"RANK "..rank.." / "..d.maxRank,14,mastered and c.gold or c.green,259,true)
            pips(1174,282,340,7,rank,d.maxRank,mastered and c.gold or c.green)
            local y=307
            for _,l in ipairs(wrap(d.detail,44)) do label(1174,y,l,15,c.text,340,false);y=y+20 end
            y=math.max(y+12,392)
            local nextRank=math.min(d.maxRank,rank+1)
            rect(1174,y,163,76,c.dim,5);rect(1349,y,165,76,c.card,5)
            label(1186,y+10,"CURRENT RANK",12,c.muted,139,true)
            label(1361,y+10,mastered and "MAXIMUM RANK" or "NEXT RANK",12,c.blue,141,true)
            label(1186,y+33,value(d,rank),25,c.text,139,true)
            label(1361,y+33,value(d,nextRank),25,c.green,141,true)
            y=y+89
            label(1174,y,"REQUIRES",13,c.muted,340,true);y=y+24
            label(1174,y,"Level "..d.rankLevels[nextRank].."  /  "..d.module,14,c.text,340,false);y=y+22
            for _,id in ipairs(d.prerequisites) do
                local pre=R.byId[id];local owned=R:rank(s,id)>0
                label(1174,y,pre.name,13,c.text,238,false)
                label(1514,y,owned and "UNLOCKED" or "LOCKED",12,owned and c.green or c.locked,94,true,2);y=y+20
            end
            if d.cooldown>0 then label(1174,y,"COOLDOWN "..d.cooldown.."s / "..d.duration.."s",12,c.muted,340,true) end
            rect(1174,693,340,68,yes and c.selected or c.dim,6)
            rect(1174,693,3,68,yes and c.blue or mastered and c.gold or c.border,2)
            label(1187,705,reason,17,yes and c.blue or mastered and c.gold or c.muted,314,true)
            label(1187,732,mastered and "MAXIMUM RANK" or ("ENTER / A  •  "..d.costs[rank+1].." POINT"..(d.costs[rank+1]==1 and "" or "S")),14,c.text,314,true)
        else
            label(1344,451,"No talent selected",16,c.muted,340,true,1)
        end
        line(72,787,1456,c.border)
        local bn=ctx.bindName or function(id)return ({talentPrev="Z / LT",talentNext="V / RT",confirm="ENTER / A",search="/",talentFilter="F / Y",pageup="PAGEUP",pagedown="PAGEDOWN",talentRespec="R / X",talentPrestige="P / RS",back="ESC / B"})[id] end
        label(72,797,bn("talentPrev").." | "..bn("talentNext").." BRANCH   •   "..bn("confirm").." UPGRADE   •   "..bn("search").." SEARCH   •   "..bn("talentFilter").." FILTER   •   "..bn("pageup").." | "..bn("pagedown").." PAGE",14,c.text,1456,true)
        local msg=self.confirm=="prestige" and ("PRESS "..bn("talentPrestige").." AGAIN: RESET LEVEL TO 1, KEEP TALENTS") or self.confirm=="respec" and ("PRESS "..bn("talentRespec").." AGAIN: RESPEC  $"..R:respecPrice(s)) or (bn("talentRespec").." RESPEC   •   "..bn("talentPrestige").." PRESTIGE   •   "..bn("back").." CLOSE")
        label(72,825,msg,14,self.confirm and c.gold or c.muted,1020,true)
    end
    return t
end
return U
