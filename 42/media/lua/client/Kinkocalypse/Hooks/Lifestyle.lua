require("Kinkocalypse/VoiceApi");
require("Kinkocalypse/ItemsController");
require("Kinkocalypse/PlayerController");

Kinkocalypse = Kinkocalypse or {};
Kinkocalypse.Hooks = Kinkocalypse.Hooks or {};
Kinkocalypse.Hooks.Lifestyle = Kinkocalypse.Hooks.Lifestyle or {};

function Kinkocalypse.Hooks.Lifestyle.ClothesAboutToChange(player, object, optiontype)
	Kinkocalypse.Hooks.Lifestyle.OriginalClothesAboutToChange(player, object, optiontype);
	local kinkData = Kinkocalypse.PlayerController.GetPlayerModData(player);
	Kinkocalypse.ItemsController.ProcessEquipmentChange(player, kinkData);
end

function Kinkocalypse.InitializeLifestyle()
	if ClothesAboutToChange and ClothesAboutToChange ~= Kinkocalypse.Hooks.Lifestyle.ClothesAboutToChange then
		Kinkocalypse.Hooks.Lifestyle.OriginalClothesAboutToChange = ClothesAboutToChange;
		ClothesAboutToChange = Kinkocalypse.Hooks.Lifestyle.ClothesAboutToChange;
	end
end