local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local ESPEnabled = false
local AimEnabled = false
local CurrentIndex = 1
local CurrentTarget = nil
local AimConnection = nil

-- GUI
local Gui = Instance.new("ScreenGui")
Gui.Name = "[🐢UPD] Zoo or OOF🎯"
Gui.ResetOnSpawn = false
Gui.Parent = Player.PlayerGui

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 250, 0, 220) -- Increased size to fit the new button
Main.Position = UDim2.new(0, 20, 0.5, -110)
Main.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Parent = Gui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 12)
Corner.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(0.8, 0, 0, 35)
Title.BackgroundTransparency = 1
Title.Text = "[🐢UPD] Zoo or OOF🎯 ESP"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextScaled = true
Title.Parent = Main

-- Close Button (X)
local CloseButton = Instance.new("TextButton")
CloseButton.Size = UDim2.new(0, 30, 0, 30)
CloseButton.Position = UDim2.new(1, -35, 0, 5)
CloseButton.Text = "X"
CloseButton.TextColor3 = Color3.fromRGB(255, 85, 85)
CloseButton.BackgroundTransparency = 1
CloseButton.TextScaled = true
CloseButton.Font = Enum.Font.SourceSansBold
CloseButton.Parent = Main

local ESPButton = Instance.new("TextButton")
ESPButton.Size = UDim2.new(0.9, 0, 0, 35)
ESPButton.Position = UDim2.new(0.05, 0, 0, 45)
ESPButton.Text = "ESP: OFF"
ESPButton.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
ESPButton.TextColor3 = Color3.new(1, 1, 1)
ESPButton.Parent = Main

local TargetButton = Instance.new("TextButton")
TargetButton.Size = UDim2.new(0.9, 0, 0, 35)
TargetButton.Position = UDim2.new(0.05, 0, 0, 85)
TargetButton.Text = "Next Target"
TargetButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
TargetButton.TextColor3 = Color3.new(1, 1, 1)
TargetButton.Parent = Main

local AimButton = Instance.new("TextButton")
AimButton.Size = UDim2.new(0.9, 0, 0, 35)
AimButton.Position = UDim2.new(0.05, 0, 0, 125)
AimButton.Text = "Aimbot: OFF"
AimButton.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
AimButton.TextColor3 = Color3.new(1, 1, 1)
AimButton.Parent = Main

-- New Teleport Button
local TPButton = Instance.new("TextButton")
TPButton.Size = UDim2.new(0.9, 0, 0, 35)
TPButton.Position = UDim2.new(0.05, 0, 0, 165)
TPButton.Text = "Teleport to Target"
TPButton.BackgroundColor3 = Color3.fromRGB(140, 60, 180)
TPButton.TextColor3 = Color3.new(1, 1, 1)
TPButton.Parent = Main

-- Function to find all available models on the map
local function GetAvailableModels()
	local Models = {}
	for _, obj in ipairs(Workspace:GetChildren()) do
		-- Check that it is a model, has a HumanoidRootPart, and is not the local player
		if obj:IsA("Model") and obj:FindFirstChild("HumanoidRootPart") and obj ~= Player.Character then
			table.insert(Models, obj)
		end
	end
	return Models
end

local function CreateESP(model)
	local root = model:FindFirstChild("HumanoidRootPart")
	if not root then return end
	if root:FindFirstChild("BoxESP") then return end

	local Billboard = Instance.new("BillboardGui")
	Billboard.Name = "BoxESP"
	Billboard.Size = UDim2.new(4, 0, 5, 0)
	Billboard.AlwaysOnTop = true
	Billboard.Adornee = root

	local Frame = Instance.new("Frame")
	Frame.Size = UDim2.new(1, 0, 1, 0)
	Frame.BackgroundTransparency = 1
	Frame.Parent = Billboard

	local Stroke = Instance.new("UIStroke")
	Stroke.Color = Color3.fromRGB(255, 0, 0)
	Stroke.Thickness = 2
	Stroke.Parent = Frame

	Billboard.Parent = root
end

local function RemoveESP()
	for _, v in ipairs(Workspace:GetDescendants()) do
		if v.Name == "BoxESP" then
			v:Destroy()
		end
	end
end

-- Close Menu Logic
CloseButton.MouseButton1Click:Connect(function()
	Gui:Destroy() -- Completely removes the menu from the screen
end)

ESPButton.MouseButton1Click:Connect(function()
	ESPEnabled = not ESPEnabled
	if ESPEnabled then
		ESPButton.Text = "ESP: ON"
		ESPButton.BackgroundColor3 = Color3.fromRGB(40, 180, 40)
		for _, obj in ipairs(GetAvailableModels()) do
			CreateESP(obj)
		end
	else
		ESPButton.Text = "ESP: OFF"
		ESPButton.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
		RemoveESP()
	end
end)

TargetButton.MouseButton1Click:Connect(function()
	local Models = GetAvailableModels()
	if #Models == 0 then return end

	if CurrentIndex > #Models then
		CurrentIndex = 1
	end

	CurrentTarget = Models[CurrentIndex]
	TargetButton.Text = "Target: " .. CurrentTarget.Name
	CurrentIndex += 1
end)

AimButton.MouseButton1Click:Connect(function()
	AimEnabled = not AimEnabled
	if AimEnabled then
		AimButton.Text = "Aimbot: ON"
		AimButton.BackgroundColor3 = Color3.fromRGB(40, 180, 40)

		AimConnection = RunService.RenderStepped:Connect(function()
			if CurrentTarget and CurrentTarget:FindFirstChild("HumanoidRootPart") then
				local Root = CurrentTarget.HumanoidRootPart
				Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, Root.Position)
			else
				TargetButton.Text = "Next Target"
				CurrentTarget = nil
			end
		end)
	else
		AimButton.Text = "Aimbot: OFF"
		AimButton.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
		if AimConnection then
			AimConnection:Disconnect()
			AimConnection = nil
		end
	end
end)

-- Teleportation Logic
TPButton.MouseButton1Click:Connect(function()
	local MyCharacter = Player.Character
	local MyRoot = MyCharacter and MyCharacter:FindFirstChild("HumanoidRootPart")
	
	if not MyRoot then return end -- If our character is dead, do nothing

	local Models = GetAvailableModels()
	if #Models == 0 then return end

	-- If no target is selected, choose a random model from the list
	if not CurrentTarget or not CurrentTarget:FindFirstChild("HumanoidRootPart") then
		local RandomModel = Models[math.random(1, #Models)]
		CurrentTarget = RandomModel
		TargetButton.Text = "Target: " .. CurrentTarget.Name
	end

	-- Teleport our character slightly above the target (to avoid getting stuck in textures)
	local TargetRoot = CurrentTarget:FindFirstChild("HumanoidRootPart")
	if TargetRoot then
		MyRoot.CFrame = TargetRoot.CFrame + Vector3.new(0, 3, 0)
	end
end)
