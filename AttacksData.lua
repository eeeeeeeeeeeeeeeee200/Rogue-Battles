local function copyTable(t)
	local copy = {}
	for k, v in pairs(t) do
		if type(v) == "table" then
			copy[k] = copyTable(v)
		else
			copy[k] = v
		end
	end
	return copy
end

local attacksData = {}

attacksData.AttackTemplate = {
	baseDamage = 0,
	scaling = 1,
	pierce = 0,
	magicScaling = 0,
	weapon = "none",
	ticks = 1,
	tp = true,
	dodgeable = true,
	blockable = false,
	energyCost = 0,
	effects = {},
	targetNumber = 1,
	minigameDifficulty = 0,
	element = nil,
	specialBehaviour = {},
	cooldown = nil,
	bypassGuard = false,
}

function attacksData.CreateAttack(description)
	local newAttack = table.clone(attacksData.AttackTemplate)
	for key, value in pairs(description) do
		if type(value) == "table" then
			newAttack[key] = copyTable(value)
		else
			newAttack[key] = value
		end
	end
	return newAttack
end

function attacksData:PullAttackData(attackName)
	local attackData = self.Attacks[attackName] or self.Attacks["Default"]
	return attackData
end

attacksData.Attacks = {
	["Default"] = {baseDamage = 3, scaling = 2},

	--Sword attacks
	["SwordStrike"] = {baseDamage = 5, scaling = 1.5, pierce = 2, weapon = "sword", minigameDifficulty = 0},
	["SwordLunge"] = {baseDamage = 7, scaling = 1, pierce = 5, weapon = "sword", minigameDifficulty = 2},
	["SwordSweep"] = {baseDamage = 5, scaling = 0.75, ticks = 2, dodgeable = false, blockable = true, weapon = "sword", minigameDifficulty = 1, effects = {{name = "LegInjury", duration = 2, gave = false}}},
	["BarbaricSlash"] = {baseDamage = 7, scaling = 1.3, weapon = "sword", minigameDifficulty = 3, cooldown = 2},

	--Spear attacks
	["SpearJab"] = {baseDamage = 5, scaling = 1.5, pierce = 2, weapon = "spear"},
	["DoubleSpearJab"] = {baseDamage = 4, scaling = 1.25, ticks = 2, pierce = 2, weapon = "spear", minigameDifficulty = 3},
	["SpearThrow"] = {baseDamage = 8, pierce = 6, weapon = "spear", tp = false},
	["CrazedStab"] = {baseDamage = 12, scaling = 1.5, minigameDifficulty = 3, pierce = 5, weapon = "spear", specialBehaviour = {{type = "SelfEffect", name = "Sanity", duration = -20}}},
	["ManiacalStabs"] = {baseDamage = 3, pierce = 2, minigameDifficulty = 4, scaling = 1.5, weapon = "spear", tp = true, ticks = 3, cooldown = 2, specialBehaviour = {{type = "SelfEffect", name = "Sanity", duration = -15}}, effects = {{name = "Bleeding", duration = 2}}},
	["NoControl"] = {baseDamage = 5, pierce = 100, scaling = 1.5, targetNumber = 0, tp = false, cooldown = 6, weapon = "spear", minigameDifficulty = -1, dodgeable = false, effects = {{name = "OutOfControl", duration = 3, gave = false}}, specialBehaviour = {{type = "SelfEffect", name = "Sanity", duration = -40}}},

	--Shield attacks
	["ShieldBash"] = {baseDamage = 6, pierce = 5, scaling = 1.25, weapon = "shield", effects = {{name = "ArmorCrushed", duration = 3}}, minigameDifficulty = 1},
	["ShieldRam"] = {baseDamage = 4, pierce = 5, weapon = "shield", minigameDifficulty = 0},
	["ShieldCombo"] = {baseDamage = 6, scaling = 1.2, ticks = 2, pierce = 5, weapon = "shield", minigameDifficulty = 2},

	--Box attacks
	["TakeAChance!"] = {baseDamage = 1, scaling = 1.5, pierce = 2, weapon = "box"},

	--Physical attacks
	["Punch"] = {baseDamage = 4, scaling = 1.5},
	["FirePunch"] = {baseDamage = 10, scaling = 4/3, element = "fire", effects = {{name = "Fire", duration = 3}}},
	["BeastSmash"] = {baseDamage = 15, scaling = 1.5, pierce = 3},
	["DarkSmash"] = {baseDamage = 15, scaling = 1.5, pierce = 3, effects = {{name = "Darkness", duration = 2}}},
	["FightingStance"] = {baseDamage = 0, scaling = 0, tp = false, targetNumber = 0, dodgeable = false, effects = {{name = "FightingStance", duration = 3, gave = false}}},
	["RabbitKick"] = {baseDamage = 5},

	--Magic attacks
	["MagicMissile"] = {baseDamage = 12, pierce = 7, energyCost = 1, magicScaling = 1.5, tp = false, weapon = "magic", minigameDifficulty = 1},
	["SelfHeal"] = {baseDamage = -4, scaling = 0, pierce = 999, ticks = 5, tp = false, element = "life", dodgeable = false, targetNumber = 0, energyCost = 1, magicScaling = -0.25, weapon = "magic", minigameDifficulty = 1},
	["Heal"] = {baseDamage = -3, scaling = 0, pierce = 999, ticks = 5, tp = false, element = "life", dodgeable = false, energyCost = 1, magicScaling = -0.25, weapon = "magic", minigameDifficulty = 1},
	["WaterPistol"] = {baseDamage = 6, scaling = 1, tp = false, element = "water", energyCost = 1, magicScaling = 1.5, effects = {{name = "Wet", duration = 3}}, weapon = "magic", minigameDifficulty = 1},
	["SandThrow"] = {baseDamage = 6, scaling = 1, tp = false, magicScaling = 1.5, weapon = "magic", minigameDifficulty = 1},
	["FireballThrow"] = {baseDamage = 6, scaling = 1, tp = false, magicScaling = 1.5, energyCost = 1, effects = {{name = "Fire", duration = 3}}, weapon = "magic", minigameDifficulty = 1},
	["FlameThrow"] = {baseDamage = 6, scaling = 1, tp = false, magicScaling = 1.5, energyCost = 2, effects = {{name = "Fire", duration = 10}}, cooldown = 3, weapon = "magic", minigameDifficulty = 1},
	["Raincast"] = {baseDamage = 6, element = "water", dodgeable = false, ticks = 2, targetNumber = 5, pierce = 2, tp = false, magicScaling = 1.5, energyCost = 1, weapon = "magic", minigameDifficulty = 1, effects = {{name = "Wet", duration = 3}}},
	["Lightningcast"] = {baseDamage = 7, scaling = 1, tp = false, element = "lightning", dodgeable = false, energyCost = 1, targetNumber = 5, magicScaling = 4, weapon = "magic"},
	["LavaBurst"] = {baseDamage = 24, pierce = 5, scaling = 1, energyCost = 2, tp = false, element = "fire", magicScaling = 2.5, weapon = "magic", minigameDifficulty = 2},
	["Forest'sAid"] = {baseDamage = 0, scaling = 0, tp = false, dodgeable = false, targetNumber = 0, energyCost = 1, effects = {{name = "ForestBarrier", duration = 3, gave = false}}, weapon = "magic", minigameDifficulty = 2},
	["VineSlap"] = {baseDamage = 6, scaling = 1.5, ticks = 2, pierce = 2, tp = false, magicScaling = 1.5, energyCost = 1, weapon = "magic", minigameDifficulty = 2},
	["ShacklingVines"] = {baseDamage = 0, scaling = 0, tp = false, energyCost = 1, cooldown = 3, effects = {{name = "Stunned", duration = 2}}, weapon = "magic", minigameDifficulty = 1},
	["LightningStrike"] = {baseDamage = 10, scaling = 1.5, dodgeable = false, tp = false, element = "lightning", energyCost = 1, magicScaling = 2, weapon = "magic", minigameDifficulty = 1},
	["LightOrb"] = {baseDamage = 0, scaling = 0, weapon = "magic"},
	["Confusion"] = {baseDamage = 0, scaling = 0, energyCost = 1, dodgeable = false, weapon = "magic", tp = false, effects = {{name = "Confused", duration = 2}}},

	-- W.I.P.
	["CrystalThorns"] = {baseDamage = 15, scaling = 1.5, pierce = 10, tp = false, dodgeable = true, targetNumber = 5},
	["SpikyLeap"] = {baseDamage = 1, scaling = 1.25, pierce = 15, tp = true, ticks = 5, dodgeable = false, blockable = false, targetNumber = 1},
	["SpikyLeapStrong"] = {baseDamage = 3, scaling = 1.25, pierce = 15, tp = true, ticks = 5, dodgeable = false, blockable = false, targetNumber = 1},
	["ScreechingEcho"] = {baseDamage = 1, scaling = 0, pierce = 999, tp = false, dodgeable = false, blockable = false, targetNumber = 5, effects = {{name = "Dizzy", duration = 4}}},

	--Flintlock attacks
	["Flintlock:Fire"] = {scaling = 0.5, dodgeable = false, weapon = "flintlock", tp = false, pierce = 3},
	["Flintlock:Reload"] = {scaling = 0, pierce = -999, dodgeable = false, targetNumber = 0, weapon = "flintlock", effects = {{name = "LoadedFlintlock", duration = 100, stacks = 1}}},
	["Flintlock:Ignite"] = {dodgeable = false, weapon = "flintlock", tp = false, pierce = 5, specialBehaviour = {{type = "SelfEffect", name = "FlintlockJammed", duration = 3}}},
	["GunWhack"] = {baseDamage = 3, scaling = 0.5, pierce = 3, weapon = "flintlock"},

	--Race attacks
	["BurningSoul"] = {baseDamage = 0, scaling = 0, pierce = 999, tp = false, dodgeable = false, targetNumber = 0, effects = {{name = "BurningSoul", duration = 1}}},
	["RockBendingKick"] = {baseDamage = 5, scaling = 1.5, magicScaling = 2, tp = false, energyCost = 1, pierce = 3, effects = {{name = "ArmorCrushed", duration = 3}}},
	["WindSlash"] = {baseDamage = 8, scaling = 2.5, tp = false, magicScaling = 2.5, element = "wind"},

	--Other attacks
	["PoisonSpit"] = {baseDamage = 5, scaling = 1.5, tp = false, effects = {{name = "Poison", duration = 1}}},
	["SoulSwitch"] = {baseDamage = 10, scaling = 0, tp = false, pierce = 999, dodgeable = false, targetNumber = 0, cooldown = 2, specialBehaviour = {{type = "ExtraTurn"}, {type = "StanceChange", name = "Barbarian"}}},
	["Detonate"] = {baseDamage = 30, scaling = 1.5, tp = false, pierce = 0, energyCost = 6, dodgeable = false, blockable = true, effects = {{name = "Fire", duration = 10}}},

	--Summon attacks
	["SummonRabbit"] = {baseDamage = 0, scaling = 0, tp = false, dodgeable = false, specialBehaviour = {{type = "Summon", entity = "Summoned Rabbit"}}},

	--Boss attacks
	["ActivateWings"] = {baseDamage = 0, scaling = 0, tp = false, dodgeable = false, targetNumber = 0, effects = {{name = "ActivatedWings", duration = 4, gave = false}}},
	["Cleave"] = {baseDamage = 7, scaling = 1.5, ticks = 3, pierce = 3, dodgeable = false, blockable = true},
	["UpSpecial"] = {baseDamage = 10, scaling = 2, pierce = 3, effects = {{name = "Stunned", duration = 1}}},
	["Mark"] = {baseDamage = 0, scaling = 0, tp = false, dodgeable = false, effects = {{name = "Marked", duration = 2}}},
	["ImperfectFlurryofSlashes"] = {baseDamage = 3, scaling = 0, ticks = 18, pierce = 3, dodgeable = false},
	["DarknessBeams"] = {baseDamage = 5, scaling = 0, ticks = 10, dodgeable = false, tp = false, element = "darkness"},
	["ShadowSurround"] = {baseDamage = 10, scaling = 0, pierce = 100, dodgeable = false, tp = false, element = "Darkness", effects = {{name = "Darkness", duration = 1 }}},
	["SelfShadowSurround"] = {baseDamage = 5, scaling = 0, pierce = 100, dodgeable = false, targetNumber = 0, tp = false, element = "Darkness", effects = {{name = "Darkness", duration = 5 }}},
	["PiercingShadow"] = {baseDamage = 6, pierce = 999, scaling = 0, dodgeable = false, element = "darkness"},
	["SummonShadowDemons"] = {baseDamage = 0, scaling = 0, tp = false, dodgeable = false, specialBehaviour = {{type = "Summon", entity = "Summoned Shadow Demon"}, {type = "Summon", entity = "Summoned Shadow Demon" }}},
	["GuardBreaker"] = {baseDamage = 35, scaling = 0, pierce = 999, dodgeable = false, weapon = "Sword", specialBehaviour = {{type = "TextBubble", Text = "Can't believe you actually fell for it!", Chance = 100}, {type = "GuardBreak"}}},
	["DoubleSwordStrike"] = {baseDamage = 13, scaling = 1, pierce = 6, weapon = "Sword", element = "light", minigameDifficulty = 4},
	["TripleLightSlash"] = {baseDamage = 7, scaling = 1.5, pierce = 3, weapon = "Sword", ticks = 3, element = "light", dodgeable = false, blockable = true},
	["Struggle"] = {baseDamage = 10, scaling = 1.75, pierce = 8, element = "Fire", specialBehaviour = {{type = "ExtraTurn"}}},
	["HalberdSlam"] = {baseDamage = 12, scaling = 2.25, pierce = 8, element = "Fire"},
	["HalberdSlash"] = {baseDamage = 12, scaling = 5, pierce = 2, element = "Fire"},
	["AxeBarrage"] = {baseDamage = 12, scaling = 2.25, pierce = 8, element = "Fire", dodgeable = false, blockable = true},

	--Dev specs
	["Cataclysm"] = {baseDamage = 999, pierce = 999, tp = false, dodgeable = false, bypassGuard = true, specialBehaviour = {{type = "Cutscene", time = 8, cameraPos = Vector3.new(5,80,120)}}}, -- heh
	["LightSpark"] = {baseDamage = 5, energyCost = 1, scaling = 2, pierce = 15, ticks = 5, tp = false, dodgeable = false, targetNumber = 2, magicScaling = 3, weapon = "magic", minigameDifficulty = 1},
	["SnowGrave"] = {baseDamage = 100, scaling = 500, pierce = 999, tp = false, dodgeable = false, weapon = "magic", minigameDifficulty = 5},
	["SummonHugo"] = {baseDamage = 0, scaling = 0, tp = false, dodgeable = false, specialBehaviour = {{type = "Summon", entity = "Hugo"}}},
	["SummonSelden"] = {baseDamage = 0, scaling = 0, tp = false, dodgeable = false, specialBehaviour = {{type = "Summon", entity = "Selden"}}, cooldown = 2},
	["SummonGiselereal"] = {baseDamage = 100, pierce = 100, scaling = 10, tp = false, targetNumber = 0, dodgeable = false, specialBehaviour = {{type = "Summon", entity = "Summoned Giselereal"}}},
	["SelfStun"] = {baseDamage = 0, scaling = 0, pierce = 999, tp = false, dodgeable = false, targetNumber = 0, effects = {{name = "Stunned", duration = 3}}},
	["Stun"] = {baseDamage = 0, scaling = 0, tp = false, dodgeable = false, effects = {{name = "Stunned", duration = 3}}},
	["HitYoSelf"] = {baseDamage = 0, scaling = 0, tp = false, dodgeable = false, effects = {{name = "HitYoSelf", duration = 3}}},
	["Test"] = {baseDamage = 0, ticks = 1, scaling = 0, tp = false, dodgeable = false, specialBehaviour = {{type = "Cutscene", time = 5, cameraPos = Vector3.new(-4,3,8)}}},
}

for name, data in pairs(attacksData.Attacks) do
	attacksData.Attacks[name] = attacksData.CreateAttack(data)
end

return attacksData
