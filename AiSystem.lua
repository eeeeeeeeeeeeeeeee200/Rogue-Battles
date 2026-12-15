local rS = game:GetService("ReplicatedStorage")
local TS = game:GetService("TweenService")
local Players = game:GetService("Players")
local MessageEvent = rS.Events.LittleMessagesEvent
local textBubbleEvent = rS.Events.TextBubbleEvent
local effectBindable = rS.bindableFunctions.effectFunction
local effectSystem = require(rS.Systems.EffectsSystem)

local bubbleTexts = {
	["Duster"] = {"Thought you'd have lost by now!", "Let's see if you can really fight!", "Let's do this again later!", "Heh!"},

}

local function makeTextBubble(rig, message)
	if not message then
		message = bubbleTexts[rig.Name][math.random(1, #bubbleTexts[rig.Name])]
	end
	if not rig then return end
	if not message then message = "It's me, flowery" end
	textBubbleEvent:FireAllClients(rig, message)
end

local AISystem = {}

function AISystem.getTarget(battleSession, currentActor)-- shouuuld work for three way battles
	local enemiesTable = currentActor.EnemyParty
	local enemyParty = {}

	for i, v in ipairs(enemiesTable) do
		local members = battleSession[v]
		if members then
			for o,b in ipairs(members) do -- ob like ouroboros from hit anime loki
				table.insert(enemyParty, b)
			end
		end
	end
	if #enemyParty > 0 then
		local randomIndex = math.random(1, #enemyParty)
		local targetInstance = enemyParty[randomIndex]

		return targetInstance
	end
end



function AISystem.getAttackList(attacks)
	local attackList = {}
	for _, attackName in pairs(attacks) do
		table.insert(attackList, attackName)
	end
	return attackList
end

function AISystem.chooseAttack(battleSession, currentActor)
	local actorData = require(currentActor.Instance.InstanceData)
	local actorAttacks = actorData.Attacks
	local attackList = AISystem.getAttackList(actorAttacks)

	local randomAttack = attackList[math.random(1, #attackList)]
	return randomAttack
end

function AISystem.Duster(battleSession, currentActor)
	local minHealthParticipant = nil
	local minHealth = math.huge
	local talkCounter = AISystem.DusterTalk
	if not talkCounter then AISystem.DusterTalk = 0 end
	AISystem.DusterTalk += 1
	if AISystem.DusterTalk == 3 then 
		makeTextBubble(currentActor.Instance)
		AISystem.DusterTalk = 0
	end

	for _, participant in ipairs(battleSession.Participants) do
		if participant == currentActor then continue end

		local participantInstance = participant.Instance
		local participantData = require(participantInstance.InstanceData)
		if participantData.Health < minHealth and participantData.Health > 0 then
			minHealth = participantData.Health
			minHealthParticipant = participantInstance
		end
	end

	if not minHealthParticipant then return end

	return {targets = {minHealthParticipant}}
end

function AISystem.Anneliese(battleSession, currentActor)
	-- for flavor battlestart text, not text bubble
	if not AISystem.AnnelieseFlavor then
		AISystem.AnnelieseFlavor = 0
	end

	if AISystem.AnnelieseFlavor == 0 then
		AISystem.AnnelieseFlavor = 1
		for _, participant in ipairs(battleSession.Participants) do
			if participant == currentActor then continue end
			local participantInstance = participant.Instance
			local participantData = require(participantInstance.InstanceData)
			if participantData.EntityType == "Player" then
				local player = Players:GetPlayerFromCharacter(participantInstance)
				MessageEvent:FireClient(player, "On equal ground with the Tinkerer.")
			end
		end
	end
	for _, participant in ipairs(battleSession.Participants) do
		if participant == currentActor then continue end

		local participantBattleData = participant.InBattleData
		if effectBindable:Invoke(participant.Instance, "findEffect", "Marked") then
			return {targets = {participant.Instance}, action = "Attack", info = "ImperfectFlurryofSlashes"}
		end
	end

	if not effectBindable:Invoke(currentActor.Instance, "findEffect", "ActivatedWings") then
		if math.random(1, 2) == 1 then
			return {action = "Attack", info = "ActivateWings"}
		end
	end

	local randomAttack = math.random(1, 3)
	local attackList = {"Cleave", "UpSpecial", "Mark"}

	local attack = attackList[randomAttack]
	return {action = "Attack", info = attack}
end

function AISystem.AnnelieseHealth(battleSession, currentActor, damage)
	local currentActorData = require(currentActor.Instance.InstanceData)
	local currentHealth = currentActorData.Health

	if currentHealth <= 150 and currentHealth + damage > 150 then
		makeTextBubble(currentActor.Instance, "I see you really want to fight, fine, let's do this then.")
	end
end

function AISystem.Dummy(battleSession, currentActor)
	return {action = "Wait"}
end

function AISystem.DummyGabriel(battleSession, currentActor)
	return {action = "Wait"}
end

function AISystem.Karli(battleSession, currentActor)
	local action = "Attack"
	local attack = ""
	local targets = {}
	local info = ""
	local currentActorData = require(currentActor.Instance.InstanceData)
	local currentactorBattleData = currentActor.InBattleData
	if not currentactorBattleData.Revives then currentactorBattleData.Revives = {KarliRevives = 3,} end
	local revivesLeft = currentactorBattleData.Revives.KarliRevives or 3
	local attacks = {"Struggle", "HalberdSlam", "HalberdSlash", "AxeBarrage"} -- remmeber to make struggle an extra turn move and set that it was used


	info = attacks[math.random(1,#attacks)]
	print(info)

	return {action = "Attack", info = "Punch"}
end

function AISystem.FlameheartReanimated(battleSession, currentActor)
	local action = "Attack"
	local attack = ""
	local targets = {}
	local info = ""
	local currentActorData = require(currentActor.Instance.InstanceData)
	local currentactorBattleData = currentActor.InBattleData


	for i, v in pairs(battleSession.Participants) do
		if v.Instance.Name ~= "Crystalized Ember" then continue end
		table.insert(targets, v.Instance)
		return {action = "Guard", targets = targets}
	end
	info = AISystem.chooseAttack(battleSession, currentActor)
	targets = AISystem.getTarget(battleSession, currentActor)

	return {action = "Attack", targets = targets, info = info}
end

function AISystem.Sariel(battleSession, currentActor)--michael fan
	local participants = battleSession.Participants
	local calloutTargets = {}
	for i, v in pairs(participants) do
		local data = require(v.InstanceData)
		if v.Name ~= "Sariel" and v.Name ~= "Raguel" then
			table.insert(calloutTargets, v)
		end
	end
	local calloutTarget = currentActor.Instance:GetAttribute("CalloutTarget")
	--if not calloutTarget we pick one, based on totally fair math to the last player in the turn order... muhehehe
	if not calloutTarget then
		for i, v in pairs(calloutTargets) do
			if v.Name == "Karli" then continue end
			if math.random(i, #calloutTargets) == #calloutTargets then-- made it this way so like as we go through the participants it becomes more likely to be the target until its giaranteed to have one
				currentActor:SetAttribute("calloutTarget", v) -- yeah so im thinking we keep sariel with the atribute even if hes not gonna use the move and reset it after he does try to use it yk
				break -- almost forgot this(if i forgot to add the "break" it would break the enemy ai... so like thats cool)
			end
		end
	end

	local attacks = {"Callout", "DoubleSwordStrike"} -- evil fake callout, also lightsweep is like gabs triple sword strike with a light beam
	local pickedAttack = attacks[math.random(1, #attacks)]
	local target = calloutTargets[math.random(1, #calloutTargets)]
	-- hopeffuly it works
	if currentActor.Instance:GetAttribute("CalledOut") == true and calloutTarget then
		local battleData = participants[calloutTarget].InBattleData
		if not battleData then warn("no battledata found") return end
			if battleData.GuardedBy then
				pickedAttack = "GuardBreaker" -- not yet added imma need to make it able to unguard i guess prob special behaviour attack
			else
				warn("target doesnt have guardedby in the inbattledata")
			end
			target = calloutTarget
			currentActor.Instance:SetAttribute("CalledOut", false)
			currentActor.Instance:SetAttribute("CalloutTarget", nil)
	else
		if pickedAttack == "Callout" then
			currentActor.Instance:SetAttribute("CalledOut", true)
			makeTextBubble(currentActor.Instance, "Hey " .. calloutTarget .. ", you better guard... because next turn you're dead!")
			task.Wait(0.2)
			return {action = "Wait"}
		elseif pickedAttack == "placeholder" then
			-- placeholder for the elseif idk bro
		end
	end

	return {action = "Attack", targets = target, info = pickedAttack}
end

function AISystem.Raguel(battleSession, currentActor) -- hmm how do i make fight end eventually...
	local target = nil

	local attacks = {"TripleLightSlash", "SwordOfLight"} -- sword of light is how im calling the arch gab thrust between you
	local pickedAttack = attacks[math.random(1,#attacks)]

	local nonAngelTargets = {}
	for i, v in pairs(participants) do
		local data = require(v.InstanceData)
		if v.Name ~= "Sariel" and v.Name ~= "Raguel" then
			table.insert(nonAngelTargets, v)
		end
	end
	target = nonAngelTargets[math.random(1, #nonAngelTargets)]
	

	return {action = "Attack", targets = target, info = pickedAttack}
end

function AISystem.RainMaker(battleSession, currentActor)

	local action = "Attack"
	local attack = "LightningCast"
	local targets = {}
	for _, participant in ipairs(battleSession.Participants) do
		local participantBattleData = participant.InBattleData
		for _, effect in ipairs(participantBattleData.Effects) do
			if effect.name == "Wet" then
				table.insert(targets, participant.Instance)
			end
		end
	end

	if #targets == 0 then
		attack = "RainCast"
		for _, participant in ipairs(battleSession.Participants) do
			if participant ~= currentActor then 
				table.insert(targets, participant.Instance)
			end
		end
	end

	return {targets = targets, action = action, info = attack}
end

function AISystem.Agres(battleSession, currentActor)
	local action = "Attack"
	local attack = ""
	local targets = {}
	local agresModel = currentActor.Instance
	local agresBattleData = currentActor.InBattleData
	local talkCounter = agresModel:GetAttribute("Talk")
	if not talkCounter then agresModel:SetAttribute("Talk", 0) talkCounter = 0 end
	if talkCounter == 0 then 
		makeTextBubble(agresModel, "Your vessel's physical strenght has been increasing rapidly, but what about your soul?")
		task.wait(3)
		makeTextBubble(agresModel, "...")
		task.wait(2)
		makeTextBubble(agresModel, "Very well master. Maybe another time.")
		task.wait(1)
		makeTextBubble(agresModel, "Then how about this instead?")
		agresModel:SetAttribute("Talk", 1)
		talkCounter = 1
		attack = "DarknessBeams"
	end

	local possibleAttacks = {"DarknessBeams", "ShadowSurround","SelfShadowSurround", "PiercingShadow", "SummonShadowDemons"}

	if attack == "" then
		if effectSystem.findEffect("Darkness", agresBattleData.Effects, "onTurn") then
			possibleAttacks = {"ShadowSurround", "PiercingShadow", "DarknessBeams", "SummonShadowDemons"}
		end
		for i, v in pairs(battleSession.Participants) do
			if v.Instance.Name == "Summoned Shadow Demon" then
				possibleAttacks = {"DarknessBeams", "ShadowSurround", "PiercingShadow", "SelfShadowSurround"}
				break
			end
		end

		for i, v in pairs(possibleAttacks) do
			if v == agresModel:GetAttribute("LastMove") then
				if math.random(1,3) ~= 3 then
					table.remove(possibleAttacks,i)
				end
				break
			end
		end
		attack = possibleAttacks[math.random(1,#possibleAttacks)]
		agresModel:SetAttribute("LastMove", attack)
	end



	if attack == "ShadowSurround" then
		for i, v in pairs(battleSession.Participants) do
			if v.Instance.Name ~= "Summoned Shadow Demon" and v.Instance.Name ~= "Agres" then
				table.insert(targets, v.Instance)
			end
		end
		return {targets = targets, action = action, info = attack}
	end

	return {action = action, info = attack}
end

function AISystem.CrystalHead(currentBattle,currentActor)

	local remote = rS.remoteFunctions.minigameHandler

	local enemies = {}

	local action = "Attack"
	local chosenTargets = {}
	local info = nil

	local attacks = {"CrystalThorns","SpikyLeap","ScreechingEcho"}

	-- get the participants of the enemy party
	for _,participant in currentBattle.Participants do
		if participant.CurrentParty == currentActor.EnemyParty[1] then --added a [1] here to fix cuz my changes messed it up idk
			table.insert(enemies,participant)
		end
	end

	if #enemies == 0 then return {} end

	local chosenAttack = attacks[math.random(1,#attacks)]

	if chosenAttack == "CrystalThorns" then
		info = "CrystalThorns"
		for _,enemy in enemies do
			table.insert(chosenTargets,enemy.Instance)
		end

		for _,v in enemies do
			task.spawn(function()
				local model = v.Instance
				local spike = rS.Assets.Spike:Clone()
				spike:PivotTo(model:GetPivot()*CFrame.new(0,-10,0))

				spike.Parent = workspace
				for i = 1,60 do
					spike:PivotTo(model:GetPivot()*CFrame.new(0,-10 * (1 - i/60),0))
					game:GetService("RunService").Heartbeat:Wait()
				end
				task.wait(0.5)
				for i = 1,60 do
					spike:PivotTo(model:GetPivot()*CFrame.new(0,-10 * i/60,0))
					game:GetService("RunService").Heartbeat:Wait()
				end
				spike:Destroy()
			end)
		end
	elseif chosenAttack == "SpikyLeap" then
		-- perform some leaping animation idk

		local target = enemies[math.random(1,#enemies)]
		local tgtmodel = target.Instance
		local player = game.Players:GetPlayerFromCharacter(tgtmodel)

		local result = "success"

		if player then
			result = remote:InvokeClient(player,"Dodge",5)
			if result ~= "Dodge" then
				result = remote:InvokeClient(game.Players:GetPlayerFromCharacter(tgtmodel),"SpamClick",20)
			end
		else
			local random = math.random(1,3)
			result = "success"
			if random == 2 then
				result = "fail"
			elseif random == 3 then
				result = "Dodge"
			end
		end
		print(result)
		if result == "fail" then
			chosenTargets = {tgtmodel}
			info = "SpikyLeapStrong"
		elseif result == "success" then
			chosenTargets = {tgtmodel}
			info = "SpikyLeap"
		else
			action = "Wait"
		end

	elseif chosenAttack == "ScreechingEcho" then
		for _,enemy in enemies do
			table.insert(chosenTargets,enemy.Instance)
		end

		info = "ScreechingEcho"
	end

	return {
		action = action,
		targets = chosenTargets,
		info = info
	}
end

return AISystem
