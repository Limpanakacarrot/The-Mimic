local Library = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/Limpanakacarrot/limprary/main/Limprary.lua"
))()

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")

local REGISTRY_URL = "https://raw.githubusercontent.com/Limpanakacarrot/The-Mimic/refs/heads/main/places.json"

local Player = Players.LocalPlayer

local Window = Library:CreateWindow({
    Title = "The Mimic",
    Id = "TheMimicLobby",
    Size = Vector2.new(720, 460),
    MenuKey = Enum.KeyCode.R,
    Hue = 142,
    Profile = true,
    Emblem = {
        Text = "THE MIMIC",
        Sub = "SCRIPTS"
    }
})

local HomeTab = Window:AddTab("Home")
local ScriptsTab = Window:AddTab("Scripts")
local LanternTab = Window:AddTab("Lanterns")
local CreditsTab = Window:AddTab("Credits")

HomeTab:AddSection("Welcome")

HomeTab:AddParagraph({
    Title = "The Mimic",
    Text = "A collection of scripts and utilities for The Mimic. Select the Scripts tab to view currently supported experiences and their available features."
})

HomeTab:AddDivider()

HomeTab:AddSection("Current Experience")

HomeTab:AddParagraph({
    Title = "Place Information",
    Text = "PlaceId: " .. tostring(game.PlaceId)
})

local SupportedParagraph = HomeTab:AddParagraph({
    Title = "Supported Places",
    Text = "Loading..."
})

ScriptsTab:AddSection("Available Scripts")

local function FetchPlaces()
    for Attempt = 1, 3 do
        local Success, Data = pcall(function()
            return HttpService:JSONDecode(game:HttpGet(REGISTRY_URL))
        end)

        if Success and type(Data) == "table" then
            return Data
        end

        if Attempt < 3 then
            task.wait(Attempt * 2)
        end
    end

    return nil
end

-- The main id first, then any extra ones from placeIds
local function GetPlaceIds(MainId, Data)
    local Ids = {MainId}
    local Seen = {[MainId] = true}

    if type(Data.placeIds) == "table" then
        for _, Id in ipairs(Data.placeIds) do
            local Text = tostring(Id)

            if not Seen[Text] then
                Seen[Text] = true
                table.insert(Ids, Text)
            end
        end
    end

    return Ids
end

local function GetScripts(Places)
    local Scripts = {}

    for MainId, Data in pairs(Places) do
        if type(Data) == "table" then
            local Ids = GetPlaceIds(MainId, Data)
            local Text = (#Ids > 1 and "PlaceIds: " or "PlaceId: ") ..
                table.concat(Ids, ", ") ..
                "\nStatus: Available"

            if type(Data.description) == "string" and Data.description ~= "" then
                Text = Text .. "\n" .. Data.description
            end

            table.insert(Scripts, {
                Title = tostring(Data.name or "Unknown"),
                Text = Text
            })
        end
    end

    table.sort(Scripts, function(A, B)
        return A.Title:lower() < B.Title:lower()
    end)

    return Scripts
end

local FirstScript = ScriptsTab:AddParagraph({
    Title = "Loading",
    Text = "Fetching the script list..."
})

-- Runs separately so the other tabs do not wait for the download
task.spawn(function()
    local Places = FetchPlaces()

    if Places then
        local Scripts = GetScripts(Places)

        SupportedParagraph:Set(
            nil,
            #Scripts .. (#Scripts == 1 and " script" or " scripts") .. " currently registered."
        )

        if #Scripts == 0 then
            FirstScript:Set("No Scripts", "No scripts are registered yet.")
        end

        for Index, Script in ipairs(Scripts) do
            if Index == 1 then
                FirstScript:Set(Script.Title, Script.Text)
            else
                ScriptsTab:AddParagraph(Script)
            end
        end
    else
        SupportedParagraph:Set(nil, "The script list could not be loaded.")
        FirstScript:Set("Could Not Load Scripts", "places.json could not be loaded. Run the script again to retry.")
    end

    ScriptsTab:AddDivider()

    ScriptsTab:AddSection("Coming Later")

    ScriptsTab:AddParagraph({
        Title = "More Scripts",
        Text = "Additional chapters and experiences will be listed here as they become available."
    })
end)

local SkinsInfo = ReplicatedStorage
    :WaitForChild("Inventory")
    :WaitForChild("SkinsInfo")

local Grid = Player
    :WaitForChild("PlayerGui")
    :WaitForChild("Inventory")
    :WaitForChild("Inventory")
    :WaitForChild("LanternSkins")
    :WaitForChild("Grid")

LanternTab:AddSection("Your Currency")

local CurrencyParagraph = LanternTab:AddParagraph({
    Title = "Currency",
    Text = "Loading..."
})

local function UpdateCurrency()
    local Yen = Player:GetAttribute("ProfileCurrency_Standard") or 0
    local Spirits = Player:GetAttribute("ProfileCurrency_Premium") or 0

    CurrencyParagraph:Set(
        "Currency",
        "Yen: " .. tostring(Yen) ..
        "\nSpirits: " .. tostring(Spirits)
    )
end

Player:GetAttributeChangedSignal("ProfileCurrency_Standard"):Connect(UpdateCurrency)
Player:GetAttributeChangedSignal("ProfileCurrency_Premium"):Connect(UpdateCurrency)

UpdateCurrency()

-- Status: Obtainable, Paid (Robux), Unobtainable, Unknown, or the season it returns in
-- Image: file on the Mimic wiki, used for lanterns you do not own
local LanternData = {
    Lantern = {
        Name = "Default Lantern",
        Status = "Obtainable",
        How = "Every player starts with this one.",
        Image = "4/4b/13523883525.png"
    },
    SpiritLantern = {
        Name = "Butterfly Spirit",
        Status = "Obtainable",
        How = "Beat Control's Book: Chapter II on Nightmare.",
        Image = "9/9e/Spiriticon.png"
    },
    CorruptedLantern = {
        Name = "Corrupted",
        Status = "Obtainable",
        How = "Beat Control's Book: Chapter III on Nightmare.",
        Image = "f/f0/Corruptedicon.png"
    },
    Kusunoki = {
        Name = "Kusunoki",
        Status = "Obtainable",
        How = "Beat Control's Book: Chapter IV on Nightmare. You also get Saigomo.",
        Image = "c/cd/Kusonokiicon.png"
    },
    Saigomo = {
        Name = "Saigomo",
        Status = "Obtainable",
        How = "Beat Control's Book: Chapter IV on Nightmare. You also get Kusunoki.",
        Image = "8/82/Samanasty.png"
    },
    Tenome = {
        Name = "Tenome",
        Status = "Obtainable",
        How = "Beat Jealousy's Book: Chapter I on Normal.",
        Image = "d/d0/Kyogiicon.png"
    },
    Futakuchi = {
        Name = "Futakuchi Onna",
        Status = "Obtainable",
        How = "Beat Jealousy's Book: Chapter I on Nightmare.",
        Image = "2/2a/Mioicon.png"
    },
    ChochinLantern = {
        Name = "Chochin Obake",
        Status = "Obtainable",
        How = "Beat Jealousy's Book: Chapter II on Normal.",
        Image = "3/31/Paperlantern.png"
    },
    HellFlower = {
        Name = "Michiko",
        Status = "Obtainable",
        How = "Beat Jealousy's Book: Chapter III on Normal.",
        Image = "3/30/15466190484.png"
    },
    GrinDemon = {
        Name = "Grin Demon",
        Status = "Obtainable",
        How = "Beat Jealousy's Book: Chapter III on Nightmare.",
        Image = "0/06/15926717386.png"
    },
    WhiteFlame = {
        Name = "Shiroi Hono",
        Status = "Obtainable",
        How = "Beat Jealousy's Book: Chapter IV on Normal. Choose to kill Enzukai (good ending).",
        Image = "8/8c/WhiteFlameLanternIcon.png"
    },
    TenomeHand = {
        Name = "Kyogi's Hand",
        Status = "Obtainable",
        How = "Beat Jealousy's Book: Chapter IV on Normal. Choose to kill Senzai (bad ending).",
        Image = "4/42/TenomeHandLantern.png"
    },
    EnzukaiHead = {
        Name = "Enzukai",
        Status = "Obtainable",
        How = "Beat Jealousy's Book: Chapter IV on Nightmare.",
        Image = "c/c3/EnzukaiHeadLantern.png"
    },
    WhaleLantern = {
        Name = "PonPon",
        Status = "Obtainable",
        How = "Buy it in the lobby shop for 1,000 Yen. You must clear Jealousy's Book: Chapter II on Nightmare first.",
        Image = "a/a2/13485952577.png"
    },
    UshiOni = {
        Name = "Zuboshi",
        Status = "Obtainable",
        How = "Buy it in the lobby shop for 1,000 Yen. You must clear Jealousy's Book: Chapter II on Nightmare first.",
        Image = "b/b1/13501883839.png"
    },
    NureLantern = {
        Name = "Nagisa",
        Status = "Obtainable",
        How = "Buy it in the lobby shop for 1,500 Yen. You must clear Jealousy's Book: Chapter II on Nightmare first.",
        Image = "f/f7/13286921494.png"
    },
    Pochi = {
        Name = "Mochi",
        Status = "Obtainable",
        How = "Buy it in the lobby shop for 2,000 Yen. You must clear Jealousy's Book: Chapter III on Nightmare first.",
        Image = "0/04/15965450114.png"
    },
    GozuMezuLantern = {
        Name = "Gozu and Mezu",
        Status = "Obtainable",
        How = "Buy it in the lobby shop for 6,000 Yen. You must clear Jealousy's Book: Chapter III on Nightmare first.",
        Image = "8/8f/15956853296.png"
    },
    Chihiro = {
        Name = "Mother and Daughter",
        Status = "Obtainable",
        How = "Buy it in the lobby shop for 4,000 Yen. You must clear Jealousy's Book: Chapter IV on Nightmare first.",
        Image = "9/9a/KurayamiAndChihiroLantern.png"
    },
    SenzaiNM = {
        Name = "Alternate Senzai",
        Status = "Obtainable",
        How = "Buy it in the lobby shop for 8,000 Yen. You must clear Jealousy's Book: Chapter IV on Nightmare first.",
        Image = "d/da/NMSenzaiLanternIcon.png"
    },
    Senzai = {
        Name = "Senzai",
        Status = "Obtainable",
        How = "Buy it in the lobby shop for 10,000 Yen. You must clear Jealousy's Book: Chapter IV on Nightmare first.",
        Image = "f/f9/SenzaiLanternIcon.png"
    },
    EnzukaiDForm = {
        Name = "Enzukai-Ryujin",
        Status = "Obtainable",
        How = "Buy it in the lobby shop for 10,000 Yen. You must clear Jealousy's Book: Chapter IV on Nightmare first.",
        Image = "d/d6/EnzukaiDragonLantern.png"
    },
    RageCage = {
        Name = "Rage's Cage",
        Status = "Obtainable",
        How = "Beat Rage's Book: Chapter I on Normal.",
        Image = "e/ef/RageCageIcon.png"
    },
    Gata = {
        Name = "Gata",
        Status = "Obtainable",
        How = "Beat Rage's Book: Chapter I on Nightmare.",
        Image = "f/fb/GataLanternIcon.png"
    },
    Egao = {
        Name = "Egao",
        Status = "Obtainable",
        How = "Survive Egao's random encounter in Rage's Book: Chapter I. She has a 5% chance to appear.",
        Image = "1/16/0fa6dd06e3fbe7a55227fc5b3dade55c.png"
    },
    Tama = {
        Name = "Tama",
        Status = "Obtainable",
        How = "Buy it in the lobby shop for 3,000 Yen. You must clear Rage's Book: Chapter I on Nightmare first.",
        Image = "7/79/TamaLanternIcon.png"
    },
    Baidama = {
        Name = "Baidama",
        Status = "Obtainable",
        How = "Buy it in the lobby shop for 4,000 Yen. You must clear Rage's Book: Chapter I on Nightmare first.",
        Image = "6/60/BaigaiLanternIcon.png"
    },
    Akari = {
        Name = "Akari",
        Status = "Obtainable",
        How = "Buy it in the lobby shop for 4,000 Yen. You must clear Rage's Book: Chapter I on Nightmare first.",
        Image = "2/22/AkariLanternIcon.png"
    },
    MukiBlade = {
        Name = "Muki Blade",
        Status = "Obtainable",
        How = "Buy it in the lobby shop for 9,000 Yen. You must clear Rage's Book: Chapter I on Nightmare first.",
        Image = "b/b4/MukiBladeIcon.png"
    },
    AkariNM = {
        Name = "Bloodlusted Akari",
        Status = "Obtainable",
        How = "Buy it in the lobby shop for 25,000 Yen. You must clear Rage's Book: Chapter I on Nightmare first.",
        Image = "5/5f/AkariNightmareLanternIcon.png"
    },
    Duality = {
        Name = "Duality",
        Status = "Obtainable",
        How = "Beat The Witch Trials on Nightmare.",
        Image = "8/86/13523882804.png"
    },
    Shinigami = {
        Name = "Shinigami",
        Status = "Obtainable",
        How = "Complete Death's Challenge. Talk to Aka Manto in Control's Book: Chapter I to enter it.",
        Image = "5/58/Shinicon.png"
    },
    HiachiPuppet = {
        Name = "Puppet Hiachi",
        Status = "Obtainable",
        How = "Beat all three chapters of The Mimic Classic (a separate game), then join The Mimic.",
        Image = "6/68/16011783680.png"
    },
    GroupLantern = {
        Name = "Community",
        Status = "Obtainable",
        How = "Free. Join the CTStudio group, like the game, then claim it at the Community Lantern stand in the lobby.",
        Image = "0/0e/CommunityLanternIcon.png"
    },
    DimitraOrb = {
        Name = "Dimitra Orb",
        Status = "Obtainable",
        How = "Beat Nightmare Circus on Normal.",
        Image = "c/c3/DimtrasOrb.png"
    },
    BunnyRingMaster = {
        Name = "Bunny Ringmaster",
        Status = "Obtainable",
        How = "In Nightmare Circus, catch the magic bunny during Dimitra's second phase, then finish the fight. The bunny does not always appear.",
        Image = "8/8c/OneLastShowBadge.png"
    },
    Lampus = {
        Name = "Krampus",
        Status = "Christmas",
        How = "Beat Christmas Trials on Nightmare. Only playable in the Christmas season.",
        Image = "b/b0/13523884018.png"
    },
    KabochaRe = {
        Name = "2024 Kabocha",
        Status = "Halloween",
        How = "Beat Halloween Trials. Only playable in the Halloween season.",
        Image = "d/df/LanternIcon.png"
    },
    Taiyo = {
        Name = "Taiyo",
        Status = "Halloween",
        How = "Collect 60 candy in Halloween Trials, then talk to Kabocha in the lobby. Only in the Halloween season.",
        Image = "1/1f/LanternIcon1.png"
    },
    Lantern2x = {
        Name = "2x Lantern",
        Status = "Paid",
        How = "Gamepass, 30 Robux in the lobby shop.",
        Image = "d/da/13523884433.png"
    },
    VIPLantern = {
        Name = "VIP",
        Status = "Paid",
        How = "Comes with the VIP gamepass, listed at 699 Robux in the lobby shop.",
        Image = "d/de/VIPLanternIcon2025.png"
    },
    SakuraGP = {
        Name = "Sakura-no-Hikari",
        Status = "Paid",
        How = "Gamepass, 499 Robux in the lobby shop.",
        Image = "3/3b/SakuranoHikariIcon.png"
    },
    Fujin = {
        Name = "Fujin",
        Status = "Unobtainable",
        How = "Beat a new chapter under the time limit during its Hall of Fame event. Only possible while such an event is running.",
        Image = "7/72/FujinLantern.png"
    },
    Raijin = {
        Name = "Raijin",
        Status = "Unobtainable",
        How = "Given to Hall of Fame winners only.",
        Image = "1/1e/Rajin.png"
    },
    JackBox = {
        Name = "Jack the Balloon",
        Status = "Unobtainable",
        How = "Was the Normal reward of the old Nightmare Circus. Removed in July 2026.",
        Image = "f/f5/JackIcon.png"
    },
    Bunny = {
        Name = "Magic Bunny",
        Status = "Unobtainable",
        How = "Was the Nightmare reward of Nightmare Circus during Halloween 2022.",
        Image = "7/73/Bunnylanternicon.png"
    },
    DimitraNM = {
        Name = "Nightmare Dimitra",
        Status = "Unobtainable",
        How = "Was the Nightmare reward of the new Nightmare Circus. Ended December 12, 2026.",
        Image = "f/ff/DimitraDefeatedIcon.png"
    },
    HiachiHollow = {
        Name = "Hollow Hiachi",
        Status = "Unobtainable",
        How = "Was the reward of The Hollow event. Ended November 3, 2026.",
        Image = "b/ba/HollowHiachiIcon.png"
    },
    Xperiment = {
        Name = "Xperiment",
        Status = "Unobtainable",
        How = "Was the reward of the Ken Carson collaboration. Ended November 3, 2026.",
        Image = "c/c1/X-GataIcon.png"
    },
    BiwaLantern = {
        Name = "Cursed Biwa",
        Status = "Unobtainable",
        How = "Was sold for 6,700 Yen during the 5th anniversary event. Ended January 29, 2026.",
        Image = "c/c0/Mimic2026AnniversaryLantern.png"
    },
    ChenooXmas = {
        Name = "Santa Chenoo",
        Status = "Unobtainable",
        How = "Was the reward of Snowy Hell in winter 2025. Ended January 2026.",
        Image = "7/74/2025Chenoolantern.png"
    },
    ChenooBoi = {
        Name = "Baby Chenoo",
        Status = "Unobtainable",
        How = "Was the reward of the first Snowy Hell event. Ended March 2024.",
        Image = "5/57/15616119826.png"
    },
    MusicBoxRonnie = {
        Name = "Music Box Ronnie",
        Status = "Unobtainable",
        How = "Was the reward of the Halloween Spotlight event. Ended November 3, 2025.",
        Image = "2/2d/ChibiRonnieIcon.png"
    },
    ["1BVisits"] = {
        Name = "Sakura (1B Visits)",
        Status = "Unobtainable",
        How = "Was given for playing during the 1 billion visits event. Ended September 2025.",
        Image = "4/41/1BillionVisitsLanternIcon.png"
    },
    BloxySamurai = {
        Name = "Bloxy Samurai",
        Status = "Unobtainable",
        How = "Was given for playing during the Roblox Innovation Awards vote in August 2024.",
        Image = "5/52/LanternIcon2.png"
    },
    EasterBunny = {
        Name = "Easter",
        Status = "Unobtainable",
        How = "Was sold for 7,500 Gold in The Hunt: First Edition in 2024.",
        Image = "2/22/Ester.png"
    },
    Hiachi = {
        Name = "Shiniachi (2021)",
        Status = "Unobtainable",
        How = "Was the reward of Hiachi's Request during Halloween 2021.",
        Image = "c/ce/13523884114.png"
    },
    HiachiB = {
        Name = "Shiniachi (2023)",
        Status = "Unobtainable",
        How = "Was the reward of Hiachi's Request during the January 2023 anniversary.",
        Image = "e/ec/Shiniachi2icon.png"
    },
    pumpkin1 = {
        Name = "Wicked Pumpkin",
        Status = "Unobtainable",
        How = "Was a reward of the old Halloween Trials, before the 2024 remake.",
        Image = "f/f4/13523883358.png"
    },
    pumpkin2 = {
        Name = "2021 Kabocha",
        Status = "Unobtainable",
        How = "Was a reward of the old Halloween Trials, before the 2024 remake.",
        Image = "a/a2/13523883157.png"
    },
    VampireLantern = {
        Name = "Lord of the Night",
        Status = "Unobtainable",
        How = "Was a limited 1,499 Robux gamepass. Removed December 2, 2026.",
        Image = "1/18/LordOfTheNight.png"
    },
    Shinisamu = {
        Name = "Shinisamu",
        Status = "Unobtainable",
        How = "Was a limited 1,499 Robux gamepass. No longer sold.",
        Image = "7/72/Shinisamuicon.png"
    },
    KoiFish = {
        Name = "Shirokuro Koi",
        Status = "Unobtainable",
        How = "Was a limited 1,499 Robux gamepass. No longer sold.",
        Image = "2/22/KoifishlanternIconnew.png"
    },
    YureiHead = {
        Name = "The Yurei",
        Status = "Unobtainable",
        How = "Was a limited 1,050 Robux gamepass. No longer sold.",
        Image = "c/cd/17564921543.png"
    },
    GreedfulAngel = {
        Name = "Greedful Angel",
        Status = "Unobtainable",
        How = "Was a limited 1,500 Robux gamepass. No longer sold.",
        Image = "1/12/15943116551.png"
    },
    Kishin = {
        Name = "Nightmare Three-Eyed",
        Status = "Unobtainable",
        How = "Was a limited 1,250 Robux gamepass. No longer sold.",
        Image = "9/9e/Kishinicon.png"
    },
    ["$ SussySlayer"] = {
        Name = "Sussy Slayer",
        Status = "Unobtainable",
        How = "Developers only.",
        Image = "c/cb/7429238070.png"
    },
    ["$ Mimicry"] = {
        Name = "Mimicry",
        Status = "Unknown",
        How = "No public information found. Probably developers only."
    },
    ModLantern = {
        Name = "Mod Lantern",
        Status = "Unknown",
        How = "No public information found. Probably staff only."
    },
    QALantern = {
        Name = "QA Lantern",
        Status = "Unknown",
        How = "No public information found. Probably staff only."
    },
    TWTLantern = {
        Name = "TWT Lantern",
        Status = "Unknown",
        How = "No public information found."
    }
}

local WIKI_IMAGES = "https://static.wikia.nocookie.net/mimic/images/"

-- Months in which seasonal lanterns can be earned
local Seasons = {
    Halloween = {[10] = true, [11] = true},
    Christmas = {[12] = true, [1] = true}
}

local StatusInfo = {
    Obtainable = {
        Order = 1,
        Label = "Not owned, obtainable",
        Background = Color3.fromRGB(75, 28, 32),
        Border = Color3.fromRGB(255, 65, 65)
    },
    Paid = {
        Order = 2,
        Label = "Not owned, costs Robux",
        Background = Color3.fromRGB(78, 64, 18),
        Border = Color3.fromRGB(255, 205, 60)
    },
    Unknown = {
        Order = 3,
        Label = "Not owned, unknown",
        Background = Color3.fromRGB(48, 48, 52),
        Border = Color3.fromRGB(150, 150, 160)
    },
    Unobtainable = {
        Order = 4,
        Label = "Not owned, unobtainable right now",
        Background = Color3.fromRGB(25, 45, 85),
        Border = Color3.fromRGB(75, 145, 255)
    },
    Owned = {
        Order = 5,
        Label = "Owned",
        Background = Color3.fromRGB(22, 66, 38),
        Border = Color3.fromRGB(70, 220, 120)
    }
}

-- "Kusunoki_Lantern" and "kusunoki" both become "kusunoki"
local function Simplify(Text)
    return (Text:lower():gsub("[^%w]", ""):gsub("lantern", ""))
end

local SimpleNames = {}

for _, Data in pairs(LanternData) do
    SimpleNames[Simplify(Data.Name)] = Data
end

for Key, Data in pairs(LanternData) do
    local Simple = Simplify(Key)

    if Simple ~= "" then
        SimpleNames[Simple] = Data
    end
end

local function GetData(Name)
    return LanternData[Name] or SimpleNames[Simplify(Name)]
end

local function GetStatus(Data, Owned)
    if Owned then
        return "Owned"
    end

    local Status = Data and Data.Status or "Unknown"
    local Season = Seasons[Status]

    if Season then
        return Season[os.date("*t").month] and "Obtainable" or "Unobtainable"
    end

    return Status
end

local CanLoadUrls = type(writefile) == "function"
    and (type(getcustomasset) == "function" or type(getsynasset) == "function")

local function IsImage(Value)
    return type(Value) == "string" and (
        Value:match("^%d%d%d+$") ~= nil
        or Value:match("^rbx") ~= nil
        or Value:match("^https?://") ~= nil
    )
end

local function GetImage(Object)
    if not Object then
        return ""
    end

    if Object:IsA("ImageLabel") or Object:IsA("ImageButton") then
        return Object.Image
    end

    for _, Name in ipairs({"Image", "Icon", "ImageId", "IconId"}) do
        local Attribute = Object:GetAttribute(Name)

        if Attribute ~= nil and IsImage(tostring(Attribute)) then
            return tostring(Attribute)
        end

        local Value = Object:FindFirstChild(Name, true)

        if Value and Value:IsA("ValueBase") and IsImage(tostring(Value.Value)) then
            return tostring(Value.Value)
        end
    end

    for _, Descendant in ipairs(Object:GetDescendants()) do
        if Descendant:IsA("ImageLabel") or Descendant:IsA("ImageButton") then
            if Descendant.Image ~= "" then
                return Descendant.Image
            end
        end
    end

    return ""
end

-- Your inventory icon first, then the wiki image, then whatever the game stores
local function GetLanternImage(Object, OwnedItem, Data)
    local Icon = OwnedItem and OwnedItem:FindFirstChild("ItemIcon")
    local InventoryImage = GetImage(Icon)

    if InventoryImage ~= "" then
        return InventoryImage
    end

    if CanLoadUrls and Data and Data.Image then
        return WIKI_IMAGES .. Data.Image .. "/revision/latest/scale-to-width-down/256?format=original"
    end

    return GetImage(Object)
end

local function GetDescription(Object)
    if not Object then
        return "Unlock information is not available."
    end

    local Data = GetData(Object.Name)

    if Data then
        return Data.How
    end

    local Names = {
        "Description",
        "Requirement",
        "UnlockRequirement",
        "HowToObtain",
        "Obtain",
        "Info"
    }

    for _, Name in ipairs(Names) do
        local Attribute = Object:GetAttribute(Name)

        if typeof(Attribute) == "string" and Attribute ~= "" then
            return Attribute
        end

        local Value = Object:FindFirstChild(Name, true)

        if Value and (Value:IsA("StringValue") or Value:IsA("TextLabel")) then
            local Text = Value:IsA("StringValue") and Value.Value or Value.Text

            if Text ~= "" then
                return Text
            end
        end
    end

    return "Unlock information has not been reliably identified."
end

local Lanterns = {}

for _, Item in ipairs(SkinsInfo:GetChildren()) do
    local Data = GetData(Item.Name)

    if not Data then
        warn("[The Mimic] No lantern data for: " .. Item.Name)
    end

    table.insert(Lanterns, {
        Name = Item.Name,
        DisplayName = Data and Data.Name or Item.Name,
        Data = Data,
        Object = Item
    })
end

local SearchQuery = ""
local RefreshGallery

local SearchBox = LanternTab:AddTextbox({
    Title = "Search Lanterns",
    Placeholder = "Enter lantern name...",
    Callback = function(Value)
        SearchQuery = Value

        if RefreshGallery then
            RefreshGallery()
        end
    end
})

local SearchInput = SearchBox.Instance:FindFirstChildWhichIsA("TextBox", true)

LanternTab:AddParagraph({
    Title = "Colors",
    Text = '<font color="#46DC78">Green</font>: owned\n' ..
        '<font color="#FF4141">Red</font>: not owned, can be earned in the game\n' ..
        '<font color="#FFCD3C">Yellow</font>: not owned, costs Robux\n' ..
        '<font color="#4B91FF">Blue</font>: not owned, unobtainable right now\n' ..
        '<font color="#9696A0">Gray</font>: not owned, no reliable information\n' ..
        "Click a lantern to see how to get it."
})

local Gallery = LanternTab:AddGallery({
    Title = "Lantern Collection",
    Columns = 4,
    CellHeight = 100
})

local CollectionParagraph = LanternTab:AddParagraph({
    Title = "Collection",
    Text = "Loading lanterns..."
})

-- The theme resets cell colors, so they are remembered and applied again
local CellColors = {}

Window:OnTheme(function()
    for Cell, Color in pairs(CellColors) do
        Cell.BackgroundColor3 = Color
    end
end)

RefreshGallery = function()
    Gallery:Clear()
    CellColors = {}

    local Counts = {
        Owned = 0,
        Obtainable = 0,
        Paid = 0,
        Unobtainable = 0,
        Unknown = 0
    }
    local Sorted = {}
    local Query = SearchQuery:lower()

    for _, Lantern in ipairs(Lanterns) do
        local OwnedItem = Grid:FindFirstChild(Lantern.Name)
        local Status = GetStatus(Lantern.Data, OwnedItem ~= nil)

        Counts[Status] = Counts[Status] + 1

        local MatchesSearch = Query == ""
            or Lantern.DisplayName:lower():find(Query, 1, true)
            or Lantern.Name:lower():find(Query, 1, true)

        if MatchesSearch then
            table.insert(Sorted, {
                Name = Lantern.Name,
                DisplayName = Lantern.DisplayName,
                Data = Lantern.Data,
                Object = Lantern.Object,
                Status = Status,
                Image = GetLanternImage(Lantern.Object, OwnedItem, Lantern.Data)
            })
        end
    end

    table.sort(Sorted, function(A, B)
        local OrderA = StatusInfo[A.Status].Order
        local OrderB = StatusInfo[B.Status].Order

        if OrderA ~= OrderB then
            return OrderA < OrderB
        end

        return A.DisplayName:lower() < B.DisplayName:lower()
    end)

    CollectionParagraph:Set(
        "Collection",
        "Total: " .. tostring(#Lanterns) ..
        "\nOwned: " .. tostring(Counts.Owned) ..
        "\nObtainable: " .. tostring(Counts.Obtainable) ..
        "\nPaid: " .. tostring(Counts.Paid) ..
        "\nUnobtainable: " .. tostring(Counts.Unobtainable) ..
        "\nUnknown: " .. tostring(Counts.Unknown) ..
        "\nShowing: " .. tostring(#Sorted)
    )

    for _, Lantern in ipairs(Sorted) do
        local Info = StatusInfo[Lantern.Status]

        local Cell = Gallery:AddItem({
            Image = Lantern.Image,
            Title = Lantern.DisplayName,
            Callback = function()
                local Owned = Grid:FindFirstChild(Lantern.Name) ~= nil
                local Current = StatusInfo[GetStatus(Lantern.Data, Owned)]

                Window:Notify({
                    Title = Lantern.DisplayName,
                    Text = "Status: " .. Current.Label ..
                        "\n\nHow to obtain:\n" .. GetDescription(Lantern.Object),
                    Image = Lantern.Image ~= "" and Lantern.Image or nil,
                    Duration = 9
                })
            end
        })

        local Border = Instance.new("UIStroke")
        Border.Thickness = 2
        Border.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        Border.Color = Info.Border
        Border.Parent = Cell

        Cell.BackgroundColor3 = Info.Background
        CellColors[Cell] = Info.Background
    end
end

if SearchInput then
    SearchInput:GetPropertyChangedSignal("Text"):Connect(function()
        SearchQuery = SearchInput.Text
        RefreshGallery()
    end)
end

RefreshGallery()

Grid.ChildAdded:Connect(function()
    task.defer(RefreshGallery)
end)

Grid.ChildRemoved:Connect(function()
    task.defer(RefreshGallery)
end)

CreditsTab:AddSection("Credits")

CreditsTab:AddParagraph({
    Title = "Developer",
    Text = "guns.lol/Limpan"
})

CreditsTab:AddParagraph({
    Title = "UI Library",
    Text = "Limprary"
})

CreditsTab:AddDivider()

CreditsTab:AddLabel("Made by Limpan")

Window:AddSettingsTab()
