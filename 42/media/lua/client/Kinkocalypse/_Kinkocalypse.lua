Kinkocalypse = Kinkocalypse or {};

------------ <<< TODO >>> ------------

-- * Provide sleeping handler...
	-- Wake up player on discomfort
	-- or wake up by vibrators
	
-- * Add few bondage related perks (like negative with bunch of bondage items, surviving in bondage (food, drink, hiding)
	-- add ability somehow consume food and water, while bondaged...
	
------------ <<< TODO >>> ------------

require("Kinkocalypse/Data/Constants");
require("Kinkocalypse/Data/ClassDefinitions");
require("Kinkocalypse/Data/Restrictions");
require("Kinkocalypse/Data/TimedActions");
require("Kinkocalypse/ModConfigs");

require("Kinkocalypse/Utils");
require("Kinkocalypse/VoiceApi");
require("Kinkocalypse/BodyLocationsApi");

require("Kinkocalypse/LocksController");
require("Kinkocalypse/Data/LocksProvider");
require("Kinkocalypse/ItemsController");
require("Kinkocalypse/Data/DevicesProvider");
require("Kinkocalypse/PlayerController");

require("Kinkocalypse/Hooks/BaseTimedActionHooks");
require("Kinkocalypse/Hooks/EquipHooks");
require("Kinkocalypse/Hooks/MouthHooks");
require("Kinkocalypse/Hooks/SimpleStatus");
require("Kinkocalypse/TimedActions/KinkDeviceAction");
require("Kinkocalypse/TimedActionsApi");
require("Kinkocalypse/UIController");
require("Kinkocalypse/UIContextMenu");

require("Kinkocalypse/GameInitializer");
require("Kinkocalypse/ModInitializer");

return Kinkocalypse;
