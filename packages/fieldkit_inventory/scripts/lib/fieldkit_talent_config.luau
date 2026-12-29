-- FieldKit player-configurable talent rules, original XP/stat system retained.
return {
    enabled=true,
    startingPoints=5, pointEvery=5, prestigeLevel=1000, prestigeMax=10,
    respecCost=5000, freeRespecLevel=500,
    notifications=true, menuKey="T", -- opened from C Character screen
    -- Effects are additive rank fractions capped once centrally.
    caps={
        carry=80000,ammoReserve=200,pickupReach=1.5,medical=.6,medkit=.4,bandage=.4,adrenaline=.4,
        criticalHeal=.3,food=.35,ration=.3,hydration=.5,hunger=.5,thirst=.5,outbreakResist=.2,
        infection=.5,treatment=.5,regen=.01,lastStand=.25,resist=.22,injuryResist=.2,
        staminaUse=.4,maxStamina=.25,maxHealth=.2,noise=.35,focus=.8,jump=5.5,melee=.25,
        sideDamage=.3,longDamage=.3,firearmDamage=.2,fullDamage=.15,criticalDamage=.2,
        sideAccuracy=.3,longAccuracy=.3,injuryAccuracy=.25,torque=.2,
        buyDiscount=.15,wholesaleDiscount=.15,medicalDiscount=.15,ammoDiscount=.15,
        valueSale=.15,drugSale=.15,rareLoot=.3,medicalLoot=.2,cashLoot=.4,quantityLoot=2,
        ammoYield=.5,hordeLoot=.25,nightSurvival=.2,xpAll=.2,xpCombat=.15,xpQuest=.2,hordeXP=.3,
    },
    disabledCategories={}, disabledTalents={},
}
