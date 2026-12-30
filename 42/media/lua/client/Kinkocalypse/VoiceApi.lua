require("Kinkocalypse/Data/Constants");
require("Kinkocalypse/Data/Restrictions");
require("Kinkocalypse/ModConfigs");
require("Kinkocalypse/Utils");

Kinkocalypse = Kinkocalypse or {};

Kinkocalypse.MoanPatterns = { 
    "mh", "mpf", "m", "p", "f", "ph", "hmpf", "mf", "h", "-", " ", ", ", ". ",
    "mmph", "hmm", "mph", "hnn", "mpph", "hng", "hmmf", "mhmf", "mmf", "mff",
    "hnff", "mmh", "ngh", "hnmph", "mhh", "hpmf", "hmmph"
};
Kinkocalypse.OrgasmPatterns = {
	"O-ooh", "A-ah", "Uuuhh", "Mmm", "Ahhh", "Oooohh", "Uuhhh", 
	"Oooh", "Aaaah", "Ohhh", "Uhhhnn", "Ooohh", "Ahhmm", "Oohhh", 
	"Mmhmm", "Uhhhmm", "Aaahhh", "Ohhhmm", "Mmmmhh"
}

function Kinkocalypse.CreateMoanText(text)
    local moan = "M";
    local patterns = Kinkocalypse.MoanPatterns;
    local x = 3;
	if text and type(text) == "string" and #text >= 12 then
		x = #text * ZombRandFloat(0.1, 0.2);
	else x = ZombRand(3, 10); end

	x = math.floor(x);
	if x < 3 then x = 3; end
    for _ = 1, x do
        moan = moan .. patterns[ZombRand(#patterns) + 1];
    end
    return moan;
end

function Kinkocalypse.CreateOrgasmText()
    local patterns = Kinkocalypse.OrgasmPatterns;
    local rand = ZombRand(#patterns);
    return patterns[rand + 1];
end

local function GetRandomTextColors(player)
	local r = ZombRandFloat(0.4, 1.0);
	local g = ZombRandFloat(0.4, 1.0);
	local b = ZombRandFloat(0.4, 1.0);
	return r, g, b;
end

function Kinkocalypse.SayQuiet(player, text, kinkData)
	if not Kinkocalypse.IsPlayerInitialized(player) then return; end
	
	kinkData = kinkData or
		(Kinkocalypse.PlayerController and Kinkocalypse.PlayerController.GetPlayerModData(player));
	if kinkData then
		local r, g, b = GetRandomTextColors(player);
		local isMuted = kinkData.Restrictions["BlockTalk"];
		if isMuted then
			local moan = Kinkocalypse.CreateMoanText(text);
			player:Say(moan.." ("..text..")");
		else player:Say(text); end
	else player:Say(text); end
end

function Kinkocalypse.SayLoud(player, text, kinkData)
	if not Kinkocalypse.IsPlayerInitialized(player) then return; end
	
	kinkData = kinkData or 
		(Kinkocalypse.PlayerController and Kinkocalypse.PlayerController.GetPlayerModData(player));
	if kinkData then
		local r, g, b = GetRandomTextColors(player);
		local isMuted = kinkData.Restrictions["BlockTalk"];
		if isMuted then
			local moan = Kinkocalypse.CreateMoanText(text);
			player:Say(moan.." ("..text..")");
		else player:SayShout(text); end
	else player:SayShout(text); end
end

function Kinkocalypse.MakeOrgasmSound(player, kinkData)
	if not Kinkocalypse.IsPlayerInitialized(player) then return; end
	
	kinkData = kinkData or
		(Kinkocalypse.PlayerController and Kinkocalypse.PlayerController.GetPlayerModData(player));
	local text = Kinkocalypse.CreateOrgasmText();
	if kinkData then
		local r, g, b = GetRandomTextColors(player);
		local isMuted = kinkData.Restrictions["BlockTalk"];
		if isMuted then
			player:Say(text);
		else player:SayShout(text); end
	else player:SayShout(text); end
end


local function GetRandComent(prefix, maxIdx)
	local idx = ZombRand(maxIdx) + 1;
	return getText(prefix..idx);
end

local function DoComment(player, kinkData, text, maxNum, doShout)
	if not Kinkocalypse.IsPlayerInitialized(player) then return; end
	
	kinkData = kinkData or
		(Kinkocalypse.PlayerController and Kinkocalypse.PlayerController.GetPlayerModData(player));
	text = GetRandComent(text, maxNum);
	if doShout then Kinkocalypse.SayLoud(player, text, kinkData);
	else Kinkocalypse.SayQuiet(player, text, kinkData); end
end

function Kinkocalypse.DoBlindComent(player, kinkData) DoComment(player, kinkData, "UI_TXT_Kinkocalypse_BlindedComent_", 25, false); end

function Kinkocalypse.DoGagComent(player, kinkData) DoComment(player, kinkData, "UI_TXT_Kinkocalypse_GagComent_", 25, false); end

function Kinkocalypse.DoFallComent(player, kinkData) DoComment(player, kinkData, "UI_TXT_Kinkocalypse_FallComent_", 20, true); end

function Kinkocalypse.DoImposibleComment(player, kinkData) DoComment(player, kinkData, "UI_TXT_Kinkocalypse_ImposibleComent_", 20, false); end

function Kinkocalypse.DoHornyComment(player, kinkData) DoComment(player, kinkData, "UI_TXT_Kinkocalypse_HornyComent_", 25, false); end

function Kinkocalypse.DoTiedLegsComent(player, kinkData) DoComment(player, kinkData, "UI_TXT_Kinkocalypse_TiedLegsComent_", 10, false); end

function Kinkocalypse.DoTiedHandsComent(player, kinkData, handsBack)
	local x = 15;
	if handsBack then x = 25; end
	DoComment(player, kinkData, "UI_TXT_Kinkocalypse_HandsTiedComent_", x, false);
end

function Kinkocalypse.DoPlugComent(player, kinkData) DoComment(player, kinkData, "UI_TXT_Kinkocalypse_PlugComent_", 25, false); end

function Kinkocalypse.DoPlugOnComent(player, kinkData) DoComment(player, kinkData, "UI_TXT_Kinkocalypse_PlugComent_VibrationOn_", 10, false); end

function Kinkocalypse.DoChastityBeltComent(player, kinkData) DoComment(player, kinkData, "UI_TXT_Kinkocalypse_ChastityComent_", 25, false); end

function Kinkocalypse.DoCollarComent(player, kinkData) DoComment(player, kinkData, "UI_TXT_Kinkocalypse_CollarComent_", 20, false); end

function Kinkocalypse.DoSlaveAnkletsComent(player, kinkData) DoComment(player, kinkData, "UI_TXT_Kinkocalypse_SlaveBootsComent_", 20, false); end

function Kinkocalypse.DoCorsetComent(player, kinkData) DoComment(player, kinkData, "UI_TXT_Kinkocalypse_CorsetComent_", 25, false); end

function Kinkocalypse.DoPiercingComent(player, kinkData) DoComment(player, kinkData, "UI_TXT_Kinkocalypse_PiercingComent_", 20, false); end

function Kinkocalypse.DoKeyBrokeComent(player, kinkData) DoComment(player, kinkData, "UI_TXT_Kinkocalypse_KeyBreakComent_", 15, false); end

function Kinkocalypse.DoPickLockComent(player, kinkData) DoComment(player, kinkData, "UI_TXT_Kinkocalypse_PickLockComent_", 20, false); end

function Kinkocalypse.DoFailComent(player, kinkData) DoComment(player, kinkData, "UI_TXT_Kinkocalypse_FailComent_", 30, false); end

return Kinkocalypse;