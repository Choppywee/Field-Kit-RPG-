-- Optional, runtime-only model references. No minigame assets are extracted.
return {
    -- Add confirmed Street Thrash NPC model names here if VISE can stream them.
    streetThrashModels = {"0xFBC06C02C6060292","0x45AB7E764CE674A0","0xCF33E8150110E5C8"}, -- vise-validate: model-hash; direct references from supplied Leonida
    useUfoCandidates = false, -- experimental; names alone do not establish appearance
    ufoCandidates = {"css_ufoara_m_00","css_ufoara_m_01","css_ufoara_m_02","ie_abufo_f_00"},
    alternatePercent = 55,
    baselineTarget = 16,
    surgeTarget = 35,
    maxSpawned = 24,
}
