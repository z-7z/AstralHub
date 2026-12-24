-- AstralHub model: advertisement hero (the big banner card).
-- Use it in CreateWindow({ Advertisement = ... }) or later with
-- Window:SetAdvertisement(...). Replace Image with your script banner.

return {
	Title = "AstralHub",
	Text = "أقوى سكربت بلوكس فروت — فارم تلقائي، ريد، فواكه، وتنقل سريع.",
	Image = "rbxassetid://0", -- ضع رقم صورة الإعلان هنا
	ButtonText = "ابدأ الآن",
	Callback = function()
		print("[AstralHub] advertisement clicked")
	end,
}
