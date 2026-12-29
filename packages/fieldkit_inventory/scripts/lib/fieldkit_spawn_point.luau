-- Shared on-foot staging search. Preserve the original near ring, then widen
-- the search without placing actors on unverified terrain or occupied points.
local S={}
local function finite(v)return type(v)=="number" and v==v and math.abs(v)<1000000 end
local function dist(a,b)return (a.x-b.x)^2+(a.y-b.y)^2+(a.z-b.z)^2 end
function S.find(call,pp,peds,vehicles,pos,serial)
    local people,cars={},{}
    for _,h in ipairs(peds) do local q=pos(h);if q then people[#people+1]=q end end
    for _,h in ipairs(vehicles) do local q=pos(h);if q then cars[#cars+1]=q end end
    local terrain,occupied=0,0
    -- Alternate near and extended rings over multiple attempts. The near
    -- search remains first, retaining the existing gameplay feel.
    for i=1,15 do
        local angle=serial*2.399963+i*2.399963
        local radius=i<=6 and (7+(i%3)*3) or (16+(i%3)*4)
        local x,y=pp.x+math.cos(angle)*radius,pp.y+math.sin(angle)*radius
        local a,z=call("PATH::GET_APPROX_HEIGHT_FOR_POINT","f32,f32->f32",x,y)
        if a and finite(z) and math.abs(z-pp.z)<5 then
            local point={x=x,y=y,z=z}
            local b,nx,ny,nz=call("PATH::_FIND_CLOSEST_NAVMESH_POINT","v3,f32,i32->v3",x,y,z,3.0,0)
            local nav=b and finite(nx) and finite(ny) and finite(nz) and dist(point,{x=nx,y=ny,z=nz})<9
            if nav then point={x=nx,y=ny,z=nz} else
                local ok,road=call("PATH::IS_POINT_ON_ROAD","v3->b",x,y,z)
                if not ok or road~=true then point=nil end
            end
            if point and dist(point,pp)>=5^2 then
                terrain=terrain+1
                local clear=true
                for _,q in ipairs(people) do if dist(point,q)<3^2 then clear=false;break end end
                -- Keep the full vehicle clearance on roads; verified navmesh
                -- allows a slightly closer approach on sidewalks and grass.
                local clearance=nav and 5 or 7
                if clear then for _,q in ipairs(cars) do if dist(point,q)<clearance^2 then clear=false;break end end end
                if clear then return point end
                occupied=occupied+1
            end
        end
    end
    return nil,terrain==0 and "no verified ground/navmesh" or ("occupied "..occupied.."/"..terrain.." candidate points")
end
return S
