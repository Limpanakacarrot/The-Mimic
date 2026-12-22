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

local LanternDescriptions = {
    Lantern = "Default lantern. Given to every player.",

    SpiritLantern = "Complete Control's Book: Chapter II on Nightmare.",
    CorruptedLantern = "Complete Control's Book: Chapter III on Nightmare.",
    Saigomo = "Complete Control's Book: Chapter IV on Nightmare.",

    Tenome = "Complete Jealousy's Book: Chapter I on Normal.",
    Futakuchi = "Complete Jealousy's Book: Chapter I on Nightmare.",
    ChochinLantern = "Complete Jealousy's Book: Chapter II on Normal.",
    Chihiro = "Complete Jealousy's Book: Chapter III on Normal.",
    GrinDemon = "Complete Jealousy's Book: Chapter III on Nightmare.",
    WhiteFlame = "Complete Jealousy's Book: Chapter IV on Normal and choose to kill Enzukai.",
    TenomeHand = "Complete Jealousy's Book: Chapter IV on Normal and choose to kill Senzai.",
    EnzukaiHead = "Complete Jealousy's Book: Chapter IV on Nightmare.",

    WhaleLantern = "Buy PonPon for 1,000 Yen in Jealousy's Book shop after the required Nightmare clear.",
    UshiOni = "Buy Zuboshi for 1,000 Yen in Jealousy's Book shop after the required Nightmare clear.",
    GozuMezuLantern = "Buy Gozu and Mezu for 6,000 Yen in Jealousy's Book shop after the required Nightmare clear.",
    Senzai = "Buy Senzai for 10,000 Yen in Jealousy's Book shop after the required Nightmare clear.",
    SenzaiNM = "Buy Alternate Senzai for 8,000 Yen in Jealousy's Book shop after the required Nightmare clear.",
    EnzukaiDForm = "Buy Enzukai-Ryujin for 10,000 Yen in Jealousy's Book shop after the required Nightmare clear.",

    RageCage = "Complete Rage's Book: Chapter I on Normal.",
    Gata = "Complete Rage's Book: Chapter I on Nightmare.",
    Tama = "Buy Tama for 3,000 Yen in Rage's Book shop after clearing Rage's Book: Chapter I on Nightmare.",
    Baidama = "Buy Baidama for 4,000 Yen in Rage's Book shop after clearing Rage's Book: Chapter I on Nightmare.",
    Akari = "Buy Akari for 4,000 Yen in Rage's Book shop after clearing Rage's Book: Chapter I on Nightmare.",
    AkariNM = "Buy Bloodlusted Akari for 25,000 Yen in Rage's Book shop after clearing Rage's Book: Chapter I on Nightmare.",
    MukiBlade = "Buy Muki Blade for 9,000 Yen in Rage's Book shop after clearing Rage's Book: Chapter I on Nightmare.",
    Egao = "Complete Egao's random encounter in Rage's Book: Chapter I. The encounter has a 5% spawn chance.",

    Duality = "Complete The Witch Trials on Nightmare.",
    Shinigami = "Complete Death's Challenge.",
    HiachiPuppet = "Complete all three chapters of The Mimic Classic.",

    Taiyo = "Collect 60 candy during Halloween Trials, then speak to Kabocha in the Gamemodes Lobby.",
    KabochaRe = "Complete Halloween Trials during the Halloween event.",
    Fujin = "Earn the Hall of Fame speedrun reward. Rage's Book: Chapter I has used a 16-minute time limit.",
    Raijin = "Awarded to Hall of Fame winners.",

    DimitraOrb = "Clear Nightmare Circus 2026 on Normal.",
    DimitraNM = "Clear Nightmare Circus 2026 on Nightmare.",
    BunnyRingMaster = "Catch the hat rabbit during Dimitra's second phase in Nightmare Circus.",
    Bunny = "Legacy Magic Bunny reward: complete Nightmare Circus on Nightmare during the 2022 Halloween event.",

    BiwaLantern = "Retired anniversary reward. Complete all Control's Book chapters on Nightmare and purchase it for 6,700 Yen during the anniversary event.",
    BloxySamurai = "Retired event reward. Join The Mimic during the Roblox Innovation Awards voting event (August 9–12, 2024).",
    ["1BVisits"] = "Retired event reward. Join The Mimic during the 1 billion visits celebration (May 30–September 20, 2025).",
    GreedfulAngel = "Former 1,500 Robux gamepass. Sales ended March 30, 2024.",
    ChenooBoi = "Retired Winter 2023 event reward. Complete Snowy Hell during that event.",
    ChenooXmas = "Retired Winter 2025 event reward. Complete Snowy Hell during that event.",
    EasterBunny = "Retired Easter reward. Collect 7,500 Gold in The Mimic: The Hunt (First Edition) and buy the badge from an Egg Monster.",
    JackBox = "Legacy Nightmare Circus reward. Earned by completing the original Nightmare Circus on Normal before its 2026 return update.",
    pumpkin1 = "Retired Halloween Trials reward.",
    pumpkin2 = "Retired Halloween Trials reward.",
    Xperiment = "Limited-time Xperiment collaboration reward. Complete the event while it is available.",
    SakuraGP = "Sakura-no-Hikari gamepass. Check the in-game gamepass shop.",
    Lantern2x = "Purchase the 2x Lantern gamepass.",
    VIPLantern = "Purchase the VIP gamepass.",
    Shinisamu = "Limited-time gamepass lantern. Check the in-game shop for current availability.",

    NureLantern = "Unlock requirement not reliably identified.",
    Pochi = "Unlock requirement not reliably identified.",
    HellFlower = "Unlock requirement not reliably identified.",
    Lampus = "Unlock requirement not reliably identified.",
    Hiachi = "Unlock requirement not reliably identified.",
    HiachiB = "Unlock requirement not reliably identified.",
    HiachiHollow = "Unlock requirement not reliably identified.",
    KoiFish = "Unlock requirement not reliably identified.",
    VampireLantern = "Unlock requirement not reliably identified.",
    YureiHead = "Unlock requirement not reliably identified.",
    TWTLantern = "Unlock requirement not reliably identified.",
    GroupLantern = "Special lantern. Unlock requirement not reliably identified.",
    ModLantern = "Special lantern. Availability may be restricted.",
    QALantern = "Special lantern. Availability may be restricted.",
    ["$ Mimicry"] = "Special lantern. Unlock requirement not reliably identified.",
    ["$ SussySlayer"] = "Special lantern. Unlock requirement not reliably identified."
}

local UnobtainableLanterns = {
    JackBox = true,
    BiwaLantern = true,
    BloxySamurai = true,
    ["1BVisits"] = true,
    GreedfulAngel = true,
    ChenooBoi = true,
    ChenooXmas = true,
    EasterBunny = true,
    Bunny = true,
    DimitraOrb = true,
    DimitraNM = true,
    BunnyRingMaster = true,
    pumpkin1 = true,
    pumpkin2 = true,
    Xperiment = true
}

local function GetImage(Object)
    if not Object then
        return ""
    end

    if Object:IsA("ImageLabel") or Object:IsA("ImageButton") then
        return Object.Image
    end

    for _, Name in ipairs({"Image", "Icon", "ImageId", "IconId"}) do
        local Attribute = Object:GetAttribute(Name)

        if Attribute ~= nil then
            return tostring(Attribute)
        end

        local Value = Object:FindFirstChild(Name, true)

        if Value and Value:IsA("ValueBase") then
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

local function GetDescription(Object)
    if not Object then
        return "Unlock information is not available."
    end

    local Description = LanternDescriptions[Object.Name]

    if Description then
        return Description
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
    table.insert(Lanterns, {
        Name = Item.Name,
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

local Gallery = LanternTab:AddGallery({
    Title = "Lantern Collection",
    Columns = 4,
    CellHeight = 100
})

local CollectionParagraph = LanternTab:AddParagraph({
    Title = "Collection",
    Text = "Loading lanterns..."
})

RefreshGallery = function()
    Gallery:Clear()

    local OwnedCount = 0
    local UnownedCount = 0
    local UnobtainableCount = 0
    local Sorted = {}

    for _, Lantern in ipairs(Lanterns) do
        local OwnedItem = Grid:FindFirstChild(Lantern.Name)
        local Owned = OwnedItem ~= nil
        local Unobtainable = UnobtainableLanterns[Lantern.Name] == true

        if Owned then
            OwnedCount += 1
        else
            UnownedCount += 1

            if Unobtainable then
                UnobtainableCount += 1
            end
        end

        local Image = GetImage(Lantern.Object)

        if OwnedItem then
            local Icon = OwnedItem:FindFirstChild("ItemIcon")

            if Icon then
                local InventoryImage = GetImage(Icon)

                if InventoryImage ~= "" then
                    Image = InventoryImage
                end
            end
        end

        local MatchesSearch = SearchQuery == "" or
            Lantern.Name:lower():find(SearchQuery:lower(), 1, true)

        if MatchesSearch then
            table.insert(Sorted, {
                Name = Lantern.Name,
                Object = Lantern.Object,
                Owned = Owned,
                Unobtainable = Unobtainable,
                Image = Image
            })
        end
    end

    table.sort(Sorted, function(A, B)
        if A.Owned ~= B.Owned then
            return not A.Owned
        end

        if A.Unobtainable ~= B.Unobtainable then
            return not A.Unobtainable
        end

        return A.Name:lower() < B.Name:lower()
    end)

    CollectionParagraph:Set(
        "Collection",
        "Total: " .. tostring(#Lanterns) ..
        "\nOwned: " .. tostring(OwnedCount) ..
        "\nUnowned: " .. tostring(UnownedCount) ..
        "\nUnobtainable: " .. tostring(UnobtainableCount) ..
        "\nShowing: " .. tostring(#Sorted)
    )

    for _, Lantern in ipairs(Sorted) do
        local Status = Lantern.Owned and " ✓" or
            (Lantern.Unobtainable and " [UNOBTAINABLE]" or " [LOCKED]")

        local Cell = Gallery:AddItem({
            Image = Lantern.Image,
            Title = Lantern.Name .. Status,
            Callback = function()
                local CurrentOwned = Grid:FindFirstChild(Lantern.Name) ~= nil
                local CurrentUnobtainable = UnobtainableLanterns[Lantern.Name] == true

                local CurrentStatus

                if CurrentOwned then
                    CurrentStatus = "Owned"
                elseif CurrentUnobtainable then
                    CurrentStatus = "Unobtainable"
                else
                    CurrentStatus = "Not owned"
                end

                Window:Notify({
                    Title = Lantern.Name,
                    Text = "Status: " .. CurrentStatus ..
                        "\n\nHow to obtain:\n" .. GetDescription(Lantern.Object),
                    Duration = 9
                })
            end
        })

        if not Lantern.Owned then
            local LockStroke = Instance.new("UIStroke")
            LockStroke.Thickness = 2
            LockStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            LockStroke.Parent = Cell

            if Lantern.Unobtainable then
                Cell.BackgroundColor3 = Color3.fromRGB(25, 45, 85)
                LockStroke.Color = Color3.fromRGB(75, 145, 255)
            else
                Cell.BackgroundColor3 = Color3.fromRGB(75, 28, 32)
                LockStroke.Color = Color3.fromRGB(255, 65, 65)
            end
        end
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
