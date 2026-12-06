-- language: Lua, file: bloxfruits.lua, target: Roblox (Blox Fruits), any Lv7 executor
-- GUI via Rayfield | fruit paths shift per update — re-derive on patch

local Rayfield = loadstring(game:HttpGet(
    "https://sirius.menu/rayfield"
))()

local Window = Rayfield:CreateWindow({
    Name            = "BF Script",
    LoadingTitle    = "Loading...",
    LoadingSubtitle = "standby",
    ConfigurationSaving = { Enabled = false },
    KeySystem = false,
})

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenSvc   = game:GetService("TweenService")
local LP         = Players.LocalPlayer
local Char       = LP.Character or LP.CharacterAdded:Wait()
local HRP        = Char:WaitForChild("HumanoidRootPart")
local Hum        = Char:WaitForChild("Humanoid")

local cfg = {
    AutoFarm     = false,
    AutoQuest    = false,
    FruitESP     = false,
    PlayerESP    = false,
    AntiAFK      = false,
    AutoMastery  = false,
    FarmRadius   = 60,
}

local espObjects  = {}
local farmConn    = nil
local questConn   = nil

local function tween_to(pos, t)
    local info = TweenInfo.new(t or 0.15, Enum.EasingStyle.Linear)
    local tw   = TweenSvc:Create(HRP, info, { CFrame = CFrame.new(pos + Vector3.new(0,3,0)) })
    tw:Play()
    tw.Completed:Wait()
end

local function nearest_mob()
    local best, dist = nil, cfg.FarmRadius
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid")
            and v:FindFirstChild("HumanoidRootPart")
            and v.Humanoid.Health > 0
            and not Players:GetPlayerFromCharacter(v) then
            local d = (v.HumanoidRootPart.Position - HRP.Position).Magnitude
            if d < dist then best, dist = v, d end
        end
    end
    return best
end

local function kill_mob(mob)
    local tool = Char:FindFirstChildOfClass("Tool")
    if not tool then return end
    local hrp = mob:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    tween_to(hrp.Position)
    local remote = tool:FindFirstChildOfClass("RemoteEvent")
        or tool:FindFirstChildOfClass("RemoteFunction")
    if remote then
        if remote:IsA("RemoteEvent") then
            remote:FireServer(hrp.Position)
        end
    end
end

local function start_farm()
    if farmConn then farmConn:Disconnect() end
    farmConn = RunService.Heartbeat:Connect(function()
        if not cfg.AutoFarm then farmConn:Disconnect() return end
        local mob = nearest_mob()
        if mob then kill_mob(mob) end
    end)
end

local function accept_quest()
    for _, npc in ipairs(workspace:GetDescendants()) do
        if npc:IsA("Model") and npc.Name:find("Quest") then
            local hrp = npc:FindFirstChild("HumanoidRootPart")
            if hrp then
                tween_to(hrp.Position)
                local remote = workspace:FindFirstChild("QuestAccept", true)
                if remote and remote:IsA("RemoteEvent") then
                    remote:FireServer(npc)
                end
                break
            end
        end
    end
end

local function refresh_fruit_esp()
    for _, v in ipairs(espObjects) do pcall(function() v:Remove() end) end
    espObjects = {}
    if not cfg.FruitESP then return end
    local folder = workspace:FindFirstChild("_Fruits") or workspace:FindFirstChild("Fruits")
    if not folder then return end
    for _, fruit in ipairs(folder:GetChildren()) do
        local part = fruit:FindFirstChildOfClass("BasePart") or fruit.PrimaryPart
        if part then
            local bb = Instance.new("BillboardGui")
            bb.AlwaysOnTop = true
            bb.Size        = UDim2.new(0, 120, 0, 40)
            bb.StudsOffset = Vector3.new(0, 3, 0)
            bb.Adornee     = part
            bb.Parent      = part
            local lbl = Instance.new("TextLabel")
            lbl.Size            = UDim2.new(1, 0, 1, 0)
            lbl.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
            lbl.BackgroundTransparency = 0.3
            lbl.TextColor3      = Color3.fromRGB(255, 215, 0)
            lbl.TextScaled      = true
            lbl.Font            = Enum.Font.GothamBold
            lbl.Text            = "🍎 " .. fruit.Name
            lbl.Parent          = bb
            table.insert(espObjects, bb)
        end
    end
end

task.spawn(function()
    while true do
        task.wait(5)
        refresh_fruit_esp()
    end
end)

local playerESPConn = nil
local function toggle_player_esp(state)
    if playerESPConn then playerESPConn:Disconnect() playerESPConn = nil end
    if not state then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LP and plr.Character then
                local existing = plr.Character:FindFirstChild("__ESP_BB")
                if existing then existing:Destroy() end
            end
        end
        return
    end
    playerESPConn = RunService.Heartbeat:Connect(function()
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LP and plr.Character then
                local root = plr.Character:FindFirstChild("HumanoidRootPart")
                local hum  = plr.Character:FindFirstChild("Humanoid")
                if root and hum then
                    local bb = plr.Character:FindFirstChild("__ESP_BB")
                    if not bb then
                        bb = Instance.new("BillboardGui")
                        bb.Name         = "__ESP_BB"
                        bb.AlwaysOnTop  = true
                        bb.Size         = UDim2.new(0, 140, 0, 50)
                        bb.StudsOffset  = Vector3.new(0, 4, 0)
                        bb.Adornee      = root
                        bb.Parent       = root
                        local lbl = Instance.new("TextLabel")
                        lbl.Size            = UDim2.new(1, 0, 1, 0)
                        lbl.BackgroundTransparency = 1
                        lbl.TextColor3      = Color3.fromRGB(255, 80, 80)
                        lbl.TextScaled      = true
                        lbl.Font            = Enum.Font.GothamBold
                        lbl.Parent          = bb
                        lbl.Name            = "__ESP_LBL"
                    end
                    local lbl = bb:FindFirstChild("__ESP_LBL")
                    if lbl then
                        local dist = math.floor((root.Position - HRP.Position).Magnitude)
                        lbl.Text = string.format("[%s]\nHP: %d/%d | %dm",
                            plr.Name,
                            math.floor(hum.Health),
                            math.floor(hum.MaxHealth),
                            dist)
                    end
                end
            end
        end
    end)
end

local afkConn = nil
local function toggle_afk(state)
    if afkConn then afkConn:Disconnect() afkConn = nil end
    if not state then return end
    afkConn = RunService.Heartbeat:Connect(function()
        LP:Move(Vector3.new(0,0,0))
    end)
    task.spawn(function()
        while cfg.AntiAFK do
            task.wait(15)
            local fake = Instance.new("Animation")
            fake.AnimationId = "rbxassetid://507770453"
            local track = Hum:LoadAnimation(fake)
            track:Play() task.wait(0.1) track:Stop()
        end
    end)
end

local masteryConn = nil
local function start_mastery()
    if masteryConn then masteryConn:Disconnect() end
    masteryConn = RunService.Heartbeat:Connect(function()
        if not cfg.AutoMastery then masteryConn:Disconnect() return end
        local mob = nearest_mob()
        if mob then
            local hrp = mob:FindFirstChild("HumanoidRootPart")
            if hrp then
                tween_to(hrp.Position)
                for _, tool in ipairs(Char:GetChildren()) do
                    if tool:IsA("Tool") then
                        local remote = tool:FindFirstChildOfClass("RemoteEvent")
                        if remote then remote:FireServer(hrp.Position) end
                    end
                end
            end
        end
    end)
end

local TabFarm = Window:CreateTab("Farm", "sword")
local TabESP  = Window:CreateTab("ESP",  "eye")
local TabUtil = Window:CreateTab("Util", "settings")
local TabTP   = Window:CreateTab("TP",   "map-pin")

TabFarm:CreateToggle({ Name="Auto Farm", CurrentValue=false, Callback=function(v) cfg.AutoFarm=v; if v then start_farm() end end })
TabFarm:CreateToggle({ Name="Auto Mastery", CurrentValue=false, Callback=function(v) cfg.AutoMastery=v; if v then start_mastery() end end })
TabFarm:CreateToggle({ Name="Auto Quest", CurrentValue=false, Callback=function(v)
    cfg.AutoQuest=v
    if v then
        questConn = task.spawn(function() while cfg.AutoQuest do accept_quest() task.wait(3) end end)
    end
end })
TabFarm:CreateSlider({ Name="Farm Radius", Range={20,300}, Increment=10, CurrentValue=60, Callback=function(v) cfg.FarmRadius=v end })

TabESP:CreateToggle({ Name="Fruit ESP", CurrentValue=false, Callback=function(v) cfg.FruitESP=v; refresh_fruit_esp() end })
TabESP:CreateToggle({ Name="Player ESP", CurrentValue=false, Callback=function(v) cfg.PlayerESP=v; toggle_player_esp(v) end })

TabUtil:CreateToggle({ Name="Anti-AFK", CurrentValue=false, Callback=function(v) cfg.AntiAFK=v; toggle_afk(v) end })
TabUtil:CreateButton({ Name="Rejoin Server", Callback=function() game:GetService("TeleportService"):Teleport(game.PlaceId, LP) end })

local locs = {
    ["Starter Island"]  = Vector3.new(975,  124, 1479),
    ["Marine Starter"]  = Vector3.new(-967, 9,   -579),
    ["Jungle"]          = Vector3.new(-1768,15,  -257),
    ["Pirate Village"]  = Vector3.new(960,  22,  -1480),
    ["Desert"]          = Vector3.new(923,  122, 4255),
    ["Middle Town"]     = Vector3.new(302,  7,   768),
    ["Frozen Village"]  = Vector3.new(1192, 56,  -1430),
    ["Marine Fortress"] = Vector3.new(-2560,91, 2360),
    ["Skylands"]        = Vector3.new(-4854,826,-3312),
}
for name, pos in pairs(locs) do
    TabTP:CreateButton({ Name=name, Callback=function() tween_to(pos) end })
end

LP.CharacterAdded:Connect(function(c)
    Char = c
    HRP  = c:WaitForChild("HumanoidRootPart")
    Hum  = c:WaitForChild("Humanoid")
end)

Rayfield:LoadConfiguration()
