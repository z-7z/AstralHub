# AstralHub Example — شرح المكتبة

`Example.luau` مثال كامل جاهز للتشغيل والنسخ.

## البداية

```lua
local Library = loadstring(game:HttpGet(
	"https://raw.githubusercontent.com/z-7z/AstralHub/main/AstralHub/Library.luau"
))()

local Window = Library:CreateWindow({
	Name = "AstralHub",
	SubName = "Blox Fruits",
	Theme = "MonoLight", -- أو "MonoDark"
	Language = "ar",     -- أو "en"
	ToggleKey = Enum.KeyCode.RightShift,
	Advertisement = {
		Title = "AstralHub",
		Text = "نص الإعلان",
		Image = "rbxassetid://0",
		ButtonText = "ابدأ الآن",
		Callback = function() end,
	},
	Songs = {
		{ Name = "Song", Artist = "Artist", Id = 0, Image = "rbxassetid://0" },
	},
})
```

## التبويبات والأقسام

```lua
local Tab = Window:CreateTab("الرئيسية", "⌂")
local Section = Tab:CreateSection("اللاعب")
```

## العناصر

```lua
Section:CreateButton({ Name = "زر", ButtonText = "تنفيذ", Callback = function() end })
Section:CreateToggle({ Name = "تبديل", Flag = "flag", Default = false, Callback = function(v) end })
Section:CreateSlider({ Name = "سلايدر", Min = 0, Max = 100, Default = 50, Callback = function(v) end })
Section:CreateDropdown({ Name = "قائمة", Options = { "A", "B" }, Default = "A", Callback = function(v) end })
Section:CreateDropdown({ Name = "متعددة", Multi = true, Options = { "A", "B" }, Callback = function(v) end })
Section:CreateInput({ Name = "إدخال", Placeholder = "اكتب...", Callback = function(v) end })
Section:CreateColorPicker({ Name = "لون", Default = Color3.fromRGB(0, 0, 0), Callback = function(c) end })
Section:CreateKeybind({ Name = "زر", Default = Enum.KeyCode.RightShift, Callback = function(k) end })
Section:CreateLabel("نص")
Section:CreateParagraph({ Title = "عنوان", Content = "محتوى" })
Section:CreateDivider()
```

كل عنصر يقبل `Flag` لحفظ قيمته في الإعدادات، ويرجع جدولًا فيه `Set` و`Get`.

## الإعلان وSong Box

```lua
Window:SetAdvertisement({ Title = "جديد", Text = "...", Image = "rbxassetid://0" })
Window.SongBox:AddSong({ Name = "Song", Artist = "Artist", Id = 0, Image = "rbxassetid://0" })
Window.SongBox:Play()
Window.SongBox:Next()
Window.SongBox:SetVolume(0.5)
```

## الثيمات والإشعارات والإعدادات

```lua
Library:SetTheme("MonoDark")
Library:AddTheme("MyTheme", { --[[ جدول ألوان كامل، شوف Models/Theme.luau ]] })
Library:Notify({ Title = "AstralHub", Content = "تم", Duration = 4 })
Library:SaveConfig("AstralHub")
Library:LoadConfig("AstralHub")
```
