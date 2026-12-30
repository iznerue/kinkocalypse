Kinkocalypse = Kinkocalypse or {};

local DistributionItems = {
	{ Item = "Kinkocalypse.Collar_Steel", Chance = 5 },
	{ Item = "Kinkocalypse.Cuffs_Wrists_Steel", Chance = 5 },
	{ Item = "Kinkocalypse.Cuffs_WristsAndElbows_Steel", Chance = 5 },
	{ Item = "Kinkocalypse.Cuffs_Ankles_Steel", Chance = 5 },
	{ Item = "Kinkocalypse.Corset_Steel", Chance = 4 },
	{ Item = "Kinkocalypse.Blindfold_Steel", Chance = 3 },
	{ Item = "Kinkocalypse.Gag_Panel_Steel", Chance = 3 },
	{ Item = "Kinkocalypse.Gag_Panel_Plug_Steel", Chance = 5 },
	{ Item = "Kinkocalypse.ChastityBelt_Female_Steel", Chance = 5 },
	{ Item = "Kinkocalypse.ChastityBelt_ThighsChains_Female_Steel", Chance = 4 },
	{ Item = "Kinkocalypse.ChastityBra_Steel", Chance = 5 },
	{ Item = "Kinkocalypse.SlaveAnklets_Steel", Chance = 3 },
	{ Item = "Kinkocalypse.Reinforced_Latex_Bodysuit", Chance = 7 },
	{ Item = "Kinkocalypse.Reinforced_Latex_Corset", Chance = 7 },
	{ Item = "Kinkocalypse.Reinforced_Latex_Gloves", Chance = 7 },
	{ Item = "Kinkocalypse.Reinforced_Latex_Boots", Chance = 7 },
	{ Item = "Kinkocalypse.Reinforced_Latex_Hood", Chance = 7 },
	{ Item = "Kinkocalypse.Reinforced_Latex_Hood_Blinded", Chance = 7 },
	{ Item = "Kinkocalypse.Steel_Plug_Anal", Chance = 5 },
	{ Item = "Kinkocalypse.Steel_Plug_Vaginal", Chance = 5 },
	{ Item = "Kinkocalypse.Piercing_Nipples", Chance = 3 },
	{ Item = "Kinkocalypse.Piercing_Genetails", Chance = 3 },
	{ Item = "Kinkocalypse.RestrictionsKey", Chance = 5 },	
	{ Item = "Kinkocalypse.Collar_Steel_Bell", Chance = 5 },
	{ Item = "Kinkocalypse.Piercing_Nipples_Bell", Chance = 3 },
	{ Item = "Kinkocalypse.Piercing_Genetails_Bell", Chance = 3 },
	{ Item = "Kinkocalypse.Reinforced_Latex_Boots_Pony", Chance = 5 },
	{ Item = "Kinkocalypse.Reinforced_Latex_Gloves_Pony", Chance = 5 },
	{ Item = "Kinkocalypse.Reinforced_Latex_BondageMittens", Chance = 5 },
	{ Item = "Kinkocalypse.Steel_Ball_Handcuffs", Chance = 3 },
	{ Item = "Kinkocalypse.Gag_Ring", Chance = 7 },
	{ Item = "Kinkocalypse.Gag_Ball", Chance = 7 },
};

local DistributionLocations = {
    { Location = "ZippeeClothing", ChanceMult = 0.5 },
    { Location = "BackstageClothingRack", ChanceMult = 1.2 },
    { Location = "BackstageCounter", ChanceMult = 1.0 },
    { Location = "BackstageDresser", ChanceMult = 1.3 },
    { Location = "BackstageLockers", ChanceMult = 1.0 },
    { Location = "BandMerchClothes", ChanceMult = 1.2 },
    { Location = "BandMerchShelves", ChanceMult = 1.0 },
    { Location = "BandPracticeClothing", ChanceMult = 0.8 },
    { Location = "BarCounterMisc", ChanceMult = 0.4 },
    { Location = "BarCounterWeapon", ChanceMult = 0.2 },
    { Location = "BathroomCabinet", ChanceMult = 0.1 },
    { Location = "BathroomCounter", ChanceMult = 0.1 },
    { Location = "BathroomCounterMotel", ChanceMult = 0.1 },
    { Location = "BathroomCounterNoMeds", ChanceMult = 0.15 },
    { Location = "BedroomDresser", ChanceMult = 0.4 },
    { Location = "BedroomDresserClassy", ChanceMult = 0.7 },
    { Location = "BedroomDresserRedneck", ChanceMult = 0.2 },
    { Location = "BeerGardenCounter", ChanceMult = 0.2 },
    { Location = "BoxingLockers", ChanceMult = 0.1 },
    { Location = "BoxingMemorabilia", ChanceMult = 0.1 },
    { Location = "ClothingPoor", ChanceMult = 0.1 },
    { Location = "ClothingRack", ChanceMult = 0.6 },
    { Location = "ClothingStoresUnderwearWoman", ChanceMult = 1.5 },
    { Location = "ClothingStoresUnderwearMan", ChanceMult = 1.2 },
    { Location = "ClothingStoresWoman", ChanceMult = 1.3 },
    { Location = "CrateClothesRandom", ChanceMult = 0.5 },
    { Location = "CrateLeather", ChanceMult = 1.2 },
    { Location = "CrateRandomJunk", ChanceMult = 0.4 },
    { Location = "DresserGeneric", ChanceMult = 0.4 },
    { Location = "GiftStoreFancy", ChanceMult = 0.8 },
    { Location = "JewelryOthers", ChanceMult = 0.5 },
    { Location = "JewelryWeddingRings", ChanceMult = 0.3 },
    { Location = "JewelryWrist", ChanceMult = 0.4 },
    { Location = "JewelryStorageAll", ChanceMult = 0.6 },
    { Location = "LingerieStoreAccessories", ChanceMult = 1.5 },
    { Location = "LingerieStoreBras", ChanceMult = 1.3 },
    { Location = "LingerieStoreOutfits", ChanceMult = 1.5 },
    { Location = "LingerieStoreUnderwear", ChanceMult = 1.5 },
    { Location = "LivingRoomWardrobe", ChanceMult = 0.3 },
    { Location = "PoliceEvidence", ChanceMult = 0.8 },
    { Location = "PrisonGuardLockers", ChanceMult = 0.3 },
    { Location = "PrisonCellRandom", ChanceMult = 0.2 },
    { Location = "PrisonCellRandomClassy", ChanceMult = 0.4 },
    { Location = "StripClubDressers", ChanceMult = 2.1 },
    { Location = "VacationStuff", ChanceMult = 0.6 },
    { Location = "UniversityWardrobe", ChanceMult = 0.6 },
    { Location = "WardrobeClassy", ChanceMult = 1.0 },
    { Location = "WardrobeGeneric", ChanceMult = 0.6 },
    { Location = "WardrobeRedneck", ChanceMult = 0.3 },
    { Location = "WeddingStoreDresses", ChanceMult = 0.9 },
    { Location = "WeddingStoreSuits", ChanceMult = 0.6 }
};

local function DistributeItems()
	if not ProceduralDistributions or not ProceduralDistributions.list then
		print("KinkDbg: ProceduralDistributions or it's list object is null!"); 
		return;
	end
	
	for i, locationData in pairs(DistributionLocations) do
		if ProceduralDistributions.list[locationData.Location] then
			local locationItems = ProceduralDistributions.list[locationData.Location].items;
			for i, distributionData in pairs(DistributionItems) do
				table.insert(locationItems, distributionData.Item);
				table.insert(locationItems, distributionData.Chance * locationData.ChanceMult);
			end
		end
	end
end

DistributeItems();