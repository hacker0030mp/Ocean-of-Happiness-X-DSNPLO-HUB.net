-- Universal Ability Hub v2.3 Mobile (Max Value: 200)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local function getUIParent()
	if typeof(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and hui then
			return hui
		end
	end
	local okCore = pcall(function()
		return CoreGui:GetChildren()
	end)
	if okCore then
		return CoreGui
	end
	return playerGui
end

local uiParent = getUIParent()

for _, container in ipairs({ uiParent, CoreGui, playerGui }) do
	pcall(function()
		local old = container:FindFirstChild("DeltaAbilityHub")
		if old then
			old:Destroy()
		end
	end)
end

local MAX_VALUE = 200

local Settings = {
	WalkSpeed = 16,
	SpeedEnabled = false,
	JumpPower = 50,
	JumpEnabled = false,
	FlySpeed = 50,
	FlyEnabled = false,
	FOV = 70,
	FOVEnabled = false,
	AttackPower = 1,
	AttackEnabled = false,
	InfJumpEnabled = false,
	NoclipEnabled = false
}

local originalAttackValues = {}
local originalCollideStates = {}

local function clampValue(inputStr, defaultVal)
	local num = tonumber(inputStr)
	if not num then
		return defaultVal
	end
	return math.clamp(num, 0, MAX_VALUE)
end

local function isPowerName(name)
	local lower = string.lower(name)
	local keywords = { "damage", "attack", "power", "strength", "dmg", "atk" }
	for _, kw in ipairs(keywords) do
		if string.find(lower, kw, 1, true) then
			return true
		end
	end
	return false
end

local function applyAttackPower(enable)
	local char = player.Character
	if not char then
		return
	end

	local targets = { char }
	local backpack = player:FindFirstChild("Backpack")
	if backpack then
		table.insert(targets, backpack)
	end

	for _, container in ipairs(targets) do
		for _, obj in ipairs(container:GetDescendants()) do
			if obj:IsA("NumberValue") or obj:IsA("IntValue") then
				if isPowerName(obj.Name) then
					pcall(function()
						if enable then
							if originalAttackValues[obj] == nil then
								originalAttackValues[obj] = obj.Value
							end
							obj.Value = Settings.AttackPower
						elseif originalAttackValues[obj] ~= nil then
							obj.Value = originalAttackValues[obj]
						end
					end)
				end
			end

			if obj:IsA("Tool") or obj == char then
				for attrName, attrVal in pairs(obj:GetAttributes()) do
					if type(attrVal) == "number" and isPowerName(attrName) then
						local key = tostring(obj) .. ":" .. obj:GetFullName() .. ":" .. attrName
						pcall(function()
							if enable then
								if originalAttackValues[key] == nil then
									originalAttackValues[key] = attrVal
								end
								obj:SetAttribute(attrName, Settings.AttackPower)
							elseif originalAttackValues[key] ~= nil then
								obj:SetAttribute(attrName, originalAttackValues[key])
							end
						end)
					end
				end
			end
		end
	end
end

-- สร้าง UI หลัก
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "DeltaAbilityHub"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 999999
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local placed = pcall(function()
	screenGui.Parent = uiParent
end)
if not placed or not screenGui.Parent then
	screenGui.Parent = playerGui
end

-- ฟังก์ชันช่วยลาก Frame ด้วยนิ้วหรือเมาส์
local function makeDraggable(dragHandle, targetFrame, onClickCallback)
	local dragging = false
	local moved = false
	local dragStart, startPos

	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			moved = false
			dragStart = input.Position
			startPos = targetFrame.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					if dragging and not moved and onClickCallback then
						onClickCallback()
					end
					dragging = false
				end
			end)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			if delta.Magnitude > 6 then
				moved = true
			end
			targetFrame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

-- ปุ่มลอยตอนย่อหน้าต่าง
local miniBubble = Instance.new("TextButton")
miniBubble.Size = UDim2.new(0, 62, 0, 38)
miniBubble.Position = UDim2.new(0, 14, 0.25, 0)
miniBubble.BackgroundColor3 = Color3.fromRGB(30, 175, 95)
miniBubble.Text = "HUB"
miniBubble.TextColor3 = Color3.fromRGB(255, 255, 255)
miniBubble.Font = Enum.Font.GothamBold
miniBubble.TextSize = 14
miniBubble.Visible = false
miniBubble.Parent = screenGui

local bubbleCorner = Instance.new("UICorner")
bubbleCorner.CornerRadius = UDim.new(0, 10)
bubbleCorner.Parent = miniBubble

local bubbleStroke = Instance.new("UIStroke")
bubbleStroke.Color = Color3.fromRGB(255, 255, 255)
bubbleStroke.Thickness = 1.2
bubbleStroke.Transparency = 0.65
bubbleStroke.Parent = miniBubble

-- หน้าต่างหลัก
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 326, 0, 410)
mainFrame.Position = UDim2.new(0.5, -163, 0.5, -205)
mainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Visible = true
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = mainFrame

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(65, 72, 90)
stroke.Thickness = 1.5
stroke.Parent = mainFrame

-- แถบหัวข้อ
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 42)
title.BackgroundColor3 = Color3.fromRGB(28, 30, 38)
title.Text = "  Ability Hub v2.3 (Max: 200)"
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.Active = true
title.Parent = mainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 12)
titleCorner.Parent = title

-- ปุ่มย่อเป็นปุ่มลอย
local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.new(0, 38, 0, 30)
minimizeBtn.Position = UDim2.new(1, -44, 0, 6)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(52, 56, 70)
minimizeBtn.Text = "-"
minimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.TextSize = 18
minimizeBtn.Parent = title

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 8)
minCorner.Parent = minimizeBtn

minimizeBtn.MouseButton1Click:Connect(function()
	mainFrame.Visible = false
	miniBubble.Visible = true
end)

makeDraggable(title, mainFrame)
makeDraggable(miniBubble, miniBubble, function()
	miniBubble.Visible = false
	mainFrame.Visible = true
end)

local contentFrame = Instance.new("ScrollingFrame")
contentFrame.Size = UDim2.new(1, 0, 1, -42)
contentFrame.Position = UDim2.new(0, 0, 0, 42)
contentFrame.BackgroundTransparency = 1
contentFrame.ScrollBarThickness = 5
contentFrame.CanvasSize = UDim2.new(0, 0, 0, 405)
contentFrame.Parent = mainFrame

local function createControlRow(yPos, labelText, defaultVal, onValueChange, onToggle)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(0.94, 0, 0, 46)
	row.Position = UDim2.new(0.03, 0, 0, yPos)
	row.BackgroundColor3 = Color3.fromRGB(26, 28, 35)
	row.Parent = contentFrame

	local rCorner = Instance.new("UICorner")
	rCorner.CornerRadius = UDim.new(0, 9)
	rCorner.Parent = row

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.40, 0, 1, 0)
	lbl.Position = UDim2.new(0.035, 0, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = Color3.fromRGB(235, 235, 240)
	lbl.Font = Enum.Font.GothamSemibold
	lbl.TextSize = 13
	lbl.Parent = row

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(0.25, 0, 0, 34)
	box.Position = UDim2.new(0.445, 0, 0.5, -17)
	box.BackgroundColor3 = Color3.fromRGB(40, 45, 56)
	box.Text = tostring(defaultVal)
	box.PlaceholderText = "0-200"
	box.TextColor3 = Color3.fromRGB(255, 255, 255)
	box.Font = Enum.Font.GothamBold
	box.TextSize = 13
	box.ClearTextOnFocus = true
	box.Parent = row

	local bCorner = Instance.new("UICorner")
	bCorner.CornerRadius = UDim.new(0, 7)
	bCorner.Parent = box

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.25, 0, 0, 34)
	btn.Position = UDim2.new(0.715, 0, 0.5, -17)
	btn.BackgroundColor3 = Color3.fromRGB(62, 68, 84)
	btn.Text = "OFF"
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 12.5
	btn.Parent = row

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 7)
	btnCorner.Parent = btn

	box.FocusLost:Connect(function()
		local clamped = clampValue(box.Text, defaultVal)
		box.Text = tostring(clamped)
		onValueChange(clamped)
	end)

	local active = false
	btn.MouseButton1Click:Connect(function()
		active = not active
		btn.Text = active and "ON" or "OFF"
		btn.BackgroundColor3 = active and Color3.fromRGB(30, 175, 95) or Color3.fromRGB(62, 68, 84)
		onToggle(active)
	end)
end

-- 1. WalkSpeed (0 - 200)
createControlRow(10, "WalkSpeed", 16, function(val)
	Settings.WalkSpeed = val
end, function(state)
	Settings.SpeedEnabled = state
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum and not state then
		hum.WalkSpeed = 16
	end
end)

-- 2. JumpPower (0 - 200)
createControlRow(64, "JumpPower", 50, function(val)
	Settings.JumpPower = val
end, function(state)
	Settings.JumpEnabled = state
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum and not state then
		hum.JumpPower = 50
	end
end)

-- 3. Fly Speed (0 - 200)
local bodyGyro, bodyVel

local function stopFly()
	if bodyGyro then
		bodyGyro:Destroy()
		bodyGyro = nil
	end
	if bodyVel then
		bodyVel:Destroy()
		bodyVel = nil
	end
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.PlatformStand = false
	end
end

local function startFly()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not root or not hum then
		return
	end

	stopFly()
	hum.PlatformStand = true

	bodyGyro = Instance.new("BodyGyro")
	bodyGyro.P = 9e4
	bodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
	bodyGyro.CFrame = root.CFrame
	bodyGyro.Parent = root

	bodyVel = Instance.new("BodyVelocity")
	bodyVel.MaxForce = Vector3.new(9e9, 9e9, 9e9)
	bodyVel.Velocity = Vector3.zero
	bodyVel.Parent = root
end

createControlRow(118, "Fly Speed", 50, function(val)
	Settings.FlySpeed = val
end, function(state)
	Settings.FlyEnabled = state
	if state then
		startFly()
	else
		stopFly()
	end
end)

-- 4. FOV (0 - 200)
createControlRow(172, "FOV (Camera)", 70, function(val)
	Settings.FOV = val
end, function(state)
	Settings.FOVEnabled = state
	if not state and workspace.CurrentCamera then
		workspace.CurrentCamera.FieldOfView = 70
	end
end)

-- 5. Attack Power (0 - 200)
createControlRow(226, "Attack Power", 1, function(val)
	Settings.AttackPower = val
	if Settings.AttackEnabled then
		applyAttackPower(true)
	end
end, function(state)
	Settings.AttackEnabled = state
	applyAttackPower(state)
end)

local function createToggleButton(yPos, textOff, textOn, onToggle)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.94, 0, 0, 42)
	btn.Position = UDim2.new(0.03, 0, 0, yPos)
	btn.BackgroundColor3 = Color3.fromRGB(48, 52, 66)
	btn.Text = textOff
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 13
	btn.Parent = contentFrame

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 9)
	corner.Parent = btn

	local active = false
	btn.MouseButton1Click:Connect(function()
		active = not active
		btn.Text = active and textOn or textOff
		btn.BackgroundColor3 = active and Color3.fromRGB(30, 175, 95) or Color3.fromRGB(48, 52, 66)
		onToggle(active)
	end)
end

-- 6. Infinite Jump
createToggleButton(282, "Infinite Jump (กระโดดไม่จำกัด): OFF", "Infinite Jump (กระโดดไม่จำกัด): ON", function(state)
	Settings.InfJumpEnabled = state
end)

-- 7. Noclip
local function restoreNoclip()
	for part, canCollide in pairs(originalCollideStates) do
		if part and part.Parent then
			pcall(function()
				part.CanCollide = canCollide
			end)
		end
	end
	table.clear(originalCollideStates)
end

createToggleButton(334, "Noclip (ทะลุกำแพง): OFF", "Noclip (ทะลุกำแพง): ON", function(state)
	Settings.NoclipEnabled = state
	if not state then
		restoreNoclip()
	end
end)

-- Infinite Jump
local lastJumpTime = 0
UserInputService.JumpRequest:Connect(function()
	if Settings.InfJumpEnabled and (os.clock() - lastJumpTime) > 0.15 then
		lastJumpTime = os.clock()
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end
end)

-- ลูปอัปเดตสถานะตัวละครและกล้องต่อเนื่อง
RunService.Heartbeat:Connect(function()
	local char = player.Character
	if not char then
		return
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart")

	if hum then
		if Settings.SpeedEnabled then
			hum.WalkSpeed = Settings.WalkSpeed
		end
		if Settings.JumpEnabled then
			pcall(function()
				hum.UseJumpPower = true
				hum.JumpPower = Settings.JumpPower
			end)
		end
	end

	if Settings.FOVEnabled and workspace.CurrentCamera then
		workspace.CurrentCamera.FieldOfView = Settings.FOV
	end

	if Settings.AttackEnabled then
		applyAttackPower(true)
	end

	if Settings.FlyEnabled and root and bodyGyro and bodyVel and hum then
		local cam = workspace.CurrentCamera
		if cam then
			bodyGyro.CFrame = CFrame.lookAt(root.Position, root.Position + cam.CFrame.LookVector)
			local moveDir = hum.MoveDirection
			if moveDir.Magnitude > 0 then
				local flatLook = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
				local verticalVel = 0
				if flatLook.Magnitude > 0.01 then
					local forwardDot = moveDir.Unit:Dot(flatLook.Unit)
					if forwardDot > 0.25 then
						verticalVel = cam.CFrame.LookVector.Y * Settings.FlySpeed
					end
				end
				bodyVel.Velocity = (moveDir.Unit * Settings.FlySpeed) + Vector3.new(0, verticalVel, 0)
			else
				bodyVel.Velocity = Vector3.zero
			end
		end
	end
end)

-- ลูป Noclip
RunService.Stepped:Connect(function()
	if Settings.NoclipEnabled and player.Character then
		for _, part in ipairs(player.Character:GetDescendants()) do
			if part:IsA("BasePart") then
				if originalCollideStates[part] == nil then
					originalCollideStates[part] = part.CanCollide
				end
				if part.CanCollide then
					part.CanCollide = false
				end
			end
		end
	end
end)

-- รีเซ็ตระบบเมื่อเกิดใหม่
player.CharacterAdded:Connect(function()
	table.clear(originalCollideStates)
	stopFly()
	task.wait(0.5)
	if Settings.FlyEnabled then
		startFly()
	end
	if Settings.AttackEnabled then
		applyAttackPower(true)
	end
end)
