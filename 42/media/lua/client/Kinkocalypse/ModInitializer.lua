require("Kinkocalypse/BodyLocationsApi");
require("Kinkocalypse/TimedActionsApi");
require("Kinkocalypse/UIController");
require("Kinkocalypse/Hooks/MouthHooks");
require("Kinkocalypse/Hooks/Excrementum");
require("Kinkocalypse/Hooks/Lifestyle");

Kinkocalypse = Kinkocalypse or {};

-- OnResetLua and OnGameBoot can both fire during the same startup. Keep the
-- guard local to this loaded chunk: it suppresses that duplicate work, while a
-- genuine Lua reload recreates the local and permits one fresh initialization.
local modHooksInitialized = false;

local function InitializeModHooks()
	if modHooksInitialized then return; end

	print("KinkDbg: Initialize mod...");
	Kinkocalypse.InitializeConstants();
	Kinkocalypse.InitializeRestrictions();
	
	Kinkocalypse.BodyLocationsAPI.InitializeBodyLocations();
	Kinkocalypse.TimedActionsApi.InitializeTimedActions();
	Kinkocalypse.UIController.InitializeUi();
	Kinkocalypse.InitializeSpeech();
	Kinkocalypse.InitializeExcrementum();
	Kinkocalypse.InitializeLifestyle();
	
	Kinkocalypse.InitializeProfessions();
	modHooksInitialized = true;
end

local function OnLuaReset() InitializeModHooks(); end

local function OnMainMenuEnter()
	Kinkocalypse.OverrideProfessions();
end

local function OnGameBoot() InitializeModHooks(); end

-- Add handlers
Events.OnResetLua.Add(OnLuaReset);
Events.OnMainMenuEnter.Add(OnMainMenuEnter);
Events.OnGameBoot.Add(OnGameBoot);

return Kinkocalypse;
