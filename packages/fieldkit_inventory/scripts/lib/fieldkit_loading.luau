-- Original loading artwork. No game asset edits, input interception or artificial wait.
local L={}
local slides={
    {"01","FIELD EQUIPMENT","Open Inventory to manage owned gear, supplies and weapon slots."},
    {"02","OUTBREAK","Tune population, infection and survival options in Settings."},
    {"03","SURVIVORS","Recruit allies and train pets through the Party and Pets tabs."},
    {"04","LEONIDA AFTER DARK","Configure world response, traffic and aviation in Settings."},
    {"05","CHARACTER SHEET","Interface preview / Each character has independent progression."},
    {"06","TALENT TREE","Interface preview / Allocate talents and explore prestige."},
    {"07","INVENTORY","Interface preview / Organize equipment, shop and supplies."},
    {"08","PARTY","Interface preview / Recruit and train your allies."},
    {"09","PETS","Interface preview / Manage your animal companions."},
    {"10","GARAGE","Interface preview / View vehicles and available upgrades."},
}
function L.new(call,ui,log,clock)
    local self={active=false,index=0,nextPoll=0,lastPositive=nil,changed=0,warned=false}
    local function now()
        if type(clock)~="function" then return nil end
        local ok,t=pcall(clock)
        if ok and type(t)=="number" and t==t and math.abs(t)<math.huge then return t end
        return nil
    end
    function self:tick(enabled)
        if not enabled then self.active=false;self.lastPositive=nil;self.nextPoll=0;return end
        local t=now()
        if not t then self.active=false;self.lastPositive=nil;return end
        if t<self.nextPoll then return end
        self.nextPoll=t+.12
        local ok,a=call("DLC::GET_IS_LOADING_SCREEN_ACTIVE","->b")
        local ok2,b=call("DLC::GET_IS_INITIAL_LOADING_SCREEN_ACTIVE","->b")
        if (ok and a==true) or (ok2 and b==true) then
            if not self.active or not self.lastPositive or t-self.lastPositive>1.2 then
                if self.index==0 then self.index=(math.floor(t*1000)%#slides)+1
                else self.index=self.index%#slides+1 end
                self.changed=t
            elseif t-self.changed>=8 then
                self.index=self.index%#slides+1;self.changed=t
            end
            self.active=true;self.lastPositive=t
        else
            self.active=false;self.lastPositive=nil
        end
    end
    function self:render(enabled)
        if not enabled or not self.active or not self.lastPositive then return false end
        local t=now()
        if not t or t-self.lastPositive>1.2 or t<self.lastPositive then return false end
        if not ui.available() or not ui.draw_image then return false end
        local w,h=ui.viewport_size()
        if type(w)~="number" or type(h)~="number" or w<=0 or h<=0 then return false end
        local scale=math.min(w/1920,h/1080)
        local iw,ih=1920*scale,1080*scale
        local x,y=(w-iw)/2,(h-ih)/2
        local slide=slides[self.index]
        if not slide then return false end
        local ok,drawn=pcall(ui.draw_image,"fieldkit_assets/loading/"..slide[1]..".jpg",x,y,iw,ih,1,1,1,1)
        if not ok or drawn~=true then return false end
        -- Do not mask the stock frame unless the replacement image was drawn.
        if x>0 then
            ui.draw_rect(0,0,x,h,.025,.035,.035,1)
            ui.draw_rect(x+iw,0,x,h,.025,.035,.035,1)
        end
        if y>0 then
            ui.draw_rect(0,0,w,y,.025,.035,.035,1)
            ui.draw_rect(0,y+ih,w,y,.025,.035,.035,1)
        end
        -- Menu captures retain their complete original layout; place the label
        -- across the bottom edge only, never a fake progress bar.
        local sh=math.min(92*scale,h)
        local base=y+ih-sh
        ui.draw_rect(x,base,iw,sh,.035,.055,.055,.96)
        ui.draw_rect(x,base,4*scale,sh,.83,.96,.51,1)
        if ui.draw_text_px then
            ui.draw_text_px(x+24*scale,base+12*scale,"FIELDKIT  /  "..slide[2],24*scale,.86,.98,.60,1,2,0)
            ui.draw_text_px(x+24*scale,base+48*scale,slide[3],17*scale,.83,.89,.87,1,0,0)
            ui.draw_text_px(x+iw-24*scale,base+15*scale,"LOADING",20*scale,.86,.98,.60,1,1,2)
        end
        return true
    end
    return self
end
return L
