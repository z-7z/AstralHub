--[[
	AstralHub Example — مثال كامل على المكتبة
	انسخ هذا الملف وعدّل عليه لبناء سكربتك.
]]

local Library = loadstring(game:HttpGet(
	"https://raw.githubusercontent.com/z-7z/AstralHub/main/AstralHub/Library.luau"
))()

local Window = Library:CreateWindow({
	Name = "AstralHub",
	SubName = "Blox Fruits",
	Logo = "AH",
	Theme = "MonoLight", -- أو "MonoDark"
	Language = "ar", -- أو "en"
	ToggleKey = Enum.KeyCode.RightShift,
	-- Responsive = true, -- افتراضي: يتكيف مع الجوال والدوران؛ false للمقاس الثابت
	Advertisement = {
		Title = "AstralHub",
		Text = "أقوى سكربت بلوكس فروت — فارم تلقائي، ريد، فواكه، وتنقل سريع.",
		Image = "rbxassetid://0", -- صورة إعلان السكربت
		ButtonText = "ابدأ الآن",
		Callback = function()
			Library:Notify({ Title = "AstralHub", Content = "يلا نبدأ", Duration = 3 })
		end,
	},
	Songs = {
		{ Name = "Song One", Artist = "Artist", Id = 0, Image = "rbxassetid://0" },
		{ Name = "Song Two", Artist = "Artist", Id = 0, Image = "rbxassetid://0" },
	},
	Stats = {
		{ Label = "الإصدار", Value = "1.1.0" },
		{ Label = "الحالة", Value = "متصل" },
		{ Label = "اللاعب", Value = game:GetService("Players").LocalPlayer.Name },
	},
	StatusTitle = "AstralHub",
	StatusText = "الواجهة جاهزة. زر RightShift يخفي ويظهر النافذة.",
})

--------------------------------------------------------------------------------
-- تبويب الرئيسية
--------------------------------------------------------------------------------

local MainTab = Window:CreateTab("الرئيسية", "⌂")
local PlayerSection = MainTab:CreateSection("اللاعب")

PlayerSection:CreateToggle({
	Name = "سرعة المشي",
	Description = "تفعيل سرعة مخصصة",
	Flag = "walkspeed_enabled",
	Default = false,
	Callback = function(value)
		print("WalkSpeed:", value)
	end,
})

PlayerSection:CreateSlider({
	Name = "السرعة",
	Flag = "walkspeed",
	Min = 16,
	Max = 200,
	Default = 16,
	Increment = 1,
	Suffix = " studs",
	Callback = function(value)
		local character = game:GetService("Players").LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.WalkSpeed = value
		end
	end,
})

PlayerSection:CreateButton({
	Name = "إعادة تعيين الشخصية",
	ButtonText = "تنفيذ",
	Callback = function()
		local character = game:GetService("Players").LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.Health = 0
		end
	end,
})

--------------------------------------------------------------------------------
-- تبويب الفارم
--------------------------------------------------------------------------------

local FarmTab = Window:CreateTab("الفارم", "⚔")
local FarmSection = FarmTab:CreateSection("الفارم التلقائي")

FarmSection:CreateToggle({
	Name = "فارم المستوى",
	Description = "قبول المهمة وقتل الأعداء تلقائيًا",
	Flag = "auto_farm",
	Default = false,
	Callback = function(value)
		print("AutoFarm:", value)
	end,
})

FarmSection:CreateDropdown({
	Name = "السلاح",
	Flag = "weapon",
	Options = { "Melee", "Sword", "Fruit", "Gun" },
	Default = "Melee",
	Callback = function(value)
		print("Weapon:", value)
	end,
})

FarmSection:CreateDropdown({
	Name = "خيارات إضافية",
	Flag = "farm_options",
	Multi = true,
	Options = { "Bring Mobs", "Fast Attack", "Auto Haki", "Auto Quest" },
	Default = { "Auto Quest" },
	Callback = function(values)
		print("Options:", table.concat(values, ", "))
	end,
})

FarmSection:CreateInput({
	Name = "اسم لاعب",
	Flag = "target_player",
	Placeholder = "اكتب الاسم...",
	Callback = function(value, enterPressed)
		print("Target:", value, enterPressed)
	end,
})

--------------------------------------------------------------------------------
-- تبويب الإعدادات
--------------------------------------------------------------------------------

local SettingsTab = Window:CreateTab("الإعدادات", "⚙")
local UiSection = SettingsTab:CreateSection("الواجهة")

UiSection:CreateDropdown({
	Name = "الثيم",
	Options = { "MonoLight", "MonoDark" },
	Default = "MonoLight",
	Callback = function(value)
		Library:SetTheme(value)
		for _, tab in ipairs(Window.Tabs) do
			tab.Render(tab == Window.ActiveTab)
		end
	end,
})

UiSection:CreateColorPicker({
	Name = "لون مخصص",
	Flag = "custom_color",
	Default = Color3.fromRGB(18, 18, 18),
	Callback = function(color)
		print("Color:", color)
	end,
})

UiSection:CreateKeybind({
	Name = "زر إظهار الواجهة",
	Flag = "toggle_key",
	Default = Enum.KeyCode.RightShift,
	Callback = function(key)
		print("Keybind:", key.Name)
	end,
})

UiSection:CreateParagraph({
	Title = "عن AstralHub",
	Content = "مكتبة واجهة سوداء وبيضاء بإعلان كبير ومشغل أغاني Song Box. عدّل الإعلان والأغاني من إعدادات النافذة.",
})

UiSection:CreateButton({
	Name = "حفظ الإعدادات",
	ButtonText = "حفظ",
	Callback = function()
		local saved = Library:SaveConfig("AstralHub")
		Library:Notify({
			Title = "AstralHub",
			Content = saved and "تم حفظ الإعدادات" or "الحفظ غير متاح في هذه البيئة",
			Duration = 3,
		})
	end,
})

Library:LoadConfig("AstralHub")
Library:Notify({ Title = "AstralHub", Content = "تم تحميل الواجهة", Duration = 4 })
