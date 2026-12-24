--[[
	AstralHub UI Library — مكتبة واجهة AstralHub
	Black & white editorial interface inspired by a profile-card layout:
	a large rounded window, an icon top bar, a big advertisement hero
	(where a character portrait would sit), side stat cards, and a
	Song Box music player along the bottom.

	Features
		Window (draggable, minimizable, closable, toggle key, resizable corners)
		Top bar with logo, icon buttons, avatar and window controls
		Advertisement hero: image / title / text / button, fully editable
		Side cards with stats (likes, views, version, status ...)
		Song Box player: playlist, play/pause, next/previous, seek bar,
			cover image, volume, shuffle and repeat
		Tabs, sections, buttons, toggles, sliders
		Dropdowns (single + multi), inputs, color pickers, keybinds
		Labels, paragraphs, dividers
		Notifications, themes (Mono Light / Mono Dark + custom)
		Arabic / English interface text (Language = "ar" | "en")
		Responsive layout: Desktop / Compact / Phone from ViewportSize,
			updated live on rotation or resize (Responsive = false to opt out)
		Flags registry + config save/load (JSON, executor filesystem)

	Usage
		local Library = loadstring(game:HttpGet(".../AstralHub/Library.luau"))()

		local Window = Library:CreateWindow({
			Name = "AstralHub",
			SubName = "Blox Fruits",
			Theme = "MonoLight",          -- or "MonoDark"
			Language = "ar",              -- or "en"
			ToggleKey = Enum.KeyCode.RightShift,
			Advertisement = {
				Title = "AstralHub",
				Text = "أقوى سكربت بلوكس فروت",
				Image = "rbxassetid://0", -- ضع صورة الإعلان هنا
				ButtonText = "ابدأ الآن",
				Callback = function() print("ad clicked") end,
			},
			Songs = {
				{ Name = "Song One", Artist = "Artist", Id = 123456789, Image = "rbxassetid://0" },
			},
		})

		local Tab = Window:CreateTab("الرئيسية", "⌂")
		local Section = Tab:CreateSection("اللاعب")
		Section:CreateToggle({
			Name = "سرعة المشي", Flag = "walkspeed", Default = false,
			Callback = function(value) print(value) end,
		})

		Library:Notify({ Title = "AstralHub", Content = "تم التحميل", Duration = 4 })
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer

--------------------------------------------------------------------------------
-- Themes — black & white only, like the reference
--------------------------------------------------------------------------------

local Themes = {
	MonoLight = {
		Background = Color3.fromRGB(246, 244, 241),
		Surface = Color3.fromRGB(255, 255, 255),
		Secondary = Color3.fromRGB(238, 235, 231),
		Element = Color3.fromRGB(255, 255, 255),
		ElementHover = Color3.fromRGB(242, 240, 237),
		Stroke = Color3.fromRGB(222, 218, 212),
		Text = Color3.fromRGB(18, 18, 18),
		SubText = Color3.fromRGB(120, 116, 110),
		Accent = Color3.fromRGB(18, 18, 18),
		OnAccent = Color3.fromRGB(255, 255, 255),
		Hero = Color3.fromRGB(28, 28, 30),
		HeroText = Color3.fromRGB(255, 255, 255),
	},
	MonoDark = {
		Background = Color3.fromRGB(16, 16, 18),
		Surface = Color3.fromRGB(24, 24, 27),
		Secondary = Color3.fromRGB(32, 32, 36),
		Element = Color3.fromRGB(28, 28, 32),
		ElementHover = Color3.fromRGB(38, 38, 43),
		Stroke = Color3.fromRGB(48, 48, 54),
		Text = Color3.fromRGB(245, 244, 242),
		SubText = Color3.fromRGB(150, 148, 144),
		Accent = Color3.fromRGB(245, 244, 242),
		OnAccent = Color3.fromRGB(16, 16, 18),
		Hero = Color3.fromRGB(38, 38, 42),
		HeroText = Color3.fromRGB(255, 255, 255),
	},
}

local Strings = {
	ar = {
		nowPlaying = "يُشغَّل الآن", noSong = "لا توجد أغنية", songs = "الأغاني",
		advertisement = "إعلان", start = "ابدأ الآن", search = "بحث...",
		loaded = "تم تحميل الواجهة", minimized = "تصغير", close = "إغلاق",
		volume = "الصوت", shuffle = "عشوائي", repeatMode = "تكرار",
	},
	en = {
		nowPlaying = "Now playing", noSong = "No song", songs = "Songs",
		advertisement = "Advertisement", start = "Get started", search = "Search...",
		loaded = "Interface loaded", minimized = "Minimize", close = "Close",
		volume = "Volume", shuffle = "Shuffle", repeatMode = "Repeat",
	},
}

local Library = {
	Themes = Themes,
	CurrentTheme = Themes.MonoLight,
	CurrentThemeName = "MonoLight",
	Language = "ar",
	Flags = {},
	Windows = {},
	Version = "1.1.0",
	LayoutMode = "Desktop",
}

--------------------------------------------------------------------------------
-- Responsive layout — Desktop / Compact / Phone from the camera viewport
--------------------------------------------------------------------------------

local function viewportSize()
	local camera = workspace.CurrentCamera
	return camera and camera.ViewportSize or Vector2.new(1280, 720)
end

local function layoutModeFor(viewport)
	if viewport.X < 640 then
		return "Phone"
	elseif viewport.X < 980 or viewport.Y < 600 then
		return "Compact"
	end
	return "Desktop"
end

Library.LayoutMode = layoutModeFor(viewportSize())

local function isTouchLayout()
	return Library.LayoutMode ~= "Desktop"
end

local function touchHeight(desktop, touch)
	return isTouchLayout() and touch or desktop
end

local viewportListeners = {}
local function onViewportChanged(callback)
	table.insert(viewportListeners, callback)
	callback(viewportSize())
end

local cameraConnection = nil
local function bindCamera()
	if cameraConnection then
		cameraConnection:Disconnect()
		cameraConnection = nil
	end
	local camera = workspace.CurrentCamera
	if camera then
		cameraConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			local viewport = viewportSize()
			Library.LayoutMode = layoutModeFor(viewport)
			for _, callback in ipairs(viewportListeners) do
				callback(viewport)
			end
		end)
	end
end
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCamera)
bindCamera()

local themeBindings = {}

local function bindTheme(object, property, key)
	table.insert(themeBindings, { object = object, property = property, key = key })
	object[property] = Library.CurrentTheme[key]
end

local function applyTheme(theme)
	Library.CurrentTheme = theme
	for _, binding in ipairs(themeBindings) do
		if binding.object and binding.object.Parent ~= nil or binding.object then
			pcall(function()
				binding.object[binding.property] = theme[binding.key]
			end)
		end
	end
end

function Library:SetTheme(nameOrTable)
	if type(nameOrTable) == "string" then
		local theme = Themes[nameOrTable]
		assert(theme, "[AstralHub] Unknown theme: " .. nameOrTable)
		Library.CurrentThemeName = nameOrTable
		applyTheme(theme)
	elseif type(nameOrTable) == "table" then
		local merged = {}
		for key, value in pairs(Themes.MonoLight) do
			merged[key] = nameOrTable[key] or value
		end
		Library.CurrentThemeName = "Custom"
		applyTheme(merged)
	end
end

function Library:AddTheme(name, theme)
	assert(type(name) == "string" and type(theme) == "table", "[AstralHub] AddTheme(name, theme)")
	Themes[name] = theme
end

function Library:SetLanguage(language)
	if Strings[language] then
		Library.Language = language
	end
end

local function text(key)
	local pack = Strings[Library.Language] or Strings.en
	return pack[key] or Strings.en[key] or key
end

--------------------------------------------------------------------------------
-- Small building helpers
--------------------------------------------------------------------------------

local function create(className, properties, parent)
	local object = Instance.new(className)
	for key, value in pairs(properties or {}) do
		object[key] = value
	end
	if parent then
		object.Parent = parent
	end
	return object
end

local function corner(parent, radius)
	return create("UICorner", { CornerRadius = UDim.new(0, radius or 14) }, parent)
end

local function stroke(parent, key, thickness)
	local line = create("UIStroke", {
		Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
	bindTheme(line, "Color", key or "Stroke")
	return line
end

local function padding(parent, amount)
	return create("UIPadding", {
		PaddingTop = UDim.new(0, amount), PaddingBottom = UDim.new(0, amount),
		PaddingLeft = UDim.new(0, amount), PaddingRight = UDim.new(0, amount),
	}, parent)
end

local function listLayout(parent, direction, gap)
	return create("UIListLayout", {
		FillDirection = direction or Enum.FillDirection.Vertical,
		Padding = UDim.new(0, gap or 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, parent)
end

local function label(parent, content, size, bold, colorKey)
	local object = create("TextLabel", {
		BackgroundTransparency = 1,
		Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
		Text = content or "",
		TextSize = size or 17,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, parent)
	bindTheme(object, "TextColor3", colorKey or "Text")
	return object
end

local function tween(object, goal, duration)
	local animation = TweenService:Create(object, TweenInfo.new(duration or 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal)
	animation:Play()
	return animation
end

local function makeDraggable(frame, handle)
	local dragging, dragStart, frameStart = false, nil, nil
	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			frameStart = frame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			frame.Position = UDim2.new(
				frameStart.X.Scale, frameStart.X.Offset + delta.X,
				frameStart.Y.Scale, frameStart.Y.Offset + delta.Y
			)
		end
	end)
end

local function getGuiParent()
	local ok, coreGui = pcall(function()
		return game:GetService("CoreGui")
	end)
	if ok and coreGui then
		local success = pcall(function()
			local probe = Instance.new("Folder")
			probe.Parent = coreGui
			probe:Destroy()
		end)
		if success then
			return coreGui
		end
	end
	if gethui then
		local okHui, hui = pcall(gethui)
		if okHui and hui then
			return hui
		end
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local gui = create("ScreenGui", {
	Name = "AstralHub",
	ResetOnSpawn = false,
	DisplayOrder = 999,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, getGuiParent())

--------------------------------------------------------------------------------
-- Notifications
--------------------------------------------------------------------------------

local notifyHolder = create("Frame", {
	Name = "Notifications",
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -12, 1, -12),
	Size = UDim2.new(0, 320, 0, 400),
}, gui)
local notifyLayout = listLayout(notifyHolder, Enum.FillDirection.Vertical, 8)
notifyLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
onViewportChanged(function(viewport)
	if not notifyHolder.Parent then
		return
	end
	notifyHolder.Size = UDim2.new(0, math.min(320, math.max(220, viewport.X - 24)), 0, math.min(400, viewport.Y - 24))
end)

function Library:Notify(options)
	options = options or {}
	local card = create("Frame", {
		Size = UDim2.new(1, 0, 0, 64),
		Position = UDim2.new(0, notifyHolder.Size.X.Offset + 20, 0, 0),
		BorderSizePixel = 0,
	}, notifyHolder)
	bindTheme(card, "BackgroundColor3", "Surface")
	corner(card, 16)
	stroke(card)
	padding(card, 12)

	local title = label(card, options.Title or "AstralHub", 14, true)
	title.Size = UDim2.new(1, -8, 0, 20)
	local content = label(card, options.Content or "", 12, false, "SubText")
	content.Position = UDim2.new(0, 0, 0, 22)
	content.Size = UDim2.new(1, -8, 0, 34)
	content.TextWrapped = true
	content.TextYAlignment = Enum.TextYAlignment.Top

	local bar = create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 6),
		Size = UDim2.new(1, 0, 0, 3),
		BorderSizePixel = 0,
	}, card)
	bindTheme(bar, "BackgroundColor3", "Accent")
	corner(bar, 3)

	tween(card, { Position = UDim2.new(0, 0, 0, 0) }, 0.25)
	local duration = options.Duration or 4
	tween(bar, { Size = UDim2.new(0, 0, 0, 3) }, duration)
	task.delay(duration, function()
		tween(card, { Position = UDim2.new(0, notifyHolder.Size.X.Offset + 20, 0, 0) }, 0.25)
		task.wait(0.3)
		card:Destroy()
	end)
	return card
end

--------------------------------------------------------------------------------
-- Elements (shared by sections)
--------------------------------------------------------------------------------

local Element = {}
Element.__index = Element

local function elementFrame(section, height)
	local frame = create("Frame", {
		Size = UDim2.new(1, 0, 0, height or 42),
		BorderSizePixel = 0,
		LayoutOrder = section.NextOrder,
	}, section.Container)
	section.NextOrder += 1
	bindTheme(frame, "BackgroundColor3", "Element")
	corner(frame, 12)
	stroke(frame)
	return frame
end

local function elementTitle(frame, name, description, height)
	local title = label(frame, name, 13, true)
	title.Position = UDim2.new(0, 14, 0, description and 6 or 0)
	title.Size = UDim2.new(1, -150, 0, description and 18 or (height or 42))
	title.TextYAlignment = description and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center
	if description then
		local desc = label(frame, description, 11, false, "SubText")
		desc.Position = UDim2.new(0, 14, 0, 24)
		desc.Size = UDim2.new(1, -150, 0, 16)
	end
	return title
end

local function registerFlag(flag, value, setter)
	if flag then
		Library.Flags[flag] = { Value = value, Set = setter }
	end
end

function Element:CreateButton(options)
	options = options or {}
	local frameHeight = touchHeight(options.Description and 54 or 42, options.Description and 62 or 50)
	local frame = elementFrame(self, frameHeight)
	elementTitle(frame, options.Name or "Button", options.Description, frameHeight)
	local button = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.new(0, touchHeight(92, 96), 0, touchHeight(30, 38)),
		Font = Enum.Font.GothamBold,
		Text = options.ButtonText or "▶",
		TextSize = 17,
		BorderSizePixel = 0,
		AutoButtonColor = false,
	}, frame)
	bindTheme(button, "BackgroundColor3", "Accent")
	bindTheme(button, "TextColor3", "OnAccent")
	corner(button, 999)
	button.MouseButton1Click:Connect(function()
		if options.Callback then
			task.spawn(options.Callback)
		end
	end)
	return { Frame = frame, Button = button }
end

function Element:CreateToggle(options)
	options = options or {}
	local value = options.Default == true
	local frameHeight = touchHeight(options.Description and 54 or 42, options.Description and 62 or 50)
	local frame = elementFrame(self, frameHeight)
	elementTitle(frame, options.Name or "Toggle", options.Description, frameHeight)

	local track = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.new(0, touchHeight(52, 58), 0, touchHeight(28, 34)),
		Text = "",
		BorderSizePixel = 0,
		AutoButtonColor = false,
	}, frame)
	corner(track, 999)
	local knob = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.new(0, touchHeight(22, 26), 0, touchHeight(22, 26)),
		BorderSizePixel = 0,
	}, track)
	corner(knob, 999)

	local function render()
		track.BackgroundColor3 = value and Library.CurrentTheme.Accent or Library.CurrentTheme.Stroke
		knob.BackgroundColor3 = value and Library.CurrentTheme.OnAccent or Library.CurrentTheme.Surface
		tween(knob, { Position = UDim2.new(0, value and touchHeight(27, 29) or 3, 0.5, 0) }, 0.15)
	end
	render()

	local toggle = { Frame = frame }
	function toggle:Set(newValue, fire)
		value = newValue == true
		render()
		registerFlag(options.Flag, value, toggle.Set)
		if fire ~= false and options.Callback then
			task.spawn(options.Callback, value)
		end
	end
	function toggle:Get()
		return value
	end
	registerFlag(options.Flag, value, toggle.Set)
	track.MouseButton1Click:Connect(function()
		toggle:Set(not value)
	end)
	return toggle
end

function Element:CreateSlider(options)
	options = options or {}
	local minValue = options.Min or 0
	local maxValue = options.Max or 100
	local increment = options.Increment or 1
	local value = math.clamp(options.Default or minValue, minValue, maxValue)
	local frame = elementFrame(self, touchHeight(62, 70))
	elementTitle(frame, options.Name or "Slider", options.Description, touchHeight(62, 70))

	local valueLabel = label(frame, "", 12, true)
	valueLabel.AnchorPoint = Vector2.new(1, 0)
	valueLabel.Position = UDim2.new(1, -14, 0, 8)
	valueLabel.Size = UDim2.new(0, 90, 0, 18)
	valueLabel.TextXAlignment = Enum.TextXAlignment.Right

	local track = create("Frame", {
		Position = UDim2.new(0, 14, 0, touchHeight(40, 46)),
		Size = UDim2.new(1, -28, 0, touchHeight(6, 8)),
		BorderSizePixel = 0,
	}, frame)
	bindTheme(track, "BackgroundColor3", "Stroke")
	corner(track, 999)
	local fill = create("Frame", { Size = UDim2.new(0, 0, 1, 0), BorderSizePixel = 0 }, track)
	bindTheme(fill, "BackgroundColor3", "Accent")
	corner(fill, 999)
	local knob = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.new(0, touchHeight(16, 22), 0, touchHeight(16, 22)),
		BorderSizePixel = 0,
	}, track)
	bindTheme(knob, "BackgroundColor3", "Surface")
	corner(knob, 999)
	stroke(knob)

	local slider = { Frame = frame }
	local function render()
		local alpha = (value - minValue) / math.max(maxValue - minValue, 0.0001)
		fill.Size = UDim2.new(alpha, 0, 1, 0)
		knob.Position = UDim2.new(alpha, 0, 0.5, 0)
		valueLabel.Text = tostring(value) .. (options.Suffix or "")
	end
	function slider:Set(newValue, fire)
		value = math.clamp(math.round(newValue / increment) * increment, minValue, maxValue)
		render()
		registerFlag(options.Flag, value, slider.Set)
		if fire ~= false and options.Callback then
			task.spawn(options.Callback, value)
		end
	end
	function slider:Get()
		return value
	end
	render()
	registerFlag(options.Flag, value, slider.Set)

	local dragging = false
	local function updateFromInput(input)
		local alpha = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
		slider:Set(minValue + alpha * (maxValue - minValue))
	end
	local hitArea = create("Frame", {
		Position = UDim2.new(0, 14, 0, touchHeight(29, 32)),
		Size = UDim2.new(1, -28, 0, 28),
		BackgroundTransparency = 1,
	}, frame)
	hitArea.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			updateFromInput(input)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromInput(input)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	return slider
end

function Element:CreateDropdown(options)
	options = options or {}
	local values = options.Options or {}
	local multi = options.Multi == true
	local selected = {}
	if multi then
		for _, item in ipairs(options.Default or {}) do
			selected[item] = true
		end
	elseif options.Default then
		selected[options.Default] = true
	end

	local baseHeight = touchHeight(42, 50)
	local frame = elementFrame(self, baseHeight)
	elementTitle(frame, options.Name or "Dropdown", options.Description, baseHeight)
	local button = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.new(0, touchHeight(150, 132), 0, touchHeight(30, 38)),
		Font = Enum.Font.Gotham,
		TextSize = 16,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, frame)
	bindTheme(button, "BackgroundColor3", "Secondary")
	bindTheme(button, "TextColor3", "Text")
	corner(button, 999)
	stroke(button)

	local list = create("ScrollingFrame", {
		Position = UDim2.new(0, 12, 0, baseHeight + 6),
		Size = UDim2.new(1, -24, 0, 0),
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Visible = false,
		ZIndex = 20,
	}, frame)
	bindTheme(list, "BackgroundColor3", "Surface")
	corner(list, 12)
	stroke(list)
	padding(list, 6)
	listLayout(list, Enum.FillDirection.Vertical, 4)

	local dropdown = { Frame = frame }
	local function currentValue()
		if multi then
			local result = {}
			for _, item in ipairs(values) do
				if selected[item] then
					table.insert(result, item)
				end
			end
			return result
		end
		for item in pairs(selected) do
			return item
		end
		return nil
	end
	local function renderButton()
		local current = currentValue()
		if multi then
			button.Text = (#current > 0 and table.concat(current, ", ") or "—") .. "  ▾"
		else
			button.Text = (current or "—") .. "  ▾"
		end
	end
	local function rebuild()
		for _, child in ipairs(list:GetChildren()) do
			if child:IsA("TextButton") then
				child:Destroy()
			end
		end
		for index, item in ipairs(values) do
			local option = create("TextButton", {
				Size = UDim2.new(1, 0, 0, touchHeight(30, 38)),
				Font = Enum.Font.Gotham,
				Text = (selected[item] and "●  " or "○  ") .. tostring(item),
				TextSize = 16,
				TextXAlignment = Enum.TextXAlignment.Left,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				LayoutOrder = index,
				ZIndex = 21,
			}, list)
			option.BackgroundColor3 = selected[item] and Library.CurrentTheme.Accent or Library.CurrentTheme.Element
			option.TextColor3 = selected[item] and Library.CurrentTheme.OnAccent or Library.CurrentTheme.Text
			corner(option, 8)
			option.MouseButton1Click:Connect(function()
				if multi then
					selected[item] = not selected[item] or nil
				else
					selected = { [item] = true }
					list.Visible = false
					frame.Size = UDim2.new(1, 0, 0, baseHeight)
				end
				rebuild()
				renderButton()
				registerFlag(options.Flag, currentValue(), dropdown.Set)
				if options.Callback then
					task.spawn(options.Callback, currentValue())
				end
			end)
		end
	end
	function dropdown:Set(newValue)
		selected = {}
		if multi and type(newValue) == "table" then
			for _, item in ipairs(newValue) do
				selected[item] = true
			end
		elseif newValue ~= nil then
			selected[newValue] = true
		end
		rebuild()
		renderButton()
	end
	function dropdown:Get()
		return currentValue()
	end
	function dropdown:Refresh(newOptions)
		values = newOptions or {}
		rebuild()
		renderButton()
	end
	rebuild()
	renderButton()
	registerFlag(options.Flag, currentValue(), dropdown.Set)

	button.MouseButton1Click:Connect(function()
		list.Visible = not list.Visible
		local height = math.min(#values * touchHeight(34, 42) + 12, touchHeight(180, 216))
		list.Size = UDim2.new(1, -24, 0, list.Visible and height or 0)
		frame.Size = UDim2.new(1, 0, 0, list.Visible and baseHeight + 12 + height or baseHeight)
	end)
	return dropdown
end

function Element:CreateInput(options)
	options = options or {}
	local frameHeight = touchHeight(42, 50)
	local frame = elementFrame(self, frameHeight)
	elementTitle(frame, options.Name or "Input", options.Description, frameHeight)
	local box = create("TextBox", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.new(0, touchHeight(170, 140), 0, touchHeight(30, 38)),
		Font = Enum.Font.Gotham,
		Text = options.Default or "",
		PlaceholderText = options.Placeholder or text("search"),
		TextSize = 16,
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
	}, frame)
	bindTheme(box, "BackgroundColor3", "Secondary")
	bindTheme(box, "TextColor3", "Text")
	bindTheme(box, "PlaceholderColor3", "SubText")
	corner(box, 999)
	stroke(box)
	local input = { Frame = frame, Box = box }
	function input:Get()
		return box.Text
	end
	function input:Set(value)
		box.Text = tostring(value or "")
		registerFlag(options.Flag, box.Text, input.Set)
	end
	registerFlag(options.Flag, box.Text, input.Set)
	box.FocusLost:Connect(function(enterPressed)
		registerFlag(options.Flag, box.Text, input.Set)
		if options.Callback then
			task.spawn(options.Callback, box.Text, enterPressed)
		end
	end)
	return input
end

function Element:CreateColorPicker(options)
	options = options or {}
	local color = options.Default or Library.CurrentTheme.Accent
	local baseHeight = touchHeight(42, 50)
	local frame = elementFrame(self, baseHeight)
	elementTitle(frame, options.Name or "Color", options.Description, baseHeight)
	local swatch = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.new(0, touchHeight(52, 58), 0, touchHeight(28, 34)),
		Text = "",
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		AutoButtonColor = false,
	}, frame)
	corner(swatch, 999)
	stroke(swatch)

	local panel = create("Frame", {
		Position = UDim2.new(0, 12, 0, baseHeight + 6),
		Size = UDim2.new(1, -24, 0, touchHeight(118, 132)),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 20,
	}, frame)
	bindTheme(panel, "BackgroundColor3", "Surface")
	corner(panel, 12)
	stroke(panel)
	padding(panel, 10)

	local picker = { Frame = frame }
	local channels = {}
	local function render()
		swatch.BackgroundColor3 = color
		for name, row in pairs(channels) do
			local component = name == "R" and color.R or name == "G" and color.G or color.B
			row.Fill.Size = UDim2.new(component, 0, 1, 0)
			row.Value.Text = tostring(math.round(component * 255))
		end
	end
	function picker:Set(newColor, fire)
		color = newColor
		render()
		registerFlag(options.Flag, color, picker.Set)
		if fire ~= false and options.Callback then
			task.spawn(options.Callback, color)
		end
	end
	function picker:Get()
		return color
	end

	for index, channel in ipairs({ "R", "G", "B" }) do
		local row = create("Frame", {
			Position = UDim2.new(0, 0, 0, (index - 1) * touchHeight(34, 40)),
			Size = UDim2.new(1, 0, 0, touchHeight(28, 36)),
			BackgroundTransparency = 1,
		}, panel)
		local nameLabel = label(row, channel, 12, true)
		nameLabel.Size = UDim2.new(0, 18, 1, 0)
		local track = create("Frame", {
			Position = UDim2.new(0, 24, 0.5, -3),
			Size = UDim2.new(1, -76, 0, touchHeight(6, 8)),
			BorderSizePixel = 0,
		}, row)
		bindTheme(track, "BackgroundColor3", "Stroke")
		corner(track, 999)
		local fill = create("Frame", { Size = UDim2.new(0, 0, 1, 0), BorderSizePixel = 0 }, track)
		fill.BackgroundColor3 = channel == "R" and Color3.fromRGB(220, 60, 60)
			or channel == "G" and Color3.fromRGB(60, 190, 90) or Color3.fromRGB(70, 110, 230)
		corner(fill, 999)
		local valueLabel = label(row, "0", 12, true)
		valueLabel.AnchorPoint = Vector2.new(1, 0)
		valueLabel.Position = UDim2.new(1, 0, 0, 4)
		valueLabel.Size = UDim2.new(0, 42, 0, 18)
		valueLabel.TextXAlignment = Enum.TextXAlignment.Right
		channels[channel] = { Fill = fill, Value = valueLabel }

		local dragging = false
		local function update(input)
			local alpha = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
			local r = channel == "R" and alpha or color.R
			local g = channel == "G" and alpha or color.G
			local b = channel == "B" and alpha or color.B
			picker:Set(Color3.new(r, g, b))
		end
		track.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				update(input)
			end
		end)
		UserInputService.InputChanged:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				update(input)
			end
		end)
		UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = false
			end
		end)
	end
	render()
	registerFlag(options.Flag, color, picker.Set)
	swatch.MouseButton1Click:Connect(function()
		panel.Visible = not panel.Visible
		frame.Size = UDim2.new(1, 0, 0, panel.Visible and baseHeight + 12 + touchHeight(118, 132) or baseHeight)
	end)
	return picker
end

function Element:CreateKeybind(options)
	options = options or {}
	local key = options.Default or Enum.KeyCode.RightShift
	local frameHeight = touchHeight(42, 50)
	local frame = elementFrame(self, frameHeight)
	elementTitle(frame, options.Name or "Keybind", options.Description, frameHeight)
	local button = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.new(0, 110, 0, touchHeight(30, 38)),
		Font = Enum.Font.GothamBold,
		Text = key.Name,
		TextSize = 16,
		BorderSizePixel = 0,
		AutoButtonColor = false,
	}, frame)
	bindTheme(button, "BackgroundColor3", "Secondary")
	bindTheme(button, "TextColor3", "Text")
	corner(button, 999)
	stroke(button)

	local keybind = { Frame = frame }
	local listening = false
	function keybind:Set(newKey)
		key = newKey
		button.Text = key.Name
		registerFlag(options.Flag, key.Name, function(name)
			local ok, parsed = pcall(function()
				return Enum.KeyCode[name]
			end)
			if ok and parsed then
				keybind:Set(parsed)
			end
		end)
	end
	function keybind:Get()
		return key
	end
	keybind:Set(key)
	button.MouseButton1Click:Connect(function()
		listening = true
		button.Text = "..."
	end)
	UserInputService.InputBegan:Connect(function(input, processed)
		if listening and input.UserInputType == Enum.UserInputType.Keyboard then
			listening = false
			keybind:Set(input.KeyCode)
			if options.Callback then
				task.spawn(options.Callback, key)
			end
		elseif not processed and input.KeyCode == key and options.OnPressed then
			task.spawn(options.OnPressed)
		end
	end)
	return keybind
end

function Element:CreateLabel(content)
	local frame = elementFrame(self, touchHeight(36, 44))
	local object = label(frame, content, 13, false)
	object.Position = UDim2.new(0, 14, 0, 0)
	object.Size = UDim2.new(1, -28, 1, 0)
	return { Frame = frame, Label = object, Set = function(_, value) object.Text = value end }
end

function Element:CreateParagraph(options)
	options = options or {}
	local frame = elementFrame(self, touchHeight(76, 84))
	local title = label(frame, options.Title or "", 14, true)
	title.Position = UDim2.new(0, 14, 0, 10)
	title.Size = UDim2.new(1, -28, 0, 20)
	local content = label(frame, options.Content or "", 12, false, "SubText")
	content.Position = UDim2.new(0, 14, 0, 32)
	content.Size = UDim2.new(1, -28, 0, 38)
	content.TextWrapped = true
	content.TextYAlignment = Enum.TextYAlignment.Top
	return { Frame = frame }
end

function Element:CreateDivider()
	local frame = create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		LayoutOrder = self.NextOrder,
	}, self.Container)
	self.NextOrder += 1
	bindTheme(frame, "BackgroundColor3", "Stroke")
	return { Frame = frame }
end

--------------------------------------------------------------------------------
-- Song Box — music player card (bottom strip, like the reference)
--------------------------------------------------------------------------------

local SongBox = {}
SongBox.__index = SongBox

local function formatTime(seconds)
	seconds = math.max(0, math.floor(seconds or 0))
	return string.format("%d:%02d", math.floor(seconds / 60), seconds % 60)
end

function SongBox.new(parent, songs)
	local self = setmetatable({
		Songs = songs or {},
		Index = 1,
		Shuffle = false,
		Repeat = false,
		Volume = 0.6,
	}, SongBox)

	self.Sound = create("Sound", {
		Name = "AstralHubSong",
		Volume = self.Volume,
	}, SoundService)

	local card = create("Frame", {
		Name = "SongBox",
		Size = UDim2.new(0, 430, 1, 0),
		BorderSizePixel = 0,
	}, parent)
	bindTheme(card, "BackgroundColor3", "Surface")
	corner(card, 20)
	stroke(card)
	self.Frame = card

	self.Cover = create("ImageLabel", {
		Position = UDim2.new(0, 12, 0.5, -34),
		Size = UDim2.new(0, 68, 0, 68),
		BorderSizePixel = 0,
		Image = "",
		ScaleType = Enum.ScaleType.Crop,
	}, card)
	bindTheme(self.Cover, "BackgroundColor3", "Secondary")
	corner(self.Cover, 14)

	local note = label(self.Cover, "♪", 28, true, "SubText")
	note.Size = UDim2.new(1, 0, 1, 0)
	note.TextXAlignment = Enum.TextXAlignment.Center

	self.TitleLabel = label(card, text("noSong"), 14, true)
	self.TitleLabel.Position = UDim2.new(0, 94, 0, 14)
	self.TitleLabel.Size = UDim2.new(1, -110, 0, 20)
	self.ArtistLabel = label(card, text("nowPlaying"), 11, false, "SubText")
	self.ArtistLabel.Position = UDim2.new(0, 94, 0, 34)
	self.ArtistLabel.Size = UDim2.new(1, -110, 0, 16)

	-- Seek bar
	self.SeekTrack = create("Frame", {
		Position = UDim2.new(0, 94, 0, 58),
		Size = UDim2.new(1, -160, 0, 5),
		BorderSizePixel = 0,
	}, card)
	bindTheme(self.SeekTrack, "BackgroundColor3", "Stroke")
	corner(self.SeekTrack, 999)
	self.SeekFill = create("Frame", { Size = UDim2.new(0, 0, 1, 0), BorderSizePixel = 0 }, self.SeekTrack)
	bindTheme(self.SeekFill, "BackgroundColor3", "Accent")
	corner(self.SeekFill, 999)
	self.TimeLabel = label(card, "0:00 / 0:00", 10, false, "SubText")
	self.TimeLabel.AnchorPoint = Vector2.new(1, 0)
	self.TimeLabel.Position = UDim2.new(1, -12, 0, 50)
	self.TimeLabel.Size = UDim2.new(0, 76, 0, 16)
	self.TimeLabel.TextXAlignment = Enum.TextXAlignment.Right

	local function controlButton(symbol, offsetX, size, filled)
		local button = create("TextButton", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, offsetX, 1, -12),
			Size = UDim2.new(0, size, 0, size),
			Font = Enum.Font.GothamBold,
			Text = symbol,
			TextSize = filled and 19 or 17,
			BorderSizePixel = 0,
			AutoButtonColor = false,
		}, card)
		if filled then
			bindTheme(button, "BackgroundColor3", "Accent")
			bindTheme(button, "TextColor3", "OnAccent")
		else
			bindTheme(button, "BackgroundColor3", "Secondary")
			bindTheme(button, "TextColor3", "Text")
		end
		corner(button, 999)
		return button
	end

	self.PreviousButton = controlButton("⏮", 94, 34, false)
	self.PlayButton = controlButton("▶", 136, 42, true)
	self.NextButton = controlButton("⏭", 186, 34, false)
	self.ShuffleButton = controlButton("⇄", 228, 34, false)
	self.RepeatButton = controlButton("↻", 270, 34, false)

	-- Volume slider
	local volumeLabel = label(card, text("volume"), 10, false, "SubText")
	self.VolumeLabel = volumeLabel
	volumeLabel.Position = UDim2.new(0, 314, 1, -42)
	volumeLabel.Size = UDim2.new(0, 44, 0, 14)
	self.VolumeTrack = create("Frame", {
		Position = UDim2.new(0, 314, 1, -24),
		Size = UDim2.new(0, 96, 0, 5),
		BorderSizePixel = 0,
	}, card)
	bindTheme(self.VolumeTrack, "BackgroundColor3", "Stroke")
	corner(self.VolumeTrack, 999)
	self.VolumeFill = create("Frame", { Size = UDim2.new(self.Volume, 0, 1, 0), BorderSizePixel = 0 }, self.VolumeTrack)
	bindTheme(self.VolumeFill, "BackgroundColor3", "Accent")
	corner(self.VolumeFill, 999)

	self.PlayButton.MouseButton1Click:Connect(function()
		self:Toggle()
	end)
	self.NextButton.MouseButton1Click:Connect(function()
		self:Next()
	end)
	self.PreviousButton.MouseButton1Click:Connect(function()
		self:Previous()
	end)
	self.ShuffleButton.MouseButton1Click:Connect(function()
		self.Shuffle = not self.Shuffle
		self.ShuffleButton.TextTransparency = self.Shuffle and 0 or 0.45
	end)
	self.RepeatButton.MouseButton1Click:Connect(function()
		self.Repeat = not self.Repeat
		self.RepeatButton.TextTransparency = self.Repeat and 0 or 0.45
	end)
	self.ShuffleButton.TextTransparency = 0.45
	self.RepeatButton.TextTransparency = 0.45
	self.ControlButtons = {
		self.PreviousButton, self.PlayButton, self.NextButton,
		self.ShuffleButton, self.RepeatButton,
	}

	self.SeekHit = create("Frame", {
		Position = UDim2.new(0, 94, 0, 47),
		Size = UDim2.new(1, -160, 0, 28),
		BackgroundTransparency = 1,
	}, card)
	self.SeekHit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if self.Sound.TimeLength > 0 then
				local alpha = math.clamp((input.Position.X - self.SeekTrack.AbsolutePosition.X) / self.SeekTrack.AbsoluteSize.X, 0, 1)
				self.Sound.TimePosition = alpha * self.Sound.TimeLength
			end
		end
	end)
	self.VolumeHit = create("Frame", {
		Position = UDim2.new(0, 314, 1, -35),
		Size = UDim2.new(0, 96, 0, 28),
		BackgroundTransparency = 1,
	}, card)
	self.VolumeHit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			local alpha = math.clamp((input.Position.X - self.VolumeTrack.AbsolutePosition.X) / self.VolumeTrack.AbsoluteSize.X, 0, 1)
			self:SetVolume(alpha)
		end
	end)

	self.Sound.Ended:Connect(function()
		if self.Repeat then
			self.Sound.TimePosition = 0
			self.Sound:Play()
		else
			self:Next()
		end
	end)

	self.Connection = RunService.RenderStepped:Connect(function()
		if not card.Parent then
			return
		end
		local length = self.Sound.TimeLength
		local position = self.Sound.TimePosition
		self.SeekFill.Size = UDim2.new(length > 0 and position / length or 0, 0, 1, 0)
		self.TimeLabel.Text = formatTime(position) .. " / " .. formatTime(length)
		self.PlayButton.Text = self.Sound.IsPlaying and "⏸" or "▶"
	end)

	if #self.Songs > 0 then
		self:Load(self.Index, false)
	end
	return self
end

-- Adapt the player card to its actual width/height (phone, compact, desktop).
function SongBox:SetLayout(width, height)
	local compact = height < 116
	local coverSize = compact and 60 or 68
	if width < 340 then
		coverSize = 52
	end
	self.Cover.Size = UDim2.new(0, coverSize, 0, coverSize)
	self.Cover.Position = UDim2.new(0, 12, 0.5, -coverSize / 2)
	local textX = 24 + coverSize
	self.TitleLabel.Position = UDim2.new(0, textX, 0, compact and 10 or 14)
	self.TitleLabel.Size = UDim2.new(1, -(textX + 12), 0, 20)
	self.ArtistLabel.Position = UDim2.new(0, textX, 0, compact and 29 or 34)
	self.ArtistLabel.Size = UDim2.new(1, -(textX + 12), 0, 16)
	local seekY = compact and 48 or 58
	local seekInset = textX + (width < 430 and 76 or 88)
	self.SeekTrack.Position = UDim2.new(0, textX, 0, seekY)
	self.SeekTrack.Size = UDim2.new(1, -seekInset, 0, 6)
	self.SeekHit.Position = UDim2.new(0, textX, 0, seekY - 11)
	self.SeekHit.Size = UDim2.new(1, -seekInset, 0, 28)
	self.TimeLabel.Position = UDim2.new(1, -12, 0, seekY - 8)
	self.TimeLabel.Size = UDim2.new(0, width < 430 and 64 or 76, 0, 16)
	-- Touch-sized controls in a row; shuffle/repeat hide on very narrow cards.
	local x = textX
	for _, button in ipairs(self.ControlButtons) do
		local isPlay = button == self.PlayButton
		local size = isPlay and (compact and 44 or 42) or (compact and 38 or 34)
		local visible = width >= 340 or (button ~= self.ShuffleButton and button ~= self.RepeatButton)
		button.Visible = visible
		if visible then
			button.Position = UDim2.new(0, x, 1, -10)
			button.Size = UDim2.new(0, size, 0, size)
			x += size + 6
		end
	end
	-- Volume only fits on the full-width desktop/compact card.
	local showVolume = width >= 430
	self.VolumeLabel.Visible = showVolume
	self.VolumeTrack.Visible = showVolume
	self.VolumeHit.Visible = showVolume
end

function SongBox:Load(index, autoplay)
	if #self.Songs == 0 then
		return
	end
	self.Index = ((index - 1) % #self.Songs) + 1
	local song = self.Songs[self.Index]
	self.TitleLabel.Text = song.Name or text("noSong")
	self.ArtistLabel.Text = song.Artist or text("nowPlaying")
	self.Cover.Image = song.Image or ""
	self.Sound.SoundId = song.Id and ("rbxassetid://" .. tostring(song.Id)) or (song.SoundId or "")
	self.Sound.TimePosition = 0
	if autoplay then
		self.Sound:Play()
	end
end

function SongBox:Play()
	if self.Sound.SoundId == "" and #self.Songs > 0 then
		self:Load(self.Index, false)
	end
	self.Sound:Play()
end

function SongBox:Pause()
	self.Sound:Pause()
end

function SongBox:Toggle()
	if self.Sound.IsPlaying then
		self:Pause()
	else
		self:Play()
	end
end

function SongBox:Next()
	if #self.Songs == 0 then
		return
	end
	local nextIndex = self.Shuffle and math.random(1, #self.Songs) or self.Index + 1
	self:Load(nextIndex, true)
end

function SongBox:Previous()
	if self.Sound.TimePosition > 3 then
		self.Sound.TimePosition = 0
		return
	end
	self:Load(self.Index - 1, true)
end

function SongBox:AddSong(song)
	table.insert(self.Songs, song)
	if #self.Songs == 1 then
		self:Load(1, false)
	end
end

function SongBox:SetPlaylist(songs)
	self.Songs = songs or {}
	self.Index = 1
	if #self.Songs > 0 then
		self:Load(1, false)
	end
end

function SongBox:SetVolume(volume)
	self.Volume = math.clamp(volume, 0, 1)
	self.Sound.Volume = self.Volume
	self.VolumeFill.Size = UDim2.new(self.Volume, 0, 1, 0)
end

function SongBox:Destroy()
	if self.Connection then
		self.Connection:Disconnect()
	end
	self.Sound:Stop()
	self.Sound:Destroy()
end

--------------------------------------------------------------------------------
-- Tabs & sections
--------------------------------------------------------------------------------

local Tab = {}
Tab.__index = Tab

function Tab:CreateSection(name)
	local section = setmetatable({ NextOrder = 1, Tab = self }, Element)
	local holder = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = self.NextSectionOrder,
	}, self.Page)
	self.NextSectionOrder += 1
	listLayout(holder, Enum.FillDirection.Vertical, 8)

	local header = label(holder, string.upper(name or ""), 11, true, "SubText")
	header.Size = UDim2.new(1, 0, 0, touchHeight(18, 20))
	header.LayoutOrder = 0

	section.Container = holder
	section.NextOrder = 1
	return section
end

--------------------------------------------------------------------------------
-- Window
--------------------------------------------------------------------------------

local Window = {}
Window.__index = Window

function Window:CreateTab(name, icon)
	local tab = setmetatable({ Window = self, NextSectionOrder = 1, Name = name }, Tab)

	local button = create("TextButton", {
		Size = self.LayoutMode == "Phone" and UDim2.new(0, 112, 0, 48)
			or UDim2.new(1, 0, 0, touchHeight(44, 48)),
		Font = Enum.Font.GothamBold,
		Text = "",
		BorderSizePixel = 0,
		AutoButtonColor = false,
		LayoutOrder = #self.Tabs + 1,
	}, self.TabList)
	corner(button, 14)
	local iconLabel = label(button, icon or "•", 15, true)
	iconLabel.Position = UDim2.new(0, 12, 0, 0)
	iconLabel.Size = UDim2.new(0, 24, 1, 0)
	iconLabel.TextXAlignment = Enum.TextXAlignment.Center
	local nameLabel = label(button, name, 13, true)
	nameLabel.Position = UDim2.new(0, 42, 0, 0)
	nameLabel.Size = UDim2.new(1, -52, 1, 0)

	local page = create("ScrollingFrame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Visible = false,
	}, self.PageHolder)
	bindTheme(page, "ScrollBarImageColor3", "Stroke")
	padding(page, 4)
	listLayout(page, Enum.FillDirection.Vertical, 16)
	tab.Page = page
	tab.Button = button
	tab.IconLabel = iconLabel
	tab.NameLabel = nameLabel

	local function render(active)
		button.BackgroundColor3 = active and Library.CurrentTheme.Accent or Library.CurrentTheme.Secondary
		iconLabel.TextColor3 = active and Library.CurrentTheme.OnAccent or Library.CurrentTheme.Text
		nameLabel.TextColor3 = active and Library.CurrentTheme.OnAccent or Library.CurrentTheme.Text
		page.Visible = active
	end
	tab.Render = render

	button.MouseButton1Click:Connect(function()
		self:SelectTab(tab)
	end)
	table.insert(self.Tabs, tab)
	if #self.Tabs == 1 then
		self:SelectTab(tab)
	else
		render(false)
	end
	return tab
end

function Window:SelectTab(selected)
	for _, tab in ipairs(self.Tabs) do
		tab.Render(tab == selected)
	end
	self.ActiveTab = selected
end

function Window:SetAdvertisement(advertisement)
	advertisement = advertisement or {}
	self.AdTitle.Text = advertisement.Title or self.Name
	self.AdText.Text = advertisement.Text or ""
	self.AdImage.Image = advertisement.Image or ""
	self.AdButton.Text = advertisement.ButtonText or text("start")
	self.AdCallback = advertisement.Callback
end

function Window:SetVisible(visible)
	self.Frame.Visible = visible
end

function Window:Toggle()
	self.Frame.Visible = not self.Frame.Visible
end

function Window:Destroy()
	self.Destroyed = true
	if self.SongBox then
		self.SongBox:Destroy()
	end
	self.Frame:Destroy()
end

function Library:CreateWindow(options)
	options = options or {}
	if options.Language then
		Library:SetLanguage(options.Language)
	end
	if options.Theme then
		Library:SetTheme(options.Theme)
	end

	local responsive = options.Responsive ~= false
	local desiredWidth = options.Size and options.Size.X.Offset > 0 and options.Size.X.Offset or 940
	local desiredHeight = options.Size and options.Size.Y.Offset > 0 and options.Size.Y.Offset or 620

	local window = setmetatable({
		Name = options.Name or "AstralHub",
		Tabs = {},
		LayoutMode = "Desktop",
		Minimized = false,
		Destroyed = false,
	}, Window)

	-- Main rounded window; size is clamped to the viewport in applyLayout.
	local frame = create("Frame", {
		Name = "AstralHubWindow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, desiredWidth, 0, desiredHeight),
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, gui)
	bindTheme(frame, "BackgroundColor3", "Background")
	local frameCorner = corner(frame, 28)
	stroke(frame)
	window.Frame = frame

	-- Top bar: icons, avatar, logo (like the reference header)
	local topBar = create("Frame", {
		Size = UDim2.new(1, -24, 0, 56),
		Position = UDim2.new(0, 12, 0, 12),
		BorderSizePixel = 0,
	}, frame)
	bindTheme(topBar, "BackgroundColor3", "Surface")
	corner(topBar, 20)
	stroke(topBar)
	makeDraggable(frame, topBar)

	local logo = label(topBar, options.Logo or "AH", 20, true)
	local title = label(topBar, window.Name, 16, true)
	local subtitle = label(topBar, options.SubName or "", 11, false, "SubText")

	-- Avatar in the middle of the top bar (hidden on phones)
	local avatar = create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, 40, 0, 40),
		BorderSizePixel = 0,
		Image = options.Avatar or ("rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=100&h=100"),
	}, topBar)
	bindTheme(avatar, "BackgroundColor3", "Secondary")
	corner(avatar, 999)
	stroke(avatar)

	local topIcons = {}
	local function topIcon(symbol, callback)
		local button = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -12, 0.5, 0),
			Size = UDim2.new(0, 38, 0, 38),
			Font = Enum.Font.GothamBold,
			Text = symbol,
			TextSize = 18,
			BorderSizePixel = 0,
			AutoButtonColor = false,
		}, topBar)
		bindTheme(button, "BackgroundColor3", "Secondary")
		bindTheme(button, "TextColor3", "Text")
		corner(button, 999)
		if callback then
			button.MouseButton1Click:Connect(callback)
		end
		table.insert(topIcons, button)
		return button
	end

	local body = create("Frame", {
		Position = UDim2.new(0, 12, 0, 80),
		Size = UDim2.new(1, -24, 1, -92),
		BackgroundTransparency = 1,
	}, frame)

	topIcon("✕", function()
		window:Destroy()
	end)
	topIcon("—", function()
		window.Minimized = not window.Minimized
		body.Visible = not window.Minimized
		window.ApplyLayout(viewportSize())
	end)
	topIcon("★", function()
		Library:Notify({ Title = window.Name, Content = text("loaded"), Duration = 3 })
	end)
	topIcon("▦", function()
		local nextTheme = Library.CurrentThemeName == "MonoLight" and "MonoDark" or "MonoLight"
		Library:SetTheme(nextTheme)
		for _, tab in ipairs(window.Tabs) do
			tab.Render(tab == window.ActiveTab)
		end
	end)

	-- Rail: tabs + side stat card (a horizontal tab bar on phones)
	local rail = create("Frame", {
		Size = UDim2.new(0, 196, 1, -128),
		BackgroundTransparency = 1,
	}, body)
	local tabList = create("ScrollingFrame", {
		Size = UDim2.new(1, 0, 1, -150),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
	}, rail)
	bindTheme(tabList, "ScrollBarImageColor3", "Stroke")
	local tabLayout = listLayout(tabList, Enum.FillDirection.Vertical, 8)
	window.TabList = tabList

	local statCard = create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 138),
		BorderSizePixel = 0,
	}, rail)
	bindTheme(statCard, "BackgroundColor3", "Surface")
	corner(statCard, 20)
	stroke(statCard)
	padding(statCard, 14)
	local stats = options.Stats or {
		{ Label = "Version", Value = Library.Version },
		{ Label = "Status", Value = "Online" },
		{ Label = "Player", Value = LocalPlayer.Name },
	}
	for index, stat in ipairs(stats) do
		local rowLabel = label(statCard, stat.Label, 11, false, "SubText")
		rowLabel.Position = UDim2.new(0, 0, 0, (index - 1) * 36)
		rowLabel.Size = UDim2.new(1, 0, 0, 14)
		local rowValue = label(statCard, tostring(stat.Value), 15, true)
		rowValue.Position = UDim2.new(0, 0, 0, (index - 1) * 36 + 15)
		rowValue.Size = UDim2.new(1, 0, 0, 20)
	end

	-- Center: advertisement hero + pages
	local center = create("Frame", {
		Position = UDim2.new(0, 208, 0, 0),
		Size = UDim2.new(1, -208, 1, -128),
		BackgroundTransparency = 1,
	}, body)

	local hero = create("Frame", {
		Size = UDim2.new(1, 0, 0, 168),
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, center)
	bindTheme(hero, "BackgroundColor3", "Hero")
	corner(hero, 24)

	window.AdImage = create("ImageLabel", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = "",
		ScaleType = Enum.ScaleType.Crop,
	}, hero)
	local shade = create("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
	}, hero)

	local adBadge = create("TextLabel", {
		Position = UDim2.new(0, 18, 0, 16),
		Size = UDim2.new(0, 86, 0, 24),
		Font = Enum.Font.GothamBold,
		Text = text("advertisement"),
		TextSize = 15,
		BorderSizePixel = 0,
	}, hero)
	adBadge.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	adBadge.TextColor3 = Color3.fromRGB(18, 18, 18)
	corner(adBadge, 999)

	window.AdTitle = label(hero, window.Name, 30, true, "HeroText")
	window.AdText = label(hero, "", 14, false, "HeroText")
	window.AdText.TextWrapped = true
	window.AdText.TextYAlignment = Enum.TextYAlignment.Top

	window.AdButton = create("TextButton", {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -18, 1, -18),
		Size = UDim2.new(0, 150, 0, 42),
		Font = Enum.Font.GothamBold,
		Text = text("start"),
		TextSize = 18,
		BorderSizePixel = 0,
		AutoButtonColor = false,
	}, hero)
	window.AdButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	window.AdButton.TextColor3 = Color3.fromRGB(18, 18, 18)
	corner(window.AdButton, 999)
	window.AdButton.MouseButton1Click:Connect(function()
		if window.AdCallback then
			task.spawn(window.AdCallback)
		end
	end)
	window:SetAdvertisement(options.Advertisement)

	window.PageHolder = create("Frame", {
		Position = UDim2.new(0, 0, 0, 180),
		Size = UDim2.new(1, 0, 1, -180),
		BackgroundTransparency = 1,
	}, center)

	-- Bottom strip: Song Box + status card
	local bottom = create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 116),
		BackgroundTransparency = 1,
	}, body)
	window.SongBox = SongBox.new(bottom, options.Songs)

	local statusCard = create("Frame", {
		Position = UDim2.new(0, 442, 0, 0),
		Size = UDim2.new(1, -442, 1, 0),
		BorderSizePixel = 0,
	}, bottom)
	bindTheme(statusCard, "BackgroundColor3", "Surface")
	corner(statusCard, 20)
	stroke(statusCard)
	padding(statusCard, 16)
	local statusTitle = label(statusCard, options.StatusTitle or window.Name, 18, true)
	statusTitle.Size = UDim2.new(1, 0, 0, 24)
	local statusText = label(statusCard, options.StatusText or text("loaded"), 12, false, "SubText")
	statusText.Position = UDim2.new(0, 0, 0, 28)
	statusText.Size = UDim2.new(1, 0, 0, 52)
	statusText.TextWrapped = true
	statusText.TextYAlignment = Enum.TextYAlignment.Top

	--------------------------------------------------------------------------------
	-- Responsive layout: Desktop keeps the original 940x620 design; Compact
	-- narrows the rail and hero; Phone stacks a horizontal tab bar, a compact
	-- hero and a full-width Song Box. Runs on creation and every viewport
	-- change (rotation / resize), recentering the window so it never strands
	-- off-screen.
	--------------------------------------------------------------------------------
	local function applyLayout(viewport)
		if window.Destroyed then
			return
		end
		local mode = responsive and layoutModeFor(viewport) or "Desktop"
		window.LayoutMode = mode
		if responsive then
			Library.LayoutMode = mode
		end
		local margin = mode == "Desktop" and 16 or 8
		local width = responsive and math.min(desiredWidth, math.max(280, viewport.X - margin * 2)) or desiredWidth
		local height = responsive and math.min(desiredHeight, math.max(320, viewport.Y - margin * 2)) or desiredHeight
		local pad = mode == "Desktop" and 12 or 8
		local topHeight = mode == "Desktop" and 56 or 48
		frame.Size = UDim2.new(0, width, 0, window.Minimized and (pad * 2 + topHeight) or height)
		frame.Position = UDim2.new(0.5, 0, 0.5, 0)
		frameCorner.CornerRadius = UDim.new(0, mode == "Phone" and 20 or 28)

		-- Top bar
		topBar.Position = UDim2.new(0, pad, 0, pad)
		topBar.Size = UDim2.new(1, -pad * 2, 0, topHeight)
		local logoWidth = mode == "Phone" and 38 or mode == "Compact" and 44 or 52
		logo.Position = UDim2.new(0, pad + 4, 0, 0)
		logo.Size = UDim2.new(0, logoWidth, 1, 0)
		logo.TextSize = mode == "Phone" and 20 or 22
		local titleX = pad + logoWidth + 8
		title.Position = UDim2.new(0, titleX, 0, mode == "Desktop" and 8 or 5)
		title.Size = UDim2.new(0, mode == "Phone" and 104 or mode == "Compact" and 150 or 220, 0, 22)
		title.TextSize = mode == "Phone" and 18 or 19
		subtitle.Visible = mode ~= "Phone"
		subtitle.Position = UDim2.new(0, titleX, 0, mode == "Desktop" and 30 or 27)
		subtitle.Size = UDim2.new(0, mode == "Compact" and 150 or 220, 0, 16)
		avatar.Visible = mode ~= "Phone" and width >= 760
		avatar.Size = UDim2.new(0, mode == "Desktop" and 40 or 36, 0, mode == "Desktop" and 40 or 36)
		local iconSize = mode == "Desktop" and 38 or 44
		for index, icon in ipairs(topIcons) do
			icon.Size = UDim2.new(0, iconSize, 0, iconSize)
			icon.Position = UDim2.new(1, -(pad + (index - 1) * (iconSize + 6)), 0.5, 0)
		end

		-- Body
		local bodyY = pad + topHeight + 8
		body.Position = UDim2.new(0, pad, 0, bodyY)
		body.Size = UDim2.new(1, -pad * 2, 1, -(bodyY + pad))
		local bodyWidth = width - pad * 2
		local bottomHeight = mode == "Desktop" and 116 or 104
		bottom.Size = UDim2.new(1, 0, 0, bottomHeight)
		local showStatus = mode == "Desktop" or (mode == "Compact" and bodyWidth >= 700)
		statusCard.Visible = showStatus
		local songWidth = showStatus and 430 or bodyWidth
		window.SongBox.Frame.Size = UDim2.new(0, songWidth, 1, 0)
		window.SongBox:SetLayout(songWidth, bottomHeight)
		if showStatus then
			statusCard.Position = UDim2.new(0, 442, 0, 0)
			statusCard.Size = UDim2.new(1, -442, 1, 0)
		end

		-- Rail + center
		local heroHeight = mode == "Desktop" and 168
			or viewport.Y < 480 and 64
			or mode == "Phone" and 84 or 96
		if mode == "Phone" then
			rail.Position = UDim2.new(0, 0, 0, 0)
			rail.Size = UDim2.new(1, 0, 0, 48)
			statCard.Visible = false
			tabList.Size = UDim2.new(1, 0, 1, 0)
			tabLayout.FillDirection = Enum.FillDirection.Horizontal
			tabList.ScrollingDirection = Enum.ScrollingDirection.X
			tabList.AutomaticCanvasSize = Enum.AutomaticSize.X
			center.Position = UDim2.new(0, 0, 0, 56)
			center.Size = UDim2.new(1, 0, 1, -(56 + bottomHeight + 8))
		else
			local railWidth = mode == "Desktop" and 196 or 132
			rail.Position = UDim2.new(0, 0, 0, 0)
			rail.Size = UDim2.new(0, railWidth, 1, -(bottomHeight + 12))
			statCard.Visible = mode == "Desktop"
			tabList.Size = UDim2.new(1, 0, statCard.Visible and 1 or 1, statCard.Visible and -150 or 0)
			tabLayout.FillDirection = Enum.FillDirection.Vertical
			tabList.ScrollingDirection = Enum.ScrollingDirection.Y
			tabList.AutomaticCanvasSize = Enum.AutomaticSize.Y
			center.Position = UDim2.new(0, railWidth + 12, 0, 0)
			center.Size = UDim2.new(1, -(railWidth + 12), 1, -(bottomHeight + 12))
		end
		for _, tab in ipairs(window.Tabs) do
			if mode == "Phone" then
				tab.Button.Size = UDim2.new(0, 112, 0, 48)
			else
				tab.Button.Size = UDim2.new(1, 0, 0, mode == "Desktop" and 44 or 48)
			end
		end

		-- Advertisement hero
		hero.Size = UDim2.new(1, 0, 0, heroHeight)
		window.PageHolder.Position = UDim2.new(0, 0, 0, heroHeight + 8)
		window.PageHolder.Size = UDim2.new(1, 0, 1, -(heroHeight + 8))
		if mode == "Desktop" then
			adBadge.Visible = true
			adBadge.Position = UDim2.new(0, 18, 0, 16)
			adBadge.Size = UDim2.new(0, 86, 0, 24)
			window.AdTitle.Position = UDim2.new(0, 20, 0, 52)
			window.AdTitle.Size = UDim2.new(1, -220, 0, 38)
			window.AdTitle.TextSize = 32
			window.AdText.Position = UDim2.new(0, 20, 0, 92)
			window.AdText.Size = UDim2.new(1, -220, 0, 44)
			window.AdText.TextSize = 18
			window.AdButton.Position = UDim2.new(1, -18, 1, -18)
			window.AdButton.Size = UDim2.new(0, 150, 0, 42)
		elseif heroHeight <= 64 then
			adBadge.Visible = false
			window.AdTitle.Position = UDim2.new(0, 14, 0, 8)
			window.AdTitle.Size = UDim2.new(1, -160, 0, 24)
			window.AdTitle.TextSize = 22
			window.AdText.Position = UDim2.new(0, 14, 0, 34)
			window.AdText.Size = UDim2.new(1, -160, 0, 20)
			window.AdText.TextSize = 15
			window.AdButton.Position = UDim2.new(1, -12, 1, -12)
			window.AdButton.Size = UDim2.new(0, 118, 0, 40)
		elseif mode == "Phone" then
			adBadge.Visible = true
			adBadge.Position = UDim2.new(0, 12, 0, 8)
			adBadge.Size = UDim2.new(0, 68, 0, 20)
			window.AdTitle.Position = UDim2.new(0, 14, 0, 30)
			window.AdTitle.Size = UDim2.new(1, -150, 0, 26)
			window.AdTitle.TextSize = 23
			window.AdText.Position = UDim2.new(0, 14, 0, 56)
			window.AdText.Size = UDim2.new(1, -150, 0, 20)
			window.AdText.TextSize = 15
			window.AdButton.Position = UDim2.new(1, -12, 1, -12)
			window.AdButton.Size = UDim2.new(0, 118, 0, 40)
		else
			adBadge.Visible = true
			adBadge.Position = UDim2.new(0, 14, 0, 10)
			adBadge.Size = UDim2.new(0, 76, 0, 22)
			window.AdTitle.Position = UDim2.new(0, 16, 0, 36)
			window.AdTitle.Size = UDim2.new(1, -190, 0, 30)
			window.AdTitle.TextSize = 27
			window.AdText.Position = UDim2.new(0, 16, 0, 66)
			window.AdText.Size = UDim2.new(1, -190, 0, 24)
			window.AdText.TextSize = 16
			window.AdButton.Position = UDim2.new(1, -14, 1, -14)
			window.AdButton.Size = UDim2.new(0, 132, 0, 40)
		end
	end
	window.ApplyLayout = applyLayout
	if responsive then
		onViewportChanged(applyLayout)
	else
		applyLayout(viewportSize())
	end

	local toggleKey = options.ToggleKey or Enum.KeyCode.RightShift
	UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == toggleKey then
			window:Toggle()
		end
	end)

	table.insert(Library.Windows, window)
	return window
end

--------------------------------------------------------------------------------
-- Config save / load (executor filesystem when available)
--------------------------------------------------------------------------------

function Library:GetConfig()
	local config = { Theme = Library.CurrentThemeName, Language = Library.Language, Flags = {} }
	for flag, entry in pairs(Library.Flags) do
		local value = entry.Value
		if typeof(value) == "Color3" then
			config.Flags[flag] = { __color = { value.R, value.G, value.B } }
		elseif type(value) == "boolean" or type(value) == "number" or type(value) == "string" or type(value) == "table" then
			config.Flags[flag] = value
		end
	end
	return config
end

function Library:ApplyConfig(config)
	if type(config) ~= "table" then
		return
	end
	if config.Theme and Themes[config.Theme] then
		Library:SetTheme(config.Theme)
	end
	if config.Language then
		Library:SetLanguage(config.Language)
	end
	for flag, value in pairs(config.Flags or {}) do
		local entry = Library.Flags[flag]
		if entry and entry.Set then
			if type(value) == "table" and value.__color then
				entry.Set(Color3.new(value.__color[1], value.__color[2], value.__color[3]))
			else
				entry.Set(value)
			end
		end
	end
end

function Library:SaveConfig(name)
	name = name or "AstralHub"
	local encoded = HttpService:JSONEncode(Library:GetConfig())
	if writefile then
		writefile(name .. ".json", encoded)
		return true
	end
	return false, encoded
end

function Library:LoadConfig(name)
	name = name or "AstralHub"
	if readfile and isfile and isfile(name .. ".json") then
		local ok, decoded = pcall(function()
			return HttpService:JSONDecode(readfile(name .. ".json"))
		end)
		if ok then
			Library:ApplyConfig(decoded)
			return true
		end
	end
	return false
end

function Library:Destroy()
	for _, window in ipairs(Library.Windows) do
		window:Destroy()
	end
	gui:Destroy()
end

return Library
