KinkocalypseRegistries = KinkocalypseRegistries or {}

local function getOrRegister(registry, id)
    return registry.get(ResourceLocation.of(id)) or registry.register(id)
end

KinkocalypseRegistries.BodyLocations = KinkocalypseRegistries.BodyLocations or {}

local bodyLocations = {
    "bondage_blindfold",
    "bondage_gag",
    "bondage_collar",
    "bondage_hood",
    "bondage_slaveanklets",
    "bondage_ankles",
    "bondage_socks",
    "bondage_wrists",
    "bondage_gloves",
    "bondage_groin",
    "bondage_belly",
    "bondage_chest",
    "bondage_body",
    "bondage_anus",
    "bondage_vagina",
    "bondage_piercingnipple",
    "bondage_piercinggenetails",
}

for _, name in ipairs(bodyLocations) do
    local id = "kinkocalypse:" .. name
    KinkocalypseRegistries.BodyLocations[name] = getOrRegister(ItemBodyLocation, id)
end

KinkocalypseRegistries.Traits = KinkocalypseRegistries.Traits or {}
for _, name in ipairs({ "sexaddict", "nymphomaniac", "lewd", "submissive", "masochist", "wimp" }) do
    local id = "kinkocalypse:" .. name
    KinkocalypseRegistries.Traits[name] = getOrRegister(CharacterTrait, id)
end

KinkocalypseRegistries.Professions = KinkocalypseRegistries.Professions or {}
KinkocalypseRegistries.Professions.sexslave = getOrRegister(CharacterProfession, "kinkocalypse:sexslave")

KinkocalypseRegistries.ItemTags = KinkocalypseRegistries.ItemTags or {}
KinkocalypseRegistries.ItemTags.kinkitem = getOrRegister(ItemTag, "kinkocalypse:kinkitem")
KinkocalypseRegistries.ItemTags.kinkkey = getOrRegister(ItemTag, "kinkocalypse:kinkkey")
KinkocalypseRegistries.ItemTags.kinkkeymaster = getOrRegister(ItemTag, "kinkocalypse:kinkkeymaster")
