local HIDE_PLAYERS  = true
local HIDE_TAB_LIST = true
local HIDE_PETS     = true   -- every pet, including yours
local POTATO        = true   -- extreme low graphics
local BLOCK_MY_CHAR = true   -- strip clothes/accessories from your character
local ANTI_IDLE     = true   -- stops the 20 min idle kick
local DISABLE_3D    = false  -- true = black screen, biggest CPU/GPU/RAM saving

if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local lp = Players.LocalPlayer

----------------------------------------------------------------
-- Hide helpers
----------------------------------------------------------------
local function hideObj(obj)
    if obj:IsA("BasePart") then
        obj.LocalTransparencyModifier = 1
        obj:GetPropertyChangedSignal("LocalTransparencyModifier"):Connect(function()
            if obj.LocalTransparencyModifier ~= 1 then
                obj.LocalTransparencyModifier = 1
            end
        end)
    elseif obj:IsA("Decal") or obj:IsA("Texture") then
        obj.Transparency = 1
    elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")
        or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then
        obj.Enabled = false
    elseif obj:IsA("BillboardGui") then
        obj.Enabled = false
    elseif obj:IsA("Humanoid") then
        obj.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
    end
end

local function hideModel(model)
    for _, d in ipairs(model:GetDescendants()) do hideObj(d) end
    model.DescendantAdded:Connect(hideObj)
end

----------------------------------------------------------------
-- Other players
----------------------------------------------------------------
local function setupPlayer(p)
    if p == lp then return end
    if p.Character then hideModel(p.Character) end
    p.CharacterAdded:Connect(hideModel)
end

if HIDE_PLAYERS then
    for _, p in ipairs(Players:GetPlayers()) do setupPlayer(p) end
    Players.PlayerAdded:Connect(setupPlayer)
end

if HIDE_TAB_LIST then
    pcall(function()
        StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
    end)
end

----------------------------------------------------------------
-- All pets (assumes workspace.Pets)
----------------------------------------------------------------
if HIDE_PETS then
    task.spawn(function()
        local petsFolder = workspace:WaitForChild("Pets", 30)
        if not petsFolder then
            warn("Pets folder not found")
            return
        end
        local function handlePet(pet)
            if pet:IsA("Model") then hideModel(pet) else hideObj(pet) end
        end
        for _, pet in ipairs(petsFolder:GetChildren()) do handlePet(pet) end
        petsFolder.ChildAdded:Connect(handlePet)
    end)
end

----------------------------------------------------------------
-- Potato graphics
----------------------------------------------------------------
if POTATO then
    pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
    pcall(function() settings().Rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level01 end)
    pcall(function() Lighting.GlobalShadows = false end)
    pcall(function() Lighting.FogEnd = 9e9 end)
    pcall(function() workspace.Terrain.Decoration = false end)
    pcall(function() workspace.Terrain.WaterWaveSize = 0 end)
    pcall(function() workspace.Terrain.WaterWaveSpeed = 0 end)
    pcall(function() workspace.Terrain.WaterReflectance = 0 end)
    pcall(function() workspace.Terrain.WaterTransparency = 0 end)

    local function killEffects(v)
        if v:IsA("PostEffect") or v:IsA("Atmosphere") or v:IsA("Sky") then
            pcall(function() v.Enabled = false end)
        end
    end
    for _, v in ipairs(Lighting:GetChildren()) do killEffects(v) end
    Lighting.ChildAdded:Connect(killEffects)

    local function potato(v)
        if v:IsA("BasePart") then
            v.Material = Enum.Material.SmoothPlastic
            v.Reflectance = 0
            v.CastShadow = false
            if v:IsA("MeshPart") then
                pcall(function() v.TextureID = "" end)
                pcall(function() v.RenderFidelity = Enum.RenderFidelity.Performance end)
            end
        elseif v:IsA("Decal") or v:IsA("Texture") or v:IsA("SurfaceAppearance") then
            v:Destroy()
        elseif v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Beam")
            or v:IsA("Fire") or v:IsA("Smoke") or v:IsA("Sparkles") then
            v.Enabled = false
        end
    end

    task.spawn(function()
        local n = 0
        for _, v in ipairs(workspace:GetDescendants()) do
            pcall(potato, v)
            n += 1
            if n % 500 == 0 then task.wait() end -- avoid freezing the client
        end
    end)
    workspace.DescendantAdded:Connect(function(v) pcall(potato, v) end)
end

----------------------------------------------------------------
-- Blocky character (your own)
----------------------------------------------------------------
if BLOCK_MY_CHAR then
    local function blockify(char)
        task.wait(1)
        for _, v in ipairs(char:GetDescendants()) do
            if v:IsA("Accessory") or v:IsA("Shirt") or v:IsA("Pants")
                or v:IsA("ShirtGraphic") or v:IsA("CharacterMesh")
                or v:IsA("SpecialMesh")
                or (v:IsA("Decal") and v.Name == "face") then
                pcall(function() v:Destroy() end)
            elseif v:IsA("BasePart") then
                pcall(function() v.Material = Enum.Material.SmoothPlastic end)
            end
        end
    end
    if lp.Character then task.spawn(blockify, lp.Character) end
    lp.CharacterAdded:Connect(blockify)
end

----------------------------------------------------------------
-- Anti idle kick
----------------------------------------------------------------
if ANTI_IDLE then
    pcall(function()
        local vu = game:GetService("VirtualUser")
        lp.Idled:Connect(function()
            vu:CaptureController()
            vu:ClickButton2(Vector2.new())
        end)
    end)
end

----------------------------------------------------------------
-- Stop 3D rendering
----------------------------------------------------------------
if DISABLE_3D then
    pcall(function() RunService:Set3dRenderingEnabled(false) end)
end
