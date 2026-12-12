local Library = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/Limpanakacarrot/limprary/main/Limprary.lua"
))()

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

HomeTab:AddParagraph({
    Title = "Supported Places",
    Text = "2 scripts currently registered."
})

ScriptsTab:AddSection("Available Scripts")

ScriptsTab:AddParagraph({
    Title = "Lobby",
    Text = "PlaceId: 6243699076\nStatus: Available\nThe Mimic lobby interface."
})

ScriptsTab:AddParagraph({
    Title = "Jealousy 4",
    Text = "PlaceId: 96354063422506\nStatus: Available\nIncludes Yen ESP, Monster ESP, Weakpoint ESP and Rescue NPC ESP."
})

ScriptsTab:AddDivider()

ScriptsTab:AddSection("Coming Later")

ScriptsTab:AddParagraph({
    Title = "More Scripts",
    Text = "Additional chapters and experiences will be listed here as they become available."
})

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
