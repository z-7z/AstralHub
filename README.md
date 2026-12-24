# AstralHub

سكربت Blox Fruits بواجهة عربية (سعودية/مصرية) أسود وأبيض، مبني على مكتبة VanadoraHub.

## التشغيل

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/z-7z/AstralHub/main/AstralHub/Main.luau"))()
```

اللهجة المصرية: `getgenv().AstralHubDialect = "eg"` قبل التشغيل، أو بدّل من تاب الأدوات وأعد التشغيل.

## التابات

الفارم، الريد، الفواكه، التنقّل، اللاعب، الأغاني (Song Box)، المظهر (الثيمات)، الأدوات (حفظ الإعدادات). الإعدادات المدمجة في مكانها الأصلي من VanadoraHub. إعلان في البطاقة الرئيسية، ومقاس جوال يبدأ مصغّرًا تلقائيًا.

الواجهة فقط: اربط منطقك في الـCallbacks والـFlags داخل `AstralHub/Main.luau`.
