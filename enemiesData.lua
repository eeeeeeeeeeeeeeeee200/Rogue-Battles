local rS = game:GetService("ReplicatedStorage")
local enemyTemplate = rS.ProfilesTemplate.EnemyDataTemplate

local EnemiesModule = {}

EnemiesModule.EnemyTemplate = {
	Health = 20,
	MaxHealth = 20,
	
	Energy = 0,
	MaxEnergy = 6,
	
	Speed = 1,
	Damage = 1,
	Defence = 0,
	
	MagicPower = 0,
	DamageMulti = 1,
	DamageReduc = 1,
	
	ElementalMulti = {},
	ElementalRes = {},
	
	Attacks = {"Punch"},
	CombatPassives = {},
	Weapons = {"None", "None", "None"},
}

function EnemiesModule.CreateEnemy(stats)
	local newEnemy = enemyTemplate:Clone()
	local newEnemyProfile = require(newEnemy)
	for stat, value in pairs(stats) do
		if newEnemyProfile[stat] then 
			if type(value) ~= "table" then
				newEnemyProfile[stat] = value
			else
				newEnemyProfile[stat] = table.clone(value)
			end
		end
	end
	newEnemyProfile.Health = newEnemyProfile.MaxHealth
	
	return newEnemy
end

EnemiesModule.EnemiesList = {
	["Water Elemental"] = EnemiesModule.CreateEnemy({
		Speed = 3,
		Damage = 3,
		Defence = 1,
		Attacks = {"Water Pistol"},
	}),
	["Sand Elemental"] = EnemiesModule.CreateEnemy({
		MaxHealth = 30,
		Damage = 3,
		Defence = 2,
		Speed = 1,
		Attacks = {"Sand Throw"},
	}),

	["Rain Maker"] = EnemiesModule.CreateEnemy({
		MaxHealth = 100,
		MaxEnergy = 8,
		Speed = 8,
		Damage = 7,
		Defence = 2,
		Attacks = {"RainCast", "LightningCast"},
	}),

	["Lava Elemental"] = EnemiesModule.CreateEnemy({
		MaxHealth = 45,
		Damage = 5,
		Defence = 2,
		Speed = 2,
		Attacks = {"Lava Burst", "Fire Punch"},
	}),
	["Basalt Golem"] = EnemiesModule.CreateEnemy({
		MaxHealth = 55,
		Damage = 2,
		Defence = 6,
		Speed = 1,
		Attacks = {"Fire Punch", "Beast Smash"},
	}),
	
	["Slundra"] = EnemiesModule.CreateEnemy({
		MaxHealth = 50,
		Damage = 4,
		Defence = 1,
		Speed = 4,
		Attacks = {"Poison Spit"},
	}),
	
	["Corrupted Leaf Elemental"] = EnemiesModule.CreateEnemy({
		MaxHealth = 45,
		Damage = 4,
		Defence = 2,
		Speed = 4,
		Attacks = {"Vine Slap", "Self Heal"},
		CombatPassives = {"JungleBlessing"}
	}),
	
	["Soul Mech"] = EnemiesModule.CreateEnemy({
		MaxHealth = 70,
		Damage = 5,
		Defence = 1,
		Speed = 7,
		Attacks = {"Lightning Strike"},
	}),

	["Light Spirit"] = EnemiesModule.CreateEnemy({
		Speed = 5,
		Damage = 5,
		Defence = 0,
		Attacks = {"Light Orb"},
		MaxHealth = 10
	}),
	
	["Duster"] = EnemiesModule.CreateEnemy({
		MaxHealth = 100,
		Speed = 5,
		Damage = 10,
		Defence = 5,
		Attacks = {"Beast Smash"},
		CombatPassives = {"IndomitableHumanSpirit", "StunImune"},
	}),
	
	["Karli"] = EnemiesModule.CreateEnemy({
		MaxHealth = 250,
		Speed = 12,
		Damage = 16,
		Defence = 10,
		Attacks = {"Punch"},
        DamageRes = 0.85,
		CombatPassives = {"KarliRevive", "StunImune", "BlazeBlast", "FireAttacks", "ForeverBurn"}, -- deal dmg to fire guys
	}),
	
	["Crystalized Ember"] = EnemiesModule.CreateEnemy({
		Speed = 5,
		Damage = 4,
		Defence = 4,
		Attacks = {"Fire Punch", "FireballThrow", "FlameThrow"},
		MaxHealth = 30,
		CombatPassives = {"FireProof", "FireEnhancement", "AdvancedCharge"},
	}),
	
	["Flameheart Reanimated"] = EnemiesModule.CreateEnemy({
		Speed = 2,
		Damage = 6,
		Defence = 4,
		Attacks = {"Fire Punch", "Beast Smash"},
		MaxHealth = 60,
		CombatPassives = {"FireProof", "FireEnhancement", "StunImune"}, -- no longer missing stun imune will not add later, guard the embers
	}),
	
	["Fire Sprite"] = EnemiesModule.CreateEnemy({
		MaxHealth = 50,
		Speed = -999,
		Damage = 8,
		Defence = 0,
		Attacks = {"Detonate"},
		CombatPassives = {"FireProof", "FireEnhancement", "AdvancedCharge"},
	}),
	
	["Dummy"] = EnemiesModule.CreateEnemy({
		MaxHealth = 10000,
		Speed = -999,
		Damage = 0,
		Defence = 0,
		Attacks = {"Punch"},
	}),
	
	["Dummy Gabriel"] = EnemiesModule.CreateEnemy({
		MaxHealth = 50,
		Speed = -999,
		Damage = 0,
		Defence = 0,
		Attacks = {"Punch"},
	}),
	
	["Forest Spirit"] = EnemiesModule.CreateEnemy({
		MaxHealth = 50,
		Speed = 7,
		Damage = 9,
		Defence = 3,
		Attacks = {"VineSlap", "SelfHeal"},
		CombatPassives = {"Energetic", "Advanced Charge", "Photosynthesis"},
		ElementalRes = {water = 0.5, fire = 1.5}
	}),
	
	["Anneliese"] = EnemiesModule.CreateEnemy({
		MaxHealth = 175,
		Speed = 10,
		Damage = 9,
		Defence = 8,
		Attacks = {"Activate Wings", "Cleave", "Up Special", "Mark", "Imperfect Flurry of Slashes"},
		CombatPassives = {"Pazaron Agility Upside", "Pazaron Agility Downside", "StunImune"},
		ElementalRes = {wind = 0.8},
		DamageRes = 0.95,
	}),
	
	["Agres"] = EnemiesModule.CreateEnemy({
		MaxHealth = 300,
		Speed = 7,
		Damage = 7,
		Defence = 4,
		Attacks = {"Punch",},
		CombatPassives = {"DemonicRegeneration", "StunImune"},
	}),
	
	["Crystal Head"] = EnemiesModule.CreateEnemy({
		MaxHealth = 75,
		Speed = 6,
		Damage = 5,
		Defence = 5,
		Attacks = {"Punch"},
		CombatPassives = {},
	}),

    ["Raguel"] = EnemiesModule.CreateEnemy({
        MaxHealth = 600,
        Speed = 7,
        Damage = 7.
        Defence = 10,
        Attacks = "Punch",
        DamageRes = 0.9,
        CombatPassives = {"LightRegeneration", "StunImune"}
    }),

      ["Sariel"] = EnemiesModule.CreateEnemy({
        MaxHealth = 500,
        Speed = 12,
        Damage = 11.
        Defence = 5,
        Attacks = "Punch",
        DamageRes = 0.8,
        CombatPassives = {"StunImune"}
    }),

}

return EnemiesModule