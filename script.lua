trueyers = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPack = game:GetService("StarterPack")

local LocalPlayer = Players.LocalPlayer

local ALLOWED_USERS = {
	["avldmgnz77"] = true,
	["Abdo_1234r3"] = true,
	["jsjsjdbdbdjdbd"] = true
}

if not ALLOWED_USERS[LocalPlayer.Name] then
	LocalPlayer:Kick("غير مسموح لك باستخدام هذا السكربت.")
	return
end

task.wait(1.2)

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
if PlayerGui:FindFirstChild("Iraq_SecRadar5_UI") then
	PlayerGui.Iraq_SecRadar5_UI:Destroy()
end

local Config = {
	radius = 25,
	active = true,
	returnMode = "My Pos", -- "My Pos" أو "Cop Pos"
	checkMode = "Auto",    -- "Auto" أو "Manual"
	bannedTools = {},
	safePlayers = {},
	CUFF_KEYWORDS = {
		"كلبشه", "كلبشة", "cuff", "handcuff", "arrest", "detain",
		"restrain", "tie", "rope", "zip", "shackle"
	},
	colors = {
		bg = Color3.fromRGB(13, 14, 17),
		panel = Color3.fromRGB(19, 20, 25),
		btn = Color3.fromRGB(28, 30, 37),
		line = Color3.fromRGB(44, 47, 56),
		txt = Color3.fromRGB(235, 235, 240),
		txtDim = Color3.fromRGB(126, 131, 145),
		accent = Color3.fromRGB(96, 224, 168),
		danger = Color3.fromRGB(255, 85, 85)
	}
}

_G.Iraq_SecRadar5 = Config

function Config.isSuspiciousTool(toolName)
	local lower = string.lower(tostring(toolName or ""))
	for _, word in ipairs(Config.CUFF_KEYWORDS) do
		if string.find(lower, string.lower(word), 1, true) then
			return true
		end
	end
	return false
end

local function addCorner(parent, px)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, px)
	c.Parent = parent
	return c
end

local function addStroke(parent, color, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness or 1
	s.Transparency = transparency or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function tweenProp(obj, info, props)
	local t = TweenService:Create(obj, info, props)
	t:Play()
	return t
end

-- الواجهة الرئيسية
local ScreenGui = Instance.new("ScreenGui", PlayerGui)
ScreenGui.Name = "Iraq_SecRadar5_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.DisplayOrder = 999
ScreenGui.IgnoreGuiInset = true

local Window = Instance.new("Frame", ScreenGui)
Window.Size = UDim2.new(0, 260, 0, 390)
Window.Position = UDim2.new(0.5, -130, 0.5, -195)
Window.BackgroundColor3 = Config.colors.bg
Window.BackgroundTransparency = 0.04
Window.BorderSizePixel = 0
Window.Visible = true
addCorner(Window, 14)
local WindowStroke = addStroke(Window, Config.colors.accent, 1.5, 0.3)

local FloatBtn = Instance.new("TextButton", ScreenGui)
FloatBtn.Size = UDim2.new(0, 140, 0, 40)
FloatBtn.Position = UDim2.new(0, 20, 0, 140)
FloatBtn.BackgroundColor3 = Config.colors.btn
FloatBtn.Text = "Radar UI"
FloatBtn.TextColor3 = Config.colors.accent
FloatBtn.Font = Enum.Font.SourceSansBold
FloatBtn.TextSize = 14
FloatBtn.AutoButtonColor = false
addCorner(FloatBtn, 8)
addStroke(FloatBtn, Config.colors.accent, 1.5, 0.4)

local Header = Instance.new("Frame", Window)
Header.Size = UDim2.new(1, 0, 0, 36)
Header.BackgroundTransparency = 1

local StatusDot = Instance.new("Frame", Header)
StatusDot.Size = UDim2.new(0, 8, 0, 8)
StatusDot.Position = UDim2.new(0, 14, 0.5, -4)
StatusDot.BackgroundColor3 = Config.colors.accent
addCorner(StatusDot, 4)

local TitleLabel = Instance.new("TextLabel", Header)
TitleLabel.Size = UDim2.new(1, -40, 1, 0)
TitleLabel.Position = UDim2.new(0, 28, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Font = Enum.Font.SourceSansBold
TitleLabel.TextSize = 14
TitleLabel.TextColor3 = Config.colors.txt
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Text = "Iraq SecRadar 5"

-- سحب النافذة
do
	local dragging, dragStart, startPos = false, nil, nil
	Header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = Window.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			Window.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

-- التبويبات
local TabBar = Instance.new("Frame", Window)
TabBar.Size = UDim2.new(1, -24, 0, 28)
TabBar.Position = UDim2.new(0, 12, 0, 38)
TabBar.BackgroundColor3 = Config.colors.panel
addCorner(TabBar, 7)

local function makeTabBtn(text, xScale)
	local b = Instance.new("TextButton", TabBar)
	b.Size = UDim2.new(0.333, -2, 1, -4)
	b.Position = UDim2.new(xScale, 0, 0, 2)
	b.BackgroundColor3 = Config.colors.btn
	b.BackgroundTransparency = 1
	b.Text = text
	b.TextColor3 = Config.colors.txtDim
	b.Font = Enum.Font.SourceSansBold
	b.TextSize = 11
	addCorner(b, 5)
	return b
end

local tabRadar = makeTabBtn("Radar", 0)
local tabTools = makeTabBtn("Tools", 0.333)
local tabSafe = makeTabBtn("Safe", 0.666)

local function makePage()
	local p = Instance.new("Frame", Window)
	p.Size = UDim2.new(1, -24, 1, -80)
	p.Position = UDim2.new(0, 12, 0, 72)
	p.BackgroundTransparency = 1
	p.Visible = false
	return p
end

local pageRadar = makePage()
local pageTools = makePage()
local pageSafe = makePage()

local function selectTab(page, btn)
	for _, p in ipairs({ pageRadar, pageTools, pageSafe }) do
		p.Visible = (p == page)
	end
	for _, b in ipairs({ tabRadar, tabTools, tabSafe }) do
		if b == btn then
			b.BackgroundTransparency = 0
			b.TextColor3 = Config.colors.accent
		else
			b.BackgroundTransparency = 1
			b.TextColor3 = Config.colors.txtDim
		end
	end
end

selectTab(pageRadar, tabRadar)
tabRadar.MouseButton1Click:Connect(function() selectTab(pageRadar, tabRadar) end)
tabTools.MouseButton1Click:Connect(function() selectTab(pageTools, tabTools) end)
tabSafe.MouseButton1Click:Connect(function() selectTab(pageSafe, tabSafe) end)

-- عناصر صفحة Radar
local startRadarBtn = Instance.new("TextButton", pageRadar)
startRadarBtn.Size = UDim2.new(1, 0, 0, 36)
startRadarBtn.Position = UDim2.new(0, 0, 0, 4)
startRadarBtn.BackgroundColor3 = Config.colors.btn
startRadarBtn.Text = "Radar: ON"
startRadarBtn.TextColor3 = Config.colors.accent
startRadarBtn.Font = Enum.Font.SourceSansBold
startRadarBtn.TextSize = 13
addCorner(startRadarBtn, 8)
local startRadarStroke = addStroke(startRadarBtn, Config.colors.accent, 1, 0)

local returnLabel = Instance.new("TextLabel", pageRadar)
returnLabel.Size = UDim2.new(1, 0, 0, 20)
returnLabel.Position = UDim2.new(0, 0, 0, 45)
returnLabel.BackgroundTransparency = 1
returnLabel.Font = Enum.Font.SourceSansBold
returnLabel.TextSize = 12
returnLabel.TextColor3 = Config.colors.txt
returnLabel.Text = "Return Mode"

local btnMyPos = Instance.new("TextButton", pageRadar)
btnMyPos.Size = UDim2.new(0.48, 0, 0, 30)
btnMyPos.Position = UDim2.new(0, 0, 0, 65)
btnMyPos.BackgroundColor3 = Config.colors.btn
btnMyPos.Text = "My Pos"
btnMyPos.TextColor3 = Config.colors.accent
btnMyPos.Font = Enum.Font.SourceSansBold
btnMyPos.TextSize = 12
addCorner(btnMyPos, 7)
local strokeMyPos = addStroke(btnMyPos, Config.colors.accent, 1, 0)

local btnCopPos = Instance.new("TextButton", pageRadar)
btnCopPos.Size = UDim2.new(0.48, 0, 0, 30)
btnCopPos.Position = UDim2.new(0.52, 0, 0, 65)
btnCopPos.BackgroundColor3 = Config.colors.panel
btnCopPos.Text = "Cop Pos"
btnCopPos.TextColor3 = Config.colors.txtDim
btnCopPos.Font = Enum.Font.SourceSansBold
btnCopPos.TextSize = 12
addCorner(btnCopPos, 7)
local strokeCopPos = addStroke(btnCopPos, Config.colors.line, 1, 0.3)

local checkLabel = Instance.new("TextLabel", pageRadar)
checkLabel.Size = UDim2.new(1, 0, 0, 20)
checkLabel.Position = UDim2.new(0, 0, 0, 100)
checkLabel.BackgroundTransparency = 1
checkLabel.Font = Enum.Font.SourceSansBold
checkLabel.TextSize = 12
checkLabel.TextColor3 = Config.colors.txt
checkLabel.Text = "Check Mode"

local btnManualCheck = Instance.new("TextButton", pageRadar)
btnManualCheck.Size = UDim2.new(0.48, 0, 0, 30)
btnManualCheck.Position = UDim2.new(0, 0, 0, 120)
btnManualCheck.BackgroundColor3 = Config.colors.panel
btnManualCheck.Text = "Manual"
btnManualCheck.TextColor3 = Config.colors.txtDim
btnManualCheck.Font = Enum.Font.SourceSansBold
btnManualCheck.TextSize = 12
addCorner(btnManualCheck, 7)
local strokeManualCheck = addStroke(btnManualCheck, Config.colors.line, 1, 0.3)

local btnAutoCheck = Instance.new("TextButton", pageRadar)
btnAutoCheck.Size = UDim2.new(0.48, 0, 0, 30)
btnAutoCheck.Position = UDim2.new(0.52, 0, 0, 120)
btnAutoCheck.BackgroundColor3 = Config.colors.btn
btnAutoCheck.Text = "Auto"
btnAutoCheck.TextColor3 = Config.colors.accent
btnAutoCheck.Font = Enum.Font.SourceSansBold
btnAutoCheck.TextSize = 12
addCorner(btnAutoCheck, 7)
local strokeAutoCheck = addStroke(btnAutoCheck, Config.colors.accent, 1, 0)

local radiusLabel = Instance.new("TextLabel", pageRadar)
radiusLabel.Size = UDim2.new(1, 0, 0, 20)
radiusLabel.Position = UDim2.new(0, 0, 0, 155)
radiusLabel.BackgroundTransparency = 1
radiusLabel.Font = Enum.Font.SourceSansBold
radiusLabel.TextSize = 12
radiusLabel.TextColor3 = Config.colors.txt
radiusLabel.TextXAlignment = Enum.TextXAlignment.Left
radiusLabel.Text = "Radius: " .. Config.radius .. " studs"

local btnMinus = Instance.new("TextButton", pageRadar)
btnMinus.Size = UDim2.new(0.48, 0, 0, 30)
btnMinus.Position = UDim2.new(0, 0, 0, 175)
btnMinus.BackgroundColor3 = Config.colors.panel
btnMinus.Text = "-5"
btnMinus.TextColor3 = Config.colors.txt
btnMinus.Font = Enum.Font.SourceSansBold
btnMinus.TextSize = 12
addCorner(btnMinus, 7)
addStroke(btnMinus, Config.colors.line, 1, 0.3)

local btnPlus = Instance.new("TextButton", pageRadar)
btnPlus.Size = UDim2.new(0.48, 0, 0, 30)
btnPlus.Position = UDim2.new(0.52, 0, 0, 175)
btnPlus.BackgroundColor3 = Config.colors.panel
btnPlus.Text = "+5"
btnPlus.TextColor3 = Config.colors.accent
btnPlus.Font = Enum.Font.SourceSansBold
btnPlus.TextSize = 12
addCorner(btnPlus, 7)
addStroke(btnPlus, Config.colors.line, 1, 0.3)

btnMinus.MouseButton1Click:Connect(function()
	Config.radius = math.clamp(Config.radius - 5, 5, 100)
	radiusLabel.Text = "Radius: " .. Config.radius .. " studs"
end)

btnPlus.MouseButton1Click:Connect(function()
	Config.radius = math.clamp(Config.radius + 5, 5, 100)
	radiusLabel.Text = "Radius: " .. Config.radius .. " studs"
end)

local stateInfo = Instance.new("TextLabel", pageRadar)
stateInfo.Size = UDim2.new(1, 0, 0, 36)
stateInfo.Position = UDim2.new(0, 0, 1, -78)
stateInfo.BackgroundColor3 = Config.colors.panel
stateInfo.Font = Enum.Font.SourceSansBold
stateInfo.TextSize = 12
stateInfo.TextColor3 = Config.colors.accent
stateInfo.Text = "Scanning..."
stateInfo.TextWrapped = true
addCorner(stateInfo, 7)

local manualResetBtn = Instance.new("TextButton", pageRadar)
manualResetBtn.Size = UDim2.new(1, 0, 0, 36)
manualResetBtn.Position = UDim2.new(0, 0, 1, -36)
manualResetBtn.BackgroundColor3 = Color3.fromRGB(40, 15, 15)
manualResetBtn.Text = "Force Reset / Escape"
manualResetBtn.TextColor3 = Config.colors.danger
manualResetBtn.Font = Enum.Font.SourceSansBold
manualResetBtn.TextSize = 13
addCorner(manualResetBtn, 8)
addStroke(manualResetBtn, Config.colors.danger, 1.5, 0.2)

function Config.setStatus(msg, color)
	stateInfo.Text = msg
	stateInfo.TextColor3 = color
	StatusDot.BackgroundColor3 = color
	WindowStroke.Color = color
end

function Config.setIdleStatus()
	stateInfo.Text = "Radar Paused"
	stateInfo.TextColor3 = Config.colors.txtDim
	StatusDot.BackgroundColor3 = Config.colors.txtDim
	WindowStroke.Color = Config.colors.accent
end

-- تبويب Tools
local refreshToolsBtn = Instance.new("TextButton", pageTools)
refreshToolsBtn.Size = UDim2.new(1, 0, 0, 30)
refreshToolsBtn.BackgroundColor3 = Config.colors.btn
refreshToolsBtn.Text = "Scan / Refresh Tools"
refreshToolsBtn.TextColor3 = Config.colors.accent
refreshToolsBtn.Font = Enum.Font.SourceSansBold
refreshToolsBtn.TextSize = 12
addCorner(refreshToolsBtn, 7)
addStroke(refreshToolsBtn, Config.colors.line, 1, 0.3)

local toolsScroll = Instance.new("ScrollingFrame", pageTools)
toolsScroll.Size = UDim2.new(1, 0, 1, -36)
toolsScroll.Position = UDim2.new(0, 0, 0, 36)
toolsScroll.BackgroundTransparency = 1
toolsScroll.ScrollBarThickness = 3
toolsScroll.ScrollBarImageColor3 = Config.colors.accent

local toolsList = Instance.new("UIListLayout", toolsScroll)
toolsList.Padding = UDim.new(0, 4)

local function refreshToolsList()
	for _, child in ipairs(toolsScroll:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end
	local seen = {}
	local function collect(root)
		if not root then return end
		for _, desc in ipairs(root:GetDescendants()) do
			if desc:IsA("Tool") and not seen[desc.Name] then
				seen[desc.Name] = true
				if Config.bannedTools[desc.Name] == nil then
					Config.bannedTools[desc.Name] = Config.isSuspiciousTool(desc.Name)
				end
			end
		end
	end
	collect(StarterPack)
	collect(ReplicatedStorage)
	collect(workspace)
	for _, plr in ipairs(Players:GetPlayers()) do
		collect(plr:FindFirstChild("Backpack"))
		collect(plr.Character)
	end

	local count = 0
	for toolName in pairs(seen) do
		count += 1
		local btn = Instance.new("TextButton", toolsScroll)
		btn.Size = UDim2.new(1, -6, 0, 28)
		btn.BackgroundColor3 = Config.colors.btn
		btn.Font = Enum.Font.SourceSansBold
		btn.TextSize = 11
		btn.TextXAlignment = Enum.TextXAlignment.Left
		addCorner(btn, 6)
		local stroke = addStroke(btn, Config.colors.line, 1, 0.4)

		local function updateBtn()
			if Config.bannedTools[toolName] then
				btn.Text = " [WATCH] " .. toolName
				btn.TextColor3 = Config.colors.danger
				stroke.Color = Config.colors.danger
			else
				btn.Text = " [IGNORE] " .. toolName
				btn.TextColor3 = Config.colors.txtDim
				stroke.Color = Config.colors.line
			end
		end
		updateBtn()
		btn.MouseButton1Click:Connect(function()
			Config.bannedTools[toolName] = not Config.bannedTools[toolName]
			updateBtn()
		end)
	end
	toolsScroll.CanvasSize = UDim2.new(0, 0, 0, count * 32)
end
refreshToolsBtn.MouseButton1Click:Connect(refreshToolsList)

-- تبويب Safe
local refreshSafeBtn = Instance.new("TextButton", pageSafe)
refreshSafeBtn.Size = UDim2.new(1, 0, 0, 30)
refreshSafeBtn.BackgroundColor3 = Config.colors.btn
refreshSafeBtn.Text = "Refresh Players"
refreshSafeBtn.TextColor3 = Config.colors.accent
refreshSafeBtn.Font = Enum.Font.SourceSansBold
refreshSafeBtn.TextSize = 12
addCorner(refreshSafeBtn, 7)
addStroke(refreshSafeBtn, Config.colors.line, 1, 0.3)

local safeScroll = Instance.new("ScrollingFrame", pageSafe)
safeScroll.Size = UDim2.new(1, 0, 1, -36)
safeScroll.Position = UDim2.new(0, 0, 0, 36)
safeScroll.BackgroundTransparency = 1
safeScroll.ScrollBarThickness = 3
safeScroll.ScrollBarImageColor3 = Config.colors.accent

local safeList = Instance.new("UIListLayout", safeScroll)
safeList.Padding = UDim.new(0, 4)

local function refreshSafeList()
	for _, child in ipairs(safeScroll:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end
	local count = 0
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			count += 1
			local btn = Instance.new("TextButton", safeScroll)
			btn.Size = UDim2.new(1, -6, 0, 28)
			btn.BackgroundColor3 = Config.colors.btn
			btn.Font = Enum.Font.SourceSansBold
			btn.TextSize = 11
			btn.TextXAlignment = Enum.TextXAlignment.Left
			addCorner(btn, 6)
			local stroke = addStroke(btn, Config.colors.line, 1, 0.4)

			local function updateBtn()
				if Config.safePlayers[plr.Name] then
					btn.Text = " [SAFE] " .. plr.DisplayName
					btn.TextColor3 = Config.colors.accent
					stroke.Color = Config.colors.accent
				else
					btn.Text = " [NORMAL] " .. plr.DisplayName
					btn.TextColor3 = Config.colors.txt
					stroke.Color = Config.colors.line
				end
			end
			updateBtn()
			btn.MouseButton1Click:Connect(function()
				Config.safePlayers[plr.Name] = not Config.safePlayers[plr.Name]
				updateBtn()
			end)
		end
	end
	safeScroll.CanvasSize = UDim2.new(0, 0, 0, count * 32)
end
refreshSafeBtn.MouseButton1Click:Connect(refreshSafeList)

-- أزرار الأنماط
btnMyPos.MouseButton1Click:Connect(function()
	Config.returnMode = "My Pos"
	btnMyPos.BackgroundColor3 = Config.colors.btn
	btnMyPos.TextColor3 = Config.colors.accent
	strokeMyPos.Color = Config.colors.accent
	strokeMyPos.Transparency = 0
	btnCopPos.BackgroundColor3 = Config.colors.panel
	btnCopPos.TextColor3 = Config.colors.txtDim
	strokeCopPos.Color = Config.colors.line
	strokeCopPos.Transparency = 0.3
end)

btnCopPos.MouseButton1Click:Connect(function()
	Config.returnMode = "Cop Pos"
	btnCopPos.BackgroundColor3 = Config.colors.btn
	btnCopPos.TextColor3 = Config.colors.danger
	strokeCopPos.Color = Config.colors.danger
	strokeCopPos.Transparency = 0
	btnMyPos.BackgroundColor3 = Config.colors.panel
	btnMyPos.TextColor3 = Config.colors.txtDim
	strokeMyPos.Color = Config.colors.line
	strokeMyPos.Transparency = 0.3
end)

btnManualCheck.MouseButton1Click:Connect(function()
	Config.checkMode = "Manual"
	btnManualCheck.BackgroundColor3 = Config.colors.btn
	btnManualCheck.TextColor3 = Config.colors.accent
	strokeManualCheck.Color = Config.colors.accent
	strokeManualCheck.Transparency = 0
	btnAutoCheck.BackgroundColor3 = Config.colors.panel
	btnAutoCheck.TextColor3 = Config.colors.txtDim
	strokeAutoCheck.Color = Config.colors.line
	strokeAutoCheck.Transparency = 0.3
end)

btnAutoCheck.MouseButton1Click:Connect(function()
	Config.checkMode = "Auto"
	btnAutoCheck.BackgroundColor3 = Config.colors.btn
	btnAutoCheck.TextColor3 = Config.colors.accent
	strokeAutoCheck.Color = Config.colors.accent
	strokeAutoCheck.Transparency = 0
	btnManualCheck.BackgroundColor3 = Config.colors.panel
	btnManualCheck.TextColor3 = Config.colors.txtDim
	strokeManualCheck.Color = Config.colors.line
	strokeManualCheck.Transparency = 0.3
end)

-- حلقة الرادار والمنطق الأصلي
if workspace:FindFirstChild("IraqRadarRing5") then
	workspace.IraqRadarRing5:Destroy()
end

local RingPart = Instance.new("Part")
RingPart.Name = "IraqRadarRing5"
RingPart.Shape = Enum.PartType.Cylinder
RingPart.Material = Enum.Material.ForceField
RingPart.Color = Config.colors.accent
RingPart.Transparency = 0.55
RingPart.Anchored = true
RingPart.CanCollide = false
RingPart.CanTouch = false
RingPart.CanQuery = false
RingPart.Size = Vector3.new(0.15, Config.radius * 2, Config.radius * 2)
RingPart.Parent = workspace

local heartbeatConn = nil
local lastSavedCFrame = nil
local lastCopCFrame = nil
local isResetting = false
local dragStuckFrames = 0
local lastPos = nil

local function findNearbyCuffer(originPos)
	local ox, oz = originPos.X, originPos.Z
	local maxDistSq = Config.radius * Config.radius
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and not Config.safePlayers[plr.Name] then
			local pChar = plr.Character
			local pRoot = pChar and pChar:FindFirstChild("HumanoidRootPart")
			if pChar and pRoot then
				local dx = pRoot.Position.X - ox
				local dz = pRoot.Position.Z - oz
				if (dx * dx + dz * dz) <= maxDistSq then
					for _, item in ipairs(pChar:GetChildren()) do
						if item:IsA("Tool") then
							if Config.bannedTools[item.Name] == nil then
								Config.bannedTools[item.Name] = Config.isSuspiciousTool(item.Name)
							end
							if Config.bannedTools[item.Name] then
								return true, plr.DisplayName, item.Name, pRoot.CFrame
							end
						end
					end
				end
			end
		end
	end
	return false, nil, nil, nil
end

local function triggerResetAndReturn()
	if isResetting then return end
	isResetting = true
	dragStuckFrames = 0
	lastPos = nil

	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		Config.setStatus("Cuff/Restraint Detected! Resetting...", Config.colors.danger)
		hum.Health = 0
		LocalPlayer.CharacterAdded:Wait()
		local newChar = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
		local newRoot = newChar:WaitForChild("HumanoidRootPart", 5)
		if newRoot then
			task.wait(0.5)
			if Config.returnMode == "My Pos" and lastSavedCFrame then
				newRoot.CFrame = lastSavedCFrame
				Config.setStatus("Returned to My Pos", Config.colors.accent)
			elseif Config.returnMode == "Cop Pos" and lastCopCFrame then
				newRoot.CFrame = lastCopCFrame
				Config.setStatus("Returned to Cop Pos", Config.colors.danger)
			else
				Config.setStatus("Respawned", Config.colors.accent)
			end
		end
	end

	task.wait(1.5)
	isResetting = false
end

manualResetBtn.MouseButton1Click:Connect(function()
	if Config.active then
		triggerResetAndReturn()
	else
		Config.setStatus("Enable Radar First", Config.colors.danger)
	end
end)

local function stepRadar()
	if not Config.active then return end
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not root or not hum then return end

	local pos = root.Position
	local found, cufferName, toolName, copCFrame = findNearbyCuffer(pos)

	RingPart.Size = Vector3.new(0.15, Config.radius * 2, Config.radius * 2)
	RingPart.Transparency = 0.55
	RingPart.CFrame = CFrame.new(pos.X, pos.Y - 2.8, pos.Z) * CFrame.Angles(0, 0, math.rad(90))

	if found then
		RingPart.Color = Config.colors.danger
		Config.setStatus("Danger: " .. cufferName .. " (" .. toolName .. ")", Config.colors.danger)
		lastCopCFrame = copCFrame

		if not isResetting then
			if hum.WalkSpeed <= 2 or root.Anchored or hum.PlatformStand then
				triggerResetAndReturn()
			end

			for _, child in ipairs(char:GetChildren()) do
				if child:IsA("Tool") and Config.isSuspiciousTool(child.Name) then
					triggerResetAndReturn()
					break
				end
			end

			if Config.checkMode == "Manual" then
				if hum.MoveDirection.Magnitude > 0 and root.AssemblyLinearVelocity.Magnitude < 0.5 then
					dragStuckFrames += 1
					if dragStuckFrames >= 10 then
						triggerResetAndReturn()
					end
				else
					dragStuckFrames = 0
				end
			elseif Config.checkMode == "Auto" then
				if lastPos then
					local dx = pos.X - lastPos.X
					local dz = pos.Z - lastPos.Z
					if math.sqrt(dx * dx + dz * dz) > 3.5 then
						triggerResetAndReturn()
					end
				end

				if not isResetting then
					for _, part in ipairs(root:GetConnectedParts()) do
						if not part:IsDescendantOf(char) and not part.Anchored then
							for _, plr in ipairs(Players:GetPlayers()) do
								if plr ~= LocalPlayer and plr.Character and part:IsDescendantOf(plr.Character) then
									triggerResetAndReturn()
									break
								end
							end
						end
						if isResetting then break end
					end
				end
			end
		end
	else
		RingPart.Color = Config.colors.accent
		dragStuckFrames = 0
		if not isResetting then
			Config.setStatus("Safe - Scanning within " .. Config.radius .. " studs", Config.colors.accent)
			lastSavedCFrame = root.CFrame
		end
	end

	if not isResetting then
		lastPos = pos
	end
end

local function stopRadar()
	if heartbeatConn then
		heartbeatConn:Disconnect()
		heartbeatConn = nil
	end
	dragStuckFrames = 0
	lastPos = nil
	RingPart.Transparency = 1
	Config.setIdleStatus()
end

local function startRadar()
	stopRadar()
	heartbeatConn = RunService.Heartbeat:Connect(stepRadar)
end

startRadarBtn.MouseButton1Click:Connect(function()
	Config.active = not Config.active
	if Config.active then
		startRadarBtn.Text = "Radar: ON"
		startRadarBtn.TextColor3 = Config.colors.accent
		startRadarStroke.Color = Config.colors.accent
		tweenProp(startRadarStroke, TweenInfo.new(0.2), { Color = Config.colors.accent, Transparency = 0 })
		startRadar()
	else
		startRadarBtn.Text = "Radar: OFF"
		startRadarBtn.TextColor3 = Config.colors.txt
		startRadarStroke.Color = Config.colors.line
		tweenProp(startRadarStroke, TweenInfo.new(0.2), { Color = Config.colors.line, Transparency = 0.3 })
		stopRadar()
	end
end)

local windowVisible = true
FloatBtn.MouseButton1Click:Connect(function()
	windowVisible = not windowVisible
	Window.Visible = windowVisible
	if windowVisible then
		refreshToolsList()
		refreshSafeList()
		tweenProp(FloatBtn, TweenInfo.new(0.2), { BackgroundColor3 = Config.colors.btn })
	else
		tweenProp(FloatBtn, TweenInfo.new(0.2), { BackgroundColor3 = Config.colors.panel })
	end
end)

if Config.active then
	startRadar()
end

print("Iraq_SecRadar5 Loaded for " .. LocalPlayer.Name)
