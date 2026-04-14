local ServerStorage = game.ServerStorage
local ReplicatedStorage = game.ReplicatedStorage
local VariableModule = require(ServerStorage.MainModules.VariableModule)
local DataModule = require(VariableModule.DataModule)
local BaseModule = require(VariableModule.BaseModule)
local SpawnModule = require(VariableModule.SpawnModule)
local FormatModule = require(VariableModule.FormatModule)
local CarryModule = require(VariableModule.CarryModule)
local RebirthModule = require(VariableModule.RebirthModule)
local PassModule = require(VariableModule.PassModule)


local MPS = game:GetService("MarketplaceService")
local Rarities = require(VariableModule.RaritiesModule)

local PhysicsService = game:GetService("PhysicsService")
PhysicsService:RegisterCollisionGroup("Players")
PhysicsService:RegisterCollisionGroup("Characters")
PhysicsService:CollisionGroupSetCollidable("Players", "Characters", false)
PhysicsService:CollisionGroupSetCollidable("Characters", "Characters", false)
local RagdollModule = require(VariableModule.MainModules.RagdollModule)


local BasePartsFolder = Instance.new("Folder")
BasePartsFolder.Name = "BasePartsFolder"
BasePartsFolder.Parent = game.ReplicatedStorage

for i, Base in pairs(game.Workspace.Bases:GetChildren()) do
	local BPFolder = Instance.new("Folder")
	BPFolder.Name = Base.Name
	BPFolder.Parent = BasePartsFolder
end


BaseModule.ResetAllBases()

local SpawnedFolder = Instance.new("Folder")
SpawnedFolder.Name = "SpawnedFolder"
SpawnedFolder.Parent = game.Workspace

local HoldingFolder = Instance.new("Folder")
HoldingFolder.Name = "Holding"
HoldingFolder.Parent = game.Workspace

local SpawnTimers=  Instance.new("Folder")
SpawnTimers.Name = "SpawnTimers"
SpawnTimers.Parent = game.ReplicatedStorage
for RarityName, Rarity in pairs(Rarities) do
	local RarityFolder = Instance.new("Folder")
	RarityFolder.Name = RarityName
	RarityFolder.Parent = SpawnedFolder
	
	if Rarity.SpawnTimer then
		local SpawnValue = Instance.new("IntValue")
		SpawnValue.Name = RarityName
		SpawnValue.Value = Rarity.SpawnTimer
		SpawnValue.Parent = SpawnTimers
	end
end

local OtherSpawnsFolder = Instance.new("Folder")
OtherSpawnsFolder.Name = "Other"
OtherSpawnsFolder.Parent = SpawnedFolder

game.Players.PlayerAdded:Connect(function(Player)

	Player:SetAttribute("Music",true)
	Player:SetAttribute("Flinging", false)
	Player:SetAttribute("SlowSpeed", false)
	Player:SetAttribute("Holding", 0)
	Player:SetAttribute("Hitting", false)
	local Leaderstats = Instance.new("Folder")
	Leaderstats.Name = "leaderstats"

	DataModule.LoadData(Player) -- DONE
	BaseModule.AssignBase(Player) -- Doing

	local PlayerHoldingFolder = Instance.new("Folder")
	PlayerHoldingFolder.Name = Player.Name
	PlayerHoldingFolder.Parent = HoldingFolder

	if Player:FindFirstChild("PlayerData") then
		local PlayerData= require(Player.PlayerData)


		for StatName, Value in pairs(PlayerData.Leaderstats) do
			local StatValue = Instance.new("StringValue")
			StatValue.Name = StatName
			StatValue.Parent = Leaderstats

			task.spawn(function()
				while task.wait() do
					if StatName ~= "Time Played" then
						StatValue.Value = FormatModule.Abbreviate(PlayerData.Leaderstats[StatValue.Name])
					else
						StatValue.Value = FormatModule.ConvertToHMS(PlayerData.Leaderstats[StatValue.Name])
					end
				end
			end)
		end
		VariableModule.Events.UpdateSpeed:FireClient(Player, PlayerData.Leaderstats["Jump Power"], PlayerData.Rebirths)
		VariableModule.Events.UpdateRebirth:FireClient(Player, PlayerData.Leaderstats["Jump Power"], PlayerData.Rebirths, PlayerData.Multiplier)
		VariableModule.Events.UpdateCash:FireClient(Player, FormatModule.Abbreviate(PlayerData.Leaderstats.Cash))
	end

	Leaderstats.Parent = Player

	local PlayerData = require(Player:WaitForChild("PlayerData"))
	VariableModule.Events.UpdateRebirth:FireClient(Player, PlayerData.Leaderstats["Jump Power"], PlayerData.Rebirths, PlayerData.Multiplier)

	Player.CharacterAdded:Connect(function(PlayerCharacter)

		for i, Base in pairs(game.Workspace.Bases:GetChildren()) do
			if Base:GetAttribute("OwnerId") == Player.UserId then
				PlayerCharacter:PivotTo(Base.SpawnPart.CFrame)
			end
		end

		Player:SetAttribute("Holding", 0)
		for i, HoldingChar in pairs(game.Workspace:WaitForChild("SpawnedFolder"):GetDescendants()) do
			if HoldingChar:GetAttribute("Owner") and HoldingChar:IsA("Model") then
				if HoldingChar:GetAttribute("Owner") == Player.UserId then
					HoldingChar:Destroy()
				end
			end
		end
		for i, HoldingChar in pairs(game.Workspace:WaitForChild("Holding"):GetDescendants()) do
			if HoldingChar:GetAttribute("Owner") and HoldingChar:IsA("Model") then
				if HoldingChar:GetAttribute("Owner") == Player.UserId then
					HoldingChar:Destroy()
				end
			end
		end
	end)
	local PlayerCharacter = Player.Character or Player.CharacterAdded:Wait()

	for i, Base in pairs(game.Workspace.Bases:GetChildren()) do
		if Base:GetAttribute("OwnerId") == Player.UserId then
			PlayerCharacter:PivotTo(Base.SpawnPart.CFrame)
		end
	end
	VariableModule.Events.UpdateRebirth:FireClient(Player, PlayerData.Leaderstats["Jump Power"], PlayerData.Rebirths, PlayerData.Multiplier)
	task.spawn(function()
		while task.wait(1) do
			PlayerData.Leaderstats["Time Played"] += 1
		end
	end)
end)

game.Players.PlayerRemoving:Connect(function(Player)

	DataModule.SaveData(Player)

	for i, Base in pairs(game.Workspace.Bases:GetChildren()) do
		if Base:GetAttribute("OwnerId") == Player.UserId then
			BaseModule.ResetSingleBase(Base)
		end
	end



end)

for i, VIPPart in pairs(game.Workspace.Map.VipParts:GetChildren()) do
	VIPPart.Touched:Connect(function(Hit)
		local Player = game.Players:GetPlayerFromCharacter(Hit.Parent)

		if Player then
			if Player.PassFolder.VIP.Value == false then
				MPS:PromptGamePassPurchase(Player, PassModule["VIP"])
			end
		end
	end)
end
game:BindToClose(function()
	
	for i, Player in pairs(game.Players:GetPlayers()) do
		task.spawn(function()
			if not game:GetService("RunService"):IsStudio() and #game.Players:GetPlayers() > 1 then
			DataModule.SaveData(Player)
			
end
		end)
	end


end)




game.Workspace.SafeZone.Touched:Connect(function(Hit)

	local Player = game.Players:GetPlayerFromCharacter(Hit.Parent)

	if Player then
		if Player:GetAttribute("Holding") >=1  then
			local PlayerData = require(Player.PlayerData)
			for i, CharacterModel in pairs(HoldingFolder:WaitForChild(Player.Name):GetChildren()) do
				if CharacterModel:GetAttribute("Owner") and CharacterModel:GetAttribute("Owner") == Player.UserId and CharacterModel:IsA("Model") then
					local CCharModel = CharacterModel:Clone()
					CCharModel:ScaleTo(0.5)
					BaseModule.AddCharacterToCollisionGroup(CCharModel, "Characters")
					local Tool = BaseModule.CreateTool(CCharModel, CCharModel:GetAttribute("Mutation"),1)
					local ToolData = {}
					ToolData.CharacterTool = true
					ToolData.CharacterName = Tool:GetAttribute("Character")
					ToolData.Mutation = Tool:GetAttribute("Mutation")

					table.insert(PlayerData.Tools, ToolData)
					Tool.Parent = Player.Backpack
					BaseModule.IndexCharacter(Player, CharacterModel.Name, CCharModel:GetAttribute("Mutation"))
					VariableModule.Events.IndexCharacter:FireClient(Player, PlayerData.CharactersIndexed)
					if Hit.Parent:FindFirstChild("Humanoid") then
						Hit.Parent.Humanoid:EquipTool(Tool)
					end
					CharacterModel:Destroy()

				end
			end

			Player:SetAttribute("Holding", 0)
		end		
	end
end)

VariableModule.Events.MuteMusic.OnServerEvent:Connect(function(Player)

	if Player:GetAttribute("Music") == true then
		Player:SetAttribute("Music", false)
	else
		Player:SetAttribute("Music", true)
	end
end)

VariableModule.Events.UpgradeSpeed.OnServerEvent:Connect(function(Player, Speed)
	local PlayerData = require(Player.PlayerData)
	local Cost = BaseModule.CalculateNextJumpUpgrade(PlayerData.Leaderstats["Jump Power"], Speed)

	if PlayerData.Leaderstats.Cash >= Cost then

		PlayerData.Leaderstats.Cash -= Cost
		PlayerData.Leaderstats["Jump Power"] += Speed
	else
		VariableModule.Events.Popup:FireClient(Player, "Not enough money", false, Color3.fromRGB(255, 0, 0))
	end

	VariableModule.Events.UpdateSpeed:FireClient(Player, PlayerData.Leaderstats["Jump Power"], PlayerData.Rebirths)
end)

VariableModule.Events.SlowDown.OnServerEvent:Connect(function(Player)
	if Player:GetAttribute("SlowSpeed") == true then

		Player:SetAttribute("SlowSpeed",false)
	else
		VariableModule.Events.Popup:FireClient(Player, "Jump power dropped to 8", false, Color3.fromRGB(255, 255, 255))
		Player:SetAttribute("SlowSpeed",true)
	end
end)
VariableModule.Events.UpgradeBase.OnServerEvent:Connect(function(Player,Base)
	BaseModule.UpgradeBase(Player,Base)
end)

VariableModule.Events.TP.OnServerEvent:Connect(function(Player, Location)
	local Character = Player.Character or Player.CharacterAdded:Wait()
	if Location == "Shops" then
		Character:PivotTo(game.Workspace.ShopTeleport.CFrame)
	else
		for i, Base in pairs(game.Workspace.Bases:GetChildren()) do
			if Base:GetAttribute("OwnerId") == Player.UserId then
				Character:PivotTo(Base.SpawnPart.CFrame)
			end
		end
	end
end)
VariableModule.Events.DropCharacter.OnServerEvent:Connect(function(Player)
	BaseModule.DropCharacter(Player)
end)
VariableModule.Events.RequestSpeed.OnServerEvent:Connect(function(Player)
	local PlayerData = require(Player.PlayerData)
	VariableModule.Events.UpdateSpeed:FireClient(Player, PlayerData.Leaderstats["Jump Power"], PlayerData.Rebirths)
end)



VariableModule.Events.RequestRebirth.OnServerEvent:Connect(function(Player)
	local PlayerData = require(Player.PlayerData)
	VariableModule.Events.UpdateRebirth:FireClient(Player, PlayerData.Leaderstats["Jump Power"], PlayerData.Rebirths, PlayerData.Multiplier)
end)

VariableModule.Events.Rebirth.OnServerEvent:Connect(function(Player)
	local PlayerData = require(Player.PlayerData)

	if RebirthModule[PlayerData.Rebirths +1] then
		if PlayerData.Leaderstats["Jump Power"] >= RebirthModule[PlayerData.Rebirths +1].JumpRequired then
--[[
			for i, Base in pairs(game.Workspace.Bases:GetChildren()) do
				if Base:GetAttribute("OwnerId") == Player.UserId then
					if RebirthModule[PlayerData.Rebirths +1].Rewards.Slots then
						if RebirthModule[PlayerData.Rebirths +1].Rewards.Slots>0 then
							for i = 1, RebirthModule[PlayerData.Rebirths +1].Rewards.Slots do
								if game.ReplicatedStorage:WaitForChild("BasePartsFolder")[Base.Name]:FindFirstChild("Slot"..tostring(PlayerData.SlotsOwned+1)) then
									PlayerData.SlotsOwned += 1
									game.ReplicatedStorage:WaitForChild("BasePartsFolder")[Base.Name]["Slot"..tostring(PlayerData.SlotsOwned)].Parent = Base.Slots

									if (PlayerData.SlotsOwned-1) % 10 == 0 then
										PlayerData.Floors += 1
										game.ReplicatedStorage:WaitForChild("BasePartsFolder")[Base.Name]["Floor"..tostring(PlayerData.Floors)].Parent = Base.Floors
									end
								end



							end
						end
					end
				end
			end
--]]
			PlayerData.Leaderstats["Jump Power"] = 8
			
			PlayerData.Multiplier +=RebirthModule [PlayerData.Rebirths +1].Multiplier
			PlayerData.Rebirths += 1
			VariableModule.Events.Popup:FireClient(Player, "Rebirthed", false, Color3.fromRGB(255, 255, 255))
			VariableModule.Events.UpdateSpeed:FireClient(Player, PlayerData.Leaderstats["Jump Power"], PlayerData.Rebirths)
			VariableModule.Events.UpdateRebirth:FireClient(Player, PlayerData.Leaderstats["Jump Power"], PlayerData.Rebirths, PlayerData.Multiplier)
		else
			VariableModule.Events.UpdateRebirth:FireClient(Player, PlayerData.Leaderstats["Jump Power"], PlayerData.Rebirths, PlayerData.Multiplier)
			VariableModule.Events.Popup:FireClient(Player, "Not enough cash", false, Color3.fromRGB(255, 0, 0))
		end
	else
		VariableModule.Events.Popup:FireClient(Player, "MAX Rebirth", false, Color3.fromRGB(255, 0, 0))
	end
end)




task.spawn(function()
	while task.wait() do
		for i, RarityFolder in pairs(SpawnedFolder:GetChildren()) do
			if Rarities[RarityFolder.Name] then
				if not Rarities[RarityFolder.Name].SpawnTimer then
					if #RarityFolder:GetChildren() < Rarities[RarityFolder.Name].MaxSpawned then
						SpawnModule.SpawnRarity(RarityFolder.Name)
					end
				end
			end
		end
	end
end)


task.spawn(function()
	for i, AreaSpawnFolder in pairs(game.Workspace.Map.AreaSpawns:GetChildren()) do
		task.spawn(function()
			while task.wait() do
				task.wait(math.random(6,10))
				SpawnModule.SpawnDisaster(AreaSpawnFolder)
				
			end
			
		end)
	end
end)
