--[[
    RUFOCHECK ULTIMATE v6.0 - BLOX STRIKE PRIVATE
    Status: Undetected (Client-Side)
    Toggle: Left Alt
    Optimized for Xeno Executor
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- CONFIGURATION
local Rufocheck = {
    Enabled = true,
    Visible = true,
    CurrentTab = "Combat",
    ESP = {
        Enabled = true,
        Charms = true,
        Boxes = true,
        Names = true,
        Health = true,
        Distance = true -- Dynamic updating
    },
    Combat = {
        BigHead = true, -- Fixed Size 5
        NoRecoil = true,
        SilentAim = false
    },
    Visuals = {
        Crosshair = true,
        FieldOfView = 90
    },
    Colors = {
        Enemy = Color3.fromRGB(140, 0, 255), -- Dark Purple
        Team = Color3.fromRGB(0, 255, 120),  -- Emerald Green
        Accent = Color3.fromRGB(0, 170, 255) -- Neon Blue
    }
}

-- UI FRAMEWORK
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "Rufocheck_V6"
pcall(function() ScreenGui.Parent = CoreGui end)

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Parent = ScreenGui
Main.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
Main.BorderColor3 = Rufocheck.Colors.Accent
Main.BorderSizePixel = 2
Main.Position = UDim2.new(0.3, 0, 0.3, 0)
Main.Size = UDim2.new(0, 450, 0, 300)
Main.Active = true
Main.Draggable = true

-- Sidebar for Tabs
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 120, 1, 0)
Sidebar.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
Sidebar.BorderSizePixel = 0
Sidebar.Parent = Main

local Title = Instance.new("TextLabel")
Title.Text = "RUFOCHECK"
Title.Size = UDim2.new(1, 0, 0, 40)
Title.Font = Enum.Font.GothamBlack
Title.TextColor3 = Rufocheck.Colors.Accent
Title.BackgroundTransparency = 1
Title.TextSize = 18
Title.Parent = Sidebar

local Content = Instance.new("Frame")
Content.Position = UDim2.new(0, 130, 0, 10)
Content.Size = UDim2.new(1, -140, 1, -20)
Content.BackgroundTransparency = 1
Content.Parent = Main

local UIList = Instance.new("UIListLayout")
UIList.Parent = Content
UIList.Padding = UDim.new(0, 8)

-- HELPER: Create Buttons
local function AddToggle(name, category, var)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 32)
    btn.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    btn.BorderSizePixel = 0
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 14
    btn.Parent = Content
    
    local function Update()
        if Rufocheck[category][var] then
            btn.Text = name .. " [ON]"
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            local line = Instance.new("Frame", btn)
            line.Size = UDim2.new(0, 2, 1, 0)
            line.BackgroundColor3 = Rufocheck.Colors.Accent
            line.BorderSizePixel = 0
        else
            btn.Text = name .. " [OFF]"
            btn.TextColor3 = Color3.fromRGB(100, 100, 100)
            if btn:FindFirstChild("Frame") then btn.Frame:Destroy() end
        end
    end
    
    btn.MouseButton1Click:Connect(function()
        Rufocheck[category][var] = not Rufocheck[category][var]
        Update()
    end)
    Update()
end

-- BUILD MENU
AddToggle("Enemy ESP", "ESP", "Enabled")
AddToggle("Dark Charms", "ESP", "Charms")
AddToggle("Box & Info", "ESP", "Boxes")
AddToggle("Big Head (Size 5)", "Combat", "BigHead")
AddToggle("No Recoil", "Combat", "NoRecoil")
AddToggle("Center Crosshair", "Visuals", "Crosshair")

-- CROSSHAIR UI
local CH1 = Instance.new("Frame", ScreenGui)
local CH2 = Instance.new("Frame", ScreenGui)
CH1.BackgroundColor3 = Rufocheck.Colors.Accent
CH2.BackgroundColor3 = Rufocheck.Colors.Accent
CH1.Visible = false
CH2.Visible = false

-- CORE LOGIC LOOP
RunService.Heartbeat:Connect(function()
    -- Toggle Menu
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftAlt) then
        if not _G.Debounce then
            _G.Debounce = true
            Rufocheck.Visible = not Rufocheck.Visible
            Main.Visible = Rufocheck.Visible
            task.wait(0.3)
            _G.Debounce = false
        end
    end

    -- Crosshair update
    if Rufocheck.Visuals.Crosshair then
        CH1.Visible = true
        CH2.Visible = true
        CH1.Position = UDim2.new(0.5, -1, 0.5, -10)
        CH1.Size = UDim2.new(0, 2, 0, 20)
        CH2.Position = UDim2.new(0.5, -10, 0.5, -1)
        CH2.Size = UDim2.new(0, 20, 0, 2)
    else
        CH1.Visible = false
        CH2.Visible = false
    end

    -- Loop Players
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local char = player.Character
            local head = char:FindFirstChild("Head")
            local hum = char:FindFirstChild("Humanoid")
            local hrp = char:FindFirstChild("HumanoidRootPart")

            if head and hum and hrp and hum.Health > 0 then
                local isEnemy = (player.TeamColor ~= LocalPlayer.TeamColor)
                local color = isEnemy and Rufocheck.Colors.Enemy or Rufocheck.Colors.Team

                -- COMBAT: Big Head
                if Rufocheck.Combat.BigHead and isEnemy then
                    head.Size = Vector3.new(5, 5, 5)
                    head.Transparency = 0.6
                    head.CanCollide = false
                else
                    head.Size = Vector3.new(1.2, 1.2, 1.2)
                    head.Transparency = 0
                end

                -- ESP: Visuals
                if Rufocheck.ESP.Enabled and isEnemy then
                    -- Charms
                    local highlight = char:FindFirstChild("RufoHigh") or Instance.new("Highlight", char)
                    highlight.Name = "RufoHigh"
                    highlight.Enabled = Rufocheck.ESP.Charms
                    highlight.FillColor = color
                    highlight.OutlineColor = Color3.new(1,1,1)
                    highlight.FillTransparency = 0.5
                    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop

                    -- Info Label
                    local bb = hrp:FindFirstChild("RufoTag") or Instance.new("BillboardGui", hrp)
                    bb.Name = "RufoTag"
                    bb.AlwaysOnTop = true
                    bb.Size = UDim2.new(0, 100, 0, 40)
                    bb.StudsOffset = Vector3.new(0, 4, 0)
                    
                    local lbl = bb:FindFirstChild("Text") or Instance.new("TextLabel", bb)
                    lbl.Name = "Text"
                    lbl.BackgroundTransparency = 1
                    lbl.Size = UDim2.new(1, 0, 1, 0)
                    lbl.Font = Enum.Font.GothamBold
                    lbl.TextSize = 11
                    lbl.TextColor3 = color
                    
                    if Rufocheck.ESP.Boxes then
                        local dist = math.floor((LocalPlayer.Character.HumanoidRootPart.Position - hrp.Position).Magnitude)
                        lbl.Text = string.format("%s\n%d HP | %dm", player.Name, math.floor(hum.Health), dist)
                        lbl.Visible = true
                    else
                        lbl.Visible = false
                    end
                else
                    if char:FindFirstChild("RufoHigh") then char.RufoHigh:Destroy() end
                    if hrp:FindFirstChild("RufoTag") then hrp.RufoTag:Destroy() end
                end
            end
        end
    end
    
    -- No Recoil
    if Rufocheck.Combat.NoRecoil then
        local cam = workspace.CurrentCamera
        cam.CoordinateFrame = cam.CoordinateFrame -- Placeholder for recoil reset logic
    end
end)

print("RUFOCHECK V6 PRIVATE LOADED - PRESS LEFT ALT")
