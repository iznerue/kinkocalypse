require("NPCs/BodyLocations");
require("Kinkocalypse/Data/Constants");
Kinkocalypse = Kinkocalypse or {};
Kinkocalypse.BodyLocationsAPI = Kinkocalypse.BodyLocationsAPI or {};
local BodyLocationsAPI = Kinkocalypse.BodyLocationsAPI;

function BodyLocationsAPI:MoveOrCreateAfter(toRelocateOrCreate, locationElement)
	local group = BodyLocations.getGroup("Human");
	local current = Kinkocalypse.ResolveBodyLocation(toRelocateOrCreate);
	local reference = Kinkocalypse.ResolveBodyLocation(locationElement);
	if not current then error("KinkDbg: Unknown body location ["..tostring(toRelocateOrCreate).."]"); end
	if not reference or group:indexOf(reference) < 0 then
		error("KinkDbg: Could not find the body location ["..tostring(locationElement).."]");
	end

	group:getOrCreateLocation(current);
	group:moveLocationToIndex(current, group:indexOf(reference) + 1);
	return current;
end

function BodyLocationsAPI.InitializeBodyLocations()
	local previous = Kinkocalypse.Constants.BodyLocationsInsertionStart;
	for _, location in ipairs(Kinkocalypse.Constants.BodyLocations) do
		previous = BodyLocationsAPI:MoveOrCreateAfter(location, previous);
	end
end

return BodyLocationsAPI;
