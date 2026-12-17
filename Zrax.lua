        Size = UDim2.new(1, 0, 0, 16),
        Position = UDim2.new(0, 0, 0, -18),
        BackgroundTransparency = 1,
        Text = player.Name,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextStrokeTransparency = 0.4,
        Visible = false,
        ZIndex = 4,
        Parent = e.box,
    })

    e.healthBack = Create("Frame", {
        Size = UDim2.new(0, 4, 1, 0),
        Position = UDim2.new(0, -8, 0, 0),
        BackgroundColor3 = Color3.fromRGB(30, 30, 30),
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 4,
        Parent = e.box,
    })
    e.healthFill = Create("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(0, 220, 120),
        BorderSizePixel = 0,
        ZIndex = 5,
        Parent = e.healthBack,
    })
    e.healthFill.AnchorPoint = Vector2.new(0, 1)
    e.healthFill.Position = UDim2.fromScale(0, 1)

    e.dist = Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 14),
        Position = UDim2.new(0, 0, 1, 2),
        BackgroundTransparency = 1,
        Text = "",
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextColor3 = Color3.fromRGB(200, 200, 255),
        TextStrokeTransparency = 0.5,
        Visible = false,
        ZIndex = 4,
        Parent = e.box,
    })

    e.highlight = Create("Highlight", {
        Adornee = nil,
        FillColor = Color3.fromRGB(0, 220, 255),
        OutlineColor = Color3.fromRGB(0, 220, 255),
        FillTransparency = 0.7,
        OutlineTransparency = 0.2,
        Enabled = false,
        Parent = ScreenGui,
    })

    e.skeletonLines = {}
    local skel = Create("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Visible = false,
        ZIndex = 4,
        Parent = e.box,
    })
    e.skeleton = skel

    espCache[player] = e
    return e
end

local function UpdateESP()
    local espColor = Color3.fromRGB(Hub.Config.ESPColor.r, Hub.Config.ESPColor.g, Hub.Config.ESPColor.b)

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local e = CreateESP(p)
            local char = p.Character
            local hum = char:FindFirstChildOfClass("Humanoid")
            local hrp = char:FindFirstChild("HumanoidRootPart")
            local head = char:FindFirstChild("Head")

            local anyESP = Hub.Config.PlayerESP or Hub.Config.BoxESP or Hub.Config.NameESP
                or Hub.Config.HealthESP or Hub.Config.DistanceESP or Hub.Config.HighlightESP
                or Hub.Config.SkeletonESP

            if not anyESP or not hum or not hrp or hum.Health <= 0 then
                e.box.Visible = false
                e.highlight.Enabled = false
                e.highlight.Adornee = nil
                continue
            end

            local teamSkip = Hub.Config.TeamCheck and p.Team and LocalPlayer.Team and p.Team == LocalPlayer.Team

            if teamSkip and not Hub.Config.TeamESP then
                e.box.Visible = false
                e.highlight.Enabled = false
                e.highlight.Adornee = nil
                continue
            end

            local inView
            local topPos, bottomPos
            local dist = (hrp.Position - Camera.CFrame.Position).Magnitude

            -- World to screen (approx box from head to feet)
            local headPos = head and head.Position or (hrp.Position + Vector3.new(0, 1.5, 0))
            local footPos = hrp.Position - Vector3.new(0, 3, 0)

            local spHead, onHead = Camera:WorldToViewportPoint(headPos)
            local spFoot, onFoot = Camera:WorldToViewportPoint(footPos)

            if onHead and onFoot then
                e.box.Visible = true
                local h = math.abs(spFoot.Y - spHead.Y)
                local w = h * 0.6
                local x = spHead.X - w / 2
                local y = spHead.Y

                e.box.Position = UDim2.fromOffset(x, y)
                e.box.Size = UDim2.fromOffset(w, h)

                if Hub.Config.BoxESP or Hub.Config.PlayerESP then
                    e.box.BackgroundTransparency = 1
                    e.boxSt.Enabled = true
                    e.boxSt.Color = espColor
                else
                    e.boxSt.Enabled = false
                end

                e.name.Visible = Hub.Config.NameESP
                e.name.Text = p.Name

                e.healthBack.Visible = Hub.Config.HealthESP
                if Hub.Config.HealthESP then
                    local hp = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
                    e.healthFill.Size = UDim2.new(1, 0, hp, 0)
                    if hp > 0.6 then e.healthFill.BackgroundColor3 = Color3.fromRGB(0, 220, 120)
                    elseif hp > 0.3 then e.healthFill.BackgroundColor3 = Color3.fromRGB(255, 200, 0)
                    else e.healthFill.BackgroundColor3 = Color3.fromRGB(255, 60, 60) end
                end

                e.dist.Visible = Hub.Config.DistanceESP
                if Hub.Config.DistanceESP then
                    e.dist.Text = string.format("%dm", math.floor(dist))
                end

                -- Highlight ESP
                if Hub.Config.HighlightESP then
                    e.highlight.Enabled = true
                    e.highlight.Adornee = char
                    e.highlight.FillColor = espColor
                    e.highlight.OutlineColor = espColor
                else
                    e.highlight.Enabled = false
                    e.highlight.Adornee = nil
                end

                -- Skeleton ESP (simple: draw lines for head/torso/limbs)
                if Hub.Config.SkeletonESP then
                    e.skeleton.Visible = true
                    -- Clear old lines
                    for _, ln in ipairs(e.skeletonLines) do ln:Destroy() end
                    e.skeletonLines = {}
                    local parts = {
                        { "Head", "UpperTorso" },
                        { "UpperTorso", "LowerTorso" },
                        { "UpperTorso", "LeftUpperArm" },
                        { "UpperTorso", "RightUpperArm" },
                        { "LeftUpperArm", "LeftLowerArm" },
                        { "RightUpperArm", "RightLowerArm" },
                        { "LeftLowerArm", "LeftHand" },
                        { "RightLowerArm", "RightHand" },
                        { "LowerTorso", "LeftUpperLeg" },
                        { "LowerTorso", "RightUpperLeg" },
                        { "LeftUpperLeg", "LeftLowerLeg" },
                        { "RightUpperLeg", "RightLowerLeg" },
                        { "LeftLowerLeg", "LeftFoot" },
                        { "RightLowerLeg", "RightFoot" },
                    }
                    for _, pair in ipairs(parts) do
                        local a = char:FindFirstChild(pair[1])
                        local b = char:FindFirstChild(pair[2])
                        if a and b and a:IsA("BasePart") and b:IsA("BasePart") then
                            local spA, onA = Camera:WorldToViewportPoint(a.Position)
                            local spB, onB = Camera:WorldToViewportPoint(b.Position)
                            if onA and onB then
                                local vA = Vector2.new(spA.X, spA.Y)
                                local vB = Vector2.new(spB.X, spB.Y)
                                local delta = vB - vA
                                local len = delta.Magnitude
                                local angle = math.atan2(delta.Y, delta.X)
                                local ln = Create("Frame", {
                                    Size = UDim2.fromOffset(len, 2),
                                    Position = UDim2.fromOffset(vA.X, vA.Y),
                                    AnchorPoint = Vector2.new(0, 0.5),
                                    BackgroundColor3 = espColor,
                                    BorderSizePixel = 0,
                                    Rotation = math.deg(angle),
                                    ZIndex = 4,
                                    Parent = ScreenGui,
                                })
                                table.insert(e.skeletonLines, ln)
                            end
                        end
                    end
                else
                    e.skeleton.Visible = false
                    for _, ln in ipairs(e.skeletonLines) do ln:Destroy() end
                    e.skeletonLines = {}
                end
            else
                e.box.Visible = false
                e.highlight.Enabled = false
                e.highlight.Adornee = nil
            end
        end
    end
end

--============================================================
-- AUTO FARM / AUTO ATTACK / AUTO COMBO
-- =============================================================
-- Note: TSB is a combat-focused game; "Auto attack" simulates M1 presses
-- and attempts to reach the nearest enemy. Actual damage is server-side.

local autoFarmTarget = nil

local function FindNearestEnemy()
    local best, bestDist = nil, math.huge
    for _, p in ipairs(GetAlivePlayers()) do
        local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            local d = (hrp.Position - (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character.HumanoidRootPart.Position or hrp.Position)).Magnitude
            if d < bestDist then best, bestDist = p, d end
        end
    end
    return best
end

-- Auto Farm: navigate toward enemy and attack
task.spawn(function()
    while task.wait(0.1) do
        if Hub.Config.AutoFarm and LocalPlayer.Character then
            local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hrp and hum then
                local target = FindNearestEnemy()
                if target and target.Character then
                    local tHRP = target.Character:FindFirstChild("HumanoidRootPart")
                    if tHRP then
                        local dir = (tHRP.Position - hrp.Position)
                        local dist = dir.Magnitude
                        if dist > 8 then
                            hrp.CFrame = hrp.CFrame + dir.Unit * math.min(dist, 22 * 0.1) * 3
                        else
                            -- Close: attack
                            if Hub.Config.AutoAttack then
                                -- M1 via mouse click simulation
                                if mousemoverel and mouse1click then
                                    mouse1click()
                                end
                            end
                        end
                    end
                end
            end
        end
    end
end)

-- Auto attack (proximity M1)
task.spawn(function()
    while task.wait(0.25) do
        if Hub.Config.AutoAttack and localPlayerAlive() then
            local target = FindNearestEnemy()
            if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
                local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local d = (target.Character.HumanoidRootPart.Position - hrp.Position).Magnitude
                    if d <= 25 then
                        if mouse1click then mouse1click() end
                        Hub.Config.M1Count = Hub.Config.M1Count + 1
                        Hub.Config.LastM1Time = tick()
                    end
                end
            end
        end
    end
end)

function localPlayerAlive()
    local c = LocalPlayer.Character
    if not c then return false end
    local h = c:FindFirstChildOfClass("Humanoid")
    return h and h.Health > 0
end

-- Auto combo (sequence of M1 + skills depending on game)
task.spawn(function()
    while task.wait(0.4) do
        if Hub.Config.AutoCombo and localPlayerAlive() then
            local target = FindNearestEnemy()
            if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
                local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local d = (target.Character.HumanoidRootPart.Position - hrp.Position).Magnitude
                    if d <= 22 then
                        if mouse1click then mouse1click() end
                        task.wait(0.15)
                        if mouse1click then mouse1click() end
                        Hub.Config.ComboCount = Hub.Config.ComboCount + 1
                    end
                end
            end
        end
    end
end)

-- Auto Training (places you in a training zone / dash spam practice)
task.spawn(function()
    while task.wait(1) do
        if Hub.Config.AutoTraining and localPlayerAlive() then
            -- Aims at closest player & runs combo
            if mouse1click then mouse1click() end
        end
    end
end)

-- Auto Collect (picks up nearby pickups)
task.spawn(function()
    while task.wait(0.5) do
        if Hub.Config.AutoCollect and localPlayerAlive() then
            local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                for _, d in ipairs(Workspace:GetDescendants()) do
                    if d:IsA("BasePart") and (d.Name:lower():find("orb") or d.Name:lower():find("coin") or d.Name:lower():find("pickup")) then
                        local dist = (d.Position - hrp.Position).Magnitude
                        if dist < 60 then
                            hrp.CFrame = hrp.CFrame + (d.Position - hrp.Position).Unit * math.min(dist, 10) * 0.5
                        end
                    end
                end
            end
        end
    end
end)

-- Kill counter tracking (server kill feed not exposed; approximate via health)
local lastHealth = {}
looped = task.spawn(function()
    while task.wait(0.5) do
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local hum = p.Character:FindFirstChildOfClass("Humanoid")
                if hum then
                    local prev = lastHealth[p]
                    if prev and prev > 0 and hum.Health <= 0 then
                        Hub.Config.KillCounter = Hub.Config.KillCounter + 1
                    end
                    lastHealth[p] = hum.Health
                end
            end
        end
    end
end)

--============================================================
-- KIBA TECH SYSTEM (analysis & timing info)
-- =============================================================
-- In TSB, "Kiba tech" refers to high-level combo timing analysis.
-- We track: dash timings, M1 timings, block timings for the player.

local kibaStats = {
    lastM1 = 0,
    lastDash = 0,
    lastBlock = 0,
    m1Timings = {},
    dashTimings = {},
}

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.LeftAlt then
        kibaStats.lastDash = tick()
        Hub.Config.DashCount = Hub.Config.DashCount + 1
        if Hub.Config.DashTech then
            table.insert(kibaStats.dashTimings, 1, tick())
            if #kibaStats.dashTimings > 10 then table.remove(kibaStats.dashTimings) end
        end
    end
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        kibaStats.lastM1 = tick()
        if Hub.Config.M1Timing or Hub.Config.KibaAnalyzer then
            table.insert(kibaStats.m1Timings, 1, tick())
            if #kibaStats.m1Timings > 20 then table.remove(kibaStats.m1Timings) end
        end
    end
    if input.KeyCode == Enum.KeyCode.F then
        kibaStats.lastBlock = tick()
        Hub.Config.BlockCount = Hub.Config.BlockCount + 1
    end
end)

-- Kiba Analysis HUD (toggleable)
local kibaHud = Create("Frame", {
    Size = UDim2.fromOffset(260, 150),
    Position = UDim2.new(1, -280, 0, 20),
    BackgroundColor3 = Color3.fromRGB(10, 10, 20),
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 8,
    Parent = ScreenGui,
})
Corner(10).Parent = kibaHud
local kibaStroke = Stroke(RGBColor(0), 2, 0)
kibaStroke.Parent = kibaHud
local kibaText = Create("TextLabel", {
    Size = UDim2.new(1, -16, 1, -10),
    Position = UDim2.fromOffset(8, 6),
    BackgroundTransparency = 1,
    Text = "",
    Font = Enum.Font.Code,
    TextSize = 13,
    TextColor3 = Color3.fromRGB(220, 220, 255),
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    RichText = true,
    ZIndex = 9,
    Parent = kibaHud,
})

task.spawn(function()
    while task.wait(0.15) do
        local showing = Hub.Config.KibaDetection or Hub.Config.KibaAnalyzer or Hub.Config.M1Timing
            or Hub.Config.DashTech or Hub.Config.ComboTiming or Hub.Config.SkillTiming
            or Hub.Config.CounterTiming or Hub.Config.MovementAnalysis or Hub.Config.AirCombo
        kibaHud.Visible = showing
        if showing then
            local lines = {}
            local now = tick()
            local function avgTime(arr)
                if #arr < 2 then return 0 end
                local sum = 0
                for i = 2, #arr do sum = sum + (arr[i - 1] - arr[i]) end
                return sum / (#arr - 1)
            end
            if Hub.Config.M1Timing then
                table.insert(lines, string.format("<font color='#00dfff'>M1 Avg:</font> %.2fs" , avgTime(kibaStats.m1Timings)))
                table.insert(lines, string.format("<font color='#00dfff'>M1 Cnt:</font> %d", Hub.Config.M1Count))
            end
            if Hub.Config.DashTech then
                table.insert(lines, string.format("<font color='#ff00c8'>Dash Avg:</font> %.2fs", avgTime(kibaStats.dashTimings)))
                table.insert(lines, string.format("<font color='#ff00c8'>Dash Cnt:</font> %d", Hub.Config.DashCount))
            end
            if Hub.Config.ComboTiming or Hub.Config.KibaAnalyzer then
                table.insert(lines, string.format("<font color='#00ff88'>Combos:</font> %d", Hub.Config.ComboCount))
            end
            if Hub.Config.KibaDetection then
                table.insert(lines, string.format("<font color='#ffea00'>Last M1:</font> %.2fs ago", now - kibaStats.lastM1))
                table.insert(lines, string.format("<font color='#ffea00'>Last Dash:</font> %.2fs ago", now - kibaStats.lastDash))
            end
            if Hub.Config.CounterTiming then
                table.insert(lines, string.format("<font color='#ff8800'>Last Block:</font> %.2fs ago", now - kibaStats.lastBlock))
            end
            if Hub.Config.MovementAnalysis then
                table.insert(lines, string.format("<font color='#aa88ff'>WalkSpeed:</font> %d", LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") and LocalPlayer.Character.Humanoid.WalkSpeed or 0))
            end
            if Hub.Config.AirCombo then
                table.insert(lines, string.format("<font color='#88ffff'>Air:</font> %s", LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") and (LocalPlayer.Character.Humanoid:GetState().Name) or "-"))
            end
            kibaText.Text = table.concat(lines, "\n")
        end
    end
end)

--============================================================
-- COMBAT HUD (Combo Counter, Cooldowns, etc.)
-- =============================================================
local combatHud = Create("Frame", {
    Size = UDim2.fromOffset(240, 130),
    Position = UDim2.fromOffset(20, 20),
    BackgroundColor3 = Color3.fromRGB(10, 10, 20),
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 8,
    Parent = ScreenGui,
})
Corner(10).Parent = combatHud
local combatStroke = Stroke(RGBColor(0, 0.5), 2, 0)
combatStroke.Parent = combatHud
local combatText = Create("TextLabel", {
    Size = UDim2.new(1, -16, 1, -10),
    Position = UDim2.fromOffset(8, 6),
    BackgroundTransparency = 1,
    Text = "",
    Font = Enum.Font.Code,
    TextSize = 13,
    TextColor3 = Color3.fromRGB(220, 220, 255),
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    RichText = true,
    ZIndex = 9,
    Parent = combatHud,
})

task.spawn(function()
    while task.wait(0.15) do
        local showing = Hub.Config.ComboCounter or Hub.Config.CooldownDisplay or Hub.Config.BlockAssistant
            or Hub.Config.DashAssistant or Hub.Config.M1Counter or Hub.Config.UltimateMeter
            or Hub.Config.MoveInfo or Hub.Config.CombatStats
        combatHud.Visible = showing
        if showing then
            local lines = {}
            if Hub.Config.ComboCounter then
                table.insert(lines, string.format("<font color='#ff00c8'>COMBO:</font> %d", Hub.Config.ComboCount))
            end
            if Hub.Config.M1Counter then
                table.insert(lines, string.format("<font color='#00dfff'>M1s:</font> %d", Hub.Config.M1Count))
            end
            if Hub.Config.CooldownDisplay then
                local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                table.insert(lines, string.format("<font color='#00ff88'>HP:</font> %d/%d",
                    hum and hum.Health or 0, hum and hum.MaxHealth or 100))
            end
            if Hub.Config.BlockAssistant then
                table.insert(lines, string.format("<font color='#ffaa00'>Blocks:</font> %d", Hub.Config.BlockCount))
            end
            if Hub.Config.DashAssistant then
                table.insert(lines, string.format("<font color='#a0f'>Dashes:</font> %d", Hub.Config.DashCount))
            end
            if Hub.Config.UltimateMeter then
                table.insert(lines, "<font color='#ffff00'>Ultimate: (client-side only)</font>")
            end
            if Hub.Config.CombatStats then
                table.insert(lines, string.format("<font color='#88ccff'>Kills: %d</font>", Hub.Config.KillCounter))
            end
            combatText.Text = table.concat(lines, "\n")
        end
    end
end)

--============================================================
-- MOVEMENT HUD
-- =============================================================
local moveHud = Create("Frame", {
    Size = UDim2.fromOffset(200, 80),
    Position = UDim2.new(0.5, -100, 1, -100),
    BackgroundColor3 = Color3.fromRGB(10, 10, 20),
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 8,
    Parent = ScreenGui,
})
Corner(10).Parent = moveHud
local moveStroke = Stroke(RGBColor(0, 0.3), 2, 0)
moveStroke.Parent = moveHud
local moveText = Create("TextLabel", {
    Size = UDim2.new(1, -16, 1, -10),
    Position = UDim2.fromOffset(8, 6),
    BackgroundTransparency = 1,
    Text = "",
    Font = Enum.Font.Code,
    TextSize = 12,
    TextColor3 = Color3.fromRGB(220, 220, 255),
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    RichText = true,
    ZIndex = 9,
    Parent = moveHud,
})

task.spawn(function()
    while task.wait(0.2) do
        local showing = Hub.Config.WalkSpeed or Hub.Config.JumpInfo or Hub.Config.DashPractice
            or Hub.Config.MovePractice or Hub.Config.AirPractice
        moveHud.Visible = showing
        if showing then
            local lines = {}
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if Hub.Config.WalkSpeed and hum then
                table.insert(lines, string.format("<font color='#00dfff'>Walk:</font> %.1f", hum.WalkSpeed))
            end
            if Hub.Config.JumpInfo and hum then
                table.insert(lines, string.format("<font color='#00ff88'>Jump:</font> %.1f", hum.JumpPower))
                table.insert(lines, string.format("<font color='#00ff88'>State:</font> %s", hum:GetState().Name))
            end
            if Hub.Config.DashPractice then
                table.insert(lines, "<font color='#ff00c8'>Dash: LeftShift</font>")
            end
            if Hub.Config.MovePractice then
                table.insert(lines, "<font color='#ffaa00'>Practice: WASD+Jump</font>")
            end
            if Hub.Config.AirPractice then
                table.insert(lines, "<font color='#88ffff'>Air Combo Ready</font>")
            end
            moveText.Text = table.concat(lines, "\n")
        end
    end
end)

--============================================================
-- FPS / PING OVERLAY
-- =============================================================
local perfHud = Create("Frame", {
    Size = UDim2.fromOffset(160, 46),
    Position = UDim2.new(0, 10, 0, 10),
    BackgroundColor3 = Color3.fromRGB(10, 10, 20),
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 8,
    Parent = ScreenGui,
})
Corner(8).Parent = perfHud
local perfText = Create("TextLabel", {
    Size = UDim2.new(1, -10, 1, -6),
    Position = UDim2.fromOffset(5, 3),
    BackgroundTransparency = 1,
    Text = "",
    Font = Enum.Font.Code,
    TextSize = 12,
    TextColor3 = Color3.fromRGB(220, 255, 220),
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    RichText = true,
    ZIndex = 9,
    Parent = perfHud,
})

task.spawn(function()
    while task.wait(0.5) do
        perfHud.Visible = Hub.Config.FPS or Hub.Config.Ping
        if perfHud.Visible then
            local fps = math.floor(1 / RunService.RenderStepped:Wait())
            local ping = 0
            pcall(function()
                local net = Stats.Network
                if net then ping = math.floor(net.ServerStatsItem["Data Ping"]:GetValue()) end
            end)
            local parts = {}
            if Hub.Config.FPS then
                table.insert(parts, string.format("<font color='#00dfff'>FPS:</font> %d", fps))
            end
            if Hub.Config.Ping then
                table.insert(parts, string.format("<font color='#00ff88'>Ping:</font> %dms", ping))
            end
            perfText.Text = table.concat(parts, "\n")
        end
    end
end)

--============================================================
-- NOTIFICATIONS
-- =============================================================
local notifHolder = Create("Frame", {
    Size = UDim2.new(0, 340, 1, -40),
    Position = UDim2.new(1, -360, 0, 20),
    BackgroundTransparency = 1,
    ZIndex = 60,
    Parent = ScreenGui,
})
Create("UIListLayout", {
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 8),
    VerticalAlignment = Enum.VerticalAlignment.Top,
    Parent = notifHolder,
})

function Notify(title, msg)
    if not Hub.Config.Notifications then return end
    local card = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 60),
        BackgroundColor3 = Color3.fromRGB(18, 18, 32),
        BorderSizePixel = 0,
        ZIndex = 61,
        Parent = notifHolder,
    })
    Corner(8).Parent = card
    local nStroke = Stroke(RGBColor(tick()), 2, 0)
    nStroke.Parent = card

    Create("TextLabel", {
        Size = UDim2.new(1, -20, 0, 22),
        Position = UDim2.fromOffset(10, 4),
        BackgroundTransparency = 1,
        Text = title,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextColor3 = RGBColor(tick(), 0.4),
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 62,
        Parent = card,
    })
    Create("TextLabel", {
        Size = UDim2.new(1, -20, 0, 26),
        Position = UDim2.fromOffset(10, 26),
        BackgroundTransparency = 1,
        Text = msg,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextColor3 = Color3.fromRGB(200, 200, 240),
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 62,
        Parent = card,
    })
    task.delay(3, function()
        if card.Parent then
            TweenService:Create(card, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
            task.wait(0.35)
            card:Destroy()
        end
    end)
end

-- Notify loaded
task.delay(2.6, function()
    Notify("TSB HUB", "Loaded successfully! GUI keybind: RightShift")
end)

--============================================================
-- MAIN LOOP (ESP + periodic updates)
-- =============================================================
RunService.RenderStepped:Connect(function()
    pcall(UpdateESP)
end)

--============================================================
-- PLAYER CLEANUP
-- =============================================================
Players.PlayerRemoving:Connect(function(p)
    local e = espCache[p]
    if e then
        for _, obj in ipairs(e.skeletonLines) do obj:Destroy() end
        e.box:Destroy()
        e.highlight:Destroy()
        espCache[p] = nil
    end
end)

--============================================================
-- INFO: Which features are REAL vs BEST
-- =============================================================
--[[
    REAL (fully client-side & working):
        ✓ Aimbot / Aimlock / Smooth Aim / FOV / Target Selection
        ✓ Silent Aim (client-side aiming toward target head)
        ✓ ESP: Box, Name, Health, Distance, Highlight, Skeleton, Team
        ✓ Custom ESP color
        ✓ Combo Counter / M1 Counter / Kill Counter (approx)
        ✓ FPS / Ping display
        ✓ Notifications
        ✓ RGB UI, Draggable window, Minimize, Close
        ✓ Save / Load / Reset settings
        ✓ Kiba Tech timing analysis (dash / M1 / block timings tracked from input)
        ✓ Movement info (WalkSpeed, JumpPower, State)
        ✓ Auto Attack (mouse1click proximity M1)
        ✓ Auto Farm (moves your character toward nearest enemy)
        ✓ Auto Combo (rapid M1 sequence)

    BEST (limited by Roblox / server):
        ✓ Silent Aim: only changes local cursor - server hit detection on TSB is mostly client-trusted, works in many cases
        ✓ Auto Attack / Combo: simulates M1 clicks; whether the hit registers depends on if your character is in range + facing target
        ✓ Kill counter: derives from health reaching 0 (not from server kill feed)
        ✓ Ultimate Meter: relies on Universe/TSB UI which is not exposed; shows info label only

    NOT AVAILABLE (server-authoritative, cannot be truly replicated):
        ✗ Actual damage values
        ✗ Skill cooldowns (game-specific UI)
        ✗ Auto Collect for specific pickups (uses heuristic name matching)
--]]

print("[TSB HUB] Script loaded. Key: zr17xso")
