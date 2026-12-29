-- Native font atlas independent fallback for CJK and Cyrillic.
-- Static label images remain the fast path. Decode only visible glyphs.
local G={}
local banks,cache={},{}
local function bank(lang)
 local k=lang==7 and "tw" or lang==8 and "hk" or lang==9 and "ko" or "sc"
 if not banks[k] then
  banks[k]=k=="tw" and require("@/fieldkit_glyphs_tw") or k=="hk" and require("@/fieldkit_glyphs_hk") or k=="ko" and require("@/fieldkit_glyphs_ko") or require("@/fieldkit_glyphs_sc")
  cache[k]={}
 end
 return banks[k],cache[k]
end
local function layout(s,lang)
 local b,c=bank(lang);local width=0;local glyphs={}
 for _,cp in utf8.codes(s) do
  local data=b[cp];if not data then return nil end
  local g=c[cp]
  if not g then
   g={w=tonumber(data:sub(1,2),16),rects={}}
   local prev={}
   for y=0,23 do
    local bits=tonumber(data:sub(3+y*6,8+y*6),16);local nextRow={}
    local x=0
    while x<24 do
     if math.floor(bits/2^(23-x))%2==0 then x=x+1
     else
      local start=x
      repeat x=x+1 until x>=24 or math.floor(bits/2^(23-x))%2==0
      local w=x-start;local key=start*24+w;local r=prev[key]
      if r then r[4]=r[4]+1 else r={start,y,w,1};g.rects[#g.rects+1]=r end
      nextRow[key]=r
     end
    end
    prev=nextRow
   end
   c[cp]=g
  end
  glyphs[#glyphs+1]=g;width=width+g.w
 end
 return glyphs,width
end
function G.width(s,lang,size)
 local ok,g,w=pcall(layout,s,lang);if ok and g then return w*size/20 end
end
function G.draw(ui,lang,x,y,s,size,c,align,maxWidth)
 local g,w=layout(s,lang);if not g then return false end
 local q=size/20;if maxWidth and w*q>maxWidth then q=maxWidth/w end
 x=x-w*q*(align==1 and .5 or align==2 and 1 or 0)
 for _,v in ipairs(g) do
  for _,r in ipairs(v.rects) do ui.draw_rect(x+r[1]*q,y+r[2]*q,r[3]*q,r[4]*q,c[1],c[2],c[3],c[4],0) end
  x=x+v.w*q
 end
 return true
end
return G
