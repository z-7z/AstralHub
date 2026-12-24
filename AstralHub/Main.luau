--[[
	AstralHub — Blox Fruits (Arabic UI)
	Built on VanadoraHub (z-7z/VanadoraHub), monochrome black & white.
	Dialects: Saudi (sa) / Egyptian (eg). Switch from the Tools tab.
	Themes live in Visuals (Theme Studio) and settings in the built-in
	VanadoraHub settings, exactly as in the VanadoraHub example.
	UI only: wire your own logic in the callbacks / Flags.
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local SoundService = game:GetService("SoundService")
local LocalPlayer = Players.LocalPlayer

local BUNDLE_URL = "https://raw.githubusercontent.com/z-7z/VanadoraHub/refs/heads/main/src/Bundle.lua"

local function loadHub()
	local ok, source = pcall(function()
		return game:HttpGet(BUNDLE_URL)
	end)
	assert(ok and type(source) == "string" and #source > 1000, "AstralHub: failed to load VanadoraHub Bundle")
	local chunk, err = loadstring(source, "VanadoraHub.Bundle")
	assert(chunk, "AstralHub: bundle compile error: " .. tostring(err))
	return chunk()
end

local VanadoraHub = loadHub()

--============================================================
-- Locale: Saudi / Egyptian
--============================================================
local Locale = {
	sa = {
		welcome = "هلا والله، ", loading = "نجهّز لك الواجهة…", adBadge = "إعلان",
		adTitle = "AstralHub — سكربت بلوكس فروت بالعربي",
		adSub = "فارم وريد وفواكه وتنقّل، كل شي مرتب وبلهجتك.",
		adPrimary = "ابدأ الفارم", adSecondary = "الإعدادات",
		home = "الرئيسية", farm = "الفارم", raid = "الريد", fruits = "الفواكه",
		teleport = "التنقّل", player = "اللاعب", music = "الأغاني", settings = "الإعدادات",
		visuals = "المظهر", tools = "الأدوات",
		homeSub = "نظرة سريعة على السكربت", farmSub = "لفّل واجمع فلوس بدون تعب",
		raidSub = "ريدات وبوسات وماستري", fruitsSub = "اصطد الفواكه وخزّنها",
		teleportSub = "روح لأي جزيرة بضغطة", playerSub = "سرعة وقفز وداش",
		musicSub = "شغّل أغانيك وانت تلعب", visualsSub = "الثيم والحركة والمظهر",
		toolsSub = "اللهجة وحفظ الإعدادات والإعدادات المدمجة",
		on = "اشتغل", off = "وقف", ready = "جاهز",
		autoFarm = "فارم تلقائي", autoQuest = "خذ المهمة تلقائيًا", farmBoss = "فارم البوسات",
		farmElite = "صيد النخبة", bringMobs = "جمّع الوحوش عندك", fastAttack = "هجوم سريع",
		weapon = "السلاح", distance = "بعد الوقوف عن العدو", tweenSpeed = "سرعة الطيران",
		autoRaid = "ريد تلقائي", raidFruit = "فاكهة الريد", autoFactory = "المصنع تلقائيًا",
		lawRaid = "ريد لاو", mastery = "ماستري", masteryTarget = "هدف الماستري",
		fruitSniper = "قنّاص الفواكه", autoStore = "خزّن الفاكهة تلقائيًا",
		autoCollect = "اجمع الفواكه من الأرض", fruitNotify = "نبّهني إذا ظهرت فاكهة",
		island = "الجزيرة", goIsland = "روح للجزيرة", npc = "الشخصية", goNpc = "روح للشخصية",
		world = "العالم", goWorld = "انتقل للعالم",
		walkSpeed = "سرعة المشي", jumpPower = "قوة القفز", infiniteDash = "داش لا نهائي",
		noClip = "اختراق الجدران", fly = "طيران", antiAfk = "ضد الطرد (AFK)",
		songId = "رقم الأغنية (ID)", play = "شغّل", pause = "وقّف", nextSong = "اللي بعدها",
		prevSong = "اللي قبلها", volume = "الصوت", playlist = "قائمة الأغاني", addSong = "أضف للقائمة",
		dialect = "اللهجة", theme = "الثيم", scale = "حجم الواجهة", saveCfg = "احفظ الإعدادات",
		loadCfg = "حمّل الإعدادات", resetCfg = "صفّر الإعدادات", toggleKey = "زر إظهار الواجهة",
		themeStudio = "استوديو الثيم", appearance = "المظهر العام", animationSpeed = "سرعة الحركة",
		transparency = "الشفافية", replay = "أعد حركة الدخول", inputPrefs = "تفضيلات الإدخال",
		dock = "مكان الشريط", configProfiles = "ملفات الإعدادات", profileName = "اسم الملف",
		openSettings = "افتح الإعدادات", openCredits = "افتح الحقوق", links = "روابط",
		dialectChanged = "تغيّرت اللهجة، أعد تشغيل السكربت عشان تتطبق على كل التابات.",
		saved = "انحفظت الإعدادات", loaded = "تحمّلت الإعدادات", reset = "تصفّرت الإعدادات",
		nowPlaying = "الحين يشتغل", enterId = "حط رقم أغنية صحيح أول",
		stats = "إحصائيات الجلسة", level = "المستوى", money = "الفلوس", status = "الحالة",
	},
	eg = {
		welcome = "أهلًا بيك، ", loading = "بنجهّزلك الواجهة…", adBadge = "إعلان",
		adTitle = "AstralHub — سكربت بلوكس فروت بالعربي",
		adSub = "فارم وريد وفواكه وتنقّل، كل حاجة مترتبة وبلهجتك.",
		adPrimary = "ابدأ الفارم", adSecondary = "الإعدادات",
		home = "الرئيسية", farm = "الفارم", raid = "الريد", fruits = "الفواكه",
		teleport = "التنقّل", player = "اللاعب", music = "الأغاني", settings = "الإعدادات",
		visuals = "المظهر", tools = "الأدوات",
		homeSub = "نظرة سريعة على السكربت", farmSub = "لفّل واجمع فلوس من غير تعب",
		raidSub = "ريدات وبوسات وماستري", fruitsSub = "اصطاد الفواكه وخزّنها",
		teleportSub = "روح لأي جزيرة بضغطة", playerSub = "سرعة وقفز وداش",
		musicSub = "شغّل أغانيك وانت بتلعب", visualsSub = "الثيم والحركة والمظهر",
		toolsSub = "اللهجة وحفظ الإعدادات والإعدادات المدمجة",
		on = "اشتغل", off = "وقف", ready = "جاهز",
		autoFarm = "فارم تلقائي", autoQuest = "خد المهمة تلقائيًا", farmBoss = "فارم البوسات",
		farmElite = "صيد النخبة", bringMobs = "جمّع الوحوش عندك", fastAttack = "هجوم سريع",
		weapon = "السلاح", distance = "بعد الوقوف عن العدو", tweenSpeed = "سرعة الطيران",
		autoRaid = "ريد تلقائي", raidFruit = "فاكهة الريد", autoFactory = "المصنع تلقائيًا",
		lawRaid = "ريد لاو", mastery = "ماستري", masteryTarget = "هدف الماستري",
		fruitSniper = "قنّاص الفواكه", autoStore = "خزّن الفاكهة تلقائيًا",
		autoCollect = "اجمع الفواكه من الأرض", fruitNotify = "نبّهني لو ظهرت فاكهة",
		island = "الجزيرة", goIsland = "روح للجزيرة", npc = "الشخصية", goNpc = "روح للشخصية",
		world = "العالم", goWorld = "انتقل للعالم",
		walkSpeed = "سرعة المشي", jumpPower = "قوة القفز", infiniteDash = "داش لا نهائي",
		noClip = "اختراق الجدران", fly = "طيران", antiAfk = "ضد الطرد (AFK)",
		songId = "رقم الأغنية (ID)", play = "شغّل", pause = "وقّف", nextSong = "اللي بعدها",
		prevSong = "اللي قبلها", volume = "الصوت", playlist = "قائمة الأغاني", addSong = "ضيف للقائمة",
		dialect = "اللهجة", theme = "الثيم", scale = "حجم الواجهة", saveCfg = "احفظ الإعدادات",
		loadCfg = "حمّل الإعدادات", resetCfg = "صفّر الإعدادات", toggleKey = "زر إظهار الواجهة",
		themeStudio = "استوديو الثيم", appearance = "المظهر العام", animationSpeed = "سرعة الحركة",
		transparency = "الشفافية", replay = "أعد حركة الدخول", inputPrefs = "تفضيلات الإدخال",
		dock = "مكان الشريط", configProfiles = "ملفات الإعدادات", profileName = "اسم الملف",
		openSettings = "افتح الإعدادات", openCredits = "افتح الحقوق", links = "روابط",
		dialectChanged = "اللهجة اتغيّرت، شغّل السكربت تاني عشان تتطبق على كل التابات.",
		saved = "الإعدادات اتحفظت", loaded = "الإعدادات اتحمّلت", reset = "الإعدادات اتصفّرت",
		nowPlaying = "دلوقتي شغال", enterId = "حط رقم أغنية صح الأول",
		stats = "إحصائيات الجلسة", level = "المستوى", money = "الفلوس", status = "الحالة",
	},
}

local dialect = (getgenv and getgenv().AstralHubDialect) or "sa"
local L = Locale[dialect] or Locale.sa

-- Mobile-first scale: phones start smaller so the window fits.
local viewport = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
local startScale = (math.min(viewport.X, viewport.Y) < 500) and 0.85 or 1

local Window = VanadoraHub:CreateWindow({
	Title = "AstralHub",
	Greeting = L.welcome,
	UserName = LocalPlayer and LocalPlayer.DisplayName or "Player",
	Theme = "monochrome",
	ThemeSyncAnime = false,
	IconPack = "solar",
	ToggleKey = Enum.KeyCode.RightShift,
	ConfirmOnClose = true,
	DockPosition = "bottom",
	Animations = true,
	LoadingScreen = true,
	LoadingTitle = "AstralHub",
	LoadingSubtitle = L.loading,
	ConfigFolder = "AstralHub/configs",
	IncludeUIInConfig = true,
	ShowBrandCard = true,
	AutoDetectGame = false,
	AutoLoad = false,
	BrandCard = {
		SectionTitle = L.adBadge,
		Badge = "AR",
		Version = "v2.0.0",
		Title = L.adTitle,
		Subtitle = L.adSub,
		PrimaryLabel = L.adPrimary,
		SecondaryLabel = L.adSecondary,
		ShowShuffle = false,
	},
	Statistic = {
		Label = L.stats,
		Total = L.ready,
		Status = "AstralHub",
		Trend = "Blox Fruits",
		Items = {
			{ Label = L.level, Value = "-", Icon = "layers", Tone = "cream" },
			{ Label = L.money, Value = "-", Icon = "sparkles", Tone = "cream" },
			{ Label = L.status, Value = L.ready, Icon = "shield", Tone = "green" },
		},
	},
	Credits = {
		BannerTitle = "AstralHub",
		BannerSubtitle = L.adSub,
		Members = {
			{ Name = "AstralHub", Handle = "@astralhub", Role = "Script", Category = "developer", Badge = "CORE", Status = "online", Avatar = 1, Bio = "Arabic Blox Fruits hub built on VanadoraHub.", CopyValue = "https://github.com/z-7z/AstralHub" },
		},
		Socials = {
			{ Platform = "GitHub", Handle = "z-7z/AstralHub", Url = "https://github.com/z-7z/AstralHub", Icon = "code", Color = "#E4E4E7" },
		},
	},
})

if Window.SetScale then
	pcall(function() Window:SetScale(startScale) end)
end

--============================================================
-- Arabic readability: VanadoraHub's default text sizes render
-- Arabic small, so Arabic text inside the AstralHub GUI gets a
-- clear size boost (tabs, controls, notifications, settings).
-- Only our own ScreenGui is touched; game UI is left alone.
--============================================================
local ARABIC_BOOST = { small = 4, medium = 3, large = 2, cap = 34 }
local boostedOriginal = setmetatable({}, { __mode = "k" })

local function hasArabic(text)
	if type(text) ~= "string" or text == "" then return false end
	for _, code in utf8.codes(text) do
		if (code >= 0x0600 and code <= 0x06FF)
			or (code >= 0x0750 and code <= 0x077F)
			or (code >= 0x08A0 and code <= 0x08FF)
			or (code >= 0xFB50 and code <= 0xFDFF)
			or (code >= 0xFE70 and code <= 0xFEFF) then
			return true
		end
	end
	return false
end

local function boostArabicText(obj)
	if not (obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox")) then return end
	if not hasArabic(obj.Text) then return end
	local original = boostedOriginal[obj]
	if not original then
		original = obj.TextSize
		boostedOriginal[obj] = original
	end
	local add = original <= 14 and ARABIC_BOOST.small
		or original <= 18 and ARABIC_BOOST.medium
		or ARABIC_BOOST.large
	local target = math.min(original + add, ARABIC_BOOST.cap)
	if obj.TextSize ~= target then
		obj.TextSize = target
	end
	-- Keep long Arabic labels inside their frame instead of clipping.
	if obj:IsA("TextLabel") then
		obj.TextWrapped = true
	end
end

local watchedGuis = setmetatable({}, { __mode = "k" })
local function watchGui(gui)
	if watchedGuis[gui] then return end
	watchedGuis[gui] = true
	for _, obj in gui:GetDescendants() do
		boostArabicText(obj)
	end
	gui.DescendantAdded:Connect(function(obj)
		boostArabicText(obj)
		if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
			obj:GetPropertyChangedSignal("Text"):Connect(function()
				boostArabicText(obj)
			end)
		end
	end)
end

local function isAstralGui(gui)
	if gui.Name:find("Astral") or gui.Name:find("Vanadora") then return true end
	for _, obj in gui:GetDescendants() do
		if (obj:IsA("TextLabel") or obj:IsA("TextButton")) and obj.Text:find("AstralHub", 1, true) then
			return true
		end
	end
	return false
end

local function scanRoots()
	local roots = {}
	local playerGui = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui then table.insert(roots, playerGui) end
	pcall(function()
		local coreGui = game:GetService("CoreGui")
		if coreGui then table.insert(roots, coreGui) end
	end)
	if gethui then
		pcall(function()
			local hui = gethui()
			if hui then table.insert(roots, hui) end
		end)
	end
	for _, root in roots do
		for _, child in root:GetChildren() do
			if child:IsA("ScreenGui") and isAstralGui(child) then
				watchGui(child)
			end
		end
		root.ChildAdded:Connect(function(child)
			if child:IsA("ScreenGui") then
				task.defer(function()
					if child.Parent and isAstralGui(child) then
						watchGui(child)
					end
				end)
			end
		end)
	end
end

scanRoots()
-- Tabs/settings/notifications created after this point are caught
-- by DescendantAdded; rescan a few times for late-built panels.
task.spawn(function()
	for _ = 1, 6 do
		task.wait(1)
		scanRoots()
	end
end)

local function notify(title, content, kind)
	Window:Notify({ Title = title, Content = content, Type = kind or "info", Duration = 2.6 })
end

local function section(page, title, subtitle, column, icon)
	return page:AddCard({ Title = title, Subtitle = subtitle, Column = column or 1, Icon = icon })
end

local function toggle(card, name, flag, default)
	return card:AddControl("toggle", {
		Name = name, Flag = flag, Default = default or false,
		Callback = function(v) notify(name, v and L.on or L.off, v and "success" or "info") end,
	})
end

-- Farm -------------------------------------------------------
local farm = Window:AddTab({ Id = "farm", Title = L.farm, Subtitle = L.farmSub, Icon = "bolt" })
local farmMain = section(farm, L.farm, L.farmSub, 1, "bolt")
toggle(farmMain, L.autoFarm, "auto_farm")
toggle(farmMain, L.autoQuest, "auto_quest", true)
toggle(farmMain, L.farmBoss, "farm_boss")
toggle(farmMain, L.farmElite, "farm_elite")
local farmOpts = section(farm, L.weapon, L.farmSub, 2, "shield")
farmOpts:AddControl("dropdown", { Name = L.weapon, Flag = "weapon", Options = { "Melee", "Sword", "Fruit", "Gun" }, Default = "Melee" })
toggle(farmOpts, L.bringMobs, "bring_mobs", true)
toggle(farmOpts, L.fastAttack, "fast_attack")
farmOpts:AddControl("slider", { Name = L.distance, Flag = "farm_distance", Min = 5, Max = 40, Default = 15, Step = 1 })
farmOpts:AddControl("slider", { Name = L.tweenSpeed, Flag = "tween_speed", Min = 50, Max = 350, Default = 200, Step = 10 })

-- Raid -------------------------------------------------------
local raid = Window:AddTab({ Id = "raid", Title = L.raid, Subtitle = L.raidSub, Icon = "layers" })
local raidMain = section(raid, L.raid, L.raidSub, 1, "layers")
toggle(raidMain, L.autoRaid, "auto_raid")
raidMain:AddControl("dropdown", { Name = L.raidFruit, Flag = "raid_fruit", Options = { "Flame", "Ice", "Quake", "Light", "Dark", "String", "Rumble", "Magma", "Human: Buddha", "Sand", "Bird: Phoenix", "Dough" }, Default = "Flame" })
toggle(raidMain, L.autoFactory, "auto_factory")
toggle(raidMain, L.lawRaid, "law_raid")
local raidMastery = section(raid, L.mastery, L.raidSub, 2, "sparkles")
raidMastery:AddControl("dropdown", { Name = L.mastery, Flag = "mastery_type", Options = { "Fruit", "Gun", "Sword", "Fighting Style" }, Default = "Fruit" })
raidMastery:AddControl("slider", { Name = L.masteryTarget, Flag = "mastery_target", Min = 100, Max = 600, Default = 600, Step = 25 })

-- Fruits -----------------------------------------------------
local fruits = Window:AddTab({ Id = "fruits", Title = L.fruits, Subtitle = L.fruitsSub, Icon = "star" })
local fruitsMain = section(fruits, L.fruits, L.fruitsSub, 1, "star")
toggle(fruitsMain, L.fruitSniper, "fruit_sniper")
toggle(fruitsMain, L.autoStore, "auto_store", true)
toggle(fruitsMain, L.autoCollect, "auto_collect")
toggle(fruitsMain, L.fruitNotify, "fruit_notify", true)

-- Teleport ---------------------------------------------------
local teleport = Window:AddTab({ Id = "teleport", Title = L.teleport, Subtitle = L.teleportSub, Icon = "globe" })
local tpMain = section(teleport, L.island, L.teleportSub, 1, "globe")
local chosenIsland, chosenNpc, chosenWorld = "Starter Island", "Quest NPC", "First Sea"
tpMain:AddControl("dropdown", { Name = L.island, Flag = "island", Options = { "Starter Island", "Jungle", "Pirate Village", "Desert", "Frozen Village", "Marine Fortress", "Skylands", "Prison", "Colosseum", "Magma Village", "Underwater City", "Fountain City" }, Default = chosenIsland, Callback = function(v) chosenIsland = v end })
tpMain:AddControl("button", { Name = L.goIsland, ButtonText = L.goIsland, Style = "dark", Callback = function() notify(L.teleport, chosenIsland, "info") end })
local tpSide = section(teleport, L.npc, L.teleportSub, 2, "key")
tpSide:AddControl("dropdown", { Name = L.npc, Flag = "npc", Options = { "Quest NPC", "Fruit Dealer", "Blox Fruit Gacha", "Ability Teacher", "Set Spawn" }, Default = chosenNpc, Callback = function(v) chosenNpc = v end })
tpSide:AddControl("button", { Name = L.goNpc, ButtonText = L.goNpc, Style = "dark", Callback = function() notify(L.teleport, chosenNpc, "info") end })
tpSide:AddControl("dropdown", { Name = L.world, Flag = "world", Options = { "First Sea", "Second Sea", "Third Sea" }, Default = chosenWorld, Callback = function(v) chosenWorld = v end })
tpSide:AddControl("button", { Name = L.goWorld, ButtonText = L.goWorld, Style = "dark", Callback = function() notify(L.teleport, chosenWorld, "info") end })

-- Player -----------------------------------------------------
local player = Window:AddTab({ Id = "player", Title = L.player, Subtitle = L.playerSub, Icon = "key" })
local playerMain = section(player, L.player, L.playerSub, 1, "key")
playerMain:AddControl("slider", { Name = L.walkSpeed, Flag = "walk_speed", Min = 16, Max = 200, Default = 16, Step = 1, Callback = function(v)
	local hum = LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.WalkSpeed = v end
end })
playerMain:AddControl("slider", { Name = L.jumpPower, Flag = "jump_power", Min = 50, Max = 300, Default = 50, Step = 5, Callback = function(v)
	local hum = LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.JumpPower = v end
end })
toggle(playerMain, L.infiniteDash, "infinite_dash")
toggle(playerMain, L.noClip, "noclip")
toggle(playerMain, L.fly, "fly")
toggle(playerMain, L.antiAfk, "anti_afk", true)
local playerPrefs = section(player, L.inputPrefs, L.playerSub, 2, "key")
playerPrefs:AddControl("keybind", { Name = L.toggleKey, Flag = "toggle_key", Default = Enum.KeyCode.RightShift, Callback = function() Window:Toggle() end })
playerPrefs:AddControl("dropdown", { Name = L.dock, Flag = "dock_position", Options = { "bottom", "top", "left", "right" }, Default = "bottom", Callback = function(v) Window:SetDockPosition(v) end })

-- Song Box ---------------------------------------------------
local music = Window:AddTab({ Id = "music", Title = L.music, Subtitle = L.musicSub, Icon = "sparkles" })
local songCard = section(music, "Song Box", L.musicSub, 1, "sparkles")
local sound = Instance.new("Sound")
sound.Name = "AstralHubSongBox"
sound.Volume = 0.5
sound.Parent = SoundService
local playlist, songIndex, typedId = {}, 0, ""
local function playId(id)
	sound.SoundId = "rbxassetid://" .. tostring(id)
	sound:Play()
	notify("Song Box", L.nowPlaying .. ": " .. tostring(id), "success")
end
songCard:AddControl("input", { Name = L.songId, Flag = "song_id", Placeholder = "123456789", Callback = function(v) typedId = v end })
songCard:AddControl("button", { Name = L.play, ButtonText = L.play, Style = "dark", Callback = function()
	local id = tonumber(typedId)
	if not id then notify("Song Box", L.enterId, "info") return end
	playId(id)
end })
songCard:AddControl("button", { Name = L.pause, ButtonText = L.pause, Style = "dark", Callback = function()
	if sound.IsPlaying then sound:Pause() else sound:Resume() end
end })
songCard:AddControl("button", { Name = L.addSong, ButtonText = L.addSong, Style = "dark", Callback = function()
	local id = tonumber(typedId)
	if id then table.insert(playlist, id) notify("Song Box", L.playlist .. ": " .. #playlist, "success") end
end })
songCard:AddControl("button", { Name = L.nextSong, ButtonText = L.nextSong, Style = "dark", Callback = function()
	if #playlist == 0 then return end
	songIndex = songIndex % #playlist + 1
	playId(playlist[songIndex])
end })
songCard:AddControl("button", { Name = L.prevSong, ButtonText = L.prevSong, Style = "dark", Callback = function()
	if #playlist == 0 then return end
	songIndex = (songIndex - 2) % #playlist + 1
	playId(playlist[songIndex])
end })
songCard:AddControl("slider", { Name = L.volume, Flag = "song_volume", Min = 0, Max = 100, Default = 50, Step = 5, Suffix = "%", Callback = function(v) sound.Volume = v / 100 end })

-- Visuals: themes live here, as in the VanadoraHub example ---
local visuals = Window:AddTab({ Id = "visuals", Title = L.visuals, Subtitle = L.visualsSub, Icon = "palette" })
local themeSection = section(visuals, L.themeStudio, L.visualsSub, 1, "palette")
themeSection:AddControl("dropdown", { Name = L.theme, Flag = "theme_preset", Options = Window:GetThemes(), Default = "monochrome", Callback = function(v) Window:SetTheme(v) end })
themeSection:AddControl("slider", { Name = L.animationSpeed, Flag = "animation_speed", Min = 0.5, Max = 2, Default = 1, Step = 0.25, Suffix = "x", Callback = function(v) Window:SetAnimationSpeed(v) end })
local appearance = section(visuals, L.appearance, L.visualsSub, 2, "sparkles")
appearance:AddControl("slider", { Name = L.scale, Flag = "window_scale", Min = 0.85, Max = 1.15, Default = startScale, Step = 0.05, Suffix = "x", Callback = function(v) Window:SetScale(v) end })
appearance:AddControl("slider", { Name = L.transparency, Flag = "window_alpha", Min = 0, Max = 0.35, Default = 0, Step = 0.05, Callback = function(v) Window:SetTransparency(v) end })
appearance:AddControl("button", { Name = L.replay, ButtonText = L.replay, Style = "dark", Callback = function() Window:ReplayEntrance() end })

-- Tools: config profiles + built-in settings, as in the example
local tools = Window:AddTab({ Id = "tools", Title = L.tools, Subtitle = L.toolsSub, Icon = "settings" })
local profiles = section(tools, L.configProfiles, L.toolsSub, 1, "save")
local profileName = "astralhub"
profiles:AddControl("input", { Name = L.profileName, Flag = "profile_name", Placeholder = "astralhub", Callback = function(v) profileName = v ~= "" and v or "astralhub" end })
profiles:AddControl("button", { Name = L.saveCfg, ButtonText = L.saveCfg, Style = "dark", Callback = function() Window:SaveNamedConfig(profileName) notify(L.tools, L.saved, "success") end })
profiles:AddControl("button", { Name = L.loadCfg, ButtonText = L.loadCfg, Style = "dark", Callback = function() Window:LoadNamedConfig(profileName) notify(L.tools, L.loaded, "success") end })
profiles:AddControl("button", { Name = L.resetCfg, ButtonText = L.resetCfg, Style = "dark", Callback = function() Window:ResetConfig() notify(L.tools, L.reset, "info") end })
local toolLinks = section(tools, L.links, L.toolsSub, 2, "settings")
toolLinks:AddControl("dropdown", {
	Name = L.dialect, Flag = "dialect",
	Options = { "سعودية", "مصرية" },
	Default = dialect == "eg" and "مصرية" or "سعودية",
	Callback = function(v)
		local code = v == "مصرية" and "eg" or "sa"
		if getgenv then getgenv().AstralHubDialect = code end
		notify(L.dialect, L.dialectChanged, "info")
	end,
})
toolLinks:AddControl("button", { Name = L.openSettings, ButtonText = L.openSettings, Style = "dark", Callback = function() Window:OpenSettings("general") end })
toolLinks:AddControl("button", { Name = L.openCredits, ButtonText = L.openCredits, Style = "dark", Callback = function() Window:OpenCredits() end })

return Window
