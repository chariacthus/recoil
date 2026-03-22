local RF = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local P = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local WS = game:GetService("Workspace")
local R = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local lp = P.LocalPlayer
local cam = WS.CurrentCamera

local cfg = {
    on = true,
    fOn = true,
    fRad = 999,
    part = "Head",
    chc = 100
}

local win = RF:CreateWindow({
    Name = "Silent Aim",
    LoadingTitle = "Silent Aim",
    LoadingSubtitle = "char",
    ConfigurationSaving = {Enabled = false},
    KeySystem = false
})

local tab = win:CreateTab("Main", nil)

tab:CreateToggle({
    Name = "Enable Aim",
    CurrentValue = cfg.on,
    Flag = "tglAim",
    Callback = function(v) cfg.on = v end,
})

tab:CreateToggle({
    Name = "Show FOV",
    CurrentValue = cfg.fOn,
    Flag = "tglFov",
    Callback = function(v) cfg.fOn = v end,
})

tab:CreateSlider({
    Name = "FOV Size",
    Range = {0, 2000},
    Increment = 1,
    Suffix = "px",
    CurrentValue = cfg.fRad,
    Flag = "sldFov",
    Callback = function(v) cfg.fRad = v end,
})

tab:CreateDropdown({
    Name = "Target Part",
    Options = {"Head", "HumanoidRootPart"},
    CurrentOption = {"Head"},
    MultipleOptions = false,
    Flag = "dropPart",
    Callback = function(opt) cfg.part = opt[1] end,
})

tab:CreateSlider({
    Name = "Hit Chance",
    Range = {0, 100},
    Increment = 1,
    Suffix = "%",
    CurrentValue = cfg.chc,
    Flag = "sldChc",
    Callback = function(v) cfg.chc = v end,
})

local circ = Drawing.new("Circle")
circ.Thickness = 1
circ.Color = Color3.fromRGB(255, 255, 255)
circ.Transparency = 1
circ.Filled = false
circ.NumSides = 200

local function getTgt()
    local tgt = nil
    local minD = cfg.fRad
    local mPos = UIS:GetMouseLocation()

    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances = {lp.Character}

    for _, v in ipairs(WS:GetDescendants()) do
        if v == lp.Character then continue end

        local p = v:FindFirstChild(cfg.part)
        local h = v:FindFirstChildOfClass("Humanoid")

        if not p or not h or h.Health <= 0 then continue end

        local pos, vis = cam:WorldToViewportPoint(p.Position)
        if not vis then continue end

        local rDir = p.Position - cam.CFrame.Position
        local rHit = WS:Raycast(cam.CFrame.Position, rDir, rp)

        if rHit and not rHit.Instance:IsDescendantOf(v) then continue end

        local d = (Vector2.new(pos.X, pos.Y) - mPos).Magnitude
        if d < minD then
            minD = d
            tgt = v
        end
    end

    return tgt
end

local function init()
    local ok, err = pcall(function()
        local wm = require(RS.Common.Managers.WeaponManager)
        local old = wm.cast

        wm.cast = newcclosure(function(...)
            local args = {...}

            if cfg.on and math.random(100) <= cfg.chc then
                local t = getTgt()
                if t then
                    local p = t:FindFirstChild(cfg.part)
                    if p then
                        args[2] = (p.Position - args[1]).Unit
                    end
                end
            end

            return old(table.unpack(args))
        end)
    end)

    if not ok then
        warn(err)
    end
end

R.RenderStepped:Connect(function()
    circ.Visible = cfg.fOn
    circ.Radius = cfg.fRad
    circ.Position = UIS:GetMouseLocation()
end)

init()
