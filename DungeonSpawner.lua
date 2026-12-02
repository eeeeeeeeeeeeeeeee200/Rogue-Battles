if not game.ServerStorage:FindFirstChild("Rooms") then return end
local cells = 100
--number of rooms^
-- dont change this
local minimumChestRooms = 0
local totalChestRooms = 0
-- do change this, number of minimum chests is number of rooms divided by chestRoomMath
local chestRoomMath = 7
-- where it spawns maybe
local dungeonSpawnLocation = Vector3.new(5000, 5000, 5000)

local rS = game:GetService("ReplicatedStorage")

local partySystem = require(rS.Systems.PartySystem)
local encounterData = require(rS.Data.EncounterData)
local battleSystem = require(rS.Systems.BattleSystem)
local dataSystem = require(rS.Systems.DataSystem)
local inventorySystem = require(rS.Systems.InvSystem)
local debris = game:GetService("Debris")
local visualSystem = require(rS:WaitForChild("Systems"):WaitForChild("VisualSystem"))
local itemsData = require(rS:WaitForChild("Data"):WaitForChild("ItemsData"))
local chestData = require(rS:WaitForChild("Data"):WaitForChild("ChestData"))
local tweenService = game:GetService("TweenService")

-- bindable event -- dude rooms sizes are so bad to do uhh
local event = rS.Events.DungeonSpawnerEvent
local battleEvent = rS.Events.startBattleServer
local updateUI = rS.Events.UpdateUI


local function spawnChest(room, floor, chestName)
	local shardMulti = floor
	if floor >= 5 then
		-- if they are at or above floor 5 then multiply random shard by 7 instead of floor number, so the max shards from a chest is 210
		shardMulti = 7
	end
	chestData.SpawnChest(chestName, room.Floor:GetPivot() + Vector3.new(0,4.6,0), room, shardMulti) -- pass name, pivot and parent and multi for shards( 0 = no shards)
end
local healPerRace = { -- negative is heal positive is damage
	["None"] = -10,
	["Demon"] = 10,
	["Ignited"] = -20, -- called it ignited
}

local function setupHealer(room)
	local model = room:FindFirstChild("healer")
	local debounce = {}

	for i,v in pairs(model:GetChildren()) do
		if v:IsA("BasePart") then
			v.Touched:Connect(function(hit)
				local plr = game.Players:GetPlayerFromCharacter(hit.Parent)
				if plr then
					if table.find(debounce, plr) then return end
					local slotData = require(plr.Character:FindFirstChild("InstanceData"))
					if slotData then
						table.insert(debounce, plr)
						local heal = healPerRace[slotData.SubRace] or 0
						visualSystem.applyEffectVFX(plr.Character, "PinkFire")
						task.spawn(function()
							for i = 1, 3 do
								task.wait(1)
								slotData.Health += math.clamp(10, 0, slotData.MaxHealth - slotData.Health)
								visualSystem.showDamageText(plr.Character, heal)
							end
							table.remove(debounce, table.find(debounce, plr))
							visualSystem.removeEffectVFX(plr.Character, "PinkFire")
						end)
					end
				end
			end)
		end
	end
end


local roomTypes = {
	StartingRoom = "StartingRoom",
	FightRoom = "",
	SpecialRoom = "SpecialRoom",
	ChestRoom = "ChestRoom",
	StairsRoom = "StairsRoom",
}

local specialRooms = { -- what rooms can be in each floor of the pillar
	[1] = {"extraChest"},  -- only chest on first floor
	[2] = {"healer", "weaponry", "extraChest"}, -- healer
	[3] = {"weaponry", "extraChest"},
	[4] = {"healer", "weaponry", "extraChest"}, -- healer
	[5] = {"puzzle", "sigil", "extraChest"}, -- puzzles drop 2 chests
	[6] = {"extraChest", "sigil", "healer", "puzzle"}, -- healer
	[7] = {"sigil", "relic", "puzzle"},
	[8] = {"relic", "sigil", "puzzle"}, 
	[9] = {"relic", "sigil", "puzzle"},
	[10] = {"relic", "puzzle"},
}

local specialRoomSetups = { -- idk if ill need more than just the pivot yet so its a table
	["extraChest"] = {pivot = Vector3.new(0,-5,0), func = spawnChest, arg = "BasaltChest", noModel = true}, -- should be functional now
	["weaponry"] = {pivot = Vector3.new(0,8,0)}, -- done
	["healer"] = {pivot = Vector3.new(0,4.5,0), func = setupHealer}, -- pretty much done
	["sigil"] = {pivot = Vector3.new(0,12,0)}, -- done
	["relic"] = {pivot = Vector3.new(0,0,0), func = spawnChest, arg = "BasaltRelicChest"}, -- needs diferent drops added
	["puzzle"] = {pivot = Vector3.new(0,0,0)}, -- not done, rewards 2 or 3 better chests maybe idk but hard or maybe a perm buff for the pillar
}

--dont change anything else unless you know what you are doing
-- i might have changed some things else

-- gonna try giving atributes to some rooms maybe

-- why am i even commenting so much aint no one reading this
-- if youre reading this tell me ok

local middlepos = Vector3.new(0,0,0)
local checkSize = game.ServerStorage.Rooms.L:FindFirstChild("RoomSize")
if not checkSize then return end
local checkSize = checkSize.Size
local cellxsize = checkSize.X
local cellysize = checkSize.Y
local cellzsize = checkSize.Z

local function pickRoomType(number, room, floor)
	if number == 1 then
		room:SetAttribute("RoomType", "StartingRoom")
		-- attempt to guarantee chest rooms 
		-- maor could never
		-- uhm idk how to make the rooms actually diferent yet, but we do that when we actually make the rooms
		-- i now know and did it
	elseif number == cells then
		-- stairs to next floor, we run this code again for next floor
		-- i want alotta floors btw :fire:
		-- not just 3
		if floor ~= 10 then
			room:SetAttribute("RoomType", "StairsRoom")
		elseif floor == 10 then
			room:SetAttribute("RoomType", "BossRoom")
		end
	elseif number == cells / 2 then
		-- maybe for a boss or smt
		room:SetAttribute("RoomType", "SpecialRoom")
	elseif (cells - number) <= (minimumChestRooms - totalChestRooms) and totalChestRooms < minimumChestRooms then
		room:SetAttribute("RoomType", "ChestRoom")
		totalChestRooms += 1
	else
		local rng = math.random(1,12)
		if rng == 12 then
			room:SetAttribute("RoomType", "ChestRoom")
			totalChestRooms += 1
		else
			room:SetAttribute("RoomType", "FightRoom")
		end
	end
end

local function addcell(cellnumber, floor)
	local room = Instance.new("Vector3Value")
	room.Name = "Room".. tostring(cellnumber)
	print(room.Name)
	pickRoomType(cellnumber, room, floor)
	room.Parent = script
	if script:FindFirstChild("Room".. tostring(cellnumber-1) ) then
		room.Value = script:FindFirstChild("Room".. tostring(cellnumber-1) ).Value
		local roomcollision = true
		repeat 
			task.wait()
			local roomposition = math.random(1,4)
			if roomposition == 1 then
				room.Value = room.Value+Vector3.new(-1,0,0)
			elseif roomposition == 2 then
				room.Value = room.Value+Vector3.new(0,0,-1)
			elseif roomposition == 3 then
				room.Value = room.Value+Vector3.new(1,0,0)
			else
				room.Value = room.Value+Vector3.new(0,0,1)
			end
			roomcollision = false
			for i,a in ipairs(script:GetChildren()) do
				if room ~= a then
					if a.Value == room.Value then
						roomcollision = true
					end
				end
			end
		until roomcollision == false
	else
		room.Value = middlepos
	end
end

local function setupBattle(room, boss)
	local touchPart = Instance.new("Part")
	touchPart.Size = Vector3.new(40,40,40)
	touchPart.CanCollide = false
	touchPart.Transparency = 1
	touchPart.Anchored = true
	local debounce = false
	touchPart.Touched:Connect(function(hit)
		if hit.Parent:FindFirstChild("Humanoid") then
			local hitPlayer = game.Players:GetPlayerFromCharacter(hit.Parent)

			if debounce == true then return end
			if hitPlayer then
				debounce = true
				touchPart.CanTouch = false
				local enemyList = {}
				if boss then
					local enemy = battleSystem.createEnemy("Karli")
					table.insert(enemyList, enemy)
				else
					local enemyNameList = encounterData.getEnemies(100, "FirePillar")

					for _, enemyName in ipairs(enemyNameList) do
						table.insert(enemyList, battleSystem.createEnemy(enemyName))
					end
				end
				battleEvent:Fire(hitPlayer, {useParty = false, otherParty = enemyList})
				debris:AddItem(touchPart, 10)
			end
		end
	end)

	touchPart.Parent = room
	touchPart.CFrame = room:GetPivot() + Vector3.new(0,3,0)

end

local function pickSpecialRoom(floor)
	if not floor or not specialRooms[floor] then floor = 1 end
	local pickedSpecialRoom = specialRooms[floor][math.random(1, #specialRooms[floor])]
	return pickedSpecialRoom
end

local function spawnDungeon(player, floor)
	if not floor then floor = 1 end
	local startingRoomModel = nil
	local playerParty = partySystem.playerParties[player]
	local playersToTP = {}
	totalChestRooms = 0
	if playerParty then
		for i, v in ipairs(playerParty.members) do
			if v.Character then
				v.Character.HumanoidRootPart.Anchored = true
				table.insert(playersToTP, v)
			end
		end
	else
		if player.Character then
			player.Character.HumanoidRootPart.Anchored = true
			table.insert(playersToTP, player)
		end
	end

	if not workspace:FindFirstChild("DungeonRooms") then 
		local folder = Instance.new("Folder")
		folder.Name = "DungeonRooms"
		folder.Parent = workspace
	end

	print("Despawning old dungeon")
	for i, v in ipairs(workspace.DungeonRooms:GetChildren()) do
		v:Destroy()
	end
	for i, v in ipairs(script:GetChildren()) do
		v:Destroy()
	end
	print("Spawning Dungeon")
	if floor then
		cells = floor * 10
		minimumChestRooms = cells / chestRoomMath
		minimumChestRooms = math.round(minimumChestRooms)
	end
	-- uhmm a number too low would break things so just incase
	if cells <= 9 then cells = 10 end
	-- not letting yall somehow spawn 2 billion rooms
	if cells >= 1000 then cells = 10 end

	for i = 1,cells do
		addcell(i, floor)
	end

	for i,a in ipairs(script:GetChildren()) do
		local roomname = ""
		local roomposition = a.Value
		for h,b in ipairs(script:GetChildren()) do
			if b~=a then
				if b.Value.X == a.Value.X-1 and b.Value.Z == a.Value.Z then
					roomname = roomname.."L"
				end
			end
		end
		for h,b in ipairs(script:GetChildren()) do
			if b~=a then
				if b.Value.X == a.Value.X+1 and b.Value.Z == a.Value.Z then
					roomname = roomname.."R"
				end
			end
		end
		for h,b in ipairs(script:GetChildren()) do
			if b~=a then
				if b.Value.Z == a.Value.Z-1 and b.Value.X == a.Value.X then
					roomname = roomname.."U"
				end
			end
		end
		for h,b in ipairs(script:GetChildren()) do
			if b~=a then
				if b.Value.Z == a.Value.Z+1 and b.Value.X == a.Value.X then
					roomname = roomname.."D"
				end
			end
		end
		local room = nil
		local typeOfRoom = a:GetAttribute("RoomType")
		room = game.ServerStorage.Rooms[roomname]:Clone()
		a:Clone().Parent = room
		if typeOfRoom == "StartingRoom" then startingRoomModel = room 
			local obelisk = game.ServerStorage.Rooms.ObeliskRed:Clone()
			obelisk:PivotTo(room:GetPivot() + Vector3.new(0,1,0))
			obelisk.Parent = room
			local info = TweenInfo.new(20, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1)
			local goal = {Rotation = Vector3.new(0,360,0)}
			local tweeniest = tweenService:Create(obelisk,info, goal)
			tweeniest:Play()
		end
		room.Parent = workspace.DungeonRooms
		room:PivotTo(CFrame.new(
			(roomposition.X * cellysize) + dungeonSpawnLocation.X, -- brother why does it only work properly when you multiply them both by y but not if you use z or x as youd think it should be
			dungeonSpawnLocation.Y, 
			(roomposition.Z * cellysize) + dungeonSpawnLocation.Z))-- so like why did maor make this use cell y size for the z???
		-- battle setup
		if typeOfRoom == "FightRoom" then
			setupBattle(room, false)
		elseif typeOfRoom == "StairsRoom" then -- more like teleporter now
			local obelisk = game.ServerStorage.Rooms.ObeliskBlue:Clone()
			obelisk:PivotTo(room:GetPivot() + Vector3.new(0,1,0))
			local info = TweenInfo.new(20, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1)
			local goal = {Rotation = Vector3.new(0,360,0)}
			local tweeniest = tweenService:Create(obelisk,info, goal)
			tweeniest:Play()
			obelisk.Touched:Connect(function(hit)
				local plr = game.Players:GetPlayerFromCharacter(hit.Parent)
				if plr then
					spawnDungeon(plr, floor + 1)
					obelisk:Destroy()
				end
			end)
			obelisk.Parent = room
		elseif typeOfRoom == "ChestRoom" then
			spawnChest(room, floor, "BasaltChest")
		elseif typeOfRoom == "BossRoom" then
			setupBattle(room, true)
			local obelisk = game.ServerStorage.Rooms.ObeliskBlue:Clone()
			obelisk:PivotTo(room:GetPivot() + Vector3.new(0,3,0))
			obelisk.Touched:Connect(function(hit)
				local plr = game.Players:GetPlayerFromCharacter(hit.Parent)
				if plr then
					spawnDungeon(plr, floor + 1)
				end
			end)
			obelisk.Parent = room
		elseif typeOfRoom == "SpecialRoom" then -- spawn special room models
			local pickedRoom = pickSpecialRoom(floor)
			local setup = specialRoomSetups[pickedRoom]
			if not setup.noModel then -- use no model if you dont want the model to spawn idk
				local model = game.ServerStorage.Rooms[pickedRoom]:Clone()
				local target = (room:GetPivot() + setup.pivot).Position
				model:PivotTo(CFrame.new(target) * model:GetPivot().Rotation)
				model.Parent = room
			end
			if setup and setup.func then setup.func(room, floor, setup.arg) end -- runs the function named the same as in the setup
		end
	end
	local tp = startingRoomModel:GetPivot()
	for i, v in pairs(playersToTP) do 
		v.Character.HumanoidRootPart.Anchored = false 
		v.Character:PivotTo(tp + Vector3.new(0,3,0))
		local slotData = require(v.Character:FindFirstChild("InstanceData"))
		slotData.InCombat = true
		updateUI:FireClient(v, slotData)
	end
end

-- made this into a function idk 
-- so i can do another floor without re calling the event
event.Event:Connect(function(player, floor)
	if not floor then warn("event didnt receive floor number") end
	spawnDungeon(player, floor)
end)
