local chestData = {}
local rS = game:GetService("ReplicatedStorage")
local itemsData = require(rS.Data.ItemsData)
local ShardTemplate = rS:WaitForChild("Templates"):WaitForChild("EmberShardPickup")
local dataSystem = require(rS.Systems.DataSystem)
local debris = game:GetService("Debris")
local updateUI = rS.Events.UpdateUI


local idToItem = {
	[1] = "Onyx",
	[2] = "Fire Scroll",
	[3] = "Tanzonite",
	[4] = "Black Rock",

}


chestData.Chests = {
	-- fire dungeon chest
	["BasaltChest"] = {
		["Drops"] = {
			[1] =  40,
			[2] =  20,
			[4] =  40,
		},
	},
	["BasaltRelicChest"] = {
		["Drops"] = {
			[1] =  40,
			[2] =  20,
			[4] =  40,
		},
	},
}
function chestData.PickItem(chest)
	local chestTable = chestData.Chests[chest]
	local rng = math.random(1,100)
	local chestDrops = chestTable.Drops
	local weight = 0
	for item, v in pairs(chestDrops) do
		weight = weight + v
		if rng <= weight then
			return idToItem[item]
		end
	end
end

function chestData.SpawnEmberShards(spawnpos, multi)
	if not multi or not spawnpos or multi >= 0 then print("no multi found " .. multi)return end
	local amount = 0

	-- might need balancing lol....
	amount = math.random(5,30) * multi

	local shardDrop = ShardTemplate:Clone()
	shardDrop:SetAttribute("Amount", amount)


	local bgui = Instance.new("BillboardGui")
	bgui.Name = "ShardDisplay"
	bgui.Size = UDim2.new(3, 0, 0.75, 0)
	bgui.Adornee = shardDrop
	bgui.ExtentsOffset = Vector3.new(0, 1.5, 0)
	bgui.AlwaysOnTop = true

	local label = Instance.new("TextLabel")
	label.Parent = bgui
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(1, 0, 1, 0)
	label.Text = tostring(amount) .. " ES"
	label.TextColor3 = Color3.new(1, 0.560784, 0.0235294)
	label.TextScaled = true
	label.TextStrokeTransparency = 0


	bgui.Parent = shardDrop

	local newSize
	local newColor

	if amount < 100 then
		newSize = Vector3.new(0.8, 0.8, 0.8)
		newColor = Color3.fromRGB(255, 141, 10)
	elseif amount < 1000 then
		newSize = Vector3.new(1, 1, 1)
		newColor = Color3.fromRGB(255, 85, 0)
	elseif amount < 5001 then
		newSize = Vector3.new(1.2, 1.2, 1.2)
		newColor = Color3.fromRGB(255, 67, 42)
	else
		newSize = Vector3.new(1.4, 1.4, 1.4)
		newColor = Color3.fromRGB(170, 0, 0)
	end

	shardDrop.Size = newSize
	shardDrop.Color = newColor
	shardDrop:PivotTo(spawnpos * CFrame.new(1, 0, 0))
	shardDrop.Parent = workspace


	local clickDetector = Instance.new("ClickDetector")
	clickDetector.MaxActivationDistance = 10
	clickDetector.Parent = shardDrop

	clickDetector.MouseClick:Connect(function(clickingPlayer)
		local targetData = dataSystem.getData(clickingPlayer)
		if targetData then
			local targetSlot = targetData.LastSlot
			local shardAmount = shardDrop:GetAttribute("Amount")
			targetData.Slots[targetSlot].EmberShards += shardAmount
			updateUI:FireClient(clickingPlayer, "Init", targetData)
			shardDrop:Destroy()
		end
	end)

	debris:AddItem(shardDrop, 120)
end

function chestData.SpawnChest(chest, cFrame, father, multi)
	if not chest or not cFrame or not father then return end -- i had forgotten to add the safeguard here heh
	local item = chestData.PickItem(chest)
	local chest = game.ReplicatedStorage.Templates:FindFirstChild(chest):Clone()
	chest:PivotTo(cFrame)
	chest.Parent = father
	if not chest:FindFirstChild("ClickDetector") then local c = Instance.new("ClickDetector") c.Parent = chest end
	chest.ClickDetector.MouseClick:Connect(function(clicker)
		task.wait(1)
		chest:Destroy()
		itemsData.SpawnItemDrop(item, cFrame)
		chestData.SpawnEmberShards(cFrame, multi)
	end)
end

return chestData

-- why wont the damn clock show a single number atleast a 0 bro and in the dashboard theres 0 time from today too like what do i even do at this point so rn im typing this to see if any damn minutes appear because im going crazy mane i cant have my pc but i cant have the damn codespace either i guess like please bro comeon workkkk i ran so many terminal commands already and and bro please comeon ughhhhhhhhh has it even been a minute yet maybe i type too fast yk this reminds me of that one time my phone lagged so my messages got sent one after the other rral quick and zeteysa went like smt smt my fingers fast typing allat also the clock icon still has NOTHING brother please comeon maybe comments dont count or something idk damn bro