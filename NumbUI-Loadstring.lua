--[[
    NumbUI-Loadstring.lua
    Carrega NumbUI-Icons.lua e NumbUI-Code.lua do repositório e devolve a Library.

    Uso:
      local Library = loadstring(game:HttpGet(URL_LOADSTRING))()
      local Win = Library:CreateWindow({ Title = "Meu Hub" })

    Se você for fazer fork, troque apenas a constante REPO abaixo.
]]

local REPO = "https://raw.githubusercontent.com/joseericksantosgomes-a11y/NumbUI-Library/refs/heads/main/NumbUI-Loadstring.lua?token=GHSAT0AAAAAAETBVA76EBSDDPPYGOZF7F5C2YUA6CA"
--                         ^^^^^^^^^^^^^^ ^^^^^^^
--                         seu usuário    nome do repositório

--//═══════════════════════════════════════════════════════════
--// BOOT GUARD
--//═══════════════════════════════════════════════════════════
if not game:IsLoaded() then game.Loaded:Wait() end
task.wait(0.1)

--//═══════════════════════════════════════════════════════════
--// FETCH
--//═══════════════════════════════════════════════════════════
local function fetch(file)
    local ok, body = pcall(game.HttpGet, game, REPO .. file)
    if not ok or not body then
        error("[NumbUI] Falha ao baixar " .. file .. " → " .. tostring(body))
    end
    return body
end

--//═══════════════════════════════════════════════════════════
--// CARREGA ÍCONES
--//═══════════════════════════════════════════════════════════
local iconsChunk = loadstring(fetch("NumbUI-Icons.lua"))
if not iconsChunk then
    error("[NumbUI] Erro de sintaxe em NumbUI-Icons.lua")
end
local Icons = iconsChunk()

if getgenv then getgenv().NumbUI_Icons = Icons end

--//═══════════════════════════════════════════════════════════
--// CARREGA CÓDIGO
--//═══════════════════════════════════════════════════════════
local codeFactory = loadstring(fetch("NumbUI-Code.lua"))
if not codeFactory then
    error("[NumbUI] Erro de sintaxe em NumbUI-Code.lua")
end

--//═══════════════════════════════════════════════════════════
--// INSTANCIA (injeta Icons)
--//═══════════════════════════════════════════════════════════
local Library = codeFactory(Icons)

if getgenv then getgenv().NumbUI = Library end

return Library
