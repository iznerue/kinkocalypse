Kinkocalypse = Kinkocalypse or {};
Kinkocalypse.Constants = Kinkocalypse.Constants or {};

local Constants = Kinkocalypse.Constants;

Constants.NoKey = Constants.NoKey or -1;
Constants.Unbreakable = Constants.Unbreakable or 100.00;
Constants.MaxKeyId = Constants.MaxKeyId or 100000;
Constants.MaxChainKeyId = Constants.MaxChainKeyId or 10000000;

Constants.Gender_Male = Constants.Gender_Male or 1;
Constants.Gender_Female = Constants.Gender_Female or 0;
Constants.Gender_Neutral = Constants.Gender_Neutral or -1;

Constants.StaticArousalGrowth = Constants.StaticArousalGrowth or 0.0001;

Constants.BodyLocationsInsertionStart = Constants.BodyLocationsInsertionStart or "MakeUp_Eyes";
Constants.BodyLocations = Constants.BodyLocations or 
{
	"Bondage_BlindFold",				-- blindfold
	"Bondage_Gag",						-- gag
	"Bondage_Collar",					-- collar
	"Bondage_Hood",						-- hood	
	"Bondage_SlaveAnklets",				-- ankles cuffs
	"Bondage_Ankles",					-- ankles cuffs
	"Bondage_Socks",					-- socks
	"Bondage_Wrists",					-- wrists cuffs
	"Bondage_Gloves",					-- gloves
	"Bondage_Groin",					-- chastity belt
	"Bondage_Belly",					-- corset
	"Bondage_Chest",					-- chastity bra
	"Bondage_Body",						-- body suit
	"Bondage_Anus",						-- anal vibrator
	"Bondage_Vagina",					-- vaginal vibrator
	"Bondage_PiercingNipple",			-- nipples
	"Bondage_PiercingGenetails",		-- genetails
};


Constants.LowerBodyParts = Constants.LowerBodyParts or 
{
	{ 
		BodyPartId = BodyPartType.Groin;
		DirtPartId = BloodBodyPartType.Groin;
		ApplyMult = 1.0;
		MaxWetness = 50;
	},	
	{ 
		BodyPartId = BodyPartType.UpperLeg_R;
		DirtPartId = BloodBodyPartType.UpperLeg_R;
		ApplyMult = 0.65;
		MaxWetness = 35;
	},
	{ 
		BodyPartId = BodyPartType.UpperLeg_L;
		DirtPartId = BloodBodyPartType.UpperLeg_L;
		ApplyMult = 0.65;
		MaxWetness = 35;
	},	
	{ 
		BodyPartId = BodyPartType.LowerLeg_R;
		DirtPartId = BloodBodyPartType.LowerLeg_R;
		ApplyMult = 0.3;
		MaxWetness = 20;
	},
	{ 
		BodyPartId = BodyPartType.LowerLeg_L;
		DirtPartId = BloodBodyPartType.LowerLeg_L;
		ApplyMult = 0.3;
		MaxWetness = 20;
	},
	{ 
		BodyPartId = BodyPartType.Foot_R;
		DirtPartId = BloodBodyPartType.Foot_R;
		ApplyMult = 0.1;
		MaxWetness = 10;
	},
	{ 
		BodyPartId = BodyPartType.Foot_L;
		DirtPartId = BloodBodyPartType.Foot_L;
		ApplyMult = 0.1;
		MaxWetness = 10;
	}
};

Constants.BloodPartToBodyPart = {};
Constants.BloodPartToBodyPart[BloodBodyPartType.Foot_L] = BodyPartType.Foot_L;
Constants.BloodPartToBodyPart[BloodBodyPartType.Foot_R] = BodyPartType.Foot_R;
Constants.BloodPartToBodyPart[BloodBodyPartType.ForeArm_L] = BodyPartType.ForeArm_L;
Constants.BloodPartToBodyPart[BloodBodyPartType.ForeArm_R] = BodyPartType.ForeArm_R;
Constants.BloodPartToBodyPart[BloodBodyPartType.Groin] = BodyPartType.Groin;
Constants.BloodPartToBodyPart[BloodBodyPartType.Hand_L] = BodyPartType.Hand_L;
Constants.BloodPartToBodyPart[BloodBodyPartType.Hand_R] = BodyPartType.Hand_R;
Constants.BloodPartToBodyPart[BloodBodyPartType.Head] = BodyPartType.Head;
Constants.BloodPartToBodyPart[BloodBodyPartType.LowerLeg_L] = BodyPartType.LowerLeg_L;
Constants.BloodPartToBodyPart[BloodBodyPartType.LowerLeg_R] = BodyPartType.LowerLeg_R;
Constants.BloodPartToBodyPart[BloodBodyPartType.Neck] = BodyPartType.Neck;
Constants.BloodPartToBodyPart[BloodBodyPartType.Torso_Lower] = BodyPartType.Torso_Lower;
Constants.BloodPartToBodyPart[BloodBodyPartType.Torso_Upper] = BodyPartType.Torso_Upper;
Constants.BloodPartToBodyPart[BloodBodyPartType.UpperArm_L] = BodyPartType.UpperArm_L;
Constants.BloodPartToBodyPart[BloodBodyPartType.UpperArm_R] = BodyPartType.UpperArm_R;
Constants.BloodPartToBodyPart[BloodBodyPartType.UpperLeg_L] = BodyPartType.UpperLeg_L;
Constants.BloodPartToBodyPart[BloodBodyPartType.UpperLeg_R] = BodyPartType.UpperLeg_R;

Constants.BodyLocationsMeta = Constants.BodyLocationsMeta or {};
Constants.BodyLocationsMetaNormalized = Constants.BodyLocationsMetaNormalized or {};
Constants.KinkDeviceActionMeta = Constants.KinkDeviceActionMeta or {};
Constants.KinkDeviceActionMetaTags = Constants.KinkDeviceActionMetaTags or {};

Constants.HandsChainsList = Constants.HandsChainsList or { "Kinkocalypse.Sys_Chains_Back", "Kinkocalypse.Sys_Chains_Front", "Kinkocalypse.Sys_BlockHands" };


local function CreateDeviceActionMetaTag(name, flags)
	if not name or name == "" then return; end
	if Constants.KinkDeviceActionMeta[name] then
		print("KinkDbg: KinkDeviceActionMetaTag '"..name.." is registered already!");
		return;
	end

    Constants.KinkDeviceActionMetaTags[name] = {
        Id = name,
		ObjClass = flags.ObjClass or "",
		TimeMult = flags.TimeMult or 1.0,
    };
end

local function CreateDeviceActionMeta(name, flags)
	if not name or name == "" then return; end
	if Constants.KinkDeviceActionMeta[name] then
		print("KinkDbg: KinkDeviceActionMeta '"..name.." is registered already!");
		return;
	end

    Constants.KinkDeviceActionMeta[name] = {
        Id = name,
		Time = flags.Time or 60,
		Tags = flags.Tags or {},
        BlockIfHandsTied = Kinkocalypse.ParseInitializationFlag(flags, "BlockIfHandsTied", false),
        BlockIfHandsTiedBack = Kinkocalypse.ParseInitializationFlag(flags, "BlockIfHandsTiedBack", true),
    };
end

local function CreateBodyLocationMeta(name, flags)
	if not name or name == "" then return; end
	if Constants.BodyLocationsMeta[name] then
		print("KinkDbg: BodyLocationMeta '"..name.." is registered already!");
		return;
	end
	
	Constants.BodyLocationsMeta[name] = {
        Id = name,
        IsUpperBody = Kinkocalypse.ParseInitializationFlag(flags, "IsUpperBody", false),
        IsLowerBody = Kinkocalypse.ParseInitializationFlag(flags, "IsLowerBody", false),
        IsFace = Kinkocalypse.ParseInitializationFlag(flags, "IsFace", false),
        IsShoes = Kinkocalypse.ParseInitializationFlag(flags, "IsShoes", false),
        IsSkirt = Kinkocalypse.ParseInitializationFlag(flags, "IsSkirt", false),
		BlockNipples = Kinkocalypse.ParseInitializationFlag(flags, "BlockNipples", false),
		BlockGenitails = Kinkocalypse.ParseInitializationFlag(flags, "BlockGenitails", false),
		BlockTongue = Kinkocalypse.ParseInitializationFlag(flags, "BlockTongue", false),
        Animation = flags.Animation or ""
	}
	local normalizedName = string.lower(string.gsub(name, "[_%s%-]", ""));
	Constants.BodyLocationsMetaNormalized[normalizedName] = Constants.BodyLocationsMeta[name];
end

function Kinkocalypse.InitializeConstants()
	--				BodyLocationMeta				--
	CreateBodyLocationMeta("Mask", { IsUpperBody = false, IsLowerBody = false, IsFace = true, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("MaskEyes", { IsUpperBody = false, IsLowerBody = false, IsFace = true, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("MaskFull", { IsUpperBody = false, IsLowerBody = false, IsFace = true, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("Underwear", { IsUpperBody = true, IsLowerBody = true, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("UnderwearBottom", { IsUpperBody = false, IsLowerBody = true, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("UnderwearTop", { IsUpperBody = true, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("UnderwearExtra1", { IsUpperBody = false, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("UnderwearExtra2", { IsUpperBody = false, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("Hat", { IsUpperBody = false, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("FullHat", { IsUpperBody = false, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("Ears", { IsUpperBody = false, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("EarTop", { IsUpperBody = false, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("Nose", { IsUpperBody = false, IsLowerBody = false, IsFace = true, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("Torso1", { IsUpperBody = true, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("Torso1Legs1", { IsUpperBody = true, IsLowerBody = true, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("TankTop", { IsUpperBody = true, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("Tshirt", { IsUpperBody = true, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("ShortSleeveShirt", { IsUpperBody = true, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("Shirt", { IsUpperBody = true, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("Neck", { IsUpperBody = true, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("Socks", { IsUpperBody = false, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("Legs1", { IsUpperBody = false, IsLowerBody = true, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("Pants", { IsUpperBody = false, IsLowerBody = true, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("Skirt", { IsUpperBody = false, IsLowerBody = true, IsFace = false, IsShoes = false, IsSkirt = true });
	CreateBodyLocationMeta("Legs5", { IsUpperBody = false, IsLowerBody = true, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("Dress", { IsUpperBody = true, IsLowerBody = true, IsFace = false, IsShoes = false, IsSkirt = true });
	CreateBodyLocationMeta("BodyCostume", { IsUpperBody = true, IsLowerBody = true, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("Sweater", { IsUpperBody = true, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("SweaterHat", { IsUpperBody = true, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("Jacket", { IsUpperBody = true, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("Jacket_Down", { IsUpperBody = true, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("Jacket_Bulky", { IsUpperBody = true, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("JacketHat", { IsUpperBody = true, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("JacketHat_Bulky", { IsUpperBody = true, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("JacketSuit", { IsUpperBody = true, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("FullSuit", { IsUpperBody = true, IsLowerBody = true, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("Boilersuit", { IsUpperBody = true, IsLowerBody = true, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("FullSuitHead", { IsUpperBody = true, IsLowerBody = true, IsFace = true, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("FullTop", { IsUpperBody = true, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("BathRobe", { IsUpperBody = true, IsLowerBody = true, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("Shoes", { IsUpperBody = false, IsLowerBody = false, IsFace = false, IsShoes = true, IsSkirt = false });
	CreateBodyLocationMeta("TorsoExtra", { IsUpperBody = true, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("TorsoExtraVest", { IsUpperBody = true, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("Eyes", { IsUpperBody = false, IsLowerBody = false, IsFace = true, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("Scarf", { IsUpperBody = true, IsLowerBody = false, IsFace = true, IsShoes = false, IsSkirt = false });
	
	CreateBodyLocationMeta("Bondage_PiercingTongue", { IsUpperBody = false, IsLowerBody = false, IsFace = true, IsShoes = false, IsSkirt = false, Animation = "Face" });
	CreateBodyLocationMeta("Bondage_PiercingNose", { IsUpperBody = false, IsLowerBody = false, IsFace = true, IsShoes = false, IsSkirt = false, Animation = "Face" });
	CreateBodyLocationMeta("Bondage_Hood", { IsUpperBody = false, IsLowerBody = false, IsFace = true, IsShoes = false, IsSkirt = false, Animation = "Face" });
	CreateBodyLocationMeta("Bondage_BlindFold", { IsUpperBody = false, IsLowerBody = false, IsFace = true, IsShoes = false, IsSkirt = false, Animation = "Face" });
	CreateBodyLocationMeta("Bondage_EarPlugs", { IsUpperBody = false, IsLowerBody = false, IsFace = true, IsShoes = false, IsSkirt = false, Animation = "Face" });
	CreateBodyLocationMeta("Bondage_Gag", { IsUpperBody = false, IsLowerBody = false, IsFace = true, IsShoes = false, IsSkirt = false, Animation = "Face", BlockTongue = true });
	CreateBodyLocationMeta("Bondage_Collar", { IsUpperBody = true, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false, Animation = "Face" });
	CreateBodyLocationMeta("Bondage_PiercingNipple", { IsUpperBody = true, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false, Animation = "Jacket" });
	CreateBodyLocationMeta("Bondage_Chest", { IsUpperBody = true, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false, Animation = "Jacket", BlockNipples = true });
	CreateBodyLocationMeta("Bondage_Belly", { IsUpperBody = true, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false, Animation = "Waist" });
	CreateBodyLocationMeta("Bondage_Body", { IsUpperBody = true, IsLowerBody = true, IsFace = false, IsShoes = false, IsSkirt = false, BlockNipples = true, Animation = "Jacket" });
	CreateBodyLocationMeta("Bondage_PiercingGenetails", { IsUpperBody = false, IsLowerBody = true, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("Bondage_Anus", { IsUpperBody = false, IsLowerBody = true, IsFace = false, IsShoes = false, IsSkirt = false, Animation = "Waist" });
	CreateBodyLocationMeta("Bondage_Vagina", { IsUpperBody = false, IsLowerBody = true, IsFace = false, IsShoes = false, IsSkirt = false, Animation = "Waist" });
	CreateBodyLocationMeta("Bondage_Groin", { IsUpperBody = false, IsLowerBody = true, IsFace = false, IsShoes = false, IsSkirt = false, BlockGenitails = true, Animation = "Waist" });
	CreateBodyLocationMeta("Bondage_Thighs", { IsUpperBody = false, IsLowerBody = true, IsFace = false, IsShoes = false, IsSkirt = false, Animation = "Waist" });	
	CreateBodyLocationMeta("Bondage_Elbows", { IsUpperBody = true, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("Bondage_Knee", { IsUpperBody = false, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false, Animation = "Feet" });
	CreateBodyLocationMeta("Bondage_Ankles", { IsUpperBody = false, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false, Animation = "Feet" });
	CreateBodyLocationMeta("Bondage_Wrists", { IsUpperBody = true, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false });
	CreateBodyLocationMeta("Bondage_BodySuit", { IsUpperBody = true, IsLowerBody = true, IsFace = false, IsShoes = false, IsSkirt = true, BlockNipples = true, BlockGenitails = true, Animation = "Pullover" });
	CreateBodyLocationMeta("Bondage_SlaveAnklets", { IsUpperBody = false, IsLowerBody = false, IsFace = false, IsShoes = true, IsSkirt = false, Animation = "Feet" });
	CreateBodyLocationMeta("Bondage_Gloves", { IsUpperBody = false, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false, Animation = "" });
	CreateBodyLocationMeta("Bondage_Socks", { IsUpperBody = false, IsLowerBody = false, IsFace = false, IsShoes = false, IsSkirt = false, Animation = "Feet" });

	--				DeviceActionMeta				--
	CreateDeviceActionMeta("Break", { Time = 240, Tags = { "Device", "Lock", "Gag", "Chain" } });
	CreateDeviceActionMeta("Repair", { Time = 360, Tags = { "Device", "Lock", "Gag", "Chain" } });
	CreateDeviceActionMeta("Weld", { Time = 150, Tags = { "Device", "Lock", "Gag", "Chain" } });
	CreateDeviceActionMeta("UnWeld", { Time = 180, Tags = { "Device", "Gag", "Chain" } });
	CreateDeviceActionMeta("Lock", { Time = 45, Tags = { "Lock", "Gag", "Chain" } });
	CreateDeviceActionMeta("UnLock", { Time = 60, Tags = { "Lock", "Gag", "Chain" } });
	CreateDeviceActionMeta("LockPick", { Time = 360, Tags = { "Lock", "Gag", "Chain" } });
	CreateDeviceActionMeta("InsertGagPlug", { Time = 90, Tags = { "Gag" } });
	CreateDeviceActionMeta("RemoveGagPlug", { Time = 90, Tags = { "Gag" } });
	CreateDeviceActionMeta("Chain", { Time = 180, Tags = { "Chain" } });
	CreateDeviceActionMeta("UnChain", { Time = 240, Tags = { "Chain" } });
	
	CreateDeviceActionMetaTag("Device", { ObjClass = "DeviceClass" });
	CreateDeviceActionMetaTag("Lock", { ObjClass = "LockClass" });
	CreateDeviceActionMetaTag("Gag", { ObjClass = "GagDataClass" });
	CreateDeviceActionMetaTag("Chain", { ObjClass = "ChainDataClass" });
end

return Constants;
