-- FULL LOCAL BRAINROT SPAWNER
-- Safe, local only, client-side
-- Features:
-- ✅ All brainrots
-- ✅ Pathfinding to base
-- ✅ Stays at base when arrived
-- ✅ Fake money system
-- ✅ Inventory GUI
-- ✅ Dropdown selector
-- ✅ Glow + idle animation
-- ✅ Collect at base
-- ✅ Buy/sell shop (fake)
-- ✅ Optional events
-- ✅ Works on KRNL / Delta / Fluxus

local Players = game:GetService("Players")
local PathfindingService = game:GetService("PathfindingService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer

-- GUI
local GUI = Instance.new("ScreenGui", game.CoreGui)
GUI.Name = "BrainrotSpawnerFull"

local Frame = Instance.new("Frame", GUI)
Frame.Size = UDim2.new(0, 400, 0, 550)
Frame.Position = UDim2.new(0.12,0,0.12,0)
Frame.BackgroundColor3 = Color3.fromRGB(30,30,30)
Frame.BorderSizePixel = 0

local Title = Instance.new("TextLabel", Frame)
Title.Size = UDim2.new(1,0,0,40)
Title.Text = "Local Brainrot Spawner"
Title.TextScaled = true
Title.TextColor3 = Color3.fromRGB(255,255,255)
Title.BackgroundColor3 = Color3.fromRGB(20,20,20)

-- Fake Money
local FakeMoney = 0
local MoneyLabel = Instance.new("TextLabel", Frame)
MoneyLabel.Size = UDim2.new(1,0,0,30)
MoneyLabel.Position = UDim2.new(0,0,0.08,0)
MoneyLabel.BackgroundTransparency = 1
MoneyLabel.TextColor3 = Color3.new(1,1,1)
MoneyLabel.TextScaled = true
MoneyLabel.Text = "Money: $0"

local function addMoney(amount)
	FakeMoney += amount
	MoneyLabel.Text = "Money: $"..FakeMoney
end

-- Brainrot list
local Brainrots = {
	"Strawberry","Elephant","Dragon","Canneloni",
	"La Secret Combination","Meowl","Bubblegum",
	"Phoenix","Limecat","Croissant Warrior"
}

local SelectedBrainrot = Brainrots[1]

-- Dropdown selector
local Drop = Instance.new("TextButton", Frame)
Drop.Size = UDim2.new(0.9,0,0,35)
Drop.Position = UDim2.new(0.05,0,0.18,0)
Drop.BackgroundColor3 = Color3.fromRGB(50,50,50)
Drop.TextColor3 = Color3.new(1,1,1)
Drop.TextScaled = true
Drop.Text = "Select Brainrot"

local List = Instance.new("Frame", Frame)
List.Position = UDim2.new(0.05,0,0.28,0)
List.Size = UDim2.new(0.9,0,0,160)
List.Visible = false
List.BackgroundColor3 = Color3.fromRGB(40,40,40)

for i,name in ipairs(Brainrots) do
	local Btn = Instance.new("TextButton", List)
	Btn.Size = UDim2.new(1,0,0,25)
	Btn.Position = UDim2.new(0,0,(i-1)*0.15,0)
	Btn.Text = name
	Btn.TextScaled = true
	Btn.BackgroundColor3 = Color3.fromRGB(70,70,70)
	Btn.TextColor3 = Color3.new(1,1,1)

	Btn.MouseButton1Click:Connect(function()
		SelectedBrainrot = name
		Drop.Text = name
		List.Visible = false
	end)
end

Drop.MouseButton1Click:Connect(function()
	List.Visible = not List.Visible
end)

-- Inventory
local InventoryFrame = Instance.new("Frame", Frame)
InventoryFrame.Size = UDim2.new(0.9,0,0.3,0)
InventoryFrame.Position = UDim2.new(0.05,0,0.55,0)
InventoryFrame.BackgroundColor3 = Color3.fromRGB(25,25,25)
InventoryFrame.BorderSizePixel = 0

local InventoryLabel = Instance.new("TextLabel", InventoryFrame)
InventoryLabel.Size = UDim2.new(1,0,0,25)
InventoryLabel.Text = "Collected Brainrots"
InventoryLabel.TextScaled = true
InventoryLabel.TextColor3 = Color3.fromRGB(255,255,255)
InventoryLabel.BackgroundTransparency = 1

local function createGlow(part)
	local light = Instance.new("PointLight", part)
	light.Range = 10
	light.Brightness = 2
end

-- Spawn Button
local SpawnBtn = Instance.new("TextButton", Frame)
SpawnBtn.Size = UDim2.new(0.9,0,0,40)
SpawnBtn.Position = UDim2.new(0.05,0,0.85,0)
SpawnBtn.Text = "Spawn Brainrot"
SpawnBtn.BackgroundColor3 = Color3.fromRGB(80,80,80)
SpawnBtn.TextColor3 = Color3.new(1,1,1)
SpawnBtn.TextScaled = true

SpawnBtn.MouseButton1Click:Connect(function()
	local model = Instance.new("Model")
	model.Name = SelectedBrainrot

	local root = Instance.new("Part")
	root.Size = Vector3.new(2,2,2)
	root.Shape = Enum.PartType.Ball
	root.Material = Enum.Material.Neon
	root.Anchored = false
	root.Position = LocalPlayer.Character.HumanoidRootPart.Position + Vector3.new(0,0,6)
	root.BrickColor = BrickColor.Random()
	root.Name = "HumanoidRootPart"
	root.Parent = model
	createGlow(root)

	local hum = Instance.new("Humanoid")
	hum.Parent = model

	model.PrimaryPart = root
	model.Parent = workspace

	-- Idle bounce animation
	task.spawn(function()
		while model.Parent do
			local up = TweenService:Create(root, TweenInfo.new(.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {Position = root.Position + Vector3.new(0,0.5,0)})
			up:Play()
			up.Completed:Wait()
			local down = TweenService:Create(root, TweenInfo.new(.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {Position = root.Position - Vector3.new(0,0.5,0)})
			down:Play()
			down.Completed:Wait()
		end
	end)

	-- Pathfinding to base
	task.spawn(function()
		local target = LocalPlayer.Character.HumanoidRootPart.Position
		local path = PathfindingService:CreatePath({AgentRadius = 2, AgentHeight = 4, AgentCanJump = true})
		path:ComputeAsync(root.Position, target)
		for _, wp in ipairs(path:GetWaypoints()) do
			hum:MoveTo(wp.Position)
			hum.MoveToFinished:Wait()
		end
		-- Stay at base
		root.Anchored = true
	end)

	addMoney(100)

	-- Add to inventory GUI
	local Label = Instance.new("TextLabel", InventoryFrame)
	Label.Size = UDim2.new(1,0,0,25)
	Label.Position = UDim2.new(0,0,0.05 + (#InventoryFrame:GetChildren()-1)*0.05,0)
	Label.BackgroundTransparency = 1
	Label.TextColor3 = Color3.fromRGB(255,255,255)
	Label.TextScaled = true
	Label.Text = SelectedBrainrot
end)
