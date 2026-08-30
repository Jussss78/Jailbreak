local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

-- SETTINGS
local ESP_ENABLED = true
local AIM_ENABLED = false
local ARREST_ENABLED = false
local AIM_DISTANCE = 100
local ARREST_DISTANCE = 12

-- =========================
-- TEAM / ENEMY ESP
-- =========================

local function updateESP(player)
	if player == LocalPlayer then return end

	local character = player.Character
	if not character then return end

	local old = character:FindFirstChild("MyGameESP")
	if old then
		old:Destroy()
	end

	if not ESP_ENABLED then return end

	local highlight = Instance.new("Highlight")
	highlight.Name = "MyGameESP"
	highlight.FillTransparency = 0.5
	highlight.OutlineTransparency = 0

	if player.Team == LocalPlayer.Team then
		highlight.FillColor = Color3.fromRGB(0, 255, 0)
	else
		highlight.FillColor = Color3.fromRGB(255, 0, 0)
	end

	highlight.Parent = character
end

local function setupPlayer(player)
	if player == LocalPlayer then return end

	player.CharacterAdded:Connect(function()
		task.wait(0.5)
		updateESP(player)
	end)

	player:GetPropertyChangedSignal("Team"):Connect(function()
		updateESP(player)
	end)

	if player.Character then
		updateESP(player)
	end
end

for _, player in ipairs(Players:GetPlayers()) do
	setupPlayer(player)
end

Players.PlayerAdded:Connect(setupPlayer)

-- =========================
-- NPC AIM ASSIST
-- =========================

local function getNearestNPC()
	local nearest = nil
	local shortest = AIM_DISTANCE

	local character = LocalPlayer.Character
	if not character then return nil end

	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then return nil end

	for _, obj in ipairs(workspace:GetChildren()) do
		if obj:IsA("Model")
			and obj ~= character
			and obj:FindFirstChildOfClass("Humanoid")
			and obj:FindFirstChild("HumanoidRootPart")
			and not Players:GetPlayerFromCharacter(obj) then

			local npcRoot = obj.HumanoidRootPart
			local distance = (root.Position - npcRoot.Position).Magnitude

			if distance < shortest then
				shortest = distance
				nearest = npcRoot
			end
		end
	end

	return nearest
end

RunService.RenderStepped:Connect(function()
	if not AIM_ENABLED then return end

	local target = getNearestNPC()
	if not target then return end

	local camera = workspace.CurrentCamera

	camera.CFrame = CFrame.lookAt(
		camera.CFrame.Position,
		target.Position
	)
end)

-- =========================
-- SIMPLE TOGGLES
-- =========================

_G.MyGameFeatures = {

	ToggleESP = function()
		ESP_ENABLED = not ESP_ENABLED

		for _, player in ipairs(Players:GetPlayers()) do
			updateESP(player)
		end

		return ESP_ENABLED
	end,

	ToggleAim = function()
		AIM_ENABLED = not AIM_ENABLED
		return AIM_ENABLED
	end,

	ToggleAutoArrest = function()
		ARREST_ENABLED = not ARREST_ENABLED
		return ARREST_ENABLED
	end

}

print("MyGame features loaded!")
print("Use _G.MyGameFeatures.ToggleESP()")
print("Use _G.MyGameFeatures.ToggleAim()")
print("Use _G.MyGameFeatures.ToggleAutoArrest()")
