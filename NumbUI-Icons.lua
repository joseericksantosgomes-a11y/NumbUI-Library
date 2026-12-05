--[[
    NumbUI-Icons.lua
    Mapa de ícones por nome. Suporta:
      - Nome registrado (ex.: "home", "settings", "user")
      - ID direto (ex.: "rbxassetid://123456")
      - URL (http...)
    Compatível com qualquer pacote de ícones (Lucide, Feather, Material).
]]

local Icons = {}

-- [[ COMO ADICIONAR ÍCONES LUCIDE ]]
-- 1. Encontre o ícone em https://lucide.dev
-- 2. Suba o SVG/PNG no Roblox como asset e copie o ID
-- 3. Registre abaixo: Icons.Map["nome"] = "rbxassetid://ID"
--
-- Exemplo (preencha com seus IDs reais):
Icons.Map = {
    -- ["home"]     = "rbxassetid://0000000000",
    -- ["settings"] = "rbxassetid://0000000000",
    -- ["user"]     = "rbxassetid://0000000000",
    -- ["search"]   = "rbxassetid://0000000000",
    -- ["play"]     = "rbxassetid://0000000000",
    -- ["pause"]    = "rbxassetid://0000000000",
    -- ["check"]    = "rbxassetid://0000000000",
    -- ["x"]        = "rbxassetid://0000000000",
    -- ["info"]     = "rbxassetid://0000000000",
    -- ["alert"]    = "rbxassetid://0000000000",
    -- ["star"]     = "rbxassetid://0000000000",
    -- ["heart"]    = "rbxassetid://0000000000",
}

-- Registra ou sobrescreve um ícone por nome
function Icons.register(name, assetId)
    if type(name) ~= "string" or type(assetId) ~= "string" then return end
    Icons.Map[name] = assetId
end

-- Resolve um nome (ou ID direto) para asset utilizável em ImageLabel
function Icons.get(name)
    if not name or type(name) ~= "string" then return nil end
    if name:match("^rbxassetid://") or name:match("^rbxasset://") or name:match("^https?://") then
        return name
    end
    return Icons.Map[name]
end

-- Lista todos os nomes disponíveis (útil para dropdowns)
function Icons.list()
    local names = {}
    for k in pairs(Icons.Map) do table.insert(names, k) end
    table.sort(names)
    return names
end

return Icons
