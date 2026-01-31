--// ESP BOX COMPLETO + TOGGLE INVISIBLE
--// LocalScript

if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local workspace = game:GetService("Workspace")
local botsFolder = workspace:WaitForChild("Bots") -- NPCs

-- Toggle global
if _G.ESP_Box == nil then
    _G.ESP_Box = false
end
_G.ESP_Box = not _G.ESP_Box -- cambia estado cada ejecución

-- Tabla para guardar los boxes
local espBoxes = {}

-- Crear Box
local function createBox(model, color)
    if not model or not model:IsA("Model") then return end
    if espBoxes[model] then return end -- ya existe

    local hrp = model:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local box = Instance.new("BoxHandleAdornment")
    box.Adornee = hrp
    box.AlwaysOnTop = true
    box.ZIndex = 10
    box.Size = Vector3.new(4,6,1)
    box.Transparency = 0.5
    box.Color3 = color
    box.Visible = _G.ESP_Box
    box.Parent = workspace

    espBoxes[model] = box
end

-- Eliminar box (solo invisible)
local function removeBox(model)
    if espBoxes[model] then
        espBoxes[model].Visible = false
    end
end

-- Actualizar boxes y limpiar
local function updateBoxes()
    -- Players
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            if not espBoxes[plr.Character] then
                createBox(plr.Character, Color3.fromRGB(0,255,0))
            end
        end
    end

    -- NPCs
    for _, npc in pairs(botsFolder:GetChildren()) do
        if npc:IsA("Model") and npc:FindFirstChild("HumanoidRootPart") then
            if not espBoxes[npc] then
                createBox(npc, Color3.fromRGB(255,255,0))
            end
        end
    end

    -- Limpiar boxes de modelos muertos o eliminados
    for model, box in pairs(espBoxes) do
        if not model.Parent or (model:FindFirstChild("Humanoid") and model.Humanoid.Health <= 0) then
            removeBox(model)
        else
            -- mantener visibilidad según toggle
            box.Visible = _G.ESP_Box
        end
    end
end

-- Eventos Players
Players.PlayerAdded:Connect(function(plr)
    plr.CharacterAdded:Connect(function(char)
        task.wait(0.2)
        updateBoxes()
    end)
end)

Players.PlayerRemoving:Connect(function(plr)
    if plr.Character then removeBox(plr.Character) end
end)

-- Eventos NPCs
botsFolder.ChildAdded:Connect(updateBoxes)
botsFolder.ChildRemoved:Connect(updateBoxes)

-- Loop para actualizar
RunService.Stepped:Connect(updateBoxes)

-- ===== Función para togglear ESP Box =====
function ToggleESPBox()
    _G.ESP_Box = not _G.ESP_Box
    for _, box in pairs(espBoxes) do
        box.Visible = _G.ESP_Box
    end
end

-- EJEMPLO: ejecutar ToggleESPBox() para activar/desactivar
-- ToggleESPBox()
