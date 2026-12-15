local rS = game:GetService("ReplicatedStorage")
local damageEvent = rS.Events.DamageEvent
local effectBindable = rS.bindableFunctions.effectFunction
local dataFunction = rS.bindableFunctions.dataFunction
local updateUI = rS.Events.UpdateUI
local players = game:GetService("Players")

local effectsData = {}

function effectsData.getEffectType(effectName)
	if effectsData[effectName] then
		return effectsData[effectName].type
	else
		return "passive"
	end
end

effectsData.Wet = {type = "statChange", effectFunction = function(bearer, effectData)
	local bearerStats = require(bearer.Instance.InstanceData)

	local direction = 1
	if effectData.duration <= 0 then
		direction = -1
	end
	local lightningres = 1
	if bearerStats.ElementalRes["lightning"] then
		lightningres = bearerStats.ElementalRes["lightning"]
	end
	bearerStats.ElementalRes["lightning"] = lightningres + 0.3*direction
end}

effectsData.Fire = {type = "onTurn", effectFunction = function(bearer, effectData)
	local bearerStats = require(bearer.Instance.InstanceData)
	for i, v in ipairs(bearerStats.CombatPassives) do
		if v == "FireProof" then
			return
		end
	end
	local damage = (3 + effectData.duration) or 0
	damageEvent:Fire(bearer.Instance, damage)
end}

effectsData.BurningSoul = {type = "onTurn", effectFunction = function(bearer, effectData)
	local bearerStats = require(bearer.Instance.InstanceData)

	local stacks = effectData.burningSoulStacks
	if stacks then
		bearerStats.Speed -= stacks
		bearerStats.Damage -= stacks
		bearerStats.Defence -= stacks
		bearerStats.DamageMulti -= 0.1
	else
		effectData.burningSoulStacks = effectData.duration
		stacks = effectData.burningSoulStacks
	end

	if effectData.duration == 0 then
		effectData.burningSoulStacks = nil
		return
	end
	if effectData.duration > 5 then
		effectData.duration = 5
	end

	local newStacks = effectData.duration

	bearerStats.Speed += newStacks
	bearerStats.Damage += newStacks
	bearerStats.Defence += newStacks
	bearerStats.DamageMulti += 0.1

	effectData.burningSoulStacks = newStacks

	if bearerStats.CurrentBattle then
		effectData.duration += 2
		local damage = math.floor(bearerStats.Health * ((newStacks * 3) / 100))
		damageEvent:Fire(bearer.Instance, damage)
	end
end}

effectsData.Darkness = {type = "onTurn", effectFunction = function(bearer, effectData)
	local bearerStats = require(bearer.Instance.InstanceData)
	
	local stacks = effectData.darknessStacks
	if stacks then
		bearerStats.Speed -= stacks
		bearerStats.Damage -= stacks
		bearerStats.Defence += stacks
	else
		effectData.darknessStacks = effectData.duration
		stacks = effectData.darknessStacks
	end

	if effectData.duration == 0 then
		effectData.darknessStacks = nil
		return
	end
	if effectData.duration > 5 then
		effectData.duration = 5
	end
	
	local newStacks = effectData.duration

	bearerStats.Speed += newStacks
	bearerStats.Damage += newStacks
	bearerStats.Defence -= newStacks
	
	effectData.darknessStacks = newStacks
		
	if bearerStats.CurrentBattle then
		effectData.duration += 1
	end
end}

effectsData.Bleeding = {type = "onTurn", effectFunction = function(bearer, effectData)
	local stacks = effectData.duration
	if stacks >= 3 then stacks = 3 end
	local damage = 2 + stacks
	damageEvent:Fire(bearer.Instance, damage)
end}

effectsData.Sanity = {type = "onTurn", effectFunction = function(bearer, effectData)
	local bearerStats = require(bearer.Instance.InstanceData)

	if effectData.duration <= 0 and effectData then
		effectData.duration = 0
		bearerStats.Damage -= effectData.givenDmg
		bearerStats.Defence -= effectData.givenDef
		return
	end

	effectData.turnCounter = effectData.turnCounter or 0
	effectData.turnCounter += 1
	effectData.duration += 1
	if effectData.turnCounter >= 3 then
		effectData.duration += 20
		effectData.turnCounter = 0
	end

	effectData.duration = math.clamp(effectData.duration, 0, 100)
	local missingSanity = 100 - effectData.duration
	local multiplier = 1 + (math.ceil(missingSanity/10) * 0.03)

	if missingSanity >= 95 and bearerStats.CurrentBattle then
		local damage = math.ceil(math.min(bearerStats.MaxHealth/5, bearerStats.Health/2))
		damageEvent:Fire(bearer.Instance, damage)
	end

	local player = players:GetPlayerFromCharacter(bearer.Instance)
	if player then
		updateUI:FireClient(player, "UpdateEffects", effectData)
	end

	if effectData.givenDmg then
		bearerStats.Damage -= effectData.givenDmg
		bearerStats.Defence -= effectData.givenDef
	end
	effectData.givenDmg = math.ceil(bearerStats.Damage * multiplier) - bearerStats.Damage
	effectData.givenDef = math.ceil(bearerStats.Defence * multiplier) - bearerStats.Defence

	bearerStats.Damage += effectData.givenDmg
	bearerStats.Defence += effectData.givenDef
	
	print(effectData)
end}

effectsData.OutOfControl = {type = "statChange", effectFunction = function(bearer, effectData)
	local bearerStats = require(bearer.Instance.InstanceData)

	local direction = 1
	if effectData.duration <= 0 then
		direction = -1
	end
	bearerStats.Speed += 2 * direction
	bearerStats.Damage += 2 * direction
	bearerStats.Defence += 1 * direction
end,}

effectsData.Poison = {type = "onTurn", effectFunction = function(bearer, effectData)
	local damage = effectData.duration
	effectData.duration += 1
	damageEvent:Fire(bearer.Instance, damage)
end}

effectsData.FightingStance = {type = "statChange", effectFunction = function(bearer, effectData)
	local bearerStats = require(bearer.Instance.InstanceData)

	local direction = 1
	if effectData.duration <= 0 then
		direction = -1
	end
	bearerStats.Speed += 3 * direction
	bearerStats.Damage += 3 * direction
	bearerStats.Defence += 1 * direction
end}

effectsData.LegInjury = {type = "statChange", effectFunction = function(bearer, effectData)
	local bearerStats = require(bearer.Instance.InstanceData)

	local direction = 1
	if effectData.duration <= 0 then
		direction = -1
	end
	bearerStats.Speed -= 2 * direction * math.max(effectData.duration, 1)
end}

effectsData.HeadInjury = {type = "Stun"}

effectsData.ArmInjury = {type = "onTurn", effectFunction = function(bearer, effectData)
	local bearerStats = require(bearer.Instance.InstanceData)

	if effectData.duration <= 0 then
		bearerStats.DamageMulti -= effectData.gave
		return
	end

	local damageReduc = -0.1 * effectData.duration
	if not effectData.gave then
		bearerStats.DamageMulti += damageReduc
	else
		bearerStats.DamageMulti += damageReduc - effectData.gave
	end
	effectData.gave = damageReduc
end,}

effectsData.TorsoInjury = {type = "onTurn", effectFunction = function(bearer, effectData)
	local bearerStats = require(bearer.Instance.InstanceData)

	if effectData.duration <= 0 then
		bearerStats.DamageRes -= effectData.gave
		return
	end

	local damageMulti = 0.16 * effectData.duration
	if not effectData.gave then
		bearerStats.DamageRes += damageMulti
	else
		bearerStats.DamageRes += damageMulti - effectData.gave
	end
	effectData.gave = damageMulti
end,}

effectsData.ArmorCrushed = {type = "statChange", effectFunction = function(bearer, effectData)
	local bearerStats = require(bearer.Instance.InstanceData)

	local direction = 1
	if effectData.duration <= 0 then
		direction = -1
	end
	bearerStats.Defence -= 3 * direction
end}

effectsData.WaterAffinity = {type = "statChange", effectFunction = function(bearer, effectData)
	local bearerStats = require(bearer.Instance.InstanceData)

	local direction = 1
	if effectData.duration <= 0 then
		direction = -1
	end
	bearerStats.Damage += 2 * direction
	bearerStats.Defence += 2 * direction
	bearerStats.Speed += 2 * direction
	bearerStats.DamageMulti += 0.1 * direction
end}

effectsData.Stunned = {type = "Stun"}

effectsData.FireAffinity = {type = "statChange", effectFunction = function(bearer, effectData)
	local bearerStats = require(bearer.Instance.InstanceData)

	local direction = 1
	if effectData.duration <= 0 then
		direction = -1
	end
	bearerStats.Damage += 3 * direction
	bearerStats.Speed += 3 * direction
end}

effectsData.PazaronAgility = {type = "onTurn", effectFunction = function(bearer, effectData)
	local bearerStats = require(bearer.Instance.InstanceData)

	if effectData.duration <= 0 then
		bearerStats.Speed -= 1 * effectData.gave
		return
	end

	if effectData.gave < effectData.stacks then
		bearerStats.Speed += 1 * (effectData.stacks - effectData.gave)
		effectData.gave = effectData.stacks
	end
end}

effectsData.ReganRage = {type = "onTurn", effectFunction = function(bearer, effectData)
	local bearerStats = require(bearer.Instance.InstanceData)
	
	if effectData.gave then bearerStats.DamageMulti -= effectData.gave end

	local currentHealthPercent = (bearerStats.Health / bearerStats.MaxHealth)
	if currentHealthPercent <= 50 then
		local currentStage = 5 - math.ceil(currentHealthPercent * 10)

		local damageIncrease = currentStage * 0.1
		bearerStats.DamageMulti += damageIncrease
		effectData.gave = damageIncrease
	end
end}

effectsData.BindingVines = {type = "statChange", effectFunction = function(bearer, effectData)
	local bearerStats = require(bearer.Instance.InstanceData)

	local direction = 1
	if effectData.duration <= 0 then
		direction = -1
	end
	bearerStats.Speed -= 2 * direction
	bearerStats.Damage -= 2 * direction
end}

effectsData.ForestBarrier = {type = "statChange", effectFunction = function(bearer, effectData)
	local bearerStats = require(bearer.Instance.InstanceData)

	local direction = 1
	if effectData.duration <= 0 then
		direction = -1
	end
	bearerStats.MaxHealth += 10 * direction
	bearerStats.Health += 10 * direction
	bearerStats.Defence += 3 * direction
end}

--[[effectsData.SoulModeChange = {type = "onTurn", effectFunction = function(bearer, effectData)
	local bearerStats = require(bearer.Instance.InstanceData)
	local bearerBattleData = require(bearer.InBattleData)
	local foundDmg = effectsData.findEffect("SoulModeDamage", bearerBattleData.Effects)
	local foundHp = effectsData.findEffect("SoulModeHealth", bearerBattleData.Effects)
	if not foundHp and not foundDmg then return end
	if foundHp then
		foundHp.duration = 0
		table.insert(bearerBattleData.Effects, {name = "SoulModeDamage", duration = 100, gave = 0})
	elseif foundDmg then
		foundDmg.duration = 0
		table.insert(bearerBattleData.Effects, {name = "SoulModeHealth", duration = 100, gave = 0})
	end
	effectData.duration = 0
end}
]]

effectsData.SoulModeHealth = {type = "onDamaged", effectFunction = function(bearer, effectData, damage)
	local bearerStats = require(bearer.Instance.InstanceData)
	local bearerBattleData = bearer.InBattleData
	if not damage or damage <= 0 then return end
	if not bearerBattleData then return end
	local maxHealth = bearerStats.MaxHealth
	if not effectData.baseMhp then
		effectData.baseMhp = maxHealth
	end
	if bearerStats.MaxHealth == effectData.baseMhp * 3 then return end
	bearerStats.MaxHealth += damage
	if bearerStats.MaxHealth >= effectData.baseMhp * 3 then
		bearerStats.MaxHealth = effectData.baseMhp * 3
	end
end}

effectsData.SoulModeHealthRegen = {type = "onTurn", effectFunction = function(bearer, effectData, damage)
	local bearerStats = require(bearer.Instance.InstanceData)
	local bearerBattleData = bearer.InBattleData
	if not bearerBattleData then return end
	damageEvent:Fire(bearer.Instance, -5)
end}

effectsData.SoulModeDamage = {type = "statChange", effectFunction = function(bearer, effectData)
	print("damage mode active")
	local bearerStats = require(bearer.Instance.InstanceData)
	local direction = 1
	if effectData.duration <= 0 then
		direction = -1
	end
	bearerStats.Damage += 4 * direction
	if bearerStats.WeaponMultis.sword then
		bearerStats.WeaponMultis.sword += 0.2 * direction
	else
		bearerStats.WeaponMultis["sword"] = 0.2 * direction
	end
end}

effectsData.Confused = {type = "onTargetting", effectFunction = function(bearer, effectData, targets)
	if not targets then return end

	local bearerStats = require(bearer.Instance.InstanceData)
	local currentBattle = dataFunction:Invoke(bearer.Instance, "getBattle", bearerStats.CurrentBattle)

	for i, target in ipairs(targets) do
		local randomTarget = currentBattle.Participants[math.random(1, #currentBattle.Participants)]
		targets[i] = randomTarget.Instance
	end

	return targets
end,}

effectsData.Dizzy = {type = "onTurn", effectFunction = function(bearer, effectData)
	local bearerStats = require(bearer.Instance.InstanceData)

	local bearerInstance: Model = bearer.Instance

	local plr = players:GetPlayerFromCharacter(bearerInstance)
	if plr then
		if effectData.duration <= 0 then
			plr:RemoveTag("Dizzy")
			return
		else
			plr:AddTag("Dizzy")
		end
	end
end,}

effectsData.HitYoSelf = {type = "onTargetting", effectFunction = function(bearer, effectData, targets)
	return {bearer.Instance}
end,}

effectsData.ActivatedWings = {type = "statChange", effectFunction = function(bearer, effectData)
	local bearerStats = require(bearer.Instance.InstanceData)

	if effectData.duration > 0 then
		bearerStats.Speed += 5
	else
		bearerStats.Speed -= 5

		local bearerBattleData = bearer.InBattleData
		effectBindable:Invoke(bearer.Instance, "addEffect", {name = "Stunned", duration = 1})
	end
end,}

effectsData.Marked = {type = "passive"}

effectsData.LightRegenerationStacks = {type = "onTurn", effectFunction = function(bearer, effectData)
    effectData.Duration += 1
    local turnCounter = effectData.TurnCounter or 0

    if turnCounter >= 3 then
        local heal = effectData.Duration
        damageEvent:Fire(bearer.Instance, math.ceil(-heal * 0.3)) -- healing!!!!! heals a third of dmg taken rounded up, store 100 dmg, heal 30
        turnCounter = 0
        effectData.Duration = 0
    end
    effectData.TurnCounter = turnCounter + 1
end}

effectsData.GamblerDecay = {type = "onTurn", effectFunction = function(bearer, effectData)
	damageEvent:Fire(bearer.Instance, 3)
end}

effectsData.GamblerRecovery = {type = "onTurn", effectFunction = function(bearer, effectData)
	damageEvent:Fire(bearer.Instance, -6)
end}

effectsData.GamblerSilenced = {type = "statChange", effectFunction = function(bearer, effectData)
	local bearerStats = require(bearer.Instance.InstanceData)

	local direction = 1
	if effectData.duration <= 0 then
		direction = -1
	end
	bearerStats.Speed -= 1 * direction
	bearerStats.Damage -= 1 * direction
	bearerStats.Defence -= 1 * direction
	bearerStats.MagicPower -= 1 * direction
end}

effectsData.LoadedFlintlock = {type = "passive"}
effectsData.FlintlockJammed = {type = "passive"}

effectsData.OneWithTheStorm = {type = "statChange", effectFunction = function(bearer, effectData)
	local bearerStats = require(bearer.Instance.InstanceData)

	local direction = 1
	if effectData.duration <= 0 then
		direction = -1
	end
	bearerStats.DamageMulti += 0.3*direction
end}

return effectsData