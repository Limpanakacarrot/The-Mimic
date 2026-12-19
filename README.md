# The Mimic

A Roblox **The Mimic** script hub. The script uses a place detector to load the right script for the associated chapter.

## Quick Start

Run the following loader in a Roblox executor that supports `loadstring` and `game:HttpGet` anywhere in-game and it should load the right UI for your chapter as long as it exists:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Limpanakacarrot/The-Mimic/refs/heads/main/placedetector.lua"))()
