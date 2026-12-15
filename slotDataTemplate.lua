local slotData = {}

-- Appearence
slotData.Gender = "None"
slotData.Eyes = "None"
slotData.EyeColor = "None"
slotData.Nose = "None"
slotData.Mouth= "None"
slotData.Skin = "WhiteRig"
slotData.Hair = "None"
slotData.HairColor = "None"


-- Stats
slotData.Health = 20
slotData.MaxHealth = 20

slotData.Energy = 0
slotData.MaxEnergy = 6

slotData.Speed = 1
slotData.Damage = 1
slotData.Defence = 0

slotData.MagicPower = 0
slotData.EnergyShield = 0
slotData.DamageMulti = 1
slotData.DamageRes = 1
slotData.ShadowDodge = 0
	
slotData.ElementalMulti = {}
slotData.ElementalRes = {}
slotData.GlobalWeaponMulti = 1
slotData.WeaponMultis = {}


-- Currencies
slotData.EmberShards = 0
slotData.Souls = 0


-- Skills
slotData.SkillsLearned = {}
	
slotData.Attacks = {["Punch"] = {position = 1, equipped = true, useable = true}}
slotData.StatPassives = {Speed = 0, Damage = 0, Defence = 0, MaxHealth = 0, MaxEnergy = 0, MagicPower = 0, DamageMulti = 0, DamageReduc = 0}
slotData.CombatPassives = {}


-- Equipments
slotData.Helmet = "None"
slotData.Armor = "None"
slotData.Weapons = {"None", "None", "None"}

slotData.Gems = {["Slot1"] = {gem = "None"}, ["Slot2"] = {gem = "None"}, ["Slot3"] = {gem = "None"}, ["Slot4"] = {gem = "None"}}
slotData.Accessories = {}
	
slotData.Inventory = {}
slotData.Relics = {}


-- Progression
slotData.T1Classes = {"None", "None"}
slotData.T2Class = "None"
slotData.T3Class = "None"
	
slotData.UnlockedFastTravels = {}
slotData.Position = {X = 3092, Y = 3800, Z = -7}

slotData.Karma = 0
slotData.HealthFromSouls = 0
slotData.MaxHealthFromSouls = 80
	
slotData.MaxInventory = 10
slotData.MaxRelics = 1

slotData.QuestProgress = {}


-- Profile
slotData.Race = "None"
slotData.SubRace = "None"
slotData.Lives = -1
slotData.CurrentBattle = nil
slotData.InCombat = false
	
slotData.EntityType = "Player"

return slotData