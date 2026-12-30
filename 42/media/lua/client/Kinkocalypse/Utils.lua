require("Kinkocalypse/Data/Constants");
require("Kinkocalypse/Data/ClassDefinitions");
require("Kinkocalypse/Data/Restrictions");
--require("Kinkocalypse/GameInitializer");

Kinkocalypse = Kinkocalypse or {};

function Kinkocalypse.IsObjClassValid(obj, class)
	if not obj then return false; end
	if not obj.ObjType then return false; end
	if class and type(class) ~= "string" then 
		print("KinkDbg: Argument 'class' is not of type string!"); 
		return false;
	end	
	return obj.ObjType == class;
end

function Kinkocalypse.PlayerHasItem(player, itemName)
	if not player or not itemName or itemName == "" then return false; end
	local items = player:getInventory():FindAll(itemName);
	return items and items:size() > 0;
end

function Kinkocalypse.RemoveItem(player, itemName)
	if not player then return; end
	local inv = player:getInventory();
	local item = inv:FindAndReturn(itemName);
	if item then
		inv:Remove(item);
		return true;
	end
	return false;
end

function Kinkocalypse.FindItemNearby(player, itemName)
    local square = player:getCurrentSquare();
    local containers = {};

    table.insert(containers, player:getInventory());
    for i=0, player:getInventory():getItems():size()-1 do
        local item = player:getInventory():getItems():get(i);
        if item and item:IsInventoryContainer() then
            table.insert(containers, item:getInventory());
        end
    end

    if square then
        for i = 0, square:getObjects():size()-1 do
            local obj = square:getObjects():get(i);
            if obj and obj:getContainer() then
                table.insert(containers, obj:getContainer());
            end
        end
    end

    for _, inv in ipairs(containers) do
        if inv then
            local found = inv:FindAndReturn(itemName);
            if found then return found; end
        end
    end
    return nil;
end

function Kinkocalypse.FindAllItemsNearby(player, itemName)
    local square = player:getCurrentSquare();
    local containers = {};
	local result = {};

    table.insert(containers, player:getInventory());
    for i=0, player:getInventory():getItems():size()-1 do
        local item = player:getInventory():getItems():get(i);
        if item and item:IsInventoryContainer() then
            table.insert(containers, item:getInventory());
        end
    end

    if square then
        for i = 0, square:getObjects():size()-1 do
            local obj = square:getObjects():get(i);
            if obj and obj:getContainer() then
                table.insert(containers, obj:getContainer());
            end
        end
    end

    for _, inv in ipairs(containers) do
        if inv then
			local foundItems = inv:FindAll(itemName);
			for i = 0, foundItems:size() - 1 do
				table.insert(result, foundItems:get(i));
			end
        end
    end
    return result;
end

function Kinkocalypse.GetChance(chance)
	if not chance or type(chance) ~= "number" then return false; end
	return ZombRand(1, 1000) <= chance;
end

function Kinkocalypse.ApproxEqual(a, b, tolerance)
    tolerance = tolerance or 0.0001;
    return math.abs(a - b) < tolerance;
end

function Kinkocalypse.AddTagToText(text, tag, divider)
    if text and type(text) == "string" and tag and type(tag) == "string" and tag ~= "" then
		divider = divider or ",";
        if text ~= "" then return text.." "..divider.." "..tag;
		elseif text == "" then return tag; 
        else return text; end
    end
    return text;
end

function Kinkocalypse.AddLineToText(text, line)
    if text and type(text) == "string" and line and type(line) == "string" then
		text = text.."\n"..line;
    end
    return text;
end

function Kinkocalypse.NumberToString(value, zeros)
    local num = tonumber(value)
    local count = tonumber(zeros)
    if not num then return "???" end
    if not count or count <= 0 then return tostring(num) end
    return string.format("%0"..count.."d", num);
end

function Kinkocalypse.NumberToDate(hours)
	if type(hours) ~= "number" or hours < 0 then return "???"; end

    local totalMinutes = math.floor(hours * 60);
    local days = math.floor(totalMinutes / (24 * 60));
    local remainingMinutes = totalMinutes % (24 * 60);
    local hours = math.floor(remainingMinutes / 60);
    local minutes = remainingMinutes % 60;

    local result = {}
    if days > 0 then table.insert(result, days .. "d") end
    if hours > 0 then table.insert(result, hours .. "h") end
    if minutes > 0 or #result == 0 then table.insert(result, minutes .. "min") end

    return table.concat(result, " ");
end


function Kinkocalypse.ChangeValueSafe(value, changeValue, minVal, maxVal)
	value = value + changeValue;
	if minVal and value < minVal then value = minVal; end
	if maxVal and value > maxVal then value = maxVal; end
	return value;
end

local function normalizeRegistryName(value)
	if value == nil then return ""; end
	local name = string.lower(tostring(value));
	name = string.gsub(name, "^.-:", "");
	return string.gsub(name, "[_%s%-]", "");
end

function Kinkocalypse.ResolveBodyLocation(location)
	if location == nil or location == "" then return nil; end
	if type(location) ~= "string" then return location; end

	local normalized = normalizeRegistryName(location);
	for _, legacyName in ipairs(Kinkocalypse.Constants.BodyLocations or {}) do
		if normalizeRegistryName(legacyName) == normalized then
			local id = "kinkocalypse:" .. string.lower(legacyName);
			return ItemBodyLocation.get(ResourceLocation.of(id));
		end
	end

	local id = string.find(location, ":", 1, true) and string.lower(location) or "base:" .. string.lower(location);
	return ItemBodyLocation.get(ResourceLocation.of(id));
end

function Kinkocalypse.GetBodyLocationMeta(location)
	local meta = Kinkocalypse.Constants.BodyLocationsMeta[location];
	if meta then return meta; end
	return Kinkocalypse.Constants.BodyLocationsMetaNormalized[normalizeRegistryName(location)];
end

function Kinkocalypse.GetCharacterTrait(name)
	if not name or name == "" then return nil; end
	local id = string.find(name, ":", 1, true) and string.lower(name) or "kinkocalypse:" .. string.lower(name);
	return CharacterTrait.get(ResourceLocation.of(id));
end

function Kinkocalypse.HasTrait(player, name)
	local trait = Kinkocalypse.GetCharacterTrait(name);
	return player ~= nil and trait ~= nil and player:hasTrait(trait);
end

function Kinkocalypse.IsProfession(player, name)
	if not player or not name or name == "" then return false; end
	local descriptor = player.getDescriptor and player:getDescriptor();
	if not descriptor then return false; end
	local id = string.find(name, ":", 1, true) and string.lower(name) or "kinkocalypse:" .. string.lower(name);
	local expectedProfession = CharacterProfession.get(ResourceLocation.of(id));
	if expectedProfession and descriptor:isCharacterProfession(expectedProfession) then return true; end
	local profession = descriptor:getCharacterProfession();
	if not profession then return false; end
	local expected = normalizeRegistryName(name);
	return normalizeRegistryName(profession) == expected;
end

function Kinkocalypse.TableInsertUnique(tbl, func)
	for _, f in ipairs(tbl) do
		if f == func then return; end
	end
	table.insert(tbl, func);
end

function Kinkocalypse.DeepCopy(orig, copies)
	copies = copies or {};
	if type(orig) ~= 'table' then return orig; end
	if copies[orig] then return copies[orig]; end

	local copy = {};
	copies[orig] = copy;
	for k, v in pairs(orig) do
		copy[Kinkocalypse.DeepCopy(k, copies)] = Kinkocalypse.DeepCopy(v, copies);
	end
	return setmetatable(copy, getmetatable(orig));
end

function Kinkocalypse.ParseInitializationFlag(flags, key, defaultValue)
    local value = flags[key];
    if value == nil then
        return defaultValue;
    end
    return value;
end

function Kinkocalypse.IsSystemChainItem(item)
	if not item then return false; end
	for _, handChainName in ipairs(Kinkocalypse.Constants.HandsChainsList) do
		if item:getFullType() == handChainName then return true; end
	end
	return false;
end

function Kinkocalypse.IsPlayerInitialized(player)
	local kinkData = Kinkocalypse.PlayerController.GetPlayerModData(player);
	if not kinkData or not kinkData.IsPlayerInitialized then return false, nil; end
	if not player or not player:isAlive() or not player:isLocalPlayer() then return false, nil;	end
	return true, kinkData;
end

return Kinkocalypse;
