# AstralHub

مكتبة واجهة Luau سوداء وبيضاء بروح بطاقة ملف شخصي: نافذة كبيرة بحواف دائرية،
شريط علوي بالأيقونات والشعار والأفاتار، إعلان كبير مكان صورة الشخصية،
بطاقات جانبية للإحصائيات، ومشغل أغاني **Song Box** في الأسفل.

## المميزات

- نافذة قابلة للسحب والتصغير والإغلاق، وزر إظهار/إخفاء
- إعلان قابل للتعديل: صورة وعنوان ونص وزر
- Song Box: قائمة أغاني، تشغيل/إيقاف، التالي/السابق، شريط تقدم، صورة غلاف، صوت، عشوائي وتكرار
- تبويبات وأقسام وأزرار وToggle وSlider وDropdown وInput وColor Picker وKeybind
- إشعارات، ثيمان Mono Light وMono Dark وثيمات مخصصة
- واجهة عربي/إنجليزي، وحفظ إعدادات JSON
- تصميم متجاوب: سطح مكتب 940×620، وعلى الجوال نافذة بعرض الشاشة مع هامش وتبويبات أفقية وإعلان وSong Box مضغوطان وأزرار لمس أكبر، ويتحدث عند الدوران

## الاستخدام

```lua
local Library = loadstring(game:HttpGet(
	"https://raw.githubusercontent.com/z-7z/AstralHub/main/AstralHub/Library.luau"
))()

local Window = Library:CreateWindow({
	Name = "AstralHub",
	SubName = "Blox Fruits",
	Theme = "MonoLight",
	Language = "ar",
	Advertisement = {
		Title = "AstralHub",
		Text = "أقوى سكربت بلوكس فروت",
		Image = "rbxassetid://0",
		ButtonText = "ابدأ الآن",
	},
	Songs = {
		{ Name = "Song One", Artist = "Artist", Id = 0, Image = "rbxassetid://0" },
	},
})

local Tab = Window:CreateTab("الرئيسية", "⌂")
local Section = Tab:CreateSection("اللاعب")
Section:CreateToggle({
	Name = "سرعة المشي",
	Flag = "walkspeed",
	Callback = function(value) print(value) end,
})
```

## البنية

```
AstralHub/
	Library.luau        المكتبة الرئيسية
	Models/             نماذج جاهزة: الثيم، الإعلان، قائمة الأغاني
	Example/            مثال كامل وشرح المكتبة
```
