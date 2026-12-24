# AstralHub Models — النماذج

نماذج جاهزة للنسخ والتعديل، كل نموذج جدول Luau بسيط تمرره للمكتبة.

| الملف | وش يسوي |
| --- | --- |
| `Theme.luau` | شكل جدول الثيم — انسخه وغيّر الألوان ثم `Library:AddTheme("MyTheme", theme)` |
| `Advertisement.luau` | إعلان البانر الكبير — العنوان والنص والصورة والزر |
| `SongBox.luau` | قائمة أغاني مشغل Song Box — الاسم والفنان ورقم الصوت وصورة الغلاف |

## مثال سريع

```lua
local Advertisement = loadstring(game:HttpGet(".../AstralHub/Models/Advertisement.luau"))()
local Songs = loadstring(game:HttpGet(".../AstralHub/Models/SongBox.luau"))()

local Window = Library:CreateWindow({
	Name = "AstralHub",
	Advertisement = Advertisement,
	Songs = Songs,
})
```
