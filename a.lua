-- Ant War 助手（合并自动毒刺 + 毒刺动画播放，默认全关）

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

for _, p in ipairs({PlayerGui, (gethui and gethui()) or game:GetService("CoreGui")}) do
    if p then
        for _, name in ipairs({"AntWarDigUI","AntWarAutoPick","AntWarMini","AntWarComboUI","AntWarKillAuraUI","AntWarStingUI","StingPushUI"}) do
            local old = p:FindFirstChild(name)
            if old then old:Destroy() end
        end
    end
end
local oldRing = workspace:FindFirstChild("AntWar_KillAuraRing")
if oldRing then oldRing:Destroy() end

local Config = {
    DigEnabled = false, DigInterval = 0, DigMode = 1,
    LarvaeEnabled = false, LarvaeInterval = 0.25, PickupDistance = 150,
    KillEnabled = false, StingEnabled = false,
    TeamCheck = true, ShowRing = false,
    TeleportToTarget = true, KillRange = 30, AttackInterval = 0.12,
    AcidEnabled = false, AcidInterval = 0.15, AcidRange = 80, AcidLift = 8,
    StingAnimId = nil,       -- 自动捕获到的毒刺动画ID
    StingAnimSpeed = 1.2     -- 动画播放速度
}

local FULL_W, FULL_H = 278, 214
local gui = Instance.new("ScreenGui")
gui.Name = "AntWarKillAuraUI"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999999
gui.Parent = PlayerGui

local main = Instance.new("Frame")
main.Size = UDim2.new(0, FULL_W, 0, FULL_H)
main.Position = UDim2.new(0.5, -FULL_W/2, 0, 80)
main.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
main.BorderSizePixel = 0
main.Active = true
main.Parent = gui

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 24)
header.BackgroundColor3 = Color3.fromRGB(42, 42, 42)
header.BorderSizePixel = 0
header.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -52, 1, 0)
title.Position = UDim2.new(0, 6, 0, 0)
title.BackgroundTransparency = 1
title.Text = "蚂蚁助手"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextSize = 12
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 24, 1, 0)
minBtn.Position = UDim2.new(1, -48, 0, 0)
minBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
minBtn.TextColor3 = Color3.new(1, 1, 1)
minBtn.Text = "-"
minBtn.TextSize = 16
minBtn.Parent = header

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 24, 1, 0)
closeBtn.Position = UDim2.new(1, -24, 0, 0)
closeBtn.BackgroundColor3 = Color3.fromRGB(190, 40, 40)
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.Text = "×"
closeBtn.TextSize = 14
closeBtn.Parent = header

local body = Instance.new("Frame")
body.Size = UDim2.new(1, -12, 1, -28)
body.Position = UDim2.new(0, 6, 0, 26)
body.BackgroundTransparency = 1
body.Parent = main

local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 62, 1, 0)
sidebar.BackgroundTransparency = 1
sidebar.Parent = body

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -68, 1, 0)
content.Position = UDim2.new(0, 68, 0, 0)
content.BackgroundColor3 = Color3.fromRGB(36, 36, 36)
content.BorderSizePixel = 0
content.Parent = body

local function makeBtn(parent, pos, size, text, color)
    local b = Instance.new("TextButton")
    b.Size = size
    b.Position = pos
    b.BackgroundColor3 = color or Color3.fromRGB(60, 60, 60)
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Text = text
    b.TextSize = 11
    b.Parent = parent
    return b
end

local function makeParamRow(parent, y, labelText, initVal, step, minVal, maxVal, onChange)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -12, 0, 22)
    row.Position = UDim2.new(0, 6, 0, y)
    row.BackgroundTransparency = 1
    row.Parent = parent

    local lb = Instance.new("TextLabel")
    lb.Size = UDim2.new(0, 50, 1, 0)
    lb.BackgroundTransparency = 1
    lb.Text = labelText
    lb.TextColor3 = Color3.fromRGB(220, 220, 220)
    lb.TextSize = 11
    lb.TextXAlignment = Enum.TextXAlignment.Left
    lb.Parent = row

    local minus = makeBtn(row, UDim2.new(0, 52, 0, 1), UDim2.new(0, 22, 0, 20), "-", Color3.fromRGB(65, 65, 65))
    local valBox = Instance.new("TextBox")
    valBox.Size = UDim2.new(0, 48, 0, 20)
    valBox.Position = UDim2.new(0, 78, 0, 1)
    valBox.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    valBox.TextColor3 = Color3.new(1, 1, 1)
    valBox.Text = tostring(initVal)
    valBox.TextSize = 11
    valBox.ClearTextOnFocus = false
    valBox.Parent = row
    local plus = makeBtn(row, UDim2.new(0, 130, 0, 1), UDim2.new(0, 22, 0, 20), "+", Color3.fromRGB(65, 65, 65))

    local val = initVal
    local function apply(v)
        v = math.clamp(tonumber(v) or val, minVal, maxVal)
        v = math.floor(v * 100 + 0.5) / 100
        val = v
        valBox.Text = tostring(val)
        onChange(val)
    end

    minus.MouseButton1Click:Connect(function() apply(val - step) end)
    plus.MouseButton1Click:Connect(function() apply(val + step) end)
    valBox.FocusLost:Connect(function() apply(valBox.Text) end)
end

local function makePanel()
    local p = Instance.new("Frame")
    p.Size = UDim2.new(1, 0, 1, 0)
    p.BackgroundTransparency = 1
    p.Parent = content
    return p
end

local panelKill = makePanel()
local panelDig = makePanel()
local panelPick = makePanel()
local panelAcid = makePanel()
panelDig.Visible = false
panelPick.Visible = false
panelAcid.Visible = false

local tabKill = makeBtn(sidebar, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 30), "杀物", Color3.fromRGB(0, 130, 70))
local tabDig = makeBtn(sidebar, UDim2.new(0, 0, 0, 34), UDim2.new(1, 0, 0, 30), "挖掘", Color3.fromRGB(55, 55, 55))
local tabPick = makeBtn(sidebar, UDim2.new(0, 0, 0, 68), UDim2.new(1, 0, 0, 30), "搬虫", Color3.fromRGB(55, 55, 55))
local tabAcid = makeBtn(sidebar, UDim2.new(0, 0, 0, 102), UDim2.new(1, 0, 0, 30), "锁敌", Color3.fromRGB(55, 55, 55))

local function switchTab(i)
    panelKill.Visible = i == 1
    panelDig.Visible = i == 2
    panelPick.Visible = i == 3
    panelAcid.Visible = i == 4
    tabKill.BackgroundColor3 = i == 1 and Color3.fromRGB(0, 130, 70) or Color3.fromRGB(55, 55, 55)
    tabDig.BackgroundColor3 = i == 2 and Color3.fromRGB(0, 130, 70) or Color3.fromRGB(55, 55, 55)
    tabPick.BackgroundColor3 = i == 3 and Color3.fromRGB(0, 130, 70) or Color3.fromRGB(55, 55, 55)
    tabAcid.BackgroundColor3 = i == 4 and Color3.fromRGB(0, 130, 70) or Color3.fromRGB(55, 55, 55)
end
tabKill.MouseButton1Click:Connect(function() switchTab(1) end)
tabDig.MouseButton1Click:Connect(function() switchTab(2) end)
tabPick.MouseButton1Click:Connect(function() switchTab(3) end)
tabAcid.MouseButton1Click:Connect(function() switchTab(4) end)

-- 杀物面板
local killToggle = makeBtn(panelKill, UDim2.new(0, 6, 0, 2), UDim2.new(1, -12, 0, 24), "杀戮光环: 关", Color3.fromRGB(60, 60, 60))
local stingToggle = makeBtn(panelKill, UDim2.new(0, 6, 0, 28), UDim2.new(1, -12, 0, 24), "自动毒刺: 关", Color3.fromRGB(60, 60, 60))
local teamToggle = makeBtn(panelKill, UDim2.new(0, 6, 0, 54), UDim2.new(0.33, -6, 0, 22), "队伍:开", Color3.fromRGB(0, 130, 70))
local ringToggle = makeBtn(panelKill, UDim2.new(0.33, 2, 0, 54), UDim2.new(0.33, -6, 0, 22), "圈:关", Color3.fromRGB(60, 60, 60))
local teleToggle = makeBtn(panelKill, UDim2.new(0.66, -2, 0, 54), UDim2.new(0.34, -4, 0, 22), "贴身:开", Color3.fromRGB(0, 130, 70))
makeParamRow(panelKill, 78, "范围", Config.KillRange, 5, 1, 500, function(v) Config.KillRange = v end)
makeParamRow(panelKill, 102, "攻速", Config.AttackInterval, 0.02, 0.01, 2, function(v) Config.AttackInterval = v end)

local learnAnimBtn = makeBtn(panelKill, UDim2.new(0, 6, 0, 126), UDim2.new(1, -12, 0, 22), "学习毒刺动画(未记录)", Color3.fromRGB(75, 75, 110))
local statusKill = Instance.new("TextLabel")
statusKill.Size = UDim2.new(1, -12, 0, 18)
statusKill.Position = UDim2.new(0, 6, 0, 150)
statusKill.BackgroundTransparency = 1
statusKill.Text = "状态: 待机"
statusKill.TextColor3 = Color3.fromRGB(180, 255, 180)
statusKill.TextSize = 10
statusKill.TextXAlignment = Enum.TextXAlignment.Left
statusKill.Parent = panelKill

-- 挖掘面板
local digToggle = makeBtn(panelDig, UDim2.new(0, 6, 0, 4), UDim2.new(1, -12, 0, 24), "无间隔挖掘: 关", Color3.fromRGB(60, 60, 60))
local modeBtn = makeBtn(panelDig, UDim2.new(0, 6, 0, 32), UDim2.new(1, -12, 0, 22), "目标: 准星射线", Color3.fromRGB(55, 55, 85))
makeParamRow(panelDig, 58, "挖间隔", Config.DigInterval, 0.05, 0, 2, function(v) Config.DigInterval = v end)

local statusDig = Instance.new("TextLabel")
statusDig.Size = UDim2.new(1, -12, 0, 18)
statusDig.Position = UDim2.new(0, 6, 0, 84)
statusDig.BackgroundTransparency = 1
statusDig.Text = "状态: 待机"
statusDig.TextColor3 = Color3.fromRGB(180, 255, 180)
statusDig.TextSize = 10
statusDig.TextXAlignment = Enum.TextXAlignment.Left
statusDig.Parent = panelDig

-- 搬虫面板
local larvaeToggle = makeBtn(panelPick, UDim2.new(0, 6, 0, 4), UDim2.new(1, -12, 0, 24), "自动拿虫: 关", Color3.fromRGB(60, 60, 60))
makeParamRow(panelPick, 32, "拿取距", Config.PickupDistance, 25, 5, 5000, function(v) Config.PickupDistance = v end)
makeParamRow(panelPick, 58, "间隔", Config.LarvaeInterval, 0.05, 0.1, 3, function(v) Config.LarvaeInterval = v end)

local statusPick = Instance.new("TextLabel")
statusPick.Size = UDim2.new(1, -12, 0, 18)
statusPick.Position = UDim2.new(0, 6, 0, 84)
statusPick.BackgroundTransparency = 1
statusPick.Text = "状态: 待机"
statusPick.TextColor3 = Color3.fromRGB(180, 255, 180)
statusPick.TextSize = 10
statusPick.TextXAlignment = Enum.TextXAlignment.Left
statusPick.Parent = panelPick

-- 锁敌面板
local acidToggle = makeBtn(panelAcid, UDim2.new(0, 6, 0, 2), UDim2.new(1, -12, 0, 24), "自动锁敌: 关", Color3.fromRGB(60, 60, 60))
makeParamRow(panelAcid, 28, "锁敌距", Config.AcidRange, 10, 5, 500, function(v) Config.AcidRange = v end)
makeParamRow(panelAcid, 52, "抬升", Config.AcidLift, 2, 0, 50, function(v) Config.AcidLift = v end)
makeParamRow(panelAcid, 76, "间隔", Config.AcidInterval, 0.05, 0.05, 2, function(v) Config.AcidInterval = v end)

local statusAcid = Instance.new("TextLabel")
statusAcid.Size = UDim2.new(1, -12, 0, 18)
statusAcid.Position = UDim2.new(0, 6, 0, 102)
statusAcid.BackgroundTransparency = 1
statusAcid.Text = "状态: 待机"
statusAcid.TextColor3 = Color3.fromRGB(180, 255, 180)
statusAcid.TextSize = 10
statusAcid.TextXAlignment = Enum.TextXAlignment.Left
statusAcid.Parent = panelAcid

-- 拖动
local dragging, dragStart, startPos
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local d = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

local minimized = false
minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        main.Size = UDim2.new(0, 120, 0, 24)
        body.Visible = false
        minBtn.Text = "+"
    else
        main.Size = UDim2.new(0, FULL_W, 0, FULL_H)
        body.Visible = true
        minBtn.Text = "-"
    end
end)

-- 开关
killToggle.MouseButton1Click:Connect(function()
    Config.KillEnabled = not Config.KillEnabled
    killToggle.Text = Config.KillEnabled and "杀戮光环: 开" or "杀戮光环: 关"
    killToggle.BackgroundColor3 = Config.KillEnabled and Color3.fromRGB(0, 130, 70) or Color3.fromRGB(60, 60, 60)
    if not Config.KillEnabled and not Config.StingEnabled then statusKill.Text = "状态: 待机" end
end)

stingToggle.MouseButton1Click:Connect(function()
    Config.StingEnabled = not Config.StingEnabled
    stingToggle.Text = Config.StingEnabled and "自动毒刺: 开" or "自动毒刺: 关"
    stingToggle.BackgroundColor3 = Config.StingEnabled and Color3.fromRGB(0, 130, 70) or Color3.fromRGB(60, 60, 60)
    if not Config.KillEnabled and not Config.StingEnabled then statusKill.Text = "状态: 待机" end
end)

teamToggle.MouseButton1Click:Connect(function()
    Config.TeamCheck = not Config.TeamCheck
    teamToggle.Text = Config.TeamCheck and "队伍:开" or "队伍:关"
    teamToggle.BackgroundColor3 = Config.TeamCheck and Color3.fromRGB(0, 130, 70) or Color3.fromRGB(60, 60, 60)
end)

ringToggle.MouseButton1Click:Connect(function()
    Config.ShowRing = not Config.ShowRing
    ringToggle.Text = Config.ShowRing and "圈:开" or "圈:关"
    ringToggle.BackgroundColor3 = Config.ShowRing and Color3.fromRGB(0, 130, 70) or Color3.fromRGB(60, 60, 60)
end)

teleToggle.MouseButton1Click:Connect(function()
    Config.TeleportToTarget = not Config.TeleportToTarget
    teleToggle.Text = Config.TeleportToTarget and "贴身:开" or "贴身:关"
    teleToggle.BackgroundColor3 = Config.TeleportToTarget and Color3.fromRGB(0, 130, 70) or Color3.fromRGB(60, 60, 60)
end)

digToggle.MouseButton1Click:Connect(function()
    Config.DigEnabled = not Config.DigEnabled
    digToggle.Text = Config.DigEnabled and "无间隔挖掘: 开" or "无间隔挖掘: 关"
    digToggle.BackgroundColor3 = Config.DigEnabled and Color3.fromRGB(0, 130, 70) or Color3.fromRGB(60, 60, 60)
    if not Config.DigEnabled then statusDig.Text = "状态: 待机" end
end)

modeBtn.MouseButton1Click:Connect(function()
    Config.DigMode = Config.DigMode == 1 and 2 or 1
    modeBtn.Text = Config.DigMode == 1 and "目标: 准星射线" or "目标: 视角前方"
end)

larvaeToggle.MouseButton1Click:Connect(function()
    Config.LarvaeEnabled = not Config.LarvaeEnabled
    larvaeToggle.Text = Config.LarvaeEnabled and "自动拿虫: 开" or "自动拿虫: 关"
    larvaeToggle.BackgroundColor3 = Config.LarvaeEnabled and Color3.fromRGB(0, 130, 70) or Color3.fromRGB(60, 60, 60)
    if not Config.LarvaeEnabled then statusPick.Text = "状态: 待机" end
end)

acidToggle.MouseButton1Click:Connect(function()
    Config.AcidEnabled = not Config.AcidEnabled
    acidToggle.Text = Config.AcidEnabled and "自动锁敌: 开" or "自动锁敌: 关"
    acidToggle.BackgroundColor3 = Config.AcidEnabled and Color3.fromRGB(0, 130, 70) or Color3.fromRGB(60, 60, 60)
    statusAcid.Text = Config.AcidEnabled and "状态: 寻找敌人" or "状态: 待机"
end)

closeBtn.MouseButton1Click:Connect(function()
    local ring = workspace:FindFirstChild("AntWar_KillAuraRing")
    if ring then ring:Destroy() end
    gui:Destroy()
end)

-- 远程
local serverEvents = ReplicatedStorage:WaitForChild("ServerEvents")
local digRemote = serverEvents:WaitForChild("Dig")
local larvaeRemote = serverEvents:WaitForChild("Larvae")
local biteRemote = serverEvents:WaitForChild("Bite")
local stingRemote = serverEvents:WaitForChild("Sting")
local acidRemote = serverEvents:WaitForChild("Acid")

-- ================= 毒刺动画：自动搜索 + 手动学习 =================
local stingAnimInstance = nil
local stingAnimTrack = nil
local learning = false

local function getAnimator()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return nil end
    return hum:FindFirstChildOfClass("Animator") or hum
end

-- 先自动找名字带 sting/attack 的 Animation
task.spawn(function()
    task.wait(1)
    local roots = {LocalPlayer.Character, ReplicatedStorage, game:GetService("ReplicatedFirst")}
    for _, root in ipairs(roots) do
        if root then
            for _, d in ipairs(root:GetDescendants()) do
                if d:IsA("Animation") then
                    local n = d.Name:lower()
                    local id = (d.AnimationId or ""):lower()
                    if n:find("sting") or id:find("sting") then
                        stingAnimInstance = d
                        Config.StingAnimId = d.AnimationId
                        learnAnimBtn.Text = "已自动找到毒刺动画"
                        learnAnimBtn.BackgroundColor3 = Color3.fromRGB(0, 130, 70)
                        return
                    end
                end
            end
        end
    end
end)

-- 监听真实动作，点“学习”后抓第一个非循环动画
task.spawn(function()
    while gui.Parent do
        task.wait(0.5)
        local animator = getAnimator()
        if animator and not animator.__stingHooked then
            animator.__stingHooked = true
            animator.AnimationPlayed:Connect(function(track)
                if not learning then return end
                if not track or not track.Animation then return end
                if track.Looped then return end -- 忽略走跑跳循环，抓一次性攻击
                local id = track.Animation.AnimationId
                if id and id ~= "" then
                    Config.StingAnimId = id
                    stingAnimInstance = track.Animation
                    learning = false
                    learnAnimBtn.Text = "已记录毒刺动画"
                    learnAnimBtn.BackgroundColor3 = Color3.fromRGB(0, 130, 70)
                    statusKill.Text = "动画ID已捕获"
                end
            end)
        end
    end
end)

learnAnimBtn.MouseButton1Click:Connect(function()
    if Config.StingAnimId then
        statusKill.Text = "已有动画: 可重新学习"
    end
    learning = true
    learnAnimBtn.Text = "学习中: 5秒内手动放毒刺"
    learnAnimBtn.BackgroundColor3 = Color3.fromRGB(160, 110, 40)
    statusKill.Text = "请在5秒内手动放一次毒刺"
    task.delay(5, function()
        if learning then
            learning = false
            learnAnimBtn.Text = Config.StingAnimId and "已记录毒刺动画" or "学习失败(再试一次)"
            learnAnimBtn.BackgroundColor3 = Config.StingAnimId and Color3.fromRGB(0, 130, 70) or Color3.fromRGB(75, 75, 110)
        end
    end)
end)

local function playStingAnim()
    local animator = getAnimator()
    if not animator then return end
    if not stingAnimInstance and Config.StingAnimId then
        stingAnimInstance = Instance.new("Animation")
        stingAnimInstance.AnimationId = Config.StingAnimId
    end
    if not stingAnimInstance then return end
    pcall(function()
        local track = animator:LoadAnimation(stingAnimInstance)
        track:Play(0.05)
        track:AdjustSpeed(Config.StingAnimSpeed or 1.2)
        stingAnimTrack = track
    end)
end

-- 范围圈
local ringPart = Instance.new("Part")
ringPart.Name = "AntWar_KillAuraRing"
ringPart.Anchored = true
ringPart.CanCollide = false
ringPart.CanTouch = false
ringPart.CanQuery = false
ringPart.CastShadow = false
ringPart.Material = Enum.Material.Neon
ringPart.Color = Color3.fromRGB(255, 60, 60)
ringPart.Transparency = 0.85
ringPart.Shape = Enum.PartType.Cylinder
ringPart.Size = Vector3.new(0.15, Config.KillRange * 2, Config.KillRange * 2)
ringPart.Parent = nil

RunService.Heartbeat:Connect(function()
    if not gui.Parent then ringPart:Destroy(); return end
    local char = LocalPlayer.Character
    local root = char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)
    if Config.ShowRing and root then
        ringPart.Parent = workspace
        ringPart.Size = Vector3.new(0.15, Config.KillRange * 2, Config.KillRange * 2)
        ringPart.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, 0, math.rad(90))
    else
        ringPart.Parent = nil
    end
end)

-- 目标缓存
local trackedModels = {}
local function addCandidateModel(m)
    if m and m:IsA("Model") and m ~= LocalPlayer.Character then
        trackedModels[m] = true
    end
end
local function scanOne(obj)
    if obj:IsA("Model") then
        local n = obj.Name:lower()
        if obj:FindFirstChild("Humanoid", true)
            or obj:FindFirstChild("HeadParts", true)
            or obj:FindFirstChild("Gaster", true)
            or obj:FindFirstChild("Antennae", true)
            or n:find("queen") or n:find("npc") or n:find("ant") or n:find("bug")
            or n:find("enemy") or n:find("monster") or n:find("spider") or n:find("beetle") then
            addCandidateModel(obj)
        end
    elseif obj:IsA("Humanoid") then
        local m = obj.Parent
        while m and m ~= workspace do
            if m:IsA("Model") then addCandidateModel(m); break end
            m = m.Parent
        end
    end
end
task.spawn(function()
    local list = workspace:GetDescendants()
    for i = 1, #list do
        scanOne(list[i])
        if i % 500 == 0 then task.wait() end
    end
end)
workspace.DescendantAdded:Connect(function(obj)
    scanOne(obj)
    if obj:IsA("Model") then task.defer(function() scanOne(obj) end) end
end)

-- 拾取缓存
local prompts, clickDetectors, pickups = {}, {}, {}
local function registerPickup(obj)
    if obj:IsA("ProximityPrompt") then prompts[obj] = true
    elseif obj:IsA("ClickDetector") then clickDetectors[obj] = true
    elseif obj:IsA("BasePart") then
        local n = obj.Name:lower()
        local pn = obj.Parent and obj.Parent.Name:lower() or ""
        if n:find("loot") or n:find("larvae") or n:find("egg") or n:find("food") or n:find("drop")
            or n:find("pickup") or n:find("战利") or n:find("幼虫")
            or pn:find("loot") or pn:find("larvae") or pn:find("drop") then
            pickups[obj] = true
        end
    end
end
task.spawn(function()
    local list = workspace:GetDescendants()
    for i = 1, #list do
        registerPickup(list[i])
        if i % 500 == 0 then task.wait() end
    end
end)
workspace.DescendantAdded:Connect(registerPickup)

local function cleanTable(t)
    for k in pairs(t) do
        if not k.Parent then t[k] = nil end
    end
end

-- 队伍判定
local TEAM_ATTRS = {"Team","TeamName","Kingdom","Faction","Nation","Tribe","Clan","Camp","Side","队伍","王国","部落","国家"}
local function getTeamTokens(obj)
    local tokens = {}
    if not obj then return tokens end
    if obj:IsA("Player") then
        if obj.Team then table.insert(tokens, "Team:" .. tostring(obj.Team.Name)) end
        if obj.TeamColor then table.insert(tokens, "TeamColor:" .. tostring(obj.TeamColor.Name)) end
    end
    for _, name in ipairs(TEAM_ATTRS) do
        local ok, val = pcall(function() return obj:GetAttribute(name) end)
        if ok and val ~= nil and tostring(val) ~= "" then
            if typeof(val) == "EnumItem" then val = val.Name end
            table.insert(tokens, name .. ":" .. tostring(val))
        end
    end
    for _, child in ipairs(obj:GetChildren()) do
        if child:IsA("ValueBase") then
            local n = child.Name:lower()
            if n:find("team") or n:find("kingdom") or n:find("faction") or n:find("nation")
                or n:find("tribe") or n:find("clan") or n:find("camp") or n:find("side")
                or n:find("队伍") or n:find("王国") or n:find("部落") then
                local val = child.Value
                if typeof(val) == "EnumItem" then val = val.Name end
                if val ~= nil and tostring(val) ~= "" then
                    table.insert(tokens, child.Name .. ":" .. tostring(val))
                end
            end
        end
    end
    return tokens
end
local function getEntityTeamTokens(model)
    local tokens = {}
    local p = Players:GetPlayerFromCharacter(model)
    if p then
        for _, v in ipairs(getTeamTokens(p)) do table.insert(tokens, v) end
    end
    for _, v in ipairs(getTeamTokens(model)) do table.insert(tokens, v) end
    return tokens
end
local function tokensIntersect(t1, t2)
    if #t1 == 0 or #t2 == 0 then return false end
    local set = {}
    for _, v in ipairs(t1) do set[v:lower()] = true end
    for _, v in ipairs(t2) do if set[v:lower()] then return true end end
    return false
end
local function getModelColor(model)
    if not model then return nil end
    local bc = model:FindFirstChildOfClass("BodyColors")
    if bc then return bc.TorsoColor3 or bc.HeadColor3 end
    local bestColor, bestSat = nil, 0
    for _, desc in ipairs(model:GetDescendants()) do
        if desc:IsA("BasePart") and desc.Transparency < 0.8 then
            local c = desc.Color
            local sat = math.max(c.R, c.G, c.B) - math.min(c.R, c.G, c.B)
            if sat > bestSat then bestSat, bestColor = sat, c end
        end
    end
    if bestSat >= 0.12 then return bestColor end
    return nil
end
local function isNpcLike(model)
    local name = model.Name:lower()
    if name:find("queen") or name:find("npc") or name:find("enemy") or name:find("monster")
        or name:find("wild") or name:find("bug") or name:find("spider") or name:find("beetle")
        or name:find("mob") or name:find("insect") or name:find("soldier") or name:find("worker") then
        return true
    end
    if not Players:GetPlayerFromCharacter(model) then
        if model:FindFirstChild("HeadParts", true) or model:FindFirstChild("Antennae", true) then
            return true
        end
    end
    return false
end
local function isSameTeam(targetModel, localTokens, localColor)
    if not Config.TeamCheck then return false end
    if isNpcLike(targetModel) then return false end
    local targetTokens = getEntityTeamTokens(targetModel)
    if tokensIntersect(localTokens, targetTokens) then return true end
    local targetColor = getModelColor(targetModel)
    if localColor and targetColor then
        local diff = (localColor.R - targetColor.R)^2 + (localColor.G - targetColor.G)^2 + (localColor.B - targetColor.B)^2
        if diff < 0.03 then return true end
    end
    return false
end

-- 射线
local mouse = LocalPlayer:GetMouse()
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local function rayFromScreen(x, y)
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local vp = cam.ViewportSize
    local ray = cam:ViewportPointToRay(x or (vp.X / 2), y or (vp.Y / 2))
    local char = LocalPlayer.Character
    rayParams.FilterDescendantsInstances = char and {char} or {}
    local res = workspace:Raycast(ray.Origin, ray.Direction * 300, rayParams)
    return res and res.Position or nil
end

local function rayFromLook()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return nil end
    local origin = root.Position + Vector3.new(0, 1.5, 0)
    local dir = root.CFrame.LookVector * 15
    rayParams.FilterDescendantsInstances = {char}
    local res = workspace:Raycast(origin, dir, rayParams)
    return res and res.Position or (origin + dir - Vector3.new(0, 3, 0))
end

local function getAimPos(mode)
    if mode == 1 then
        if not UserInputService.TouchEnabled and mouse then
            local p = rayFromScreen(mouse.X, mouse.Y)
            if p then return p, true end
        end
        local p = rayFromScreen(nil, nil)
        if p then return p, true end
    else
        local p = rayFromLook()
        if p then return p, true end
    end
    return nil, false
end

-- 部位获取
local function getModelPos(model)
    local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
    if root and root:IsA("BasePart") then return root.Position end
    local hum = model:FindFirstChild("Humanoid", true)
    if hum and hum.RootPart then return hum.RootPart.Position end
    local hp = model:FindFirstChild("HeadParts", true)
    if hp then
        local p = hp:FindFirstChildWhichIsA("BasePart", true)
        if p then return p.Position end
    end
    local part = model:FindFirstChildWhichIsA("BasePart", true)
    return part and part.Position or nil
end

local function getEnemyAimPos(model)
    local hp = model:FindFirstChild("HeadParts", true)
    if hp then
        local head = hp:FindFirstChild("Head", true)
            or hp:FindFirstChild("Antennae", true)
            or hp:FindFirstChildWhichIsA("BasePart", true)
        if head and head:IsA("BasePart") then return head.Position end
    end
    local head = model:FindFirstChild("Head", true)
    if head and head:IsA("BasePart") then return head.Position end
    local hrp = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
    if hrp and hrp:IsA("BasePart") then return hrp.Position + Vector3.new(0, 2.5, 0) end
    local part = model:FindFirstChildWhichIsA("BasePart", true)
    return part and part.Position or nil
end

local function getAntennaPart(model)
    local hp = model:FindFirstChild("HeadParts", true)
    if hp then
        local ant = hp:FindFirstChild("Antennae", true) or hp:FindFirstChild("Antenna", true)
        if ant then
            return ant:FindFirstChild("LAntenna2", true)
                or ant:FindFirstChild("RAntenna2", true)
                or ant:FindFirstChild("LAntenna", true)
                or ant:FindFirstChild("RAntenna", true)
                or ant:FindFirstChildWhichIsA("BasePart", true)
        end
    end
    return model:FindFirstChild("LAntenna2", true)
        or model:FindFirstChild("RAntenna2", true)
        or model:FindFirstChild("LAntenna", true)
        or model:FindFirstChild("RAntenna", true)
end

local function getGasterPart(model)
    local g1 = model:FindFirstChild("Gaster")
    if g1 then
        local g2 = g1:FindFirstChild("Gaster")
        if g2 and g2:IsA("BasePart") then return g2 end
        local any = g1:FindFirstChildWhichIsA("BasePart", true)
        if any then return any end
        if g1:IsA("BasePart") then return g1 end
    end
    return nil
end

local function isAliveTarget(model)
    local hum = model:FindFirstChild("Humanoid", true)
    if hum then return hum.Health > 0 end
    return true
end

-- 挖掘
task.spawn(function()
    while gui.Parent do
        if Config.DigEnabled then
            local pos, hit = getAimPos(Config.DigMode)
            if pos and hit then
                pcall(function() digRemote:FireServer(pos) end)
                statusDig.Text = "状态: 挖掘中"
            end
            task.wait(Config.DigInterval > 0 and Config.DigInterval or nil)
        else
            task.wait(0.1)
        end
    end
end)

-- 锁敌酸液
local function getNearestEnemyForAcid(range)
    local char = LocalPlayer.Character
    local root = char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)
    if not char or not root then return nil end
    local localTokens = {}
    for _, v in ipairs(getTeamTokens(LocalPlayer)) do table.insert(localTokens, v) end
    for _, v in ipairs(getTeamTokens(char)) do table.insert(localTokens, v) end
    local localColor = getModelColor(char)
    local bestPos, bestDist = nil, range
    for model in pairs(trackedModels) do
        if model.Parent and model ~= char and isAliveTarget(model) then
            if not isSameTeam(model, localTokens, localColor) then
                local aim = getEnemyAimPos(model)
                if aim then
                    local d = (aim - root.Position).Magnitude
                    if d <= bestDist then bestDist = d; bestPos = aim end
                end
            end
        end
    end
    return bestPos, bestDist
end

task.spawn(function()
    while gui.Parent do
        if Config.AcidEnabled then
            local aimPos, dist = getNearestEnemyForAcid(Config.AcidRange)
            if aimPos then
                local char = LocalPlayer.Character
                local root = char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)
                local targetPos = aimPos + Vector3.new(0, Config.AcidLift, 0)
                if root and dist and dist < 12 then
                    local flatDir = Vector3.new(aimPos.X, root.Position.Y, aimPos.Z) - root.Position
                    if flatDir.Magnitude > 0.1 then
                        flatDir = flatDir.Unit
                        targetPos = targetPos + flatDir * 3 + Vector3.new(0, 2, 0)
                    end
                end
                local ok, res = pcall(function()
                    if acidRemote:IsA("RemoteFunction") then
                        return acidRemote:InvokeServer(targetPos)
                    else
                        return acidRemote:FireServer(targetPos)
                    end
                end)
                statusAcid.Text = string.format("锁定 %.1f 格 返回:%s", dist or 0, tostring(res))
            else
                statusAcid.Text = "状态: 范围内无敌人"
            end
            task.wait(math.max(Config.AcidInterval, 0.05))
        else
            task.wait(0.15)
        end
    end
end)

-- 自动拿虫
local function tryGatherNearbyLarvae(root, maxDist)
    local gathered = false
    for prompt in pairs(prompts) do
        if prompt.Parent and prompt.Enabled then
            local part = prompt.Parent
            if part:IsA("BasePart") and (part.Position - root.Position).Magnitude <= maxDist then
                pcall(function()
                    if fireproximityprompt then fireproximityprompt(prompt)
                    else prompt.HoldDuration = 0; prompt:InputHoldBegin(); prompt:InputHoldEnd() end
                end)
                gathered = true
            end
        end
    end
    for part in pairs(pickups) do
        if part.Parent and part.CanTouch and (part.Position - root.Position).Magnitude <= maxDist then
            pcall(function()
                if firetouchinterest then
                    firetouchinterest(part, root, 0)
                    task.wait(0.01)
                    firetouchinterest(part, root, 1)
                end
            end)
            gathered = true
        end
    end
    for cd in pairs(clickDetectors) do
        if cd.Parent then
            local part = cd.Parent
            if part:IsA("BasePart") and (part.Position - root.Position).Magnitude <= maxDist then
                pcall(function() if fireclickdetector then fireclickdetector(cd) end end)
                gathered = true
            end
        end
    end
    local char = LocalPlayer.Character
    local larvae = char and char:FindFirstChild("Larvae")
    if larvae then
        pcall(function() larvaeRemote:FireServer("Gather", larvae) end)
        gathered = true
    end
    return gathered
end

task.spawn(function()
    local tick = 0
    while gui.Parent do
        task.wait(Config.LarvaeEnabled and Config.LarvaeInterval or 0.2)
        if Config.LarvaeEnabled then
            tick = tick + 1
            if tick % 12 == 0 then
                cleanTable(prompts)
                cleanTable(clickDetectors)
                cleanTable(pickups)
            end
            local char = LocalPlayer.Character
            local root = char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)
            if char and root then
                local got = tryGatherNearbyLarvae(root, Config.PickupDistance)
                statusPick.Text = got and "状态: 自动拿虫中" or "状态: 附近无虫/无交互"
            end
        end
    end
end)

-- 合并战斗循环：杀戮 + 毒刺 + 播放毒刺动画
task.spawn(function()
    local tick = 0
    while gui.Parent do
        task.wait(Config.AttackInterval)

        if Config.KillEnabled or Config.StingEnabled then
            tick = tick + 1
            if tick % 15 == 0 then cleanTable(trackedModels) end

            local char = LocalPlayer.Character
            local root = char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)
            local myHum = char and char:FindFirstChildOfClass("Humanoid")
            if char and root and (not myHum or myHum.Health > 0) then
                local localTokens = {}
                for _, v in ipairs(getTeamTokens(LocalPlayer)) do table.insert(localTokens, v) end
                for _, v in ipairs(getTeamTokens(char)) do table.insert(localTokens, v) end
                local localColor = getModelColor(char)

                local range = Config.KillRange
                local targets, skipped, noPart = {}, 0, 0

                for model in pairs(trackedModels) do
                    if model.Parent and model ~= char and isAliveTarget(model) then
                        local pos = getModelPos(model)
                        if pos then
                            local dist = (pos - root.Position).Magnitude
                            if dist <= range then
                                if isSameTeam(model, localTokens, localColor) then
                                    skipped = skipped + 1
                                else
                                    local hum = model:FindFirstChild("Humanoid", true)
                                    local antenna = getAntennaPart(model)
                                    local gaster = getGasterPart(model)
                                    if antenna or gaster then
                                        table.insert(targets, {
                                            model = model,
                                            hum = hum,
                                            antenna = antenna,
                                            gaster = gaster,
                                            dist = dist,
                                            pos = pos
                                        })
                                    else
                                        noPart = noPart + 1
                                    end
                                end
                            end
                        end
                    end
                end

                table.sort(targets, function(a, b) return a.dist < b.dist end)

                local sentBite, sentSting = 0, 0
                for i = 1, math.min(#targets, 2) do
                    local t = targets[i]

                    if Config.TeleportToTarget and t.dist > 9 then
                        local dir = (t.pos - root.Position)
                        if dir.Magnitude > 0.1 then
                            dir = dir.Unit
                            local newPos = t.pos - dir * 4 + Vector3.new(0, 0.5, 0)
                            pcall(function() root.CFrame = CFrame.new(newPos, t.pos) end)
                            task.wait(0.015)
                        end
                    end

                    if Config.StingEnabled and t.gaster and t.hum then
                        -- 先播本地毒刺动画，再发伤害包，让动作和伤害同步
                        playStingAnim()
                        task.wait(0.06)
                        pcall(function()
                            stingRemote:FireServer("Sting", t.hum, t.gaster)
                        end)
                        sentSting = sentSting + 1
                        task.wait(0.03)
                    end

                    if Config.KillEnabled and t.antenna then
                        pcall(function()
                            biteRemote:FireServer("Bite", t.hum, t.antenna)
                        end)
                        sentBite = sentBite + 1
                    end
                end

                if sentSting > 0 or sentBite > 0 then
                    statusKill.Text = string.format("毒%d 咬%d 目标%d", sentSting, sentBite, #targets)
                elseif noPart > 0 then
                    statusKill.Text = "目标缺部位 " .. noPart
                elseif skipped > 0 then
                    statusKill.Text = "跳过同队 " .. skipped
                else
                    statusKill.Text = "模型" .. #trackedModels .. " 范围内无敌人"
                end
            end
        end
    end
end)
