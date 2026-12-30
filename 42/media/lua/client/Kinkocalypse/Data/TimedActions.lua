Kinkocalypse = Kinkocalypse or {};
Kinkocalypse.TimedActionsMeta = Kinkocalypse.TimedActionsMeta or {};
Kinkocalypse.TimedActionsFuncs = Kinkocalypse.TimedActionsFuncs or { "isValidStart", "isValid", "update", "complete", "perform", "start", "begin", "create", "adjustMaxTime" };

local function BuildHandlersList()
	local funcs = {};
	for _, funcName in ipairs(Kinkocalypse.TimedActionsFuncs) do
		funcs[funcName] = nil;
	end
	return funcs;
end

local function CreateTimedActionMeta(name, flags)
	if not name or name == "" then return; end
	if Kinkocalypse.TimedActionsMeta[name] then
		print("KinkDbg: TimedActionMeta '"..name.."' is registered already!");
		return;
	end

    Kinkocalypse.TimedActionsMeta[name] = {
        Id = name,
		BlockIfHandsBlocked = Kinkocalypse.ParseInitializationFlag(flags, "BlockIfHandsBlocked", false),
        BlockIfHandsTied = Kinkocalypse.ParseInitializationFlag(flags, "BlockIfHandsTied", false),
        BlockIfHandsTiedBack = Kinkocalypse.ParseInitializationFlag(flags, "BlockIfHandsTiedBack", true),
        BlockIfLegsTied = Kinkocalypse.ParseInitializationFlag(flags, "BlockIfLegsTied", false),
        BlockIfGaged = Kinkocalypse.ParseInitializationFlag(flags, "BlockIfGaged", false),
        BlockIfBlinded = Kinkocalypse.ParseInitializationFlag(flags, "BlockIfBlinded", false),
        BlockIfChained = Kinkocalypse.ParseInitializationFlag(flags, "BlockIfChained", false),
		BlockIfAnusBlocked = Kinkocalypse.ParseInitializationFlag(flags, "BlockIfAnusBlocked", false),
		BlockIfGenitailsBlocked = Kinkocalypse.ParseInitializationFlag(flags, "BlockIfGenitailsBlocked", false),
        BlockIfTooHorny = Kinkocalypse.ParseInitializationFlag(flags, "BlockIfTooHorny", true),
        AllowModifyTime = Kinkocalypse.ParseInitializationFlag(flags, "AllowModifyTime", true),
		OriginalHandlers = BuildHandlersList(),
		PathName = flags.PathName or nil,
		RequirePath = flags.RequirePath or nil,
		Hooked = false,
    };
	print("KinkDbg: Registered TimedActionMeta - '"..name.."'");
end

function Kinkocalypse.InitializeTimedActionsMeta()
	CreateTimedActionMeta("ISBaseTimedAction", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISAddFluidFromItemAction", { });
	CreateTimedActionMeta("ISApplyBandage", { });
	CreateTimedActionMeta("ISAttachItemHotbar", { });
	CreateTimedActionMeta("ISBarricadeAction", { BlockIfHandsTied = true });
	CreateTimedActionMeta("ISBBQAddFuel", { });
	CreateTimedActionMeta("ISBBQExtinguish", { });
	CreateTimedActionMeta("ISBBQInfoAction", { BlockIfHandsTiedBack = false, AllowModifyTime = false });
	CreateTimedActionMeta("ISBBQInsertPropaneTank", { });
	CreateTimedActionMeta("ISBBQLightFromKindle", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISBBQLightFromLiterature", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISBBQLightFromPetrol", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISBBQRemovePropaneTank", { });
	CreateTimedActionMeta("ISBBQToggle", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISBurnCorpseAction", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISBuryCorpse", { });
	CreateTimedActionMeta("ISCampingInfoAction", { BlockIfHandsTiedBack = false, AllowModifyTime = false });
	CreateTimedActionMeta("ISChopTreeAction", { });
	CreateTimedActionMeta("ISCleanBandage", { });
	CreateTimedActionMeta("ISCleanBlood", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISCleanBurn", { });
	CreateTimedActionMeta("ISClearAshes", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISClimbOverFence", { BlockIfLegsTied = true });
	CreateTimedActionMeta("ISClimbSheetRopeAction", { });
	CreateTimedActionMeta("ISClimbThroughWindow", { });
	CreateTimedActionMeta("ISClothingExtraAction", { });
	CreateTimedActionMeta("ISComfreyCataplasm", { });
	CreateTimedActionMeta("ISConnectCarBatteryToChargerAction", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISConsolidateDrainable", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISCraftAction", { });
	CreateTimedActionMeta("ISCraftAnimAction", { RequirePath = "Entity/TimedActions/ISCraftAnimAction" });
	CreateTimedActionMeta("ISGenericCraftStart", { RequirePath = "Entity/TimedActions/ISGenericCraftStart" });
	CreateTimedActionMeta("ISHandcraftAction", { RequirePath = "Entity/TimedActions/ISHandcraftAction" });
	CreateTimedActionMeta("ISStartCraftProcessorAction", { RequirePath = "Entity/TimedActions/ISStartCraftProcessorAction" });
	CreateTimedActionMeta("ISCutHair", { });
	CreateTimedActionMeta("ISDestroyStuffAction", { });
	CreateTimedActionMeta("ISDetachItemHotbar", { });
	CreateTimedActionMeta("ISDisinfect", { });
	CreateTimedActionMeta("ISDismantleAction", { });
	CreateTimedActionMeta("ISDrinkFromBottle", { BlockIfGaged = true });
	CreateTimedActionMeta("ISDropWorldItemAction", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISDryMyself", { });
	CreateTimedActionMeta("ISDumpContentsAction", { });
	CreateTimedActionMeta("ISDumpWaterAction", { });
	CreateTimedActionMeta("ISDyeHair", { });
	CreateTimedActionMeta("ISEatFoodAction", { BlockIfGaged = true });
	CreateTimedActionMeta("ISEjectMagazine", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISEmptyRainBarrelAction", { BlockIfHandsTiedBack = false, AllowModifyTime = false });
	CreateTimedActionMeta("ISEquipHeavyItem", { BlockIfHandsTied = true });
	CreateTimedActionMeta("ISEquipWeaponAction", { });
	CreateTimedActionMeta("ISFillGrave", { });
	CreateTimedActionMeta("ISFitnessAction", { BlockIfHandsTied = true });
	CreateTimedActionMeta("ISFixAction", { });
	CreateTimedActionMeta("ISFixGenerator", { });
	CreateTimedActionMeta("ISGarlicCataplasm", { });
	CreateTimedActionMeta("ISGeneratorInfoAction", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISGetCompost", { });
	CreateTimedActionMeta("ISGrabCorpseAction", { });
	CreateTimedActionMeta("ISGrabItemAction", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISInsertMagazine", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISInventoryTransferAction", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISLightActions", { });
	CreateTimedActionMeta("ISLoadBulletsInMagazine", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISLockDoor", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISMedicalCheckAction", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISOpenCloseCurtain", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISOpenCloseDoor", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISOpenCloseWindow", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISOpenContainerTimedAction", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISOvenUITimedAction", { BlockIfHandsTiedBack = false, AllowModifyTime = false });
	CreateTimedActionMeta("ISPadlockAction", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISPickupBrokenGlass", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISPlaceCarBatteryChargerAction", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISPlaceTrap", { });
	CreateTimedActionMeta("ISPlantainCataplasm", { });
	CreateTimedActionMeta("ISPlugGenerator", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISPlumbItem", { });
	CreateTimedActionMeta("ISPutOutFire", { });
	CreateTimedActionMeta("ISRackFirearm", { });
	CreateTimedActionMeta("ISReadABook", { BlockIfBlinded = true, AllowModifyTime = false });
	CreateTimedActionMeta("ISReadWorldMap", { BlockIfBlinded = true, AllowModifyTime = false });
	CreateTimedActionMeta("ISReloadWeaponAction", { });
	CreateTimedActionMeta("ISRemoveBrokenGlass", { });
	CreateTimedActionMeta("ISRemoveBullet", { });
	CreateTimedActionMeta("ISRemoveBush", { });
	CreateTimedActionMeta("ISRemoveCarBatteryFromChargerAction", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISRemoveGlass", { });
	CreateTimedActionMeta("ISRemoveGrass", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISRemovePatch", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISRemoveSheetAction", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISRemoveSheetRope", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISRemoveWeaponUpgrade", { });
	CreateTimedActionMeta("ISRepairClothing", { });
	CreateTimedActionMeta("ISRestAction", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISForageAction", { BlockIfBlinded = true, RequirePath = "Foraging/ISForageAction" });
	CreateTimedActionMeta("ISFluidEmptyAction", { RequirePath = "Fluids/ISFluidEmptyAction" });
	CreateTimedActionMeta("ISFluidTransferAction", { RequirePath = "Fluids/ISFluidTransferAction" });
	CreateTimedActionMeta("ISSetComboWasherDryerMode", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISSmashWindow", { });
	CreateTimedActionMeta("ISSplint", { });
	CreateTimedActionMeta("ISStitch", { });
	CreateTimedActionMeta("ISStopAlarmClockAction", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISTakeCarBatteryChargerAction", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISTakeFuel", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISTakeGenerator", { });
	CreateTimedActionMeta("ISTakePillAction", { BlockIfGaged = true });
	CreateTimedActionMeta("ISTakeTrap", { });
	CreateTimedActionMeta("ISTakeWaterAction", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISToggleClothingDryer", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISToggleClothingWasher", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISToggleComboWasherDryer", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISToggleLightAction", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISToggleStoveAction", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISTransferWaterAction", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISTrimBeard", { });
	CreateTimedActionMeta("ISUnbarricadeAction", { });
	CreateTimedActionMeta("ISUnequipAction", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISUnloadBulletsFromFirearm", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISUnloadBulletsFromMagazine", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISUpgradeWeapon", { });
	CreateTimedActionMeta("ISWakeOtherPlayer", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISWashClothing", { });
	CreateTimedActionMeta("ISWashYourself", { });
	CreateTimedActionMeta("ISWearClothing", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISWalkToTimedAction", { BlockIfChained = true, BlockIfHandsTiedBack = false, PathName = "WalkToTimedAction" });
	CreateTimedActionMeta("ISActivateCarBatteryChargerAction", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISActivateGenerator", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISAddCompost", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISAddFuel", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISAddItemInRecipe", { });
	CreateTimedActionMeta("ISAddSheetAction", { BlockIfHandsTiedBack = false });
	CreateTimedActionMeta("ISAddSheetRope", { BlockIfHandsTiedBack = false });
end

return Kinkocalypse.TimedActionsMeta;
