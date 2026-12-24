-- AstralHub model: theme table shape.
-- Pass a copy with your own colors to Library:AddTheme("MyTheme", Theme)
-- or Library:SetTheme(Theme). Every key is a Color3.

return {
	Background = Color3.fromRGB(246, 244, 241), -- window background
	Surface = Color3.fromRGB(255, 255, 255), -- cards / top bar / song box
	Secondary = Color3.fromRGB(238, 235, 231), -- pills and inactive tabs
	Element = Color3.fromRGB(255, 255, 255), -- element rows
	ElementHover = Color3.fromRGB(242, 240, 237),
	Stroke = Color3.fromRGB(222, 218, 212), -- hairline borders
	Text = Color3.fromRGB(18, 18, 18),
	SubText = Color3.fromRGB(120, 116, 110),
	Accent = Color3.fromRGB(18, 18, 18), -- active tab, toggles, play button
	OnAccent = Color3.fromRGB(255, 255, 255), -- text on top of Accent
	Hero = Color3.fromRGB(28, 28, 30), -- advertisement hero background
	HeroText = Color3.fromRGB(255, 255, 255),
}
