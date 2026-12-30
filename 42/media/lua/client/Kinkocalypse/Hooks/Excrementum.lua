require("Kinkocalypse/VoiceApi");
require("Kinkocalypse/ItemsController");

Kinkocalypse = Kinkocalypse or {};
Kinkocalypse.Hooks = Kinkocalypse.Hooks or {};
Kinkocalypse.Hooks.Excrementum = Kinkocalypse.Hooks.Excrementum or {};

function Kinkocalypse.Hooks.Excrementum.GetAllPantsGroin(player, is_male_pee, is_any)
	local pantsItems = Kinkocalypse.Hooks.Excrementum.OriginalGetAllPantsGroin(player, is_male_pee, is_any);
	if pantsItems and type(pantsItems) == "table" then
		for i = #pantsItems, 1, -1 do
			local item = pantsItems[i];
			if not Kinkocalypse.ItemsController.CanUnEquipItem(item, player) then
				table.remove(pantsItems, i);
			end
		end
	end
	return pantsItems;
end

function Kinkocalypse.InitializeExcrementum()
	if Excrementum then
		if Excrementum.GetAllPantsGroin and Excrementum.GetAllPantsGroin ~= Kinkocalypse.Hooks.Excrementum.GetAllPantsGroin then
			Kinkocalypse.Hooks.Excrementum.OriginalGetAllPantsGroin = Excrementum.GetAllPantsGroin;
			Excrementum.GetAllPantsGroin = Kinkocalypse.Hooks.Excrementum.GetAllPantsGroin;
		end
	end
end