-- Hold the exact native score AND separate condition, never force a chosen tier.
-- Native shapes: VISE profile names + https://kerosene.gg/research/player/criminal-profile/
local P={}
local T={};T.__index=T
local keys={0x257E5BAC,0x2FE5AF54}
local function validScore(v)return type(v)=="number" and v==v and v>=-100 and v<=10 end
local function validCondition(v)return type(v)=="number" and v>=0 and v<=3 and v%1==0 end
function P.new(call,log)
    return setmetatable({call=call,log=log,baseline={},elapsed=0,scope=nil,failures={}},T)
end
function T:reset()
    self.baseline={};self.elapsed=0;self.scope=nil;self.failures={}
end
function T:read(k)
    local a,v=self.call("PLAYER::_GET_STORY_CHARACTER_TEMPERAMENT_VALUE","i32->f32",k)
    local b,c=self.call("PLAYER::_GET_STORY_CHARACTER_TEMPERAMENT_CONDITION","i32->i32",k)
    if a and b and validScore(v) and validCondition(c) then return v,c end
end
function T:tick(dt,enabled,allowed,scope)
    if not enabled then self:reset();return end
    if not allowed or not scope then return end
    if scope~=self.scope then self:reset();self.scope=scope;self.elapsed=.2 end
    self.elapsed=self.elapsed+dt
    if self.elapsed<.2 then return end
    self.elapsed=0
    for _,k in ipairs(keys) do
        local score,condition=self:read(k)
        if score~=nil then
            local b=self.baseline[k]
            if not b then
                self.baseline[k]={score=score,condition=condition}
                self.log(string.format("Outbreak profile lock captured %08X score=%.5f condition=%d",k,score,condition))
            elseif score~=b.score or condition~=b.condition then
                if score~=b.score then self.call("PLAYER::_SET_STORY_CHARACTER_TEMPERAMENT_VALUE","u32,f32->",k,b.score) end
                -- Score changes may change condition; always recheck it before restoring.
                local _,actual=self:read(k)
                if actual~=nil and actual~=b.condition then self.call("PLAYER::_SET_STORY_CHARACTER_TEMPERAMENT_CONDITION","i32,i32->",k,b.condition) end
                local nv,nc=self:read(k)
                if nv==b.score and nc==b.condition then
                    self.failures[k]=nil
                elseif not self.failures[k] then
                    self.failures[k]=true
                    self.log(string.format("Outbreak profile lock readback failed for %08X; will retry captured values",k))
                end
            end
        elseif not self.failures[k] then
            self.failures[k]=true
            self.log(string.format("Outbreak profile lock read unavailable for %08X; no unverified writes",k))
        end
    end
end
return P
