-- Optional compatibility with Workshop mod "Simple Status" (id=simpleStatus).
-- Its public addStat API lets another mod supply a value without modifying the
-- Workshop files, so updates to Simple Status will not overwrite this hook.

if not getActivatedMods():contains("simpleStatus") then return; end

local loaded, err = pcall(require, "SimpleStatus");
if not loaded or not SimpleStatus or not SimpleStatus.addStat then
	print("KinkDbg: Simple Status compatibility unavailable: "..tostring(err));
	return;
end

local arousalStat = {
	name = "arousal",
	type = "simple,negative",
	shown = true,
	ruler = { 25, 50, 75, 90 },
	valueFn = function(player)
		if not player or not Kinkocalypse.PlayerController then return 0; end
		local kinkData = Kinkocalypse.PlayerController.GetPlayerModData(player);
		if not kinkData or type(kinkData.CurrentArousal) ~= "number" then return 0; end
		return math.floor(kinkData.CurrentArousal * 10 + 0.5) / 10;
	end,
};

SimpleStatus:addStat("arousal", arousalStat, nil);

