local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local VariableModule = require(ServerStorage.MainModules.VariableModule)
local ProductsModule = require(VariableModule.ProductsModule)
local PassModule = require(VariableModule.PassModule)
local BaseModule = require(VariableModule.BaseModule)
local CharacterModels = ReplicatedStorage.Characters
local FormatModule = require(VariableModule.FormatModule)
local FormatModule = require(VariableModule.FormatModule)
local ProductFunctions = {}
local SpawnModule = require(VariableModule.SpawnModule)
local Mutations = require(VariableModule.MutationsModule)
local RebirthModule = require(VariableModule.RebirthModule)
local CharacterModule = require(VariableModule.CharacterModule)

local function GetDragonQuantityLabel(ProductData)
	for _, Descendant in ipairs(game.Workspace:GetDescendants()) do
		if Descendant:IsA("TextLabel") then
			if Descendant.Text:find("/"..tostring(ProductData.TotalQuantity).." LEFT", 1, true) then
				return Descendant
			end
		end
	end
end

local function SyncDragonQuantity(ProductData)
	local QuantityLabel = GetDragonQuantityLabel(ProductData)
	if QuantityLabel then
		local Quantity = tonumber(string.match(QuantityLabel.Text, "(%d+)/"..tostring(ProductData.TotalQuantity)))
		if Quantity then
			ProductData.QuantityAvailable = Quantity
		end
	end
end

local function UpdateDragonQuantityLabel(ProductData)
	local QuantityLabel = GetDragonQuantityLabel(ProductData)
	if QuantityLabel then
		QuantityLabel.Text = "ONLY "..tostring(ProductData.QuantityAvailable).."/"..tostring(ProductData.TotalQuantity).." LEFT"
	end
end

local function TakeDragonQuantity(ProductData)
	SyncDragonQuantity(ProductData)
	if ProductData.QuantityAvailable <= 0 then
		return false
	end
	ProductData.QuantityAvailable -= 1
	UpdateDragonQuantityLabel(ProductData)
	return true
end

game.Players.PlayerAdded:Connect(function(Player)

	local PassFolder = Instance.new("Folder")
	PassFolder.Name = "PassFolder"
	PassFolder.Parent = Player
	for i, Pass in pairs(PassModule) do
		local PassValue = Instance.new("BoolValue")
		PassValue.Name = i
		PassValue.Parent = PassFolder

		if MarketplaceService:UserOwnsGamePassAsync(Player.UserId, Pass) then
			PassValue.Value = true
		end
	end
end)

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(Player, ID, WasPurchased)
	if WasPurchased == true then
		for PassName, PassID in pairs(PassModule) do
			if PassID == ID then
				Player:WaitForChild("PassFolder"):WaitForChild(PassName).Value = true
			end
		end
	end
end)

for ProductName, ProductData in pairs(ProductsModule) do


	ProductFunctions[ProductData.ID] = function(Reciept, Player)
		local Character = Player.Character or Player.CharacterAdded:Wait()
		local PlayerData = require(Player:WaitForChild("PlayerData"))

		if ProductName == "RandomCharacter" then
			local ChosenChar = ""
			while task.wait() do
				local ChosenCharModel = CharacterModels:GetChildren()[math.random(1, #CharacterModels:GetChildren())]
				ChosenChar = ChosenCharModel.Name

				if CharacterModule[ChosenChar] then
					break
				end
			end

			local Tool =BaseModule.CreateTool(CharacterModels[ChosenChar]:Clone(), "Normal",1)
			Tool.Parent = Player.Backpack
			local ToolData = {}
			ToolData.CharacterTool = true
			ToolData.CharacterName = Tool:GetAttribute("Character")
			ToolData.Mutation = Tool:GetAttribute("Mutation")
			ToolData.Level = Tool:GetAttribute("Level")
			table.insert(PlayerData.Tools, ToolData)
		end

		if ProductName == "Jump10" then
			PlayerData.Leaderstats["Jump Power"] += 10
			VariableModule.Events.UpdateSpeed:FireClient(Player, PlayerData.Leaderstats["Jump Power"], PlayerData.Rebirths)
			VariableModule.Events.UpdateRebirth:FireClient(Player, PlayerData.Leaderstats["Jump Power"], PlayerData.Rebirths, PlayerData.Multiplier)
			VariableModule.Events.Popup:FireClient(Player, "+10 Jump Power", false, Color3.fromRGB(85, 255, 0))
		end

		if ProductName == "Cash1" or ProductName == "Cash2" or ProductName == "Cash3" or ProductName == "Cash4" then
			PlayerData.Leaderstats.Cash += ProductData.Cash
			VariableModule.Events.Popup:FireClient(Player, "+$"..FormatModule.Abbreviate(ProductData.Cash), false, Color3.fromRGB(85, 255, 0))
			VariableModule.Events.UpdateCash:FireClient(Player, FormatModule.Abbreviate(PlayerData.Leaderstats.Cash))
		end

		if ProductName == "StarterPack" then

			local Tool =BaseModule.CreateTool(CharacterModels[ProductData.Character]:Clone(), "Normal",1)
			Tool.Parent = Player.Backpack
			local ToolData = {}
			ToolData.CharacterTool = true
			ToolData.CharacterName = Tool:GetAttribute("Character")
			ToolData.Mutation = Tool:GetAttribute("Mutation")
			ToolData.Level = Tool:GetAttribute("Level")
			table.insert(PlayerData.Tools, ToolData)
			local Tool2 =BaseModule.CreateTool(CharacterModels[ProductData.Character2]:Clone(), "Normal",1)
			Tool2.Parent = Player.Backpack
			local ToolData2 = {}
			ToolData2.CharacterTool = true
			ToolData2.CharacterName = Tool2:GetAttribute("Character")
			ToolData2.Mutation = Tool2:GetAttribute("Mutation")
			ToolData2.Level = Tool2:GetAttribute("Level")
			table.insert(PlayerData.Tools, ToolData2)

			PlayerData.Leaderstats.Cash += ProductData.Cash

			VariableModule.Events.Popup:FireClient(Player, "+$"..FormatModule.Abbreviate(ProductData.Cash), false, Color3.fromRGB(85, 255, 0))
			VariableModule.Events.UpdateCash:FireClient(Player, FormatModule.Abbreviate(PlayerData.Leaderstats.Cash))
			BaseModule.IndexCharacter(Player, ProductData.Character, "Normal")
			VariableModule.Events.IndexCharacter:FireClient(Player, PlayerData.CharactersIndexed)
		end

		if ProductName == "DragonCannelloni" then
			if not TakeDragonQuantity(ProductData) then
				VariableModule.Events.Popup:FireClient(Player, "Sold out", false, Color3.fromRGB(255, 0, 0))
				return false
			end
			local Tool = BaseModule.CreateTool(CharacterModels[ProductData.Character]:Clone(), ProductData.Mutation)
			Tool.Parent = Player.Backpack
			local ToolData = {}
			ToolData.CharacterTool = true
			ToolData.CharacterName = Tool:GetAttribute("Character")
			ToolData.Mutation = Tool:GetAttribute("Mutation")
			ToolData.Level = Tool:GetAttribute("Level")
			table.insert(PlayerData.Tools, ToolData)
			BaseModule.IndexCharacter(Player, ProductData.Character, ProductData.Mutation)
			VariableModule.Events.IndexCharacter:FireClient(Player, PlayerData.CharactersIndexed)
		end

		if ProductName == "Steal" then
			if Player:GetAttribute("StealName") and Player:GetAttribute("StealMutation") then

				local StealN = Player:GetAttribute("StealName")
				local StealM = Player:GetAttribute("StealMutation")
				local CharacterModel = CharacterModels[StealN]:Clone()

				local Highlight = Instance.new("Highlight")
				Highlight.DepthMode = Enum.HighlightDepthMode.Occluded
				Highlight.Enabled = false
				Highlight.FillTransparency = .5
				Highlight.Name = "MutationHighlight"
				Highlight.Parent = CharacterModel

				if StealM ~= "Normal" then

					Highlight.Enabled = true
					Highlight.FillTransparency = .7
					if typeof(Mutations[StealM].Color) == "ColorSequence" then
						Highlight.FillColor = Mutations[StealM].Color.Keypoints[1].Value
						Highlight.OutlineColor = Mutations[StealM].Color.Keypoints[1].Value
						for _, Descendant in ipairs(CharacterModel:GetDescendants()) do
							if Descendant:IsA("BasePart") then
								local OriginalColour = Descendant.Color
								Descendant.Color = Color3.new(
									OriginalColour.R * Mutations[StealM].Color.Keypoints[1].Value.R,
									OriginalColour.G * Mutations[StealM].Color.Keypoints[1].Value.G,
									OriginalColour.B * Mutations[StealM].Color.Keypoints[1].Value.B
								)
							end
						end
					else
						Highlight.FillColor = Mutations[StealM].Color
						Highlight.OutlineColor = Mutations[StealM].Color
						for _, Descendant in ipairs(CharacterModel:GetDescendants()) do
							if Descendant:IsA("BasePart") then
								local OriginalColour = Descendant.Color
								Descendant.Color = Color3.new(
									OriginalColour.R * Mutations[StealM].Color.R,
									OriginalColour.G * Mutations[StealM].Color.G,
									OriginalColour.B * Mutations[StealM].Color.B
								)
							end
						end

					end
				end


				local Tool = BaseModule.CreateTool(CharacterModel, StealM)
				Tool.Parent = Player.Backpack
				local ToolData = {}
				ToolData.CharacterTool = true
				ToolData.CharacterName = Tool:GetAttribute("Character")
				ToolData.Mutation = Tool:GetAttribute("Mutation")
				table.insert(PlayerData.Tools, ToolData)
			end		
		end

		return true
	end
end

local function ProcessReceipt(ReceiptInfo)
	local UserId = ReceiptInfo.PlayerId
	local ProductId = ReceiptInfo.ProductId

	local Player = game.Players:GetPlayerByUserId(UserId)
	if Player then

		local Handler = ProductFunctions[ProductId]
		if Handler then
			local Result = Handler(ReceiptInfo, Player)
			if Result then
				VariableModule.Events.Popup:FireClient(Player, "Purchase successful", "Purchase")
				return Enum.ProductPurchaseDecision.PurchaseGranted
			end
		end
	end

	return Enum.ProductPurchaseDecision.NotProcessedYet
end
MarketplaceService.ProcessReceipt = ProcessReceipt