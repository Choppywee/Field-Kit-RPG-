-- Native host simulation: explicit UI shortcuts must not be swallowed by story safety.
do
 unloadfn("removed")
 stored.settings_v1.enabled=true;stored.settings_v1.freeRoam=true;stored.settings_v1.combatInventory=false
 stored.settings_v1.inventoryKey158=true;stored.settings_v1.bindKeys.inventory="B";stored.settings_v1.bindKeys.character="C"
 stored.settings_v1.trauma=true;stored.settings_v1.traumaExpanded=true;stored.settings_v1.backpack=true;stored.settings_v1.payBuckMe=true;stored.settings_v1.showInventory=true;stored.settings_v1.showCharacter=true;stored.settings_v1.shop=true
 mission=false;extra.cutscene=false;extra.wanted=0;inVehicle=false;falling=false
 reload();for j=1,55 do step() end
 local x;for j=1,80 do local name,value=debug.getupvalue(tickfn,j);if name=="X" then x=value;break end;if not name then break end end
 expect(x,"story fixture obtains UI state")
 mission=true;step()
 local logStart=#log
 local before,eq,funds,spawns=controlCalls,nativeEquip,bank,extra.spawnCount
 step("B");tab("LIVE INVENTORY");expect(x.review and has("STORY VIEW"),"mission keyboard opens protected inventory")
 step("ENTER");step("DELETE");expect(nativeEquip==eq and bank==funds,"protected view denies equip, removal and payments")
 step("TAB");tab("PROTECTED STORY VIEW");expect(x.screen.tab=="shop","shop available as protected service tab")
 step("ENTER");step("F6");tab("CONTROL CENTER");expect(x.review,"mission F6 opens protected settings")
 local old=stored.settings_v1.enabled;local oldOutbreak=stored.settings_v1.outbreak
 step("ENTER");step("RIGHT");expect(stored.settings_v1.enabled==old,"protected settings do not mutate configuration")
 local target=table.find(Settings.pages,"Outbreak") or table.find(Settings.pages,"OUTBREAK") or 7
 for j=1,#Settings.pages do if x.pausePage==target then break end;step("E") end
 expect(x.pausePage==target and #x.pauseRows()>8,"protected Outbreak category")
 local function selectedVisible()
  local rows=x.pauseRows();local row=rows[x.pauseIndex]
  expect(x.pauseIndex>=x.pauseFirst and x.pauseIndex<=x.pauseFirst+7 and row and has(row[2]),"protected selected setting rendered")
 end
 for j=1,#x.pauseRows()+2 do step("DOWN");selectedVisible() end
 for j=1,#x.pauseRows()+2 do step(nil,"DPAD_UP");selectedVisible() end
 expect(stored.settings_v1.enabled==old and stored.settings_v1.outbreak==oldOutbreak,"protected browsing leaves settings unchanged")
 tab("CONTROL CENTER")
 print("PASS protected story Outbreak selection follows eight-row viewport, wraps, keyboard/controller and read-only configuration")
 step("ESCAPE");noPage()
 step("C");tab("LIVE CHARACTER PROFILE")
 for i=1,#x.Screen.tabs-1 do step("TAB");expect(x.review and has("STORY VIEW"),"all enabled story tabs stay open") end
 step("ESCAPE");noPage()
 step(nil,{"RB","Y"});tab("LIVE INVENTORY")
 step(nil,{"RB","Y"});tab("LIVE INVENTORY")
 step(nil,"B");noPage()
 expect(controlCalls>before and nativeEquip==eq and bank==funds and extra.spawnCount==spawns,"mission navigation suppresses controls without equip, payment or spawn")
 print("PASS mission protected UI: keyboard/controller entry, main tabs, F6 settings browsing, isolated mission controls and no other actions")
 -- Safe on-foot mission treatment shares normal transaction/confirmation paths.
 local k=string.format("fieldkit.pack.%08X",charId)
 unloadfn("removed");local data=B.new();data.supplies.bandage=1;data.injuries={[1]={hp=20,bleed=1,fracture=false}};storyBlobs[k]=B.encode(data)
 hp=100;bank=10000;reload();for j=1,55 do step() end
 for j=1,80 do local name,value=debug.getupvalue(tickfn,j);if name=="X" then x=value;break end;if not name then break end end
 step("C");step("TAB");tab("FIELDKIT / MEDICAL");step();expect(x.storyCareReady and has("MEDICAL ACTIVE"),"mission Medical active")
 local funds=bank;step(nil,"DPAD_RIGHT");step(nil,"DPAD_LEFT");step(nil,"Y");expect(x.med.action==1 and bank==funds,"navigation and context cannot trigger paid recovery")
 step(nil,"A");expect(B.decode(storyBlobs[k]).supplies.bandage==0,"mission bandage applied")
 x.med.action=#x.med:options();step(nil,"A");expect(bank==funds,"paid requires confirmation");step(nil,"A");expect(bank==funds-500,"confirmed mission paid recovery")
 step("ESCAPE");noPage()
 print("PASS safe story Medical: navigation isolation, controller bandage, paid two-step recovery")

 mission=false;extra.cutscene=true;inVehicle=true;falling=true;step()
 before=controlCalls
 step("C");tab("LIVE CHARACTER PROFILE");expect(x.review and has("STORY VIEW"),"cutscene opens while vehicle/motion guards fail")
 step("TAB");tab("FIELDKIT / MEDICAL")
 step("ENTER");step("TAB");tab("TALENT")
 step("F6");tab("CONTROL CENTER")
 step("ESCAPE");noPage()
 step(nil,{"LB","Y"});tab("LIVE INVENTORY")
 expect(controlCalls==before,"cutscene leaves native controls alone")
 extra.cutscene=false;inVehicle=false;falling=false;step();noPage()
 step("C");tab("LIVE CHARACTER PROFILE");expect(not x.review,"safe gameplay opens normal interactive menu")
 step("ESCAPE");noPage()
 print("PASS cutscene protected UI: vehicle and falling bypass for viewing, F6/controller, safe teardown and normal reopening")
 unloadfn("removed");stored.settings_v1.freeRoam=false;reload();for j=1,55 do step() end
 mission=true;step();step("B");tab("LIVE INVENTORY")
 for j=1,4 do step() end
 -- Explicitly inspect active module in the reloaded session.
 for j=1,80 do local name,value=debug.getupvalue(tickfn,j);if name=="X" then x=value;break end;if not name then break end end
 expect(not x.review,"free roam only off retains ordinary safe mission interaction")
 step("ESCAPE");mission=false;step();noPage()
 for i=logStart+1,#log do expect(not log[i]:find("Runtime error;",1,true) and not log[i]:find("HUD failed:",1,true),"story rendering/runtime error: "..log[i]) end
 print("PASS existing live-mission opt-in and free-roam menu behavior retained")
end
