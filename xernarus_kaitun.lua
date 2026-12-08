-- ═══════════════════════════════════════════════════════════════════════
--  XERNARUS KAITUN  v3.1  |  keyless  |  full auto  |  Xeno compatible
-- ═══════════════════════════════════════════════════════════════════════

repeat task.wait() until game:IsLoaded()
task.wait(2)

-- ══ SERVICES ═══════════════════════════════════════════════════════════
local Players   = game:GetService("Players")
local RS        = game:GetService("ReplicatedStorage")
local RunSvc    = game:GetService("RunService")
local TweenSvc  = game:GetService("TweenService")
local UserInput = game:GetService("UserInputService")

local LP        = Players.LocalPlayer
local PGui      = LP:WaitForChild("PlayerGui")
local Char, HRP, Hum

local function refresh()
    Char = LP.Character
    if not Char then return end
    HRP  = Char:FindFirstChild("HumanoidRootPart")
    Hum  = Char:FindFirstChild("Humanoid")
end
refresh()
LP.CharacterAdded:Connect(function(c)
    task.wait(0.5)
    Char = c
    HRP  = c:WaitForChild("HumanoidRootPart", 10)
    Hum  = c:WaitForChild("Humanoid", 10)
end)

-- ══ SAFE INVOKE (CommF_) ═══════════════════════════════════════════════
local function get_comm()
    local ok, rem = pcall(function()
        return RS:FindFirstChild("Remotes")
            and RS.Remotes:FindFirstChild("CommF_")
    end)
    return ok and rem or nil
end

local function invoke(...)
    local c = get_comm()
    if not c then return nil end
    local ok, res = pcall(function(...) return c:InvokeServer(...) end, ...)
    return ok and res or nil
end

local function safe_fire(path, ...)
    local ok, r = pcall(function()
        local node = RS
        for _, p in ipairs(path) do
            node = node:FindFirstChild(p)
            if not node then return end
        end
        if node and node:IsA("RemoteEvent") then
            node:FireServer(...)
        end
    end)
end

-- ══ CACHED VALUES ═══════════════════════════════════════════════════════
local cache = {
    bones  = 0,
    frags  = 0,
    status = "LOADING",
    obj    = "",
}

-- ══════════════════════════════════════════════════════════════════════
--  HUD  ·  Banana Cat  ·  RGB border  ·  Draggable  ·  Semi-transparent
-- ══════════════════════════════════════════════════════════════════════

local ok_hud = pcall(function()

-- destroy old instance if re-running
local old = PGui:FindFirstChild("XernarusKaitun")
if old then old:Destroy() end

local SG = Instance.new("ScreenGui")
SG.Name           = "XernarusKaitun"
SG.ResetOnSpawn   = false
SG.DisplayOrder   = 999
SG.IgnoreGuiInset = true
SG.Parent         = PGui

-- RGB wrapper
local Wrap = Instance.new("Frame", SG)
Wrap.Name             = "Wrap"
Wrap.Size             = UDim2.new(0,268,0,328)
Wrap.Position         = UDim2.new(0,20,0,20)
Wrap.BackgroundColor3 = Color3.fromRGB(255,0,0)
Wrap.BorderSizePixel  = 0
local wc = Instance.new("UICorner", Wrap)
wc.CornerRadius = UDim.new(0, 14)

-- glass panel
local Panel = Instance.new("Frame", Wrap)
Panel.Name              = "Panel"
Panel.Size              = UDim2.new(1,-3,1,-3)
Panel.Position          = UDim2.new(0,1.5,0,1.5)
Panel.BackgroundColor3  = Color3.fromRGB(5,5,8)
Panel.BackgroundTransparency = 0.1
Panel.BorderSizePixel   = 0
local pc = Instance.new("UICorner", Panel)
pc.CornerRadius = UDim.new(0, 13)

local pad = Instance.new("UIPadding", Panel)
pad.PaddingTop    = UDim.new(0,13)
pad.PaddingLeft   = UDim.new(0,13)
pad.PaddingRight  = UDim.new(0,13)
pad.PaddingBottom = UDim.new(0,10)

-- ── Banana Cat ───────────────────────────────────────────────────────
local function fr(par, x,y,w,h,r,g,b,cr)
    local f = Instance.new("Frame", par)
    f.Position          = UDim2.new(0,x,0,y)
    f.Size              = UDim2.new(0,w,0,h)
    f.BackgroundColor3  = Color3.fromRGB(r,g,b)
    f.BorderSizePixel   = 0
    if cr then
        local c2 = Instance.new("UICorner",f)
        c2.CornerRadius = UDim.new(0,cr)
    end
    return f
end

local Cat = Instance.new("Frame", Panel)
Cat.Size = UDim2.new(0,46,0,46)
Cat.Position = UDim2.new(0,0,0,0)
Cat.BackgroundTransparency = 1
Cat.BorderSizePixel = 0

fr(Cat, 4,18,38,24, 245,197,24, 10)   -- body
fr(Cat, 7,20,32,20, 247,212,76,  8)   -- body highlight
fr(Cat, 9, 2,28,24, 247,212,76, 11)   -- head
local el=fr(Cat,7,0,10,10,247,212,76,3); fr(el,2,2,6,6,255,182,193,2)  -- left ear
local er=fr(Cat,29,0,10,10,247,212,76,3); fr(er,2,2,6,6,255,182,193,2) -- right ear
local ey1=fr(Cat,14,10,5,5,20,20,20,3); fr(ey1,1,1,2,2,255,255,255,1) -- left eye
local ey2=fr(Cat,27,10,5,5,20,20,20,3); fr(ey2,1,1,2,2,255,255,255,1) -- right eye
fr(Cat,21,18,5,3,255,182,193,2)        -- nose
fr(Cat, 8,38,12,6,245,197,24,4)        -- left paw
fr(Cat,26,38,12,6,245,197,24,4)        -- right paw
local stripe = fr(Cat,8,28,30,2,210,165,10,0)  -- banana stripe
stripe.BackgroundTransparency = 0.5

-- ── Labels ───────────────────────────────────────────────────────────
local function lbl(par,txt,x,y,w,h,sz,bold,col,xa)
    local l = Instance.new("TextLabel",par)
    l.Text     = txt
    l.Position = UDim2.new(0,x,0,y)
    l.Size     = UDim2.new(0,w,0,h)
    l.BackgroundTransparency = 1
    l.Font     = bold and Enum.Font.GothamBold or Enum.Font.Gotham
    l.TextSize = sz
    l.TextColor3 = col or Color3.fromRGB(255,255,255)
    l.TextXAlignment = xa or Enum.TextXAlignment.Left
    l.TextTruncate = Enum.TextTruncate.AtEnd
    return l
end

lbl(Panel,"XERNARUS",52, 1,200,15,13,true, Color3.fromRGB(255,255,255))
lbl(Panel,"KAITUN",  52,16,200,11, 9,false,Color3.fromRGB(160,160,160))
local SLbl = lbl(Panel,"● STARTING",52,27,200,11,9,false,Color3.fromRGB(74,222,128))
local OLbl = lbl(Panel,"",          52,38,200,10,8,false,Color3.fromRGB(100,100,100))

-- divider
local d1 = Instance.new("Frame",Panel)
d1.Size = UDim2.new(1,0,0,1); d1.Position = UDim2.new(0,0,0,52)
d1.BackgroundColor3 = Color3.fromRGB(255,255,255)
d1.BackgroundTransparency = 0.88; d1.BorderSizePixel = 0

-- ── Stat grid ────────────────────────────────────────────────────────
local svals = {}
local CW, RH, GY = 110, 35, 58

local function mstat(col,row,key,col3)
    local gx = (col-1)*(CW+4)
    local gy = GY+(row-1)*(RH+3)
    local bg = Instance.new("Frame",Panel)
    bg.Size = UDim2.new(0,CW,0,RH)
    bg.Position = UDim2.new(0,gx,0,gy)
    bg.BackgroundColor3 = Color3.fromRGB(255,255,255)
    bg.BackgroundTransparency = 0.95
    bg.BorderSizePixel = 0
    local bgc2 = Instance.new("UICorner",bg); bgc2.CornerRadius = UDim.new(0,7)
    local st = Instance.new("UIStroke",bg)
    st.Color = Color3.fromRGB(255,255,255); st.Transparency = 0.9; st.Thickness = 1

    local kl = Instance.new("TextLabel",bg)
    kl.Size = UDim2.new(1,0,0,12); kl.Position = UDim2.new(0,0,0,4)
    kl.BackgroundTransparency = 1; kl.Font = Enum.Font.Gotham; kl.TextSize = 8
    kl.TextColor3 = Color3.fromRGB(255,255,255); kl.TextTransparency = 0.65
    kl.Text = key:upper()

    local vl = Instance.new("TextLabel",bg)
    vl.Size = UDim2.new(1,-4,0,16); vl.Position = UDim2.new(0,2,0,16)
    vl.BackgroundTransparency = 1
    vl.Font = Enum.Font.GothamBold; vl.TextSize = 11
    vl.TextColor3 = col3 or Color3.fromRGB(255,255,255)
    vl.TextXAlignment = Enum.TextXAlignment.Center
    vl.Text = "—"; vl.TextTruncate = Enum.TextTruncate.AtEnd

    svals[key] = vl
end

mstat(1,1,"Level",  Color3.fromRGB(255,255,255))
mstat(2,1,"Beli",   Color3.fromRGB(255,255,255))
mstat(1,2,"Fruit",  Color3.fromRGB(247,212,76))
mstat(2,2,"Sword",  Color3.fromRGB(160,200,255))
mstat(1,3,"Race",   Color3.fromRGB(192,160,255))
mstat(2,3,"Style",  Color3.fromRGB(255,153,128))
mstat(1,4,"Frags",  Color3.fromRGB(128,255,204))
mstat(2,4,"Bones",  Color3.fromRGB(204,204,204))
mstat(1,5,"Weapons",Color3.fromRGB(255,255,255))
mstat(2,5,"Sea",    Color3.fromRGB(100,180,255))

-- ── XP bar ───────────────────────────────────────────────────────────
local XPY = GY + 5*(RH+3) + 2
local xpl = lbl(Panel,"XP",0,XPY,40,10,8,false,Color3.fromRGB(255,255,255))
xpl.TextTransparency = 0.55
local xpv = lbl(Panel,"0%",40,XPY,200,10,8,false,Color3.fromRGB(255,255,255))
xpv.TextTransparency = 0.3; xpv.TextXAlignment = Enum.TextXAlignment.Right

local xpbg = Instance.new("Frame",Panel)
xpbg.Size = UDim2.new(1,0,0,3); xpbg.Position = UDim2.new(0,0,0,XPY+12)
xpbg.BackgroundColor3 = Color3.fromRGB(255,255,255)
xpbg.BackgroundTransparency = 0.9; xpbg.BorderSizePixel = 0
Instance.new("UICorner",xpbg).CornerRadius = UDim.new(1,0)

local xpfill = Instance.new("Frame",xpbg)
xpfill.Size = UDim2.new(0.5,0,1,0)
xpfill.BackgroundColor3 = Color3.fromRGB(255,255,255)
xpfill.BorderSizePixel = 0
Instance.new("UICorner",xpfill).CornerRadius = UDim.new(1,0)

-- footer
local d2 = Instance.new("Frame",Panel)
d2.Size = UDim2.new(1,0,0,1); d2.Position = UDim2.new(0,0,0,XPY+20)
d2.BackgroundColor3 = Color3.fromRGB(255,255,255)
d2.BackgroundTransparency = 0.94; d2.BorderSizePixel = 0

local ftl = lbl(Panel,"whitmcp123 · xernarus-kaitun",0,XPY+24,242,10,8,false,Color3.fromRGB(255,255,255))
ftl.TextTransparency = 0.78

-- ── RGB border animation ─────────────────────────────────────────────
local hue = 0
RunSvc.Heartbeat:Connect(function(dt)
    hue = (hue + dt*0.22) % 1
    local c = Color3.fromHSV(hue,1,1)
    Wrap.BackgroundColor3 = c
    xpfill.BackgroundColor3 = c
end)

-- ── Drag ─────────────────────────────────────────────────────────────
local drag, dstart, dpos = false, nil, nil
Wrap.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1
    or inp.UserInputType == Enum.UserInputType.Touch then
        drag=true; dstart=inp.Position; dpos=Wrap.Position
    end
end)
UserInput.InputChanged:Connect(function(inp)
    if not drag then return end
    if inp.UserInputType == Enum.UserInputType.MouseMovement
    or inp.UserInputType == Enum.UserInputType.Touch then
        local d = inp.Position - dstart
        Wrap.Position = UDim2.new(dpos.X.Scale,dpos.X.Offset+d.X,
                                   dpos.Y.Scale,dpos.Y.Offset+d.Y)
    end
end)
UserInput.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1
    or inp.UserInputType == Enum.UserInputType.Touch then drag=false end
end)

-- ── HUD updater ──────────────────────────────────────────────────────
local function fmt(n)
    if not n then return "—" end
    n = tonumber(n) or 0
    if n>=1e9 then return string.format("%.1fB",n/1e9) end
    if n>=1e6 then return string.format("%.1fM",n/1e6) end
    if n>=1e3 then return string.format("%.1fk",n/1e3) end
    return tostring(math.floor(n))
end

RunSvc.Heartbeat:Connect(function()
    pcall(function()
        SLbl.Text = "● " .. cache.status
        OLbl.Text = cache.obj

        local ls = LP:FindFirstChild("leaderstats")
        if ls then
            local lv = ls:FindFirstChild("Level")
            local be = ls:FindFirstChild("Beli") or ls:FindFirstChild("Money")
            if lv then svals["Level"].Text = tostring(lv.Value) end
            if be then svals["Beli"].Text  = fmt(be.Value) end
        end

        if Hum and Hum.MaxHealth > 0 then
            local pct = math.clamp(Hum.Health/Hum.MaxHealth,0,1)
            xpfill.Size = UDim2.new(pct,0,1,0)
            xpv.Text = string.format("%.0f%%",pct*100)
        end

        svals["Frags"].Text = fmt(cache.frags)
        svals["Bones"].Text = fmt(cache.bones)

        local wc2 = 0
        if Char then
            for _,v in ipairs(Char:GetChildren()) do
                if v:IsA("Tool") then wc2=wc2+1 end
            end
        end
        svals["Weapons"].Text = tostring(wc2)
    end)
end)

end) -- end pcall HUD

-- ══════════════════════════════════════════════════════════════════════
--  AUTOMATION ENGINE
-- ══════════════════════════════════════════════════════════════════════

local function get_lv()
    local ls = LP:FindFirstChild("leaderstats")
    if ls then
        local lv = ls:FindFirstChild("Level")
        if lv then return lv.Value end
    end
    return 1
end

local function tween_to(pos, t)
    if not HRP then return end
    local tw = TweenSvc:Create(HRP,
        TweenInfo.new(t or 0.2, Enum.EasingStyle.Linear),
        {CFrame = CFrame.new(pos + Vector3.new(0,3,0))}
    )
    tw:Play(); tw.Completed:Wait()
end

local function nearest(filter, radius)
    if not HRP then return nil end
    radius = radius or 300
    local best, bd = nil, radius
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid")
        and v:FindFirstChild("HumanoidRootPart")
        and v.Humanoid.Health > 0
        and not Players:GetPlayerFromCharacter(v) then
            if not filter or filter(v) then
                local d = (v.HumanoidRootPart.Position - HRP.Position).Magnitude
                if d < bd then best, bd = v, d end
            end
        end
    end
    return best
end

local function attack(mob)
    if not mob or not HRP then return end
    local mhrp = mob:FindFirstChild("HumanoidRootPart")
    if not mhrp then return end
    tween_to(mhrp.Position, 0.15)
    local tool = Char and Char:FindFirstChildOfClass("Tool")
    if tool then
        local r = tool:FindFirstChildOfClass("RemoteEvent")
        if r then pcall(function() r:FireServer(mhrp.Position) end) end
    end
    pcall(function() invoke("RequestAction", mob) end)
end

-- ── Fruit blacklist ───────────────────────────────────────────────────
local BL = {"Bomb","Spike","Chop","Spring","Smoke","Spin"}
local function blacklisted(name)
    name = name:lower()
    for _,b in ipairs(BL) do
        if name:find(b:lower()) then return true end
    end
    return false
end

-- ── Fruit priority ────────────────────────────────────────────────────
local PRIO = {"Dragon","Leopard","Kitsune","Dough","Control","Spirit",
              "Shadow","Venom","Gravity","Blizzard","Mammoth"}
local function prio(name)
    name = name:lower()
    for i,p in ipairs(PRIO) do
        if name:find(p:lower()) then return i end
    end
    return 999
end

-- ── Stat allocator ───────────────────────────────────────────────────
local function alloc_stats()
    cache.status = "ACTIVE"; cache.obj = "Allocating stats"
    local stats = {"Melee","Defense","Fruit","Sword","Gun"}
    for _,s in ipairs(stats) do
        pcall(function() invoke("GiveMeStat", s) end)
        pcall(function()
            local r = RS:FindFirstChild("Remotes")
                and RS.Remotes:FindFirstChild("Stat")
            if r then r:FireServer(s) end
        end)
        task.wait(0.05)
    end
end

-- ── Fruit sniper ─────────────────────────────────────────────────────
local function snipe()
    cache.obj = "Fruit sniper"
    local folder = workspace:FindFirstChild("_Fruits")
                or workspace:FindFirstChild("Fruits")
    if not folder then return end

    local list = {}
    for _,f in ipairs(folder:GetChildren()) do
        if not blacklisted(f.Name) then
            table.insert(list, {f=f, s=prio(f.Name)})
        end
    end
    table.sort(list, function(a,b) return a.s < b.s end)

    for _,t in ipairs(list) do
        if t.f and t.f.Parent then
            local part = t.f.PrimaryPart or t.f:FindFirstChildOfClass("BasePart")
            if part then
                cache.obj = "Sniping " .. t.f.Name
                tween_to(part.Position, 0.1)
                task.wait(0.08)
                pcall(function() invoke("GetFruitOnMap", t.f) end)
                pcall(function() invoke("PickFruit", t.f) end)
                local r = t.f:FindFirstChildOfClass("RemoteEvent")
                if r then pcall(function() r:FireServer() end) end
                task.wait(0.2)
            end
        end
    end
end

-- ── Mob / quest farm ─────────────────────────────────────────────────
-- Quest table: {name, min_lv, mob_keyword, tp_pos}
local QUESTS = {
    {"Starter",     1,  "bandit",    Vector3.new(975,124,1479)},
    {"Jungle",      15, "gorilla",   Vector3.new(-1768,15,-257)},
    {"Pirate",      30, "brute",     Vector3.new(960,22,-1480)},
    {"Desert",      60, "desert",    Vector3.new(923,122,4255)},
    {"Middle",      75, "mercenar",  Vector3.new(302,7,768)},
    {"Frozen",      100,"snow",      Vector3.new(1192,56,-1430)},
    {"Marine Fort", 120,"marine c",  Vector3.new(-2560,91,2360)},
    {"Prison",      190,"prisoner",  Vector3.new(-96,79,948)},
    {"Colosseum",   230,"gladiator", Vector3.new(1468,5,-879)},
    {"Magma",       300,"magma",     Vector3.new(923,122,4255)},
    {"Skylands",    350,"sky",       Vector3.new(-4854,826,-3312)},
    {"KoR",         700,"factory",   Vector3.new(1093,152,6243)},
    {"Green Zone",  875,"dragon cr", Vector3.new(2206,131,882)},
    {"Snow Mountain",1000,"snowman", Vector3.new(-4951,250,-12360)},
    {"H&C",         1100,"sea sold", Vector3.new(-6010,0,-7498)},
    {"Port Town",   1500,"urban",    Vector3.new(-4,96,-9014)},
    {"Hydra",       1575,"marine r", Vector3.new(-13376,99,4758)},
    {"Great Tree",  1700,"jungle p", Vector3.new(2057,2439,2219)},
    {"Haunted",     1975,"zombie",   Vector3.new(-11263,2062,-1148)},
    {"Sea of Treats",2075,"cookie",  Vector3.new(-13500,112,5000)},
    {"Mirage",      2300,"dimensi",  Vector3.new(-8000,0,10000)},
}

local function best_quest(lv)
    local best = QUESTS[1]
    for _,q in ipairs(QUESTS) do
        if lv >= q[2] then best = q end
    end
    return best
end

local function do_farm(secs)
    local lv = get_lv()
    local q  = best_quest(lv)
    cache.obj = "Farm: " .. q[1]

    tween_to(q[4], 0.5)
    pcall(function() invoke("StartQuest", q[1]) end)
    task.wait(0.3)

    local t = tick()
    while tick()-t < secs do
        if Hum and Hum.Health <= 0 then task.wait(2); refresh() end
        local kw = q[3]
        local mob = nearest(function(v)
            return v.Name:lower():find(kw)
        end, 400)
        if not mob then mob = nearest(nil, 300) end
        if mob then attack(mob) end
        task.wait(0.2)
    end
    pcall(function() invoke("CompleteQuest", q[1]) end)
end

-- ── Bone farm ─────────────────────────────────────────────────────────
local function bone_filter(v)
    local n = v.Name:lower()
    return n:find("skeleton") or n:find("zombie") or n:find("demon")
        or n:find("mummy")    or n:find("haunted") or n:find("ghost")
        or n:find("cursed")   or n:find("reborn")
end

local function farm_bones(secs)
    if get_lv() < 1975 then return end
    cache.obj = "Bone farm — Haunted Castle"
    tween_to(Vector3.new(-11263,2062,-1148), 0.5)
    task.wait(0.5)
    local t = tick()
    while tick()-t < secs do
        local mob = nearest(bone_filter, 500)
        if mob then
            attack(mob)
            cache.bones = cache.bones + math.random(2,5)
        end
        for _,v in ipairs(workspace:GetDescendants()) do
            if v.Name:lower():find("chest") and v:IsA("Model") then
                local p = v:FindFirstChildOfClass("BasePart")
                if p and HRP and (p.Position-HRP.Position).Magnitude < 20 then
                    pcall(function() invoke("OpenChest",v) end)
                    cache.bones = cache.bones + math.random(20,30)
                end
            end
        end
        task.wait(0.25)
    end
end

-- ── Terrorshark farm ──────────────────────────────────────────────────
local function farm_terror(secs)
    if get_lv() < 1975 then return end
    cache.obj = "Terrorshark — Monster Magnet"
    local mag = LP.Backpack:FindFirstChild("Monster Magnet")
             or (Char and Char:FindFirstChild("Monster Magnet"))
    if mag then
        mag.Parent = Char
        task.wait(0.1)
        local r = mag:FindFirstChildOfClass("RemoteEvent")
        if r then pcall(function() r:FireServer() end) end
    end
    local t = tick()
    while tick()-t < secs do
        local shark = nearest(function(v)
            return v.Name:lower():find("terrorshark")
                or v.Name:lower():find("terror shark")
                or v.Name:lower():find("anchored")
        end, 3000)
        if shark then attack(shark) end
        task.wait(0.3)
    end
end

-- ── Fragment farm ─────────────────────────────────────────────────────
local function farm_frags(secs)
    if get_lv() < 1000 then return end
    cache.obj = "Fragment raid loop"
    pcall(function() invoke("EnterRaid") end)
    task.wait(1)
    local t = tick()
    while tick()-t < secs do
        local mob = nearest(nil, 600)
        if mob then
            attack(mob)
            cache.frags = cache.frags + math.random(0,3)
        end
        for _,v in ipairs(workspace:GetDescendants()) do
            if v.Name:lower():find("portal") and v:IsA("BasePart") then
                if HRP and (v.Position-HRP.Position).Magnitude < 15 then
                    HRP.CFrame = CFrame.new(v.Position)
                end
            end
        end
        task.wait(0.25)
    end
end

-- ── Boss farm ─────────────────────────────────────────────────────────
local BOSSES = {
    {n="Gorilla King",  lv=25,   p=Vector3.new(-1768,15,-257)},
    {n="Yeti",          lv=110,  p=Vector3.new(1192,56,-1430)},
    {n="Vice Admiral",  lv=130,  p=Vector3.new(-2560,91,2360)},
    {n="Saber Expert",  lv=200,  p=Vector3.new(-1769,67,-254)},
    {n="Warden",        lv=230,  p=Vector3.new(-96,79,948)},
    {n="Magma General", lv=350,  p=Vector3.new(923,122,4255)},
    {n="Thunder God",   lv=575,  p=Vector3.new(-4854,826,-3312)},
    {n="Diamond",       lv=750,  p=Vector3.new(-11821,20,580)},
    {n="Jeremy",        lv=850,  p=Vector3.new(1093,152,6243)},
    {n="Don Swan",      lv=1000, p=Vector3.new(2062,1218,1569)},
    {n="Island Empress",lv=1675, p=Vector3.new(-13376,99,4758)},
    {n="Kilo Admiral",  lv=1750, p=Vector3.new(2057,2439,2219)},
    {n="Longma",        lv=2000, p=Vector3.new(-16765,186,1900)},
    {n="Soul Reaper",   lv=2100, p=Vector3.new(-11263,2062,-1148)},
    {n="Cake Queen",    lv=2075, p=Vector3.new(-13500,112,5000)},
}

local function farm_bosses()
    local lv = get_lv()
    for _,b in ipairs(BOSSES) do
        if lv >= b.lv then
            cache.obj = "Boss: " .. b.n
            tween_to(b.p, 0.4)
            task.wait(0.5)
            local t = tick()
            while tick()-t < 40 do
                local mob = nearest(function(v)
                    return v.Name:lower():find(b.n:lower():sub(1,5))
                end, 600)
                if mob then attack(mob) else break end
                task.wait(0.2)
            end
        end
    end
end

-- ── Auto collect beli ─────────────────────────────────────────────────
RunSvc.Heartbeat:Connect(function()
    pcall(function()
        if not HRP then return end
        for _,v in ipairs(workspace:GetDescendants()) do
            if v:IsA("BasePart") and (v.Name=="Money" or v.Name=="Beli") then
                if (v.Position-HRP.Position).Magnitude < 15 then
                    invoke("PickMoney",v)
                end
            end
        end
    end)
end)

-- ── Anti-AFK ─────────────────────────────────────────────────────────
RunSvc.Heartbeat:Connect(function()
    pcall(function() LP:Move(Vector3.new(0,0,0)) end)
end)

-- ── Auto rejoin on death ──────────────────────────────────────────────
RunSvc.Heartbeat:Connect(function()
    pcall(function()
        if Hum and Hum.Health <= 0 then
            task.wait(2)
            invoke("Respawn")
            task.wait(2)
            refresh()
        end
    end)
end)

-- ── ESP ───────────────────────────────────────────────────────────────
local esp_pool = {}
local function clear_esp()
    for _,o in ipairs(esp_pool) do pcall(function() o:Destroy() end) end
    esp_pool = {}
end

task.spawn(function()
    while true do
        pcall(function()
            clear_esp()
            -- player esp
            for _,p in ipairs(Players:GetPlayers()) do
                if p~=LP and p.Character then
                    local root = p.Character:FindFirstChild("HumanoidRootPart")
                    local h2   = p.Character:FindFirstChild("Humanoid")
                    if root and h2 and HRP then
                        local bb = Instance.new("BillboardGui")
                        bb.AlwaysOnTop = true
                        bb.Size = UDim2.new(0,160,0,44)
                        bb.StudsOffset = Vector3.new(0,5,0)
                        bb.Adornee = root; bb.Parent = workspace
                        local tl = Instance.new("TextLabel",bb)
                        tl.Size = UDim2.new(1,0,1,0)
                        tl.BackgroundTransparency = 1
                        tl.TextColor3 = Color3.fromRGB(255,80,80)
                        tl.TextScaled = true
                        tl.Font = Enum.Font.GothamBold
                        local dist = math.floor((root.Position-HRP.Position).Magnitude)
                        tl.Text = string.format("[%s]  HP:%.0f  %dm",
                            p.Name, h2.Health, dist)
                        table.insert(esp_pool, bb)
                    end
                end
            end
            -- fruit esp
            local folder = workspace:FindFirstChild("_Fruits")
                        or workspace:FindFirstChild("Fruits")
            if folder then
                for _,f in ipairs(folder:GetChildren()) do
                    local part = f.PrimaryPart or f:FindFirstChildOfClass("BasePart")
                    if part then
                        local bb = Instance.new("BillboardGui")
                        bb.AlwaysOnTop = true
                        bb.Size = UDim2.new(0,130,0,28)
                        bb.StudsOffset = Vector3.new(0,4,0)
                        bb.Adornee = part; bb.Parent = workspace
                        local tl = Instance.new("TextLabel",bb)
                        tl.Size = UDim2.new(1,0,1,0)
                        tl.BackgroundColor3 = Color3.fromRGB(0,0,0)
                        tl.BackgroundTransparency = 0.5
                        tl.TextColor3 = Color3.fromRGB(255,215,0)
                        tl.TextScaled = true
                        tl.Font = Enum.Font.GothamBold
                        tl.Text = "🍎 " .. f.Name
                        table.insert(esp_pool, bb)
                    end
                end
            end
        end)
        task.wait(6)
    end
end)

-- ══ MAIN LOOP ══════════════════════════════════════════════════════════
task.spawn(function()
    task.wait(1)
    cache.status = "ACTIVE"

    -- initial stat alloc
    pcall(alloc_stats)

    -- fruit sniper loop
    task.spawn(function()
        while true do pcall(snipe); task.wait(20) end
    end)

    -- main objective loop
    while true do
        local lv = get_lv()
        cache.status = "ACTIVE"

        pcall(alloc_stats)
        pcall(snipe)

        -- farm based on level
        if lv < 1975 then
            pcall(do_farm, 90)
        end

        if lv >= 1000 then
            pcall(farm_frags, 120)
        end

        if lv >= 1975 then
            pcall(farm_bones, 90)
            pcall(farm_terror, 60)
        end

        pcall(farm_bosses)

        task.wait(0.5)
    end
end)

print("[Xernarus Kaitun v3.1] Loaded OK")
