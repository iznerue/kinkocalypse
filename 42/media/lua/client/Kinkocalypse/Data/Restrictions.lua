Kinkocalypse = Kinkocalypse or {};
Kinkocalypse.Restrictions = Kinkocalypse.Restrictions or {};
Kinkocalypse.ChainSlots = Kinkocalypse.ChainSlots or {};

local function CreateRestrictions(name, flags)
	if not name or name == "" then return; end
	if Kinkocalypse.Restrictions[name] then
		print("KinkDbg: Restriction '"..name.."' already registered!");
		return;
	end
	
    Kinkocalypse.Restrictions[name] = {
        Id = name;
		MoveSpeed = flags.MoveSpeed or 0.0;
		CombatSpeed = 0.0;
		ActionSpeed = flags.ActionSpeed or 0.0;
		DropWeaponChance = flags.DropWeaponChance or 0.0;
		TripChance = flags.TripChance or 0;
		Stamina = flags.Stamina or 0.0;
		Comfort = flags.Comfort or 0.0;
		Arousal = flags.Arousal or 0.0;
		Pain = flags.Pain or 0.0;
		MoveNoise = flags.MoveNoise or 0.0;
		StaticNoise = flags.StaticNoise or 0.0;
		WeightMod = flags.WeightMod or 0.0;
    };
end

local function CreateChainSlot(name, flags)
	if not name or name == "" then return; end
	if Kinkocalypse.ChainSlots[name] then
		print("KinkDbg: ChainSlot '"..name.."' already registered!");
		return;
	end

    Kinkocalypse.ChainSlots[name] = {
        Id = name;
		Name = flags.Name or "???";
		Restrictions = flags.Restrictions or {};
    };
end

function Kinkocalypse.InitializeRestrictions()
	CreateRestrictions("BlockVision", { MoveSpeed = -0.05, ActionSpeed = 0.2, TripChance = 50 });
	CreateRestrictions("BlockHearing", { });
	CreateRestrictions("BlockTalk", { });
	CreateRestrictions("BlockEating", { });
	CreateRestrictions("BlockDrinking", { });
	CreateRestrictions("BlockRunning", { MoveSpeed = -0.15, TripChance = 50 });
	CreateRestrictions("BlockHandsForward", { ActionSpeed = 0.75 });
	CreateRestrictions("BlockHandsBack", { ActionSpeed = 1.75 });
	CreateRestrictions("BlockHands", { ActionSpeed = 1.5 });
	CreateRestrictions("BlockAnkles", { MoveSpeed = -0.25, TripChance = 75 });
	CreateRestrictions("BlockAnus", { MoveSpeed = -0.005 });
	CreateRestrictions("BlockGenitails", { MoveSpeed = -0.005 });
	CreateRestrictions("BlockGenitailsPlug", { MoveSpeed = -0.005 });
	CreateRestrictions("BlockThighs", { MoveSpeed = -0.01 });
	CreateRestrictions("BlockBreath", { MoveSpeed = -0.03, ActionSpeed = 0.1, Stamina = -0.00001, TripChance = 10 });
	CreateRestrictions("PiercedNose", { });
	CreateRestrictions("PiercedNipples", { });
	CreateRestrictions("PiercedGenitails", { });
	CreateRestrictions("PiercedTongue", { });
	CreateRestrictions("BoundedToWorldPos", { });
	CreateRestrictions("BlockShoes", { });
	CreateRestrictions("BlockNipples", { });
	CreateRestrictions("BlockNeck", { Stamina = -0.000005 });

	CreateChainSlot("WorldChain", { Name = "UI_TXT_Kinkocalypse_ChainsInfo_WorldChains", Restrictions = { "BoundedToWorldPos" }});
	CreateChainSlot("WristChainFront", { Name = "UI_TXT_Kinkocalypse_ChainsInfo_WristChainsFront", Restrictions = { "BlockHandsForward" }});
	CreateChainSlot("WristChainBack", { Name = "UI_TXT_Kinkocalypse_ChainsInfo_WristChainsBack", Restrictions = { "BlockHandsBack" }});
	CreateChainSlot("AnkleChain", { Name = "UI_TXT_Kinkocalypse_ChainsInfo_AnkleChains", Restrictions = { "BlockRunning" }});
	CreateChainSlot("AnkleChainTight", { Name = "UI_TXT_Kinkocalypse_ChainsInfo_AnkleChainsTight", Restrictions = { "BlockAnkles" }});
	CreateChainSlot("ThighsChain", { Name = "UI_TXT_Kinkocalypse_ChainsInfo_ThighsChain", Restrictions = { "BlockThighs" }});
end

return Kinkocalypse;