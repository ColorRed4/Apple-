local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local TargetName = ""

local ScreenGui = Instance.new("ScreenGui", LocalPlayer:WaitForChild("PlayerGui"))
ScreenGui.Name = "StableTargetGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.DisplayOrder = 10

local DARK_COLOR = Color3.fromRGB(10, 10, 10) 
local BG_ACCENT = Color3.fromRGB(20, 20, 20)
local TEXT_COLOR = Color3.new(1, 1, 1)        
local ACCENT_FONT = Enum.Font.GothamBold      

local function makeDraggable(obj)
	local dragging, dragInput, dragStart, startPos
	obj.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = obj.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	obj.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			obj.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
end

local ToggleButton = Instance.new("TextButton", ScreenGui)
ToggleButton.Size = UDim2.new(0, 100, 0, 35)
ToggleButton.Position = UDim2.new(0.5, -50, 0.05, 0)
ToggleButton.BackgroundColor3 = DARK_COLOR
ToggleButton.TextColor3 = TEXT_COLOR
ToggleButton.Text = "MENU"
ToggleButton.Font = ACCENT_FONT
ToggleButton.TextSize = 14
ToggleButton.BorderSizePixel = 2
makeDraggable(ToggleButton)
Instance.new("UICorner", ToggleButton).CornerRadius = UDim.new(0, 6)

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 440, 0, 240)
MainFrame.Position = UDim2.new(0.5, -220, 0.4, -120)
MainFrame.BackgroundColor3 = DARK_COLOR
MainFrame.BorderSizePixel = 2
MainFrame.Visible = true
makeDraggable(MainFrame)
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)

local NameInput = Instance.new("TextBox", MainFrame)
NameInput.Size = UDim2.new(0, 410, 0, 35)
NameInput.Position = UDim2.new(0.5, -205, 0, 15)
NameInput.BackgroundColor3 = BG_ACCENT
NameInput.TextColor3 = TEXT_COLOR
NameInput.Text = ""
NameInput.PlaceholderText = "ТЕКУЩАЯ ЦЕЛЬ..."
NameInput.Font = ACCENT_FONT
NameInput.TextSize = 12
NameInput.BorderSizePixel = 0
Instance.new("UICorner", NameInput).CornerRadius = UDim.new(0, 6)
NameInput.FocusLost:Connect(function() TargetName = NameInput.Text end)

local ButtonsContainer = Instance.new("Frame", MainFrame)
ButtonsContainer.Size = UDim2.new(1, -20, 0, 120)
ButtonsContainer.Position = UDim2.new(0, 10, 0, 60)
ButtonsContainer.BackgroundTransparency = 1

local ButtonsGrid = Instance.new("UIGridLayout", ButtonsContainer)
ButtonsGrid.CellSize = UDim2.new(0, 200, 0, 35)
ButtonsGrid.CellPadding = UDim2.new(0, 10, 0, 8)
ButtonsGrid.HorizontalAlignment = Enum.HorizontalAlignment.Center

local ListToggleBtn = Instance.new("TextButton", MainFrame)
ListToggleBtn.Size = UDim2.new(0, 410, 0, 30)
ListToggleBtn.Position = UDim2.new(0.5, -205, 1, -40)
ListToggleBtn.BackgroundColor3 = Color3.fromRGB(40, 10, 10)
ListToggleBtn.Text = "ВЫБРАТЬ ИГРОКА"
ListToggleBtn.TextColor3 = TEXT_COLOR
ListToggleBtn.Font = ACCENT_FONT
ListToggleBtn.TextSize = 12
Instance.new("UICorner", ListToggleBtn).CornerRadius = UDim.new(0, 6)

local PlayerListFrame = Instance.new("Frame", MainFrame)
PlayerListFrame.Size = UDim2.new(0, 410, 0, 160)
PlayerListFrame.Position = UDim2.new(0.5, -205, 0, 60)
PlayerListFrame.BackgroundColor3 = Color3.fromRGB(15, 5, 5)
PlayerListFrame.Visible = false
PlayerListFrame.ZIndex = 5
Instance.new("UICorner", PlayerListFrame)

local ScrollFrame = Instance.new("ScrollingFrame", PlayerListFrame)
ScrollFrame.Size = UDim2.new(1, 0, 1, -35)
ScrollFrame.Position = UDim2.new(0, 0, 0, 0)
ScrollFrame.BackgroundTransparency = 1
ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
ScrollFrame.ScrollBarThickness = 4
ScrollFrame.ZIndex = 6

local ListLayout = Instance.new("UIListLayout", ScrollFrame)
ListLayout.Padding = UDim.new(0, 4)
ListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

local ManualRefreshBtn = Instance.new("TextButton", PlayerListFrame)
ManualRefreshBtn.Size = UDim2.new(1, 0, 0, 30)
ManualRefreshBtn.Position = UDim2.new(0, 0, 1, -30)
ManualRefreshBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
ManualRefreshBtn.Text = "ОБНОВИТЬ СПИСОК"
ManualRefreshBtn.TextColor3 = TEXT_COLOR
ManualRefreshBtn.Font = ACCENT_FONT
ManualRefreshBtn.TextSize = 10
ManualRefreshBtn.ZIndex = 7
Instance.new("UICorner", ManualRefreshBtn)

local function updatePlayerList()
	for _, child in pairs(ScrollFrame:GetChildren()) do
		if child:IsA("TextButton") then child:Destroy() end
	end
	for _, player in pairs(Players:GetPlayers()) do
		if player ~= LocalPlayer then
			local pBtn = Instance.new("TextButton", ScrollFrame)
			pBtn.Size = UDim2.new(0, 390, 0, 30)
			pBtn.BackgroundColor3 = BG_ACCENT
			pBtn.Text = player.Name
			pBtn.TextColor3 = TEXT_COLOR
			pBtn.Font = Enum.Font.SourceSansBold
			pBtn.TextSize = 14
			pBtn.ZIndex = 7
			Instance.new("UICorner", pBtn)
			pBtn.MouseButton1Click:Connect(function()
				TargetName = player.Name
				NameInput.Text = player.Name
				PlayerListFrame.Visible = false
				ListToggleBtn.Text = "ВЫБРАТЬ ИГРОКА"
			end)
		end
	end
	ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, ListLayout.AbsoluteContentSize.Y)
end

ListToggleBtn.MouseButton1Click:Connect(function()
	PlayerListFrame.Visible = not PlayerListFrame.Visible
	ListToggleBtn.Text = PlayerListFrame.Visible and "ЗАКРЫТЬ СПИСОК" or "ВЫБРАТЬ ИГРОКА"
	if PlayerListFrame.Visible then updatePlayerList() end
end)

ManualRefreshBtn.MouseButton1Click:Connect(updatePlayerList)

local states = {Stick = false, Spin = false, Orbit = false, Float = false, AntiSit = false, Jitter = false}
local angle, waveTime, lastJitter = 0, 0, 0

local function createButton(name, toggleKey)
	local btn = Instance.new("TextButton", ButtonsContainer)
	btn.BackgroundColor3 = BG_ACCENT
	btn.TextColor3 = TEXT_COLOR
	btn.Text = name:upper() .. ": ВЫКЛ"
	btn.Font = ACCENT_FONT
	btn.TextSize = 11
	btn.BorderSizePixel = 0
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

	btn.MouseButton1Click:Connect(function()
		states[toggleKey] = not states[toggleKey]
		if toggleKey ~= "AntiSit" and states[toggleKey] then
			for k, _ in pairs(states) do if k ~= toggleKey and k ~= "AntiSit" then states[k] = false end end
		end
		for _, child in pairs(ButtonsContainer:GetChildren()) do
			if child:IsA("TextButton") and child:GetAttribute("Key") then
				local k = child:GetAttribute("Key")
				local base = (k=="Stick" and "Приклеиться") or (k=="Spin" and "Крутиться") or (k=="Orbit" and "Орбита") or (k=="Float" and "Качание") or (k=="AntiSit" and "Анти-сит") or (k=="Jitter" and "Рывок")
				child.Text = base:upper() .. (states[k] and ": ВКЛ" or ": ВЫКЛ")
				child.BackgroundColor3 = states[k] and Color3.fromRGB(80, 0, 0) or BG_ACCENT
			end
		end
	end)
	btn:SetAttribute("Key", toggleKey)
end

createButton("Приклеиться", "Stick")
createButton("Крутиться", "Spin")
createButton("Орбита", "Orbit")
createButton("Качание", "Float")
createButton("Анти-сит", "AntiSit")
createButton("Хаотичный Рывок", "Jitter")

ToggleButton.MouseButton1Click:Connect(function() MainFrame.Visible = not MainFrame.Visible end)

RunService.Heartbeat:Connect(function(dt)
	local t = (math.sin(os.clock() * 3) + 1) / 2
	local pulseColor = Color3.new(t, 0, 0)
	MainFrame.BorderColor3 = pulseColor
	ToggleButton.BorderColor3 = pulseColor
	
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChild("Humanoid")
	local targetPlayer = Players:FindFirstChild(TargetName)
	local targetHrp = targetPlayer and targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart")

	if hum and states.AntiSit then hum.Sit = false end
	if targetHrp and hrp then
		hrp.Velocity, hrp.RotVelocity = Vector3.zero, Vector3.zero
		if states.Stick then
			hrp.CFrame = targetHrp.CFrame * CFrame.new(0, 5, 0)
		elseif states.Spin then
			angle = angle + (dt * 6)
			hrp.CFrame = CFrame.new(targetHrp.Position + Vector3.new(math.cos(angle) * 5, 0, math.sin(angle) * 5), targetHrp.Position)
		elseif states.Orbit then
			angle = angle + (dt * 6)
			hrp.CFrame = CFrame.new(targetHrp.Position + Vector3.new(math.cos(angle) * 5, 1.5 + math.sin(angle * 0.5) * 2.5, math.sin(angle) * 5), targetHrp.Position)
		elseif states.Float then
			waveTime = waveTime + dt
			hrp.CFrame = (targetHrp.CFrame * CFrame.new(0, 5, 2)) * CFrame.Angles(math.sin(waveTime * 2) * 0.25, 0, math.cos(waveTime * 2) * 0.25)
		elseif states.Jitter then
			if os.clock() - lastJitter > 0.05 then 
				lastJitter = os.clock()
				local randomPos = Vector3.new(math.random(-8, 8), math.random(-3, 6), math.random(-8, 8))
				hrp.CFrame = CFrame.new(targetHrp.Position + randomPos, targetHrp.Position)
			end
		end
	end
end)
