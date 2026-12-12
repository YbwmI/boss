local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("ChristmasBossKiller")
if oldGui then
	oldGui:Destroy()
end

-- Настройки
local state = {
	enabled = false,
	targetFilter = "ALL", -- "ALL", "Frostfang Yeti", "Peppermint Commander", "T4", "North Star Titan"
	distance = 4,
	hitDelay = 0.08,
}

local targetModes = {
	{ label = "Цель: Все боссы", filter = "ALL" },
	{ label = "1. Frostfang Yeti", filter = "Frostfang Yeti" },
	{ label = "2. Peppermint Commander", filter = "Peppermint Commander" },
	{ label = "3. Арена T4 (рядом с T4)", filter = "T4" },
	{ label = "4. North Star Titan", filter = "North Star Titan" },
}
local currentModeIndex = 1

local function getMyParts()
	local char = player.Character
	if not char then return nil, nil, nil end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart")
	if not hum or not root or hum.Health <= 0 then
		return nil, nil, nil
	end
	return char, hum, root
end

-- Экипировка кулака (Punch)
local function getPunchTool()
	local char = player.Character
	local backpack = player:FindFirstChildOfClass("Backpack")
	if not char or not backpack then return nil end

	local equipped = char:FindFirstChildOfClass("Tool")
	if equipped and string.find(string.lower(equipped.Name), "punch") then
		return equipped
	end

	for _, item in ipairs(backpack:GetChildren()) do
		if item:IsA("Tool") and string.find(string.lower(item.Name), "punch") then
			item.Parent = char
			return item
		end
	end

	if equipped then
		return equipped
	end

	local fallback = backpack:FindFirstChildOfClass("Tool")
	if fallback then
		fallback.Parent = char
		return fallback
	end
	return nil
end

-- Поиск хитбокса нужного босса
local function findBossHitbox()
	local _, _, myRoot = getMyParts()
	if not myRoot then return nil, nil end

	local t4Marker = Workspace:FindFirstChild("ChristmasGym")
		and Workspace.ChristmasGym:FindFirstChild("Markers")
		and Workspace.ChristmasGym.Markers:FindFirstChild("BossArena_T4_ArenaCentre")

	local bestHitbox = nil
	local bestBossName = nil
	local bestDist = math.huge

	for _, obj in ipairs(Workspace:GetChildren()) do
		local hitbox = obj:FindFirstChild("BossDamageHitbox", true)
		if hitbox and hitbox:IsA("BasePart") then
			local bossName = obj.Name
			local matchesFilter = false

			if state.targetFilter == "ALL" then
				matchesFilter = true
			elseif state.targetFilter == "T4" then
				if t4Marker and (hitbox.Position - t4Marker.Position).Magnitude <= 90 then
					matchesFilter = true
				end
			else
				if string.find(string.lower(bossName), string.lower(state.targetFilter)) then
					matchesFilter = true
				end
			end

			if matchesFilter then
				local dist = (hitbox.Position - myRoot.Position).Magnitude
				if dist < bestDist then
					bestDist = dist
					bestHitbox = hitbox
					bestBossName = bossName
				end
			end
		end
	end

	return bestHitbox, bestBossName
end

-- Интерфейс под телефон
local gui = Instance.new("ScreenGui")
gui.Name = "ChristmasBossKiller"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(250, 195)
main.Position = UDim2.new(0.5, -125, 0.2, 0)
main.BackgroundColor3 = Color3.fromRGB(22, 24, 34)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 32)
header.BackgroundColor3 = Color3.fromRGB(36, 40, 56)
header.BorderSizePixel = 0
header.Parent = main
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 1, 0)
title.Position = UDim2.fromOffset(10, 0)
title.BackgroundTransparency = 1
title.Text = "Christmas Boss AutoKill"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.Parent = header

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.fromOffset(26, 22)
minBtn.Position = UDim2.new(1, -32, 0, 5)
minBtn.BackgroundColor3 = Color3.fromRGB(65, 70, 95)
minBtn.Text = "-"
minBtn.TextColor3 = Color3.new(1, 1, 1)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 15
minBtn.Parent = header
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(1, -16, 0, 22)
statusLbl.Position = UDim2.fromOffset(8, 38)
statusLbl.BackgroundTransparency = 1
statusLbl.Text = "Статус: выключено"
statusLbl.TextColor3 = Color3.fromRGB(170, 215, 255)
statusLbl.TextXAlignment = Enum.TextXAlignment.Left
statusLbl.Font = Enum.Font.Gotham
statusLbl.TextSize = 11
statusLbl.Parent = main

local filterBtn = Instance.new("TextButton")
filterBtn.Size = UDim2.new(1, -16, 0, 32)
filterBtn.Position = UDim2.fromOffset(8, 64)
filterBtn.BackgroundColor3 = Color3.fromRGB(48, 56, 82)
filterBtn.Text = targetModes[currentModeIndex].label
filterBtn.TextColor3 = Color3.new(1, 1, 1)
filterBtn.Font = Enum.Font.GothamBold
filterBtn.TextSize = 12
filterBtn.Parent = main
Instance.new("UICorner", filterBtn).CornerRadius = UDim.new(0, 8)

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(1, -16, 0, 38)
toggleBtn.Position = UDim2.fromOffset(8, 104)
toggleBtn.BackgroundColor3 = Color3.fromRGB(52, 52, 70)
toggleBtn.Text = "Auto Kill Boss: ВЫКЛ"
toggleBtn.TextColor3 = Color3.new(1, 1, 1)
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 13
toggleBtn.Parent = main
Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 8)

local tpT3Btn = Instance.new("TextButton")
tpT3Btn.Size = UDim2.new(1, -16, 0, 32)
tpT3Btn.Position = UDim2.fromOffset(8, 150)
tpT3Btn.BackgroundColor3 = Color3.fromRGB(44, 74, 96)
tpT3Btn.Text = "ТП к боссу (если далеко)"
tpT3Btn.TextColor3 = Color3.new(1, 1, 1)
tpT3Btn.Font = Enum.Font.GothamBold
tpT3Btn.TextSize = 12
tpT3Btn.Parent = main
Instance.new("UICorner", tpT3Btn).CornerRadius = UDim.new(0, 8)

-- Переключение цели
filterBtn.MouseButton1Click:Connect(function()
	currentModeIndex = currentModeIndex + 1
	if currentModeIndex > #targetModes then
		currentModeIndex = 1
	end
	local mode = targetModes[currentModeIndex]
	state.targetFilter = mode.filter
	filterBtn.Text = mode.label
end)

-- Вкл/выкл автокилла
toggleBtn.MouseButton1Click:Connect(function()
	state.enabled = not state.enabled
	if state.enabled then
		toggleBtn.BackgroundColor3 = Color3.fromRGB(50, 155, 85)
		toggleBtn.Text = "Auto Kill Boss: ВКЛ"
		statusLbl.Text = "Поиск босса..."
	else
		toggleBtn.BackgroundColor3 = Color3.fromRGB(52, 52, 70)
		toggleBtn.Text = "Auto Kill Boss: ВЫКЛ"
		statusLbl.Text = "Статус: выключено"
	end
end)

-- Разовый ТП к найденному боссу
tpT3Btn.MouseButton1Click:Connect(function()
	local _, _, myRoot = getMyParts()
	local hitbox, bossName = findBossHitbox()
	if myRoot and hitbox then
		myRoot.CFrame = hitbox.CFrame * CFrame.new(0, 0, state.distance)
		statusLbl.Text = "ТП к: " .. tostring(bossName)
	else
		statusLbl.Text = "Босс сейчас не заспавнен"
	end
end)

-- Сворачивание
local collapsed = false
minBtn.MouseButton1Click:Connect(function()
	collapsed = not collapsed
	statusLbl.Visible = not collapsed
	filterBtn.Visible = not collapsed
	toggleBtn.Visible = not collapsed
	tpT3Btn.Visible = not collapsed
	if collapsed then
		main.Size = UDim2.fromOffset(250, 32)
		minBtn.Text = "+"
	else
		main.Size = UDim2.fromOffset(250, 195)
		minBtn.Text = "-"
	end
end)

-- Удержание позиции за спиной хитбокса босса
RunService.Heartbeat:Connect(function()
	if not state.enabled then return end
	local _, _, myRoot = getMyParts()
	if not myRoot then return end

	local hitbox = findBossHitbox()
	if hitbox then
		local targetPos = hitbox.Position - (hitbox.CFrame.LookVector * state.distance)
		myRoot.CFrame = CFrame.lookAt(targetPos, hitbox.Position)
	end
end)

-- Цикл нанесения урона
task.spawn(function()
	while true do
		task.wait(state.hitDelay)
		if state.enabled then
			pcall(function()
				local char, _, myRoot = getMyParts()
				local hitbox, bossName = findBossHitbox()

				if char and myRoot and hitbox then
					statusLbl.Text = "Бьём: " .. tostring(bossName)
					local tool = getPunchTool()
					if tool then
						tool:Activate()
						-- Если поддерживается firetouchinterest — дополнительно триггерим хитбокс
						if type(firetouchinterest) == "function" then
							local handle = tool:FindFirstChild("Handle") or char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm") or myRoot
							if handle then
								firetouchinterest(handle, hitbox, 0)
								firetouchinterest(handle, hitbox, 1)
							end
						end
					end
				else
					statusLbl.Text = "Ждём спавн босса..."
				end
			end)
		end
	end
end)
