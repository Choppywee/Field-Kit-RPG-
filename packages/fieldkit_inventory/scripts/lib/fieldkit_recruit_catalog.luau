-- Candidate hashes are resolved by the supplied VISE SDK and probed before use.
-- Civilian candidates include ordinary horde reinforcement hashes confirmed in the
-- user's 0.9.9f log (fresh validation still required); uniform models from the
-- supplied reference's emergency response model identifiers.
local C={
    {id="civilian",label="Civilian",base=10000,step=10000,models={"0x4BEC7AD8E68C98D3","a_m_y_beach_01","a_f_y_beach_01","a_m_m_business_01", -- vise-validate: model-hash
        "0xFBC6586561543E14","0xE020EF3A1A48776F","0x10300286A890FA8A","0xAC9A0A25B567AAB7", -- vise-validate: model-hash
        "0x571CB5EC54825BA3","0x939E9A80FE0701D5","0xB18C7DFA250214B5","0xD13B84FEA300D58A", -- vise-validate: model-hash
        "0xEF9BB1AE64C02BEA","0x7A9F50487FF0AF05","0x9A3A5AAAEE35D3E4","0x34AC974D6DDD663E", -- vise-validate: model-hash
        "0xD9A837F1D496EC8B","0x04C5945FEDAF50E7"}}, -- vise-validate: model-hash
    {id="police",label="Police",base=25000,step=20000,models={"s_m_x_lc_policeambient_00","s_m_x_lc_policeambient_01","s_f_x_lc_policeambient_00"}},
    {id="military",label="Military / tactical",base=50000,step=40000,models={"s_m_x_aa_coastguardtacticallight_00","s_m_x_aa_coastguardtacticalheavy_00","s_m_x_aa_coastguard_00","s_f_x_aa_coastguard_00","s_m_x_aa_coastguardboat_00","s_m_x_aa_elitecoastguard_00","s_m_x_aa_elitecoastguardheavy_00","s_m_x_aa_elitecoastguardlight_00"}},
}
function C.price(tier,hired)
    local r=C[tier];return r and r.base+r.step*math.max(0,hired) or nil
end
return C
