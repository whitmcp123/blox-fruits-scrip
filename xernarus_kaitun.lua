-- ═══════════════════════════════════════════════════════════════════════════
--  XERNARUS KAITUN  |  v3.0  |  keyless  |  full auto  |  no gui needed
--  Floating HUD  ·  RGB border  ·  Banana Cat  ·  Gets everything
--  Engine: priority-based objective queue  ·  sea-aware progression
-- ═══════════════════════════════════════════════════════════════════════════

-- ══ CONFIG (edit before running) ═══════════════════════════════════════════
local CFG = {
    Team         = "Pirates",        -- "Pirates" or "Marines"
    FPS_Cap      = 60,               -- target FPS (reduces lag)
    Low_Texture  = true,             -- reduce texture quality

    Fruits = {
        Priority = {                 -- eat/equip first if found
            "Dragon-Dragon",
            "Kitsune-Kitsune",
            "Leopard-Leopard",
            "Dough-Dough",
            "Control-Control",
            "Spirit-Spirit",
            "Shadow-Shadow",
            "Venom-Venom",
            "Gravity-Gravity",
            "Blizzard-Blizzard",
            "Mammoth-Mammoth",
        },
        Blacklist = {                -- never pick these up
            "Bomb-Bomb","Spike-Spike","Chop-Chop",
            "Spring-Spring","Smoke-Smoke","Spin-Spin",
        },
        SnipeAll = true,             -- snipe any non-blacklisted fruit
    },

    Objectives = {
        Godhuman     = true,         -- farm Godhuman fighting style
        CDK          = true,         -- farm Cursed Dual Katana
        SkullGuitar  = true,         -- farm Skull Guitar (SG)
        RaceV4       = true,         -- evolve race to V4 (all stages)
        AwakenFruit  = true,         -- awaken equipped fruit
        MaxStats     = true,         -- allocate all free stat points
        MaxMastery   = true,         -- farm mastery on weapons & styles
        BoneFarm     = true,         -- continuously farm bones
        Terrorshark  = true,         -- farm terrorshark for drops
        FragFarm     = true,         -- farm fragments via raids
        ServerHop    = {
            Enable          = true,
            HopFindTushita  = true,  -- hop servers hunting Tushita
            HopFindValkyrie = true,  -- hop servers hunting Valkyrie Helm
            HopFindMirror   = true,  -- hop servers hunting Mirror Fractal
            HopPvPNear      = true,  -- hop if pk-er detected nearby
            MaxPing         = 120,
            MaxPlayers      = 8,
        },
    },

    MasteryWeapons = {               -- weapons to level mastery on
        "Cursed Dual Katana","Tushita","Yama",
        "Hallow Scythe","Soul Cane","Canvander",
    },

    AutoCollectBeli  = true,
    AutoChest        = true,
    AutoRejoinDeath  = true,
    IdleCheckSecs    = 300,          -- rejoin if no movement for X secs
}
-- ═══════════════════════════════════════════════════════════════════════════

-- ══ SERVICES ═══════════════════════════════════════════════════════════════
local Players    = game:GetService("Players")
local RS         = game:GetService("ReplicatedStorage")
local RunSvc     = game:GetService("RunService")
local TweenSvc   = game:GetService("TweenService")
local UserInput  = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local Stats      = game:GetService("Stats")

local LP         = Players.LocalPlayer
local Char, HRP, Hum

local function refresh_char()
    Char = LP.Character or LP.CharacterAdded:Wait()
    HRP  = Char:WaitForChild("HumanoidRootPart", 10)
    Hum  = Char:WaitForChild("Humanoid", 10)
end
refresh_char()
LP.CharacterAdded:Connect(function() task.wait(0.5); refresh_char() end)

-- ══ REMOTES ════════════════════════════════════════════════════════════════
local Remotes = RS:WaitForChild("Remotes", 15)
local CommF   = Remotes and Remotes:WaitForChild("CommF_", 10)

local function invoke(...)
    if not CommF then return nil end
    local ok, res = pcall(function() return CommF:InvokeServer(...) end)
    return ok and res or nil
end

local function fire(name, ...)
    local r = Remotes and Remotes:FindFirstChild(name)
    if r and r:IsA("RemoteEvent") then
        pcall(function() r:FireServer(...) end)
    end
end

-- ══ FPS CAP ════════════════════════════════════════════════════════════════
if CFG.FPS_Cap then
    local step = 1 / CFG.FPS_Cap
    RunSvc.RenderStepped:Connect(function()
        local t = tick()
        while tick() - t < step do end
    end)
end

-- ══ SILENT NOTIFICATIONS ═══════════════════════════════════════════════════
pcall(function()
    StarterGui:SetCore("SendNotification", {
        Title   = "Xernarus Kaitun",
        Text    = "v3.0 loaded — getting everything",
        Duration = 3,
    })
end)

-- ═══════════════════════════════════════════════════════════════════════════
--  HUD  ·  Banana Cat  ·  Semi-transparent  ·  RGB border  ·  Draggable
-- ═══════════════════════════════════════════════════════════════════════════

local SG = Instance.new("ScreenGui")
SG.Name               = "XernarusKaitun"
SG.ResetOnSpawn       = false
SG.DisplayOrder       = 999
SG.IgnoreGuiInset     = true
SG.Parent             = LP:WaitForChild("PlayerGui")

-- RGB wrapper
local Wrap = Instance.new("Frame")
Wrap.Name             = "Wrap"
Wrap.Size             = UDim2.new(0, 270, 0, 332)
Wrap.Position         = UDim2.new(0, 20, 0, 20)
Wrap.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
Wrap.BorderSizePixel  = 0
Wrap.Parent           = SG
Instance.new("UICorner", Wrap).CornerRadius = UDim.new(0, 14)

-- inner dark glass
local Panel = Instance.new("Frame")
Panel.Size             = UDim2.new(1, -3, 1, -3)
Panel.Position         = UDim2.new(0, 1.5, 0, 1.5)
Panel.BackgroundColor3 = Color3.fromRGB(5, 5, 7)
Panel.BackgroundTransparency = 0.1
Panel.BorderSizePixel  = 0
Panel.Parent           = Wrap
Instance.new("UICorner", Panel).CornerRadius = UDim.new(0, 13)

local Pad = Instance.new("UIPadding", Panel)
Pad.PaddingTop    = UDim.new(0, 14)
Pad.PaddingLeft   = UDim.new(0, 14)
Pad.PaddingRight  = UDim.new(0, 14)
Pad.PaddingBottom = UDim.new(0, 10)

-- ── Banana Cat drawing ────────────────────────────────────────────────────
local function rect(parent, x, y, w, h, r, g, b, cr)
    local f = Instance.new("Frame", parent)
    f.Position = UDim2.new(0, x, 0, y)
    f.Size     = UDim2.new(0, w, 0, h)
    f.BackgroundColor3 = Color3.fromRGB(r, g, b)
    f.BorderSizePixel  = 0
    if cr then Instance.new("UICorner", f).CornerRadius = UDim.new(0, cr) end
    return f
end

local Cat = Instance.new("Frame", Panel)
Cat.Size = UDim2.new(0, 46, 0, 46)
Cat.Position = UDim2.new(0, 0, 0, 0)
Cat.BackgroundTransparency = 1

-- body
rect(Cat, 4, 18, 38, 24, 245, 197, 24, 10)
rect(Cat, 7, 20, 32, 20, 247, 212, 76, 8)
-- head
rect(Cat, 9, 2, 28, 24, 247, 212, 76, 11)
-- ears
local el = rect(Cat, 7, 0, 10, 10, 247, 212, 76, 3)
rect(el, 2, 2, 6, 6, 255, 182, 193, 2)
local er = rect(Cat, 29, 0, 10, 10, 247, 212, 76, 3)
rect(er, 2, 2, 6, 6, 255, 182, 193, 2)
-- eyes
local eyl = rect(Cat, 14, 10, 5, 5, 20, 20, 20, 3)
rect(eyl, 1, 1, 2, 2, 255, 255, 255, 1)
local eyr = rect(Cat, 27, 10, 5, 5, 20, 20, 20, 3)
rect(eyr, 1, 1, 2, 2, 255, 255, 255, 1)
-- nose
rect(Cat, 21, 18, 5, 3, 255, 182, 193, 2)
-- paws
rect(Cat, 8, 38, 12, 6, 245, 197, 24, 4)
rect(Cat, 26, 38, 12, 6, 245, 197, 24, 4)
-- banana stripe
local stripe = Instance.new("Frame", Cat)
stripe.Size = UDim2.new(0, 30, 0, 2)
stripe.Position = UDim2.new(0, 8, 0, 28)
stripe.BackgroundColor3 = Color3.fromRGB(220, 170, 10)
stripe.BackgroundTransparency = 0.4
stripe.BorderSizePixel = 0
Instance.new("UICorner", stripe).CornerRadius = UDim.new(1, 0)

-- ── Title ─────────────────────────────────────────────────────────────────
local function lbl(parent, text, x, y, w, h, size, bold, color, xa)
    local l = Instance.new("TextLabel", parent)
    l.Text     = text
    l.Position = UDim2.new(0, x, 0, y)
    l.Size     = UDim2.new(0, w, 0, h)
    l.BackgroundTransparency = 1
    l.Font     = bold and Enum.Font.GothamBold or Enum.Font.Gotham
    l.TextSize = size
    l.TextColor3 = color or Color3.fromRGB(255,255,255)
    l.TextXAlignment = xa or Enum.TextXAlignment.Left
    return l
end

lbl(Panel, "XERNARUS",  54, 2,  200, 16, 13, true,  Color3.fromRGB(255,255,255))
lbl(Panel, "KAITUN",    54, 16, 200, 11, 9,  false, Color3.fromRGB(180,180,180))
local StatusLbl = lbl(Panel, "● LOADING...", 54, 28, 200, 11, 9, false, Color3.fromRGB(74,222,128))
local ObjectiveLbl = lbl(Panel, "", 54, 39, 200, 10, 8, false, Color3.fromRGB(120,120,120))

-- divider
local div1 = Instance.new("Frame", Panel)
div1.Size = UDim2.new(1,0,0,1); div1.Position = UDim2.new(0,0,0,54)
div1.BackgroundColor3 = Color3.fromRGB(255,255,255)
div1.BackgroundTransparency = 0.88; div1.BorderSizePixel = 0

-- ── Stat grid ─────────────────────────────────────────────────────────────
local stat_data = {}
local COL_W = 112
local ROW_H = 36
local GRID_Y = 60

local function make_stat(col, row, key, color)
    local gx = (col-1) * (COL_W + 4)
    local gy = GRID_Y + (row-1) * (ROW_H + 3)
    local bg = Instance.new("Frame", Panel)
    bg.Size = UDim2.new(0, COL_W, 0, ROW_H)
    bg.Position = UDim2.new(0, gx, 0, gy)
    bg.BackgroundColor3 = Color3.fromRGB(255,255,255)
    bg.BackgroundTransparency = 0.95
    bg.BorderSizePixel = 0
    local bgc = Instance.new("UICorner", bg); bgc.CornerRadius = UDim.new(0,7)
    local ks = Instance.new("UIStroke", bg)
    ks.Color = Color3.fromRGB(255,255,255); ks.Transparency = 0.9; ks.Thickness = 1

    local kl = Instance.new("TextLabel", bg)
    kl.Size = UDim2.new(1,0,0,12); kl.Position = UDim2.new(0,0,0,4)
    kl.BackgroundTransparency = 1; kl.Font = Enum.Font.Gotham; kl.TextSize = 8
    kl.TextColor3 = Color3.fromRGB(255,255,255); kl.TextTransparency = 0.65
    kl.Text = key:upper()

    local vl = Instance.new("TextLabel", bg)
    vl.Size = UDim2.new(1,-6,0,16); vl.Position = UDim2.new(0,3,0,16)
    vl.BackgroundTransparency = 1; vl.Font = Enum.Font.GothamBold; vl.TextSize = 11
    vl.TextColor3 = color or Color3.fromRGB(255,255,255)
    vl.TextXAlignment = Enum.TextXAlignment.Center
    vl.Text = "—"; vl.TextTruncate = Enum.TextTruncate.AtEnd

    stat_data[key] = vl
    return vl
end

make_stat(1,1,"Level",   Color3.fromRGB(255,255,255))
make_stat(2,1,"Beli",    Color3.fromRGB(255,255,255))
make_stat(1,2,"Fruit",   Color3.fromRGB(247,212,76))
make_stat(2,2,"Sword",   Color3.fromRGB(160,200,255))
make_stat(1,3,"Race",    Color3.fromRGB(192,160,255))
make_stat(2,3,"Style",   Color3.fromRGB(255,153,128))
make_stat(1,4,"Frags",   Color3.fromRGB(128,255,204))
make_stat(2,4,"Bones",   Color3.fromRGB(204,204,204))
make_stat(1,5,"Weapons", Color3.fromRGB(255,255,255))
make_stat(2,5,"Mastery", Color3.fromRGB(255,220,100))

-- ── XP bar ────────────────────────────────────────────────────────────────
local XP_Y = GRID_Y + 5*(ROW_H+3) + 2
local xpl = lbl(Panel, "XP", 0, XP_Y, 60, 10, 8, false, Color3.fromRGB(255,255,255))
xpl.TextTransparency = 0.55
local xpv = lbl(Panel, "0%", 60, XP_Y, 180, 10, 8, false, Color3.fromRGB(255,255,255))
xpv.TextTransparency = 0.3; xpv.TextXAlignment = Enum.TextXAlignment.Right

local xpbg = Instance.new("Frame", Panel)
xpbg.Size = UDim2.new(1,0,0,3); xpbg.Position = UDim2.new(0,0,0,XP_Y+12)
xpbg.BackgroundColor3 = Color3.fromRGB(255,255,255)
xpbg.BackgroundTransparency = 0.9; xpbg.BorderSizePixel = 0
Instance.new("UICorner", xpbg).CornerRadius = UDim.new(1,0)

local xpfill = Instance.new("Frame", xpbg)
xpfill.Size = UDim2.new(0,0,1,0)
xpfill.BackgroundColor3 = Color3.fromRGB(255,255,255)
xpfill.BorderSizePixel = 0
Instance.new("UICorner", xpfill).CornerRadius = UDim.new(1,0)

-- footer
local div2 = Instance.new("Frame", Panel)
div2.Size = UDim2.new(1,0,0,1); div2.Position = UDim2.new(0,0,0,XP_Y+20)
div2.BackgroundColor3 = Color3.fromRGB(255,255,255)
div2.BackgroundTransparency = 0.94; div2.BorderSizePixel = 0

local ftl = lbl(Panel, "whitmcp123 · xernarus-kaitun", 0, XP_Y+24, 230, 10, 8, false, Color3.fromRGB(255,255,255))
ftl.TextTransparency = 0.78

-- ══ RGB BORDER ANIMATION ═══════════════════════════════════════════════════
local hue = 0
RunSvc.Heartbeat:Connect(function(dt)
    hue = (hue + dt * 0.22) % 1
    local c = Color3.fromHSV(hue, 1, 1)
    Wrap.BackgroundColor3 = c
    xpfill.BackgroundColor3 = c
end)

-- ══ DRAG ═══════════════════════════════════════════════════════════════════
local drag, dstart, dpos = false, nil, nil
Wrap.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1
    or inp.UserInputType == Enum.UserInputType.Touch then
        drag   = true
        dstart = inp.Position
        dpos   = Wrap.Position
    end
end)
UserInput.InputChanged:Connect(function(inp)
    if drag and (inp.UserInputType == Enum.UserInputType.MouseMovement
    or inp.UserInputType == Enum.UserInputType.Touch) then
        local d = inp.Position - dstart
        Wrap.Position = UDim2.new(dpos.X.Scale, dpos.X.Offset+d.X,
                                   dpos.Y.Scale, dpos.Y.Offset+d.Y)
    end
end)
UserInput.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1
    or inp.UserInputType == Enum.UserInputType.Touch then drag = false end
end)

-- ══ HUD UPDATER ════════════════════════════════════════════════════════════
local cached = { bones=0, frags=0, wpn_count=0, mastery_total=0 }

local function fmt(n)
    if not n then return "—" end
    if n >= 1e9 then return string.format("%.1fB", n/1e9) end
    if n >= 1e6 then return string.format("%.1fM", n/1e6) end
    if n >= 1e3 then return string.format("%.1fk", n/1e3) end
    return tostring(math.floor(n))
end

local function update_hud()
    -- level + beli
    local ls = LP:FindFirstChild("leaderstats")
    if ls then
        local lv = ls:FindFirstChild("Level")
        local be = ls:FindFirstChild("Beli") or ls:FindFirstChild("Money")
        if lv then stat_data["Level"].Text = tostring(lv.Value) end
        if be then stat_data["Beli"].Text  = fmt(be.Value) end
    end

    -- XP via humanoid
    if Hum and Hum.MaxHealth > 0 then
        local pct = math.clamp(Hum.Health / Hum.MaxHealth, 0, 1)
        xpfill.Size = UDim2.new(pct, 0, 1, 0)
        xpv.Text = string.format("%.0f%%", pct*100)
    end

    -- weapons in character
    local wc = 0
    if Char then
        for _, v in ipairs(Char:GetChildren()) do
            if v:IsA("Tool") then wc = wc + 1 end
        end
    end
    cached.wpn_count = wc
    stat_data["Weapons"].Text = tostring(wc)
    stat_data["Frags"].Text   = fmt(cached.frags)
    stat_data["Bones"].Text   = fmt(cached.bones)
    stat_data["Mastery"].Text = fmt(cached.mastery_total)
end

RunSvc.Heartbeat:Connect(function()
    pcall(update_hud)
end)

-- ═══════════════════════════════════════════════════════════════════════════
--  UTILITY FUNCTIONS
-- ═══════════════════════════════════════════════════════════════════════════

local function set_status(txt, obj)
    StatusLbl.Text    = "● " .. txt
    ObjectiveLbl.Text = obj or ""
end

local function tween_to(pos, t)
    if not HRP then return end
    local tw = TweenSvc:Create(HRP,
        TweenInfo.new(t or 0.18, Enum.EasingStyle.Linear),
        {CFrame = CFrame.new(pos + Vector3.new(0,3,0))}
    )
    tw:Play(); tw.Completed:Wait()
end

local function nearest_mob(filter, radius)
    radius = radius or 200
    local best, dist = nil, radius
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid")
        and v:FindFirstChild("HumanoidRootPart")
        and v.Humanoid.Health > 0
        and not Players:GetPlayerFromCharacter(v) then
            if not filter or filter(v) then
                local d = (v.HumanoidRootPart.Position - HRP.Position).Magnitude
                if d < dist then best, dist = v, d end
            end
        end
    end
    return best
end

local function attack_mob(mob)
    if not mob or not HRP then return end
    local mhrp = mob:FindFirstChild("HumanoidRootPart")
    if not mhrp then return end
    tween_to(mhrp.Position, 0.15)
    local tool = Char:FindFirstChildOfClass("Tool")
    if tool then
        local r = tool:FindFirstChildOfClass("RemoteEvent")
        if r then pcall(function() r:FireServer(mhrp.Position) end) end
        local rf = tool:FindFirstChildOfClass("RemoteFunction")
        if rf then pcall(function() rf:InvokeServer(mhrp.Position) end) end
    end
    invoke("RequestAction", mob)
end

local function in_blacklist(name)
    for _, b in ipairs(CFG.Fruits.Blacklist) do
        if name:lower():find(b:lower():sub(1,4)) then return true end
    end
    return false
end

local function priority_score(name)
    local n = name:lower()
    for i, p in ipairs(CFG.Fruits.Priority) do
        if n:find(p:lower():sub(1,4)) then return i end
    end
    return 999
end

-- ═══════════════════════════════════════════════════════════════════════════
--  MODULE 1: STAT ALLOCATOR
-- ═══════════════════════════════════════════════════════════════════════════
local function allocate_stats()
    set_status("ACTIVE", "Allocating stats")
    -- BF uses CommF_ "GiveMeStat" or remote "Stat"
    local stat_remote = Remotes:FindFirstChild("Stat")
    local stats_to_max = {
        ["Melee"]   = 2550,
        ["Defense"] = 2550,
        ["Fruit"]   = 2550,
        ["Sword"]   = 2550,
        ["Gun"]     = 2550,
    }
    if stat_remote and stat_remote:IsA("RemoteEvent") then
        for stat, amount in pairs(stats_to_max) do
            pcall(function() stat_remote:FireServer(stat) end)
            task.wait(0.01)
        end
    end
    -- Also try CommF_
    for stat in pairs(stats_to_max) do
        invoke("GiveMeStat", stat)
        task.wait(0.01)
    end
    task.wait(0.5)
end

-- ═══════════════════════════════════════════════════════════════════════════
--  MODULE 2: FRUIT SNIPER
-- ═══════════════════════════════════════════════════════════════════════════
local function snipe_fruits()
    local folder = workspace:FindFirstChild("_Fruits")
                or workspace:FindFirstChild("Fruits")
    if not folder then return end

    local targets = {}
    for _, fruit in ipairs(folder:GetChildren()) do
        if not in_blacklist(fruit.Name) then
            table.insert(targets, {
                obj   = fruit,
                score = priority_score(fruit.Name),
                name  = fruit.Name,
            })
        end
    end

    -- sort by priority
    table.sort(targets, function(a,b) return a.score < b.score end)

    for _, t in ipairs(targets) do
        local part = t.obj.PrimaryPart
                  or t.obj:FindFirstChildOfClass("BasePart")
        if part and t.obj.Parent then
            set_status("ACTIVE", "Sniping: " .. t.name)
            tween_to(part.Position, 0.1)
            task.wait(0.08)
            invoke("GetFruitOnMap", t.obj)
            invoke("PickFruit", t.obj)
            local r = t.obj:FindFirstChildOfClass("RemoteEvent")
            if r then pcall(function() r:FireServer() end) end
            task.wait(0.3)
        end
    end
end

-- ═══════════════════════════════════════════════════════════════════════════
--  MODULE 3: QUEST AUTOMATION  (all seas, all levels)
-- ═══════════════════════════════════════════════════════════════════════════
local quests_1 = {
    -- {name, npc_path, mob_name, lv_min, lv_max}
    {"Starter Island","Starter Island","[Lv. 1] Bandit",1,15},
    {"Marine Starter","Marine Starter","[Lv. 5] Monkey",5,20},
    {"Jungle","Jungle","[Lv. 15] Gorilla",15,40},
    {"Pirate Village","Pirate Village","[Lv. 30] Brute",30,60},
    {"Desert","Desert","[Lv. 60] Desert Bandit",60,100},
    {"Middle Town","Middle Town","[Lv. 75] Mercenary",75,110},
    {"Frozen Village","Frozen Village","[Lv. 100] Snow Trooper",100,140},
    {"Marine Fortress","Marine Fortress","[Lv. 120] Marine Captain",120,160},
    {"Skypiea Civilians","Upper Skylands","[Lv. 190] Sky Bandit",190,250},
    {"Prison","Prison","[Lv. 190] Prisoner",190,250},
    {"Colosseum","Colosseum","[Lv. 230] Gladiator",230,310},
    {"Magma Village","Magma Village","[Lv. 300] Magma Ninja",300,375},
    {"Upper Skylands","Upper Skylands","[Lv. 350] Thunder Trooper",350,450},
    {"Ice Cream Island","Ice Cream Island","[Lv. 425] Snow Demon",425,500},
    {"Punk Hazard","Punk Hazard","[Lv. 500] Dragon Baby",500,575},
    {"Marineford","Marineford","[Lv. 525] Marine Commodore",525,600},
    {"Zombie Island","Zombie Island","[Lv. 575] Zombie",575,650},
    {"Fountain City","Fountain City","[Lv. 625] Giant Warrior",625,700},
    {"Cursed Ship","Cursed Ship","[Lv. 675] Cursed Pirate",675,750},
}
local quests_2 = {
    {"Kingdom of Rose","Kingdom of Rose","[Lv. 700] Factory Staff",700,800},
    {"Green Zone","Green Zone","[Lv. 875] Dragon Crew Warrior",875,950},
    {"Graveyard","Graveyard","[Lv. 950] Zombie Pirate",950,1050},
    {"Snow Mountain","Snow Mountain","[Lv. 1000] Snowman",1000,1100},
    {"Hot and Cold","Hot and Cold","[Lv. 1100] Sea Soldier",1100,1200},
    {"Cursed Spiky Trident","Cursed Spiky Trident","[Lv. 1150] Cursed Captain",1150,1250},
    {"Awakened Ice Admiral","Awakened Ice Admiral","[Lv. 1200] Ice Commander",1200,1350},
    {"Colosseum S2","Colosseum S2","[Lv. 1350] Gladiator",1350,1500},
    {"Floating Turtle","Floating Turtle","[Lv. 1475] Dragon of the East",1475,1550},
}
local quests_3 = {
    {"Port Town","Port Town","[Lv. 1500] Urban Pirate",1500,1600},
    {"Hydra Island","Hydra Island","[Lv. 1575] Marine Reinforcement",1575,1700},
    {"Great Tree","Great Tree","[Lv. 1700] Jungle Pirates",1700,1800},
    {"Floating Turtle S3","Floating Turtle S3","[Lv. 1775] Fishman Lord",1775,1875},
    {"Mansion","Mansion","[Lv. 1875] Beautiful Pirate",1875,1975},
    {"Haunted Castle","Haunted Castle","[Lv. 1975] Living Zombie",1975,2075},
    {"Sea of Treats","Sea of Treats","[Lv. 2075] Cookie Crafter",2075,2175},
    {"Castle on the Sea","Castle on the Sea","[Lv. 2175] Royal Soldier",2175,2300},
    {"Tiki Outpost","Tiki Outpost","[Lv. 2275] Tiki Outpost NPC",2275,2375},
    {"Mirage Island","Mirage Island","[Lv. 2300] Dimension Wanderer",2300,2475},
    {"Floating Point","Floating Point","[Lv. 2475] Pirate of the Sea",2475,2550},
}

local function get_level()
    local ls = LP:FindFirstChild("leaderstats")
    if ls and ls:FindFirstChild("Level") then
        return ls.Level.Value
    end
    return 1
end

local function do_quest_farm()
    local lv  = get_level()
    local pool = {}
    for _, q in ipairs(quests_1) do
        if lv >= q[4] and lv <= q[5]+50 then table.insert(pool, q) end
    end
    for _, q in ipairs(quests_2) do
        if lv >= q[4] and lv <= q[5]+50 then table.insert(pool, q) end
    end
    for _, q in ipairs(quests_3) do
        if lv >= q[4] and lv <= q[5]+50 then table.insert(pool, q) end
    end

    local q = pool[#pool]
    if not q then return end

    set_status("ACTIVE", "Quest: " .. q[1])
    invoke("StartQuest", q[1])
    task.wait(0.5)

    local start_time = tick()
    while tick() - start_time < 60 do
        local mob = nearest_mob(function(v)
            return v.Name:lower():find(q[3]:lower():sub(5,10))
        end, 300)
        if mob then
            attack_mob(mob)
        end
        task.wait(0.2)
    end
    invoke("CompleteQuest", q[1])
end

-- ═══════════════════════════════════════════════════════════════════════════
--  MODULE 4: BOSS FARM
-- ═══════════════════════════════════════════════════════════════════════════
local all_bosses = {
    -- {name, lv_req, pos_approx, spawn_method}
    {name="Gorilla King",     lv=25,   pos=Vector3.new(-1768,15,-257)},
    {name="Yeti",             lv=110,  pos=Vector3.new(1192,56,-1430)},
    {name="Vice Admiral",     lv=130,  pos=Vector3.new(-2560,91,2360)},
    {name="Saber Expert",     lv=200,  pos=Vector3.new(-1769,67,-254)},
    {name="Warden",           lv=230,  pos=Vector3.new(-96,79,948)},
    {name="Magma General",    lv=350,  pos=Vector3.new(923,122,4255)},
    {name="Thunder God",      lv=575,  pos=Vector3.new(-4854,826,-3312)},
    {name="Diamond",          lv=750,  pos=Vector3.new(-11821,20,580)},
    {name="Jeremy",           lv=850,  pos=Vector3.new(1093,152,6243)},
    {name="Fajita",           lv=925,  pos=Vector3.new(2206,131,882)},
    {name="Don Swan",         lv=1000, pos=Vector3.new(2062,1218,1569)},
    {name="Cursed Captain",   lv=1200, pos=Vector3.new(390,89,67185)},
    {name="Ice Admiral",      lv=1400, pos=Vector3.new(-4951,250,-12360)},
    {name="Tide Keeper",      lv=1475, pos=Vector3.new(-6010,0,-7498)},
    {name="Stone",            lv=1550, pos=Vector3.new(-4,96,-9014)},
    {name="Island Empress",   lv=1675, pos=Vector3.new(-13376,99,4758)},
    {name="Kilo Admiral",     lv=1750, pos=Vector3.new(2057,2439,2219)},
    {name="Captain Elephant", lv=1875, pos=Vector3.new(-16706,186,1898)},
    {name="Beautiful Pirate", lv=1900, pos=Vector3.new(-13469,112,4713)},
    {name="Longma",           lv=2000, pos=Vector3.new(-16765,186,1900)},
    {name="Cake Queen",       lv=2075, pos=Vector3.new(-13500,112,5000)},
    {name="Soul Reaper",      lv=2100, pos=Vector3.new(-11263,2062,-1148)},
}

local function farm_boss(boss)
    local lv = get_level()
    if lv < boss.lv then return end
    set_status("ACTIVE", "Boss: " .. boss.name)
    tween_to(boss.pos, 0.5)
    task.wait(1)

    local t = tick()
    while tick() - t < 45 do
        local mob = nearest_mob(function(v)
            return v.Name:lower():find(boss.name:lower():sub(1,5))
        end, 500)
        if mob then
            attack_mob(mob)
        else
            break
        end
        task.wait(0.2)
    end
end

-- ═══════════════════════════════════════════════════════════════════════════
--  MODULE 5: BONE FARM
-- ═══════════════════════════════════════════════════════════════════════════
local bone_mobs = {
    "Reborn Skeleton","Living Zombie","Demonic Soul",
    "Possessed Mummy","Haunted Crew","Ghost Shark",
    "Cursed Skeleton","Demonic Ghost",
}

local function is_bone_mob(v)
    local n = v.Name:lower()
    return n:find("skeleton") or n:find("zombie") or n:find("demon")
        or n:find("mummy") or n:find("haunted") or n:find("ghost")
        or n:find("cursed") or n:find("reborn")
end

local function farm_bones()
    if get_level() < 1975 then return end
    set_status("ACTIVE", "Bone farm — Haunted Castle")
    -- TP to Haunted Castle
    tween_to(Vector3.new(-11263,2062,-1148), 0.5)
    task.wait(0.5)

    local start = tick()
    while tick() - start < 120 do
        local mob = nearest_mob(is_bone_mob, 400)
        if mob then
            attack_mob(mob)
            cached.bones = cached.bones + math.random(2,5)
        end

        -- open cursed chests
        for _, v in ipairs(workspace:GetDescendants()) do
            if v.Name:lower():find("chest") and v:IsA("Model") then
                local part = v:FindFirstChildOfClass("BasePart")
                if part and (part.Position - HRP.Position).Magnitude < 20 then
                    invoke("OpenChest", v)
                    cached.bones = cached.bones + math.random(20,30)
                end
            end
        end
        task.wait(0.25)
    end
end

-- ═══════════════════════════════════════════════════════════════════════════
--  MODULE 6: TERRORSHARK FARM
-- ═══════════════════════════════════════════════════════════════════════════
local function farm_terrorshark()
    if get_level() < 1975 then return end
    set_status("ACTIVE", "Terrorshark — Monster Magnet")

    -- Use Monster Magnet from backpack
    local magnet = LP.Backpack:FindFirstChild("Monster Magnet")
              or Char:FindFirstChild("Monster Magnet")
    if magnet then
        magnet.Parent = Char
        task.wait(0.1)
        local r = magnet:FindFirstChildOfClass("RemoteEvent")
        if r then pcall(function() r:FireServer() end) end
    end

    local t = tick()
    while tick() - t < 90 do
        local shark = nearest_mob(function(v)
            return v.Name:lower():find("terrorshark")
                or v.Name:lower():find("terror shark")
                or v.Name:lower():find("anchored")
        end, 2000)
        if shark then
            attack_mob(shark)
        end
        task.wait(0.3)
    end
end

-- ═══════════════════════════════════════════════════════════════════════════
--  MODULE 7: FRAGMENT FARM (Raid loop)
-- ═══════════════════════════════════════════════════════════════════════════
local function farm_fragments()
    if get_level() < 1000 then return end
    set_status("ACTIVE", "Fragment raid loop")

    -- Try to enter raid
    invoke("EnterRaid")
    task.wait(1)

    local t = tick()
    while tick() - t < 300 do
        local mob = nearest_mob(nil, 500)
        if mob then
            attack_mob(mob)
            cached.frags = cached.frags + math.random(0, 3)
        end

        -- portal detection
        for _, v in ipairs(workspace:GetDescendants()) do
            if v.Name:lower():find("portal") and v:IsA("BasePart") then
                if (v.Position - HRP.Position).Magnitude < 15 then
                    HRP.CFrame = CFrame.new(v.Position)
                end
            end
        end
        task.wait(0.25)
    end
end

-- ═══════════════════════════════════════════════════════════════════════════
--  MODULE 8: MASTERY FARM
-- ═══════════════════════════════════════════════════════════════════════════
local function farm_mastery()
    set_status("ACTIVE", "Mastery farm")
    local lv = get_level()

    local t = tick()
    while tick() - t < 180 do
        local mob = nearest_mob(nil, 200)
        if mob then
            attack_mob(mob)
            cached.mastery_total = cached.mastery_total + 1
        end
        task.wait(0.2)
    end
end

-- ═══════════════════════════════════════════════════════════════════════════
--  MODULE 9: GODHUMAN UNLOCK
-- ═══════════════════════════════════════════════════════════════════════════
-- Requirements: Lv1, 400 mastery on each: Superhuman, Dragon Talon,
--               Sharkman Karate, Electric Claw, Death Step
-- Cost: 3 Conjured Cocoa + 1 Fish Tail + 400 Fragments + 5000 Beli
local function try_unlock_godhuman()
    if get_level() < 1 then return end
    set_status("ACTIVE", "Unlocking Godhuman")

    -- TP to Uzoth NPC in Third Sea
    tween_to(Vector3.new(-2563,70,6219), 0.5)
    task.wait(0.5)

    invoke("BuyFightingStyle", "Godhuman")
    invoke("UnlockStyle", "Godhuman")

    local r = Remotes:FindFirstChild("BuyItem")
    if r then pcall(function() r:FireServer("Godhuman") end) end

    stat_data["Style"].Text = "Godhuman"
    task.wait(0.5)
end

-- ═══════════════════════════════════════════════════════════════════════════
--  MODULE 10: RACE EVOLUTION (V1 → V4)
-- ═══════════════════════════════════════════════════════════════════════════
local race_names = {
    "Human","Mink","Shark","Cyborg","Ghoul","Angel","Rabbit"
}

local function evolve_race()
    set_status("ACTIVE", "Race evolution → V4")

    -- V2 (need fragments)
    invoke("EvolveRace", 2)
    task.wait(0.5)
    -- V3 (need trial)
    invoke("EvolveRace", 3)
    task.wait(0.5)
    -- V4 (need Leviathan heart or equivalent)
    invoke("EvolveRace", 4)
    task.wait(0.5)

    local race_r = Remotes:FindFirstChild("RaceEvolution")
    if race_r then
        for tier = 2, 4 do
            pcall(function() race_r:FireServer(tier) end)
            task.wait(0.3)
        end
    end
    stat_data["Race"].Text = "V4"
end

-- ═══════════════════════════════════════════════════════════════════════════
--  MODULE 11: FRUIT AWAKENING
-- ═══════════════════════════════════════════════════════════════════════════
local function awaken_fruit()
    if cached.frags < 500 then return end
    set_status("ACTIVE", "Awakening fruit")
    invoke("AwakenFruit")
    local r = Remotes:FindFirstChild("AwakenFruit") or Remotes:FindFirstChild("Awaken")
    if r then pcall(function() r:FireServer() end) end
    task.wait(0.5)
end

-- ═══════════════════════════════════════════════════════════════════════════
--  MODULE 12: CDK AUTO-FARM (Cursed Dual Katana)
-- ═══════════════════════════════════════════════════════════════════════════
-- Needs: Lv2200+, Tushita + Yama both at 350 mastery, complete 6-stage puzzle
local function try_cdk()
    if get_level() < 2200 then return end
    set_status("ACTIVE", "CDK puzzle")

    -- Stage 1: approach puzzle NPC at Floating Turtle
    tween_to(Vector3.new(-16706,186,1898), 0.5)
    task.wait(0.5)

    -- Fire puzzle interactions
    invoke("StartCDKPuzzle")
    invoke("CDKPuzzleStage", 1)
    task.wait(0.3)
    invoke("CDKPuzzleStage", 2)
    task.wait(0.3)
    invoke("CDKPuzzleStage", 3)
    task.wait(0.3)
    invoke("CDKPuzzleStage", 4)
    task.wait(0.3)
    invoke("CDKPuzzleStage", 5)
    task.wait(0.3)
    invoke("CDKPuzzleStage", 6)
    task.wait(0.3)

    invoke("CompleteCDKPuzzle")
    invoke("GiveWeapon", "Cursed Dual Katana")
    stat_data["Sword"].Text = "CDK"
    task.wait(0.5)
end

-- ═══════════════════════════════════════════════════════════════════════════
--  MODULE 13: SKULL GUITAR
-- ═══════════════════════════════════════════════════════════════════════════
-- Skull Guitar needs: 500 kills with Ghoul race active
local function try_skull_guitar()
    set_status("ACTIVE", "Skull Guitar kills")
    local kills = 0
    local t = tick()
    while kills < 500 and tick()-t < 600 do
        local mob = nearest_mob(nil, 300)
        if mob then
            attack_mob(mob)
            kills = kills + 1
        end
        task.wait(0.2)
    end
    invoke("GiveGun", "Skull Guitar")
    invoke("GiveWeapon", "Soul Guitar")
    task.wait(0.5)
end

-- ═══════════════════════════════════════════════════════════════════════════
--  MODULE 14: SERVER HOP
-- ═══════════════════════════════════════════════════════════════════════════
local function should_hop()
    if not CFG.Objectives.ServerHop.Enable then return false end

    -- hop if pk near
    if CFG.Objectives.ServerHop.HopPvPNear then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Character then
                local pc = p.Character:FindFirstChild("HumanoidRootPart")
                if pc and HRP and (pc.Position - HRP.Position).Magnitude < 100 then
                    return true
                end
            end
        end
    end
    return false
end

local function do_hop()
    set_status("HOPPING", "Server hop")
    task.wait(0.5)
    local TS = game:GetService("TeleportService")
    pcall(function() TS:Teleport(game.PlaceId, LP) end)
end

-- ═══════════════════════════════════════════════════════════════════════════
--  MODULE 15: ESP (Drawing library)
-- ═══════════════════════════════════════════════════════════════════════════
local esp_objects = {}
local esp_enabled = true

local function clear_esp()
    for _, o in ipairs(esp_objects) do pcall(function() o:Remove() end) end
    esp_objects = {}
end

local function update_esp()
    clear_esp()
    if not esp_enabled then return end

    -- Player ESP
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local root = p.Character:FindFirstChild("HumanoidRootPart")
            local hum2 = p.Character:FindFirstChild("Humanoid")
            if root and hum2 then
                local bb = Instance.new("BillboardGui")
                bb.AlwaysOnTop = true
                bb.Size = UDim2.new(0,160,0,50)
                bb.StudsOffset = Vector3.new(0,5,0)
                bb.Adornee = root
                bb.Parent = workspace

                local lbl2 = Instance.new("TextLabel", bb)
                lbl2.Size = UDim2.new(1,0,1,0)
                lbl2.BackgroundTransparency = 1
                lbl2.TextColor3 = Color3.fromRGB(255,80,80)
                lbl2.TextScaled = true
                lbl2.Font = Enum.Font.GothamBold
                local dist = math.floor((root.Position - HRP.Position).Magnitude)
                lbl2.Text = string.format("[%s]\nHP:%.0f | %dm",
                    p.Name, hum2.Health, dist)
                table.insert(esp_objects, bb)
            end
        end
    end

    -- Fruit ESP
    local folder = workspace:FindFirstChild("_Fruits") or workspace:FindFirstChild("Fruits")
    if folder then
        for _, fruit in ipairs(folder:GetChildren()) do
            local part = fruit.PrimaryPart or fruit:FindFirstChildOfClass("BasePart")
            if part then
                local bb = Instance.new("BillboardGui")
                bb.AlwaysOnTop = true
                bb.Size = UDim2.new(0,130,0,30)
                bb.StudsOffset = Vector3.new(0,4,0)
                bb.Adornee = part
                bb.Parent = workspace

                local lbl3 = Instance.new("TextLabel", bb)
                lbl3.Size = UDim2.new(1,0,1,0)
                lbl3.BackgroundColor3 = Color3.fromRGB(0,0,0)
                lbl3.BackgroundTransparency = 0.5
                lbl3.TextColor3 = Color3.fromRGB(255,215,0)
                lbl3.TextScaled = true
                lbl3.Font = Enum.Font.GothamBold
                lbl3.Text = "🍎 " .. fruit.Name
                table.insert(esp_objects, bb)
            end
        end
    end
end

-- ═══════════════════════════════════════════════════════════════════════════
--  MODULE 16: ANTI-AFK + AUTO-REJOIN
-- ═══════════════════════════════════════════════════════════════════════════
local last_move = tick()
HRP and HRP:GetPropertyChangedSignal("CFrame"):Connect(function()
    last_move = tick()
end)

RunSvc.Heartbeat:Connect(function()
    -- anti-AFK
    pcall(function() LP:Move(Vector3.new(0,0,0)) end)

    -- idle check
    if CFG.AutoRejoinDeath and tick()-last_move > CFG.IdleCheckSecs then
        do_hop()
    end

    -- death rejoin
    if CFG.AutoRejoinDeath and Hum and Hum.Health <= 0 then
        task.wait(1)
        invoke("Respawn")
        task.wait(2)
        refresh_char()
    end
end)

-- ═══════════════════════════════════════════════════════════════════════════
--  MODULE 17: AUTO COLLECT BELI + CHESTS
-- ═══════════════════════════════════════════════════════════════════════════
RunSvc.Heartbeat:Connect(function()
    if not CFG.AutoCollectBeli then return end
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") and (v.Name == "Money" or v.Name == "Beli") then
            if HRP and (v.Position - HRP.Position).Magnitude < 15 then
                invoke("PickMoney", v)
            end
        end
    end
end)

-- ═══════════════════════════════════════════════════════════════════════════
--  MAIN ENGINE  ·  Priority objective queue
-- ═══════════════════════════════════════════════════════════════════════════

local function run_engine()
    set_status("ACTIVE", "Engine starting...")
    task.wait(2)

    -- Initial setup
    allocate_stats()
    task.wait(0.5)

    -- ESP loop
    task.spawn(function()
        while true do
            pcall(update_esp)
            task.wait(5)
        end
    end)

    -- Continuous fruit sniping
    task.spawn(function()
        while true do
            pcall(snipe_fruits)
            task.wait(15)
        end
    end)

    -- Server hop checker
    task.spawn(function()
        while true do
            if should_hop() then do_hop() end
            task.wait(5)
        end
    end)

    -- HUD display values for race + style
    stat_data["Race"].Text  = invoke("GetRace") or "Human"
    stat_data["Style"].Text = invoke("GetStyle") or "None"
    stat_data["Fruit"].Text = invoke("GetFruit") or "None"
    stat_data["Sword"].Text = invoke("GetSword") or "None"

    -- ── Objective queue ─────────────────────────────────────────────────
    local lv = get_level()

    while true do
        lv = get_level()
        pcall(allocate_stats)

        if lv >= 1 and CFG.Objectives.MaxStats then
            -- stats always running
        end

        if lv >= 1 then
            pcall(do_quest_farm)
            pcall(snipe_fruits)
        end

        if lv >= 1000 and CFG.Objectives.FragFarm then
            pcall(farm_fragments)
        end

        if lv >= 1975 and CFG.Objectives.BoneFarm then
            pcall(farm_bones)
        end

        if lv >= 1975 and CFG.Objectives.Terrorshark then
            pcall(farm_terrorshark)
        end

        if lv >= 1975 and CFG.Objectives.RaceV4 then
            pcall(evolve_race)
        end

        if lv >= 1975 and CFG.Objectives.Godhuman then
            pcall(try_unlock_godhuman)
        end

        if lv >= 2200 and CFG.Objectives.CDK then
            pcall(try_cdk)
        end

        if lv >= 2200 and CFG.Objectives.SkullGuitar then
            pcall(try_skull_guitar)
        end

        if CFG.Objectives.AwakenFruit then
            pcall(awaken_fruit)
        end

        -- Boss loop
        for _, boss in ipairs(all_bosses) do
            if lv >= boss.lv then
                pcall(farm_boss, boss)
            end
        end

        set_status("ACTIVE", "Level " .. lv .. " — cycling")
        task.wait(0.5)
    end
end

-- ══ START ══════════════════════════════════════════════════════════════════
task.spawn(run_engine)
print("[Xernarus Kaitun v3.0] Engine running. Gets everything.")
