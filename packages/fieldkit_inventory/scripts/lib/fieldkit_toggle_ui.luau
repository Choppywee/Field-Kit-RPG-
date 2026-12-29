-- FieldKit shared toggle presentation. Pure drawing; no state or input writes.
local T={}
local colors={
 on={.38,.92,.56,1},
 off={.99,.39,.41,1},
 onBg={.085,.22,.135,1},
 offBg={.26,.092,.105,1},
 onTrack={.16,.37,.23,1},
 offTrack={.43,.16,.18,1},
}
function T.color(on)return on and colors.on or colors.off end
function T.valueColor(value,palette)
 if value=="ON" then return T.color(true) end
 if value=="OFF" then return T.color(false) end
 return palette.accent
end
-- Text remains present so the state is clear without relying on color alone.
function T.draw(rect,txt,x,y,w,h,on,lang,fit)
 local c=T.color(on)
 local bg=on and colors.onBg or colors.offBg
 local track=on and colors.onTrack or colors.offTrack
 rect(x,y,w,h,bg,5)
 local tw=42;local th=20;local tx=x+w-tw-8;local ty=y+(h-th)/2
 rect(tx,ty,tw,th,track,10)
 rect(tx+2,ty+2,tw-4,th-4,bg,8)
 rect(tx+(on and tw-16 or 4),ty+4,12,12,c,6)
 local name=on and "ON" or "OFF"
 local space=tx-x-12;local size=fit and fit(name,lang,16,space) or 16
 txt(x+space/2+4,y+(h-size)/2,name,size,c,true,1)
end
return T
