-- SPDX-License-Identifier: LicenseRef-CLL-2.0
-- Copyright (c) 2026 Canyon Lake Labs
-- Main menu. It shows when you join and every time you respawn (and with M, or the MENU button on a phone): a column of buttons over a dark
-- gradient, and the camera slowly drifts through the control room (reactor panel, buttons, side panel, turbines) behind it. PLAY closes it.
--   HARD MODE: on a public server it sends you to the public hard server (see MainMenuServer), and inside it the button takes you back to a
--   normal server. On a private server (or Studio) the owner / admins switch the hard preset on and off.
--   Phones and tablets: bigger touch layout that fits a small screen, plus a MENU button to bring the menu back.
-- Edit SHOTS to change the fly-through.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("MainMenuEvent")
local ACCENT = Color3.fromRGB(84, 215, 198)
local GOLD = Color3.fromRGB(246, 196, 112)
local BG = Color3.fromRGB(5, 12, 20)
local PANEL = Color3.fromRGB(10, 21, 32)
local TEXT = Color3.fromRGB(239, 245, 249)
local MUTED = Color3.fromRGB(139, 163, 181)

local SHOT_TIME = 9
local SHOTS = {      -- each shot orbits a target: { target, radius, camera height, start angle, end angle (degrees) } - all checked for clear sight lines
	{ Vector3.new(27, 3.5, -12), 6, 5.5, 90, 135 },      -- the reactor panel and rod dials
	{ Vector3.new(27, 2.8, -9), 6, 4.5, 75, 150 },       -- buttons and switches
	{ Vector3.new(32, 2.8, 10), 6, 5.5, 150, 210 },      -- the side panel
	{ Vector3.new(30, 4, 36), 6, 5.5, 285, 330 },        -- the turbines
	{ Vector3.new(24, 2.8, 40), 6, 5.5, 15, 90 },        -- the far panel
}

local gui = Instance.new("ScreenGui")
gui.Name = "MainMenu"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 100
gui.Parent = player:WaitForChild("PlayerGui")

local fade = Instance.new("Frame")        -- black between camera shots
fade.Size = UDim2.fromScale(1, 1)
fade.BackgroundColor3 = Color3.new(0, 0, 0)
fade.BackgroundTransparency = 1
fade.BorderSizePixel = 0
fade.ZIndex = 1
fade.Parent = gui

local shade = Instance.new("Frame")       -- dark on the left, clear on the right
shade.Size = UDim2.fromScale(1, 1)
shade.BackgroundColor3 = Color3.fromRGB(3, 9, 16)
shade.BorderSizePixel = 0
shade.ZIndex = 2
shade.Active = true
shade.Parent = gui
local grad = Instance.new("UIGradient")
grad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(2, 8, 13)),
	ColorSequenceKeypoint.new(0.55, Color3.fromRGB(5, 20, 29)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 35, 43)),
})
grad.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.02), NumberSequenceKeypoint.new(0.5, 0.35), NumberSequenceKeypoint.new(1, 0.86) })
grad.Parent = shade

local root = Instance.new("Frame")        -- everything sits in here so one UIScale fits any screen
root.BackgroundTransparency = 1
root.Size = UDim2.fromOffset(1920, 1080)
root.ZIndex = 3
root.Parent = gui
local scale = Instance.new("UIScale") scale.Parent = root

local title = Instance.new("TextLabel")
title.Name = "Title"
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBlack
title.TextColor3 = TEXT
title.TextStrokeColor3 = Color3.fromRGB(2, 20, 26)
title.TextStrokeTransparency = 0.62
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "THE UNIT 4"
title.ZIndex = 6
title.Parent = root
local titleStroke = Instance.new("UIStroke", title)
titleStroke.Color = ACCENT
titleStroke.Thickness = 2
titleStroke.Transparency = 0.62

local titleRule = Instance.new("Frame")
titleRule.Name = "TitleRule"
titleRule.BackgroundColor3 = ACCENT
titleRule.BorderSizePixel = 0
titleRule.ZIndex = 5
titleRule.Parent = root

local subtitle = Instance.new("TextLabel")
subtitle.Name = "Subtitle"
subtitle.BackgroundTransparency = 1
subtitle.Font = Enum.Font.GothamBold
subtitle.Text = "CONTROL ROOM SIMULATOR  //  RBMK-1000"
subtitle.TextColor3 = ACCENT
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.ZIndex = 6
subtitle.Parent = root

local badge = Instance.new("TextLabel")
badge.Name = "BuildBadge"
badge.BackgroundColor3 = Color3.fromRGB(8, 34, 40)
badge.BackgroundTransparency = 0.15
badge.Font = Enum.Font.GothamBold
badge.Text = "CLL // SOURCE BUILD"
badge.TextColor3 = GOLD
badge.ZIndex = 6
badge.Parent = root
Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 4)
local badgeStroke = Instance.new("UIStroke", badge)
badgeStroke.Color = Color3.fromRGB(45, 94, 102)
badgeStroke.Thickness = 1

local brandPanel = Instance.new("Frame")
brandPanel.Name = "BrandPanel"
brandPanel.BackgroundColor3 = PANEL
brandPanel.BackgroundTransparency = 0.22
brandPanel.BorderSizePixel = 0
brandPanel.ClipsDescendants = true
brandPanel.ZIndex = 3
brandPanel.Parent = root
Instance.new("UICorner", brandPanel).CornerRadius = UDim.new(0, 18)
local brandStroke = Instance.new("UIStroke", brandPanel)
brandStroke.Color = Color3.fromRGB(42, 86, 94)
brandStroke.Thickness = 1

local bigMark = Instance.new("TextLabel")
bigMark.BackgroundTransparency = 1
bigMark.Font = Enum.Font.GothamBlack
bigMark.Text = "04"
bigMark.TextColor3 = ACCENT
bigMark.TextTransparency = 0.78
bigMark.TextXAlignment = Enum.TextXAlignment.Left
bigMark.TextYAlignment = Enum.TextYAlignment.Top
bigMark.ZIndex = 4
bigMark.Parent = brandPanel

local brandTitle = Instance.new("TextLabel")
brandTitle.BackgroundTransparency = 1
brandTitle.Font = Enum.Font.GothamBlack
brandTitle.Text = "RBMK-1000"
brandTitle.TextColor3 = GOLD
brandTitle.TextXAlignment = Enum.TextXAlignment.Left
brandTitle.ZIndex = 4
brandTitle.Parent = brandPanel

local brandSub = Instance.new("TextLabel")
brandSub.BackgroundTransparency = 1
brandSub.Font = Enum.Font.Gotham
brandSub.Text = "CONTROL ROOM  /  UNIT 4"
brandSub.TextColor3 = MUTED
brandSub.TextXAlignment = Enum.TextXAlignment.Left
brandSub.ZIndex = 4
brandSub.Parent = brandPanel

local brandRule = Instance.new("Frame")
brandRule.BackgroundColor3 = ACCENT
brandRule.BorderSizePixel = 0
brandRule.ZIndex = 4
brandRule.Parent = brandPanel

local brandFoot = Instance.new("TextLabel")
brandFoot.BackgroundTransparency = 1
brandFoot.Font = Enum.Font.GothamBold
brandFoot.Text = "CANYON LAKE LABS"
brandFoot.TextColor3 = TEXT
brandFoot.TextXAlignment = Enum.TextXAlignment.Left
brandFoot.ZIndex = 4
brandFoot.Parent = brandPanel

local brandFoot2 = Instance.new("TextLabel")
brandFoot2.BackgroundTransparency = 1
brandFoot2.Font = Enum.Font.Gotham
brandFoot2.Text = "SOURCE-AVAILABLE  •  CLL LICENSE 2.0"
brandFoot2.TextColor3 = MUTED
brandFoot2.TextXAlignment = Enum.TextXAlignment.Left
brandFoot2.ZIndex = 4
brandFoot2.Parent = brandPanel

local grid = Instance.new("Frame")
grid.Name = "Grid"
grid.BackgroundTransparency = 1
grid.Size = UDim2.fromOffset(1920, 1080)
grid.ZIndex = 2
grid.Parent = root
for i = 0, 11 do
	local line = Instance.new("Frame")
	line.BackgroundColor3 = ACCENT
	line.BackgroundTransparency = 0.93
	line.BorderSizePixel = 0
	line.Position = UDim2.fromOffset(i * 160, 0)
	line.Size = UDim2.new(0, 1, 1, 0)
	line.ZIndex = 2
	line.Parent = grid
end
for i = 0, 6 do
	local line = Instance.new("Frame")
	line.BackgroundColor3 = ACCENT
	line.BackgroundTransparency = 0.94
	line.BorderSizePixel = 0
	line.Position = UDim2.fromOffset(0, i * 180)
	line.Size = UDim2.new(1, 0, 0, 1)
	line.ZIndex = 2
	line.Parent = grid
end

local footer = Instance.new("TextLabel")
footer.Name = "Footer"
footer.BackgroundTransparency = 1
footer.Font = Enum.Font.Gotham
footer.Text = "CANYON LAKE LABS  •  CLL LICENSE 2.0  •  SOURCE BUILD"
footer.TextColor3 = MUTED
footer.TextXAlignment = Enum.TextXAlignment.Left
footer.ZIndex = 5
footer.Parent = root

local buttons = {}
local function button(text, order, primary)
	local b = Instance.new("TextButton")
	b.BackgroundColor3 = primary and ACCENT or PANEL
	b.BackgroundTransparency = primary and 0.04 or 0.08
	b.AutoButtonColor = false
	b.Font = Enum.Font.GothamBold
	b.TextColor3 = primary and Color3.fromRGB(4, 16, 20) or TEXT
	b.Text = string.upper(text)
	b.TextXAlignment = Enum.TextXAlignment.Left
	b.ZIndex = 5
	b.ClipsDescendants = true
	b.Parent = root
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
	local padding = Instance.new("UIPadding", b)
	padding.PaddingLeft = UDim.new(0, 24)
	local stroke = Instance.new("UIStroke", b)
	stroke.Color = primary and Color3.fromRGB(137, 242, 224) or Color3.fromRGB(38, 72, 84)
	stroke.Thickness = 1
	local bar = Instance.new("Frame")
	bar.BackgroundColor3 = primary and GOLD or ACCENT
	bar.BackgroundTransparency = primary and 0.05 or 0.22
	bar.BorderSizePixel = 0
	bar.Position = UDim2.new(0, 0, 0, 10)
	bar.Size = UDim2.new(0, 4, 1, -20)
	bar.ZIndex = 6
	bar.Parent = b
	Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 2)
	b.MouseEnter:Connect(function()
		TweenService:Create(b, TweenInfo.new(0.14), {
			BackgroundColor3 = primary and Color3.fromRGB(119, 240, 220) or Color3.fromRGB(18, 42, 54),
			BackgroundTransparency = 0,
		}):Play()
		stroke.Color = GOLD
	end)
	b.MouseLeave:Connect(function()
		TweenService:Create(b, TweenInfo.new(0.2), {
			BackgroundColor3 = primary and ACCENT or PANEL,
			BackgroundTransparency = primary and 0.04 or 0.08,
		}):Play()
		stroke.Color = primary and Color3.fromRGB(137, 242, 224) or Color3.fromRGB(38, 72, 84)
	end)
	buttons[order] = b
	return b
end
local play = button("Play", 1, true)
local hardBtn = button("Hard Mode", 2)
local modernBtn = button("Modern", 3)
local rebuildBtn = button("Rebuild", 4)
local creditsBtn = button("Credits", 5)
local settingsBtn = button("Settings", 6)
local helpBtn = button("Help", 7)

-- the text card next to the buttons
local card = Instance.new("Frame")
card.Size = UDim2.fromOffset(520, 280)
card.BackgroundColor3 = PANEL
card.BackgroundTransparency = 0.06
card.Visible = false
card.ZIndex = 3
card.Parent = root
Instance.new("UICorner", card).CornerRadius = UDim.new(0, 14)
local cs = Instance.new("UIStroke", card) cs.Color = ACCENT cs.Thickness = 1
local cardTitle = Instance.new("TextLabel")
cardTitle.BackgroundTransparency = 1
cardTitle.Position = UDim2.fromOffset(20, 14)
cardTitle.Size = UDim2.new(1, -40, 0, 28)
cardTitle.Font = Enum.Font.GothamBold
cardTitle.TextSize = 22
cardTitle.TextColor3 = GOLD
cardTitle.TextXAlignment = Enum.TextXAlignment.Left
cardTitle.ZIndex = 4
cardTitle.Parent = card
local cardBody = Instance.new("TextLabel")
cardBody.BackgroundTransparency = 1
cardBody.Position = UDim2.fromOffset(20, 50)
cardBody.Size = UDim2.new(1, -40, 1, -64)
cardBody.Font = Enum.Font.Gotham
cardBody.TextSize = 16
cardBody.TextColor3 = Color3.fromRGB(209, 224, 232)
cardBody.TextXAlignment = Enum.TextXAlignment.Left
cardBody.TextYAlignment = Enum.TextYAlignment.Top
cardBody.TextWrapped = true
cardBody.ZIndex = 4
cardBody.Parent = card
local function showCard(t, body)
	if card.Visible and cardTitle.Text == t then card.Visible = false return end
	cardTitle.Text, cardBody.Text = t, body
	card.Visible = true
end

-- ------------------------------------------------------------------ layout (desktop, or a compact one for phones / small windows)
local setCard      -- (the Settings card, made below)
local function layout()
	local cam = workspace.CurrentCamera
	local v = cam and cam.ViewportSize or Vector2.new(1920, 1080)
	local compact = UserInputService.TouchEnabled or v.Y < 650
	if compact then
		scale.Scale = math.clamp(math.min(v.Y / 620, v.X / 920), 0.4, 1.6) * (player:GetAttribute("InterfaceSize") or 1)
		title.Position, title.Size, title.TextSize = UDim2.fromOffset(50, 18), UDim2.fromOffset(700, 64), 52
		titleRule.Position, titleRule.Size = UDim2.fromOffset(50, 84), UDim2.fromOffset(260, 3)
		subtitle.Position, subtitle.Size, subtitle.TextSize = UDim2.fromOffset(50, 90), UDim2.fromOffset(600, 22), 13
		badge.Position, badge.Size, badge.TextSize = UDim2.fromOffset(50, 116), UDim2.fromOffset(240, 24), 11
		for i, b in ipairs(buttons) do
			b.Position = UDim2.fromOffset(50, 155 + 64 * (i - 1))
			b.Size = UDim2.fromOffset(300, 50)
			b.TextSize = 20
		end
		card.Position = UDim2.fromOffset(390, 155)
		if setCard then setCard.Position = UDim2.fromOffset(390, 155) end
		grid.Visible = false
		brandPanel.Visible = false
		footer.Visible = false
	else
		scale.Scale = math.clamp(math.min(v.X / 1920, v.Y / 1080), 0.5, 1.5) * (player:GetAttribute("InterfaceSize") or 1)
		title.Position, title.Size, title.TextSize = UDim2.fromOffset(190, 195), UDim2.fromOffset(900, 105), 92
		titleRule.Position, titleRule.Size = UDim2.fromOffset(195, 307), UDim2.fromOffset(300, 3)
		subtitle.Position, subtitle.Size, subtitle.TextSize = UDim2.fromOffset(195, 320), UDim2.fromOffset(720, 28), 16
		badge.Position, badge.Size, badge.TextSize = UDim2.fromOffset(195, 354), UDim2.fromOffset(270, 28), 12
		for i, b in ipairs(buttons) do
			b.Position = UDim2.fromOffset(190, 420 + 80 * (i - 1))
			b.Size = UDim2.fromOffset(340, 60)
			b.TextSize = 24
		end
		card.Position = UDim2.fromOffset(570, 420)
		if setCard then setCard.Position = UDim2.fromOffset(570, 420) end
		grid.Visible = true
		brandPanel.Visible = true
		footer.Visible = true
		footer.Position, footer.Size, footer.TextSize = UDim2.fromOffset(190, 1012), UDim2.fromOffset(1400, 24), 12
		brandPanel.Position, brandPanel.Size = UDim2.fromOffset(1120, 190), UDim2.fromOffset(620, 650)
		bigMark.Position, bigMark.Size, bigMark.TextSize = UDim2.fromOffset(24, 10), UDim2.fromOffset(300, 260), 230
		brandTitle.Position, brandTitle.Size, brandTitle.TextSize = UDim2.fromOffset(36, 286), UDim2.fromOffset(300, 34), 24
		brandSub.Position, brandSub.Size, brandSub.TextSize = UDim2.fromOffset(36, 322), UDim2.fromOffset(420, 24), 13
		brandRule.Position, brandRule.Size = UDim2.fromOffset(36, 362), UDim2.fromOffset(280, 2)
		brandFoot.Position, brandFoot.Size, brandFoot.TextSize = UDim2.fromOffset(36, 384), UDim2.fromOffset(380, 24), 13
		brandFoot2.Position, brandFoot2.Size, brandFoot2.TextSize = UDim2.fromOffset(36, 410), UDim2.fromOffset(500, 22), 11
	end
end
layout()
TweenService:Create(titleRule, TweenInfo.new(2.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
	BackgroundTransparency = 0.55,
}):Play()
TweenService:Create(brandStroke, TweenInfo.new(3.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
	Transparency = 0.45,
}):Play()
player:GetAttributeChangedSignal("InterfaceSize"):Connect(function() layout() end)

-- ------------------------------------------------------------------ hard mode, credits, help
local function canChange() return player:GetAttribute("SettingsAccess") == true end
local publicServer = ReplicatedStorage:GetAttribute("PublicServer") ~= false      -- (the server sets it: PrivateServerId cannot be read on the client)
local HARD_TEXT = "Xenon and iodine poisoning, no automatic protection (APS) and faster bearing wear."
local function refresh()
	local on = ReplicatedStorage:GetAttribute("HardMode") == true
	hardBtn.Text = on and "HARD MODE: ON" or "HARD MODE"
	hardBtn.BackgroundColor3 = on and Color3.fromRGB(126, 38, 50) or PANEL
end
refresh()
ReplicatedStorage:GetAttributeChangedSignal("HardMode"):Connect(refresh)

hardBtn.Activated:Connect(function()
	local on = ReplicatedStorage:GetAttribute("HardMode") == true
	if publicServer and not RunService:IsStudio() then
		if on then      -- you are in the public hard server: Hard Mode off = back to a normal server
			showCard("Hard Mode", "Taking you back to a normal server...")
			remote:FireServer("normal")
		else
			showCard("Hard Mode", "Sending you to the public hard server...\n" .. HARD_TEXT)
			remote:FireServer("hard", true)
		end
	elseif canChange() then      -- private server / Studio: the owner switches it on and off
		remote:FireServer("hard", not on)
		showCard("Hard Mode", (on and "Hard mode off." or "Hard mode on.") .. "\n" .. HARD_TEXT)
	else
		showCard("Hard Mode", "Only the server owner or an admin can switch hard mode on a private server.\n" .. HARD_TEXT)
	end
end)
remote.OnClientEvent:Connect(function(action, text, title)
	if action == "note" then
		if setCard then setCard.Visible = false end
		cardTitle.Text, cardBody.Text, card.Visible = title or "Hard Mode", tostring(text), true
	end
end)
modernBtn.Activated:Connect(function()
	if RunService:IsStudio() then
		showCard("Modern", "Teleporting does not work inside Studio. In the real game this takes you to:\nThe modernized version of the game: the SUIB monitors, hot spot and rods-out MTK boards, and the core map.")
		return
	end
	showCard("Modern", "Taking you there...\nThe modernized version of the game: the SUIB monitors, hot spot and rods-out MTK boards, and the core map.")
	remote:FireServer("modern")
end)
rebuildBtn.Activated:Connect(function()
	if RunService:IsStudio() then
		showCard("Rebuild", "Teleporting does not work inside Studio. In the real game this takes you to:\nThe rebuilt version of the plant.")
		return
	end
	showCard("Rebuild", "Taking you there...\nThe rebuilt version of the plant.")
	remote:FireServer("rebuild")
end)
creditsBtn.Activated:Connect(function()
	showCard("Credits", "The Unit 4 - a nuclear power plant control room simulator.\n\nModelling and Programming: Delw2304\nCanyon Lake Labs: source maintenance, licensing and menu refresh\nAdditional contributions: community members and third-party components - see CONTRIBUTORS.md\nAI assistance: Claude by Anthropic (Opus 5.5, Fable 5.2 and Sonnet 5.5)\n\nThe Player: thank you for playing and being awesome!")
end)
helpBtn.Activated:Connect(function()
	showCard("Help", "Click or tap switches, buttons and rods on the panels.\nPick up a phone and talk in the chat.\nHold AZ-5 to scram.\nPress M (or the MENU button on a phone) to open this menu again.\nOn a phone: the + / - buttons on the right zoom, Reset Zoom puts it back, RUN sprints.")
end)

local show      -- (defined further down)
-- ------------------------------------------------------------------ Settings: personal options for everyone (this session, client side only)
setCard = Instance.new("Frame")
setCard.Size = UDim2.fromOffset(520, 562)
setCard.BackgroundColor3 = PANEL
setCard.BackgroundTransparency = 0.06
setCard.Visible = false
setCard.ZIndex = 3
setCard.Parent = root
Instance.new("UICorner", setCard).CornerRadius = UDim.new(0, 14)
local scs = Instance.new("UIStroke", setCard) scs.Color = ACCENT scs.Thickness = 1
layout()
local setTitle = Instance.new("TextLabel")
setTitle.BackgroundTransparency = 1
setTitle.Position = UDim2.fromOffset(20, 14)
setTitle.Size = UDim2.new(1, -40, 0, 28)
setTitle.Font = Enum.Font.GothamBold
setTitle.TextSize = 22
setTitle.TextColor3 = GOLD
setTitle.TextXAlignment = Enum.TextXAlignment.Left
setTitle.Text = "Settings"
setTitle.ZIndex = 4
setTitle.Parent = setCard

local function rowLabel(y, text)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Position = UDim2.fromOffset(20, y)
	l.Size = UDim2.new(1, -230, 0, 36)
	l.Font = Enum.Font.Gotham
	l.TextSize = 16
	l.TextColor3 = Color3.fromRGB(215, 218, 224)
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Text = text
	l.ZIndex = 4
	l.Parent = setCard
end
local function smallButton(x, y, w, text)
	local b = Instance.new("TextButton")
	b.Position = UDim2.new(1, x, 0, y)
	b.Size = UDim2.fromOffset(w, 36)
	b.BackgroundColor3 = Color3.fromRGB(14, 35, 44)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 16
	b.TextColor3 = TEXT
	b.Text = text
	b.ZIndex = 4
	b.Parent = setCard
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
	local s = Instance.new("UIStroke", b) s.Color = Color3.fromRGB(38, 92, 98)
	return b
end
-- an ON / OFF option (the attribute is true when it is switched OFF)
local function toggleRow(y, text, attr)
	rowLabel(y, text)
	local b = smallButton(-120, y, 100, "")
	local function paint()
		local on = player:GetAttribute(attr) ~= true
		b.Text = on and "ON" or "OFF"
		b.BackgroundColor3 = on and Color3.fromRGB(26, 112, 92) or Color3.fromRGB(32, 46, 58)
	end
	paint()
	b.Activated:Connect(function() player:SetAttribute(attr, player:GetAttribute(attr) ~= true and true or nil) paint() end)
end
-- a number option with - and + buttons
local function stepRow(y, text, attr, min, max, step, default, suffix)
	rowLabel(y, text)
	local minus = smallButton(-210, y, 40, "-")
	local plus = smallButton(-60, y, 40, "+")
	local value = Instance.new("TextLabel")
	value.BackgroundTransparency = 1
	value.Position = UDim2.new(1, -170, 0, y)
	value.Size = UDim2.fromOffset(110, 36)
	value.Font = Enum.Font.GothamBold
	value.TextSize = 16
	value.TextColor3 = Color3.new(1, 1, 1)
	value.ZIndex = 4
	value.Parent = setCard
	local function paint() value.Text = tostring(math.floor((player:GetAttribute(attr) or default) * (suffix == "%" and 100 or 1) + 0.5)) .. suffix end
	paint()
	local function change(d)
		local v = math.clamp(math.floor(((player:GetAttribute(attr) or default) + d * step) / step + 0.5) * step, min, max)
		player:SetAttribute(attr, v)
		paint()
	end
	minus.Activated:Connect(function() change(-1) end)
	plus.Activated:Connect(function() change(1) end)
end
stepRow(58, "Alarm volume", "AlarmVolume", 0, 10, 0.1, 1, "%")
stepRow(104, "Control room ambience", "AmbienceVolume", 0, 10, 0.1, 1, "%")
stepRow(150, "Field of view", "FieldOfView", 1, 120, 5, 70, "")
toggleRow(196, "Camera shake (explosions)", "NoCameraShake")
toggleRow(242, "Moving camera behind this menu", "StillMenuCamera")
stepRow(288, "Interface size", "InterfaceSize", 0.2, 5, 0.1, 1, "%")
toggleRow(334, "Plant announcements in chat", "NoAnnouncements")
toggleRow(380, "Show this menu when I respawn", "NoRespawnMenu")
toggleRow(426, "Control tooltips (hover text)", "NoTooltips")
-- the glow (outline) colour of the control you look at: click to cycle through the colours
do
	local GLOWS = {
		{ "White",  Color3.fromRGB(255, 255, 255) }, { "Yellow", Color3.fromRGB(255, 214, 64) }, { "Orange", Color3.fromRGB(255, 150, 40) },
		{ "Red",    Color3.fromRGB(255, 70, 70) },   { "Pink",   Color3.fromRGB(255, 110, 200) }, { "Purple", Color3.fromRGB(170, 110, 255) },
		{ "Blue",   Color3.fromRGB(80, 150, 255) },  { "Cyan",   Color3.fromRGB(70, 230, 240) },  { "Green",  Color3.fromRGB(90, 235, 110) },
	}
	rowLabel(472, "Tooltip glow colour")
	local b = smallButton(-150, 472, 130, "")
	local function current()
		local c = player:GetAttribute("TooltipGlow")
		for i, g in ipairs(GLOWS) do if c and g[2] == c then return i end end
		return 1
	end
	local function paint()
		local g = GLOWS[current()]
		b.Text = g[1]
		b.TextColor3 = g[2]
	end
	paint()
	b.Activated:Connect(function()
		local g = GLOWS[current() % #GLOWS + 1]
		player:SetAttribute("TooltipGlow", g[2])
		paint()
	end)
end
local setNote = Instance.new("TextLabel")
setNote.BackgroundTransparency = 1
setNote.Position = UDim2.fromOffset(20, 520)
setNote.Size = UDim2.new(1, -40, 0, 30)
setNote.Font = Enum.Font.Gotham
setNote.TextSize = 13
setNote.TextColor3 = Color3.fromRGB(150, 155, 165)
setNote.TextXAlignment = Enum.TextXAlignment.Left
setNote.Text = "These only change what you see and hear. They reset when you rejoin."
setNote.ZIndex = 4
setNote.Parent = setCard

settingsBtn.Activated:Connect(function()
	local open = not setCard.Visible
	card.Visible = false
	setCard.Visible = open
end)
local oldShowCard = showCard
showCard = function(...) setCard.Visible = false oldShowCard(...) end

-- the alarm volume setting scales the plant's alarm sounds on this client only (a sound the server changes becomes the new base volume)
local ALARMS = { ["SIUB-Emergency"] = true, ["rbmk turbine alarm"] = true, ["Turbine Warn"] = true, ["Turbine Scram"] = true, ["SUIB-Warning"] = true, ["SUZ"] = true, ["A3-5"] = true }
local alarmList, alarmState, lastScan = {}, {}, 0
task.spawn(function()
	while true do
		if os.clock() - lastScan > 15 then
			lastScan = os.clock()
			alarmList = {}
			for _, d in ipairs(workspace:GetDescendants()) do
				if d:IsA("Sound") and ALARMS[d.Name] then table.insert(alarmList, d) end
			end
		end
		local vol = player:GetAttribute("AlarmVolume") or 1
		if ReplicatedStorage:GetAttribute("AlarmsMuted") == true then vol = 0 end      -- the Alarm mute button on the panel
		for _, snd in ipairs(alarmList) do
			if snd.Parent then
				local st = alarmState[snd]
				if not st or snd.Volume ~= st.applied then st = { base = snd.Volume, applied = snd.Volume } alarmState[snd] = st end
				st.applied = st.base * vol
				snd.Volume = st.applied
			end
		end
		task.wait(0.3)
	end
end)

-- ------------------------------------------------------------------ camera fly-through
local camConn = nil
local function startCamera()
	local cam = workspace.CurrentCamera
	if not cam or camConn then return end
	cam.CameraType = Enum.CameraType.Scriptable
	cam.FieldOfView = 65
	local idx, t0, fading = 1, os.clock(), false
	camConn = RunService.RenderStepped:Connect(function()
		local a = SHOTS[idx]
		local t = os.clock() - t0
		local still = player:GetAttribute("StillMenuCamera") == true
		if not fading and not still and t > SHOT_TIME - 0.5 then
			fading = true
			TweenService:Create(fade, TweenInfo.new(0.5), { BackgroundTransparency = 0 }):Play()
			task.delay(0.55, function()
				idx = idx % #SHOTS + 1
				t0 = os.clock()
				fading = false
				TweenService:Create(fade, TweenInfo.new(0.6), { BackgroundTransparency = 1 }):Play()
			end)
		end
		local k = still and 0 or math.clamp(t / SHOT_TIME, 0, 1)
		local ang = math.rad(a[4] + (a[5] - a[4]) * k)
		cam.CFrame = CFrame.lookAt(Vector3.new(a[1].X + a[2] * math.cos(ang), a[3], a[1].Z + a[2] * math.sin(ang)), a[1])
	end)
end
local function stopCamera()
	if camConn then camConn:Disconnect() camConn = nil end
	fade.BackgroundTransparency = 1
	local cam = workspace.CurrentCamera
	if not cam then return end
	cam.CameraType = Enum.CameraType.Custom
	cam.FieldOfView = player:GetAttribute("FieldOfView") or 70
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then cam.CameraSubject = hum end
end

-- no walking around behind the menu. The character is frozen through its Humanoid (the PlayerModule is not in PlayerScripts here, so its
-- controls cannot be switched off), which also stops a phone's thumbstick.
local frozen = nil
local function setControls(on)
	if on then
		if frozen and frozen.hum.Parent then
			frozen.hum.WalkSpeed, frozen.hum.JumpPower, frozen.hum.JumpHeight = frozen.speed, frozen.power, frozen.height
		end
		frozen = nil
	else
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum and not (frozen and frozen.hum == hum) then
			frozen = { hum = hum, speed = hum.WalkSpeed, power = hum.JumpPower, height = hum.JumpHeight }
			hum.WalkSpeed, hum.JumpPower, hum.JumpHeight = 0, 0, 0
		end
	end
end

-- phones have no M key: a small MENU button (only while the menu is closed) brings it back
local menuGui = Instance.new("ScreenGui")
menuGui.Name = "MenuButton"
menuGui.ResetOnSpawn = false
menuGui.DisplayOrder = 99
menuGui.IgnoreGuiInset = true      -- really the corner of the screen
menuGui.Enabled = false
menuGui.Parent = player:WaitForChild("PlayerGui")
local menuButton = Instance.new("TextButton")
menuButton.AnchorPoint = Vector2.new(1, 0)
menuButton.Position = UDim2.new(1, -4, 0, 4)      -- squeezed into the very top right corner
menuButton.Size = UDim2.fromOffset(64, 28)
menuButton.BackgroundColor3 = PANEL
menuButton.BackgroundTransparency = 0.2
menuButton.Font = Enum.Font.GothamBold
menuButton.TextSize = 13
menuButton.TextColor3 = ACCENT
menuButton.Text = "MENU"
menuButton.Parent = menuGui
Instance.new("UICorner", menuButton).CornerRadius = UDim.new(0, 8)

show = function(open)
	if gui.Enabled == open and (camConn ~= nil) == open then return end
	gui.Enabled = open
	menuGui.Enabled = (not open) and UserInputService.TouchEnabled
	setControls(not open)
	if open then card.Visible = false setCard.Visible = false refresh() layout() startCamera() else stopCamera() end
end
menuButton.Activated:Connect(function() show(true) end)
play.Activated:Connect(function() show(false) end)
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.M then show(not gui.Enabled) end
end)
if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(layout) end
player.CharacterAdded:Connect(function()      -- the menu comes back every time you respawn (unless switched off in Settings)
	task.wait()
	if player:GetAttribute("NoRespawnMenu") then return end
	if camConn and workspace.CurrentCamera then workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable end      -- (the default camera script resets it on respawn)
	show(true)
	setControls(false)
end)
show(true)
