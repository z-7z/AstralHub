--[[
	AstralHub — Blox Fruits (Arabic UI)
	Built on VanadoraHub (z-7z/VanadoraHub), monochrome black & white.
	Dialects: Saudi (sa) / Egyptian (eg). Switch from Settings tab.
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
		homeSub = "نظرة سريعة على السكربت", farmSub = "لفّل واجمع فلوس بدون تعب",
		raidSub = "ريدات وبوسات وماستري", fruitsSub = "اصطد الفواكه وخزّنها",
		teleportSub = "روح لأي جزيرة بضغطة", playerSub = "سرعة وقفز وداش",
		musicSub = "شغّل أغانيك وانت تلعب", settingsSub = "اللهجة والثيم والحفظ",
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
		homeSub = "نظرة سريعة على السكربت", farmSub = "لفّل واجمع فلوس من غير تعب",
		raidSub = "ريدات وبوسات وماستري", fruitsSub = "اصطاد الفواكه وخزّنها",
		teleportSub = "روح لأي جزيرة بضغطة", playerSub = "سرعة وقفز وداش",
		musicSub = "شغّل أغانيك وانت بتلعب", settingsSub = "اللهجة والثيم والحفظ",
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

-- Settings ---------------------------------------------------
local settings = Window:AddTab({ Id = "settings", Title = L.settings, Subtitle = L.settingsSub, Icon = "palette" })
local setMain = section(settings, L.settings, L.settingsSub, 1, "palette")
setMain:AddControl("dropdown", {
	Name = L.dialect, Flag = "dialect",
	Options = { "سعودية", "مصرية" },
	Default = dialect == "eg" and "مصرية" or "سعودية",
	Callback = function(v)
		local code = v == "مصرية" and "eg" or "sa"
		if getgenv then getgenv().AstralHubDialect = code end
		notify(L.dialect, L.dialectChanged, "info")
	end,
})
setMain:AddControl("dropdown", { Name = L.theme, Flag = "theme", Options = Window:GetThemes(), Default = "monochrome", Callback = function(v) Window:SetTheme(v) end })
setMain:AddControl("slider", { Name = L.scale, Flag = "window_scale", Min = 0.85, Max = 1.15, Default = startScale, Step = 0.05, Suffix = "x", Callback = function(v) Window:SetScale(v) end })
setMain:AddControl("keybind", { Name = L.toggleKey, Flag = "toggle_key", Default = Enum.KeyCode.RightShift, Callback = function() Window:Toggle() end })
local setCfg = section(settings, L.saveCfg, L.settingsSub, 2, "save")
setCfg:AddControl("button", { Name = L.saveCfg, ButtonText = L.saveCfg, Style = "dark", Callback = function() Window:SaveNamedConfig("astralhub") notify(L.settings, L.saved, "success") end })
setCfg:AddControl("button", { Name = L.loadCfg, ButtonText = L.loadCfg, Style = "dark", Callback = function() Window:LoadNamedConfig("astralhub") notify(L.settings, L.loaded, "success") end })
setCfg:AddControl("button", { Name = L.resetCfg, ButtonText = L.resetCfg, Style = "dark", Callback = function() Window:ResetConfig() notify(L.settings, L.reset, "info") end })

return Window
