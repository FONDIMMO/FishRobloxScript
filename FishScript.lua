--========================================
-- FONDI FISH SCRIPT | FULL VERSION
-- Executor: Xeno
--========================================

-- SERVICES
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local VirtualInput = game:GetService("VirtualInputManager")
local TweenService = game:GetService("TweenService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

--========================================
-- SETTINGS + SAVE
--========================================
local Settings = {
    AutoFish = false,
    FishESP = false,
    ESPColor = {255, 170, 0},
    GUITransparency = 0.1
}

pcall(function()
    for k,v in pairs(Settings) do
        local s = LocalPlayer:GetAttribute("FONDI_FISH_"..k)
        if s ~= nil then Settings[k] = s end
    end
end)

local function SaveSettings()
    for k,v in pairs(Settings) do
        pcall(function()
            LocalPlayer:SetAttribute("FONDI_FISH_"..k, v)
        end)
    end
end

--========================================
-- GUI
--========================================
local gui = Instance.new("ScreenGui", game.CoreGui)
gui.Name = "FONDI_FISH_GUI"

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.fromScale(0.25, 0.5)
frame.Position = UDim2.fromScale(0.37, 0.25)
frame.BackgroundColor3 = Color3.fromRGB(20,20,20)
frame.BackgroundTransparency = Settings.GUITransparency
frame.Active = true
frame.Draggable = true

-- HEADER
local header = Instance.new("Frame", frame)
header.Size = UDim2.fromScale(1, 0.12)
header.BackgroundTransparency = 1

local title = Instance.new("TextLabel", header)
title.Size = UDim2.fromScale(0.85, 1)
title.BackgroundTransparency = 1
title.Text = "ISCH SCRIPT BY FONDI V1.1"
title.Font = Enum.Font.GothamBold
title.TextScaled = true
title.TextColor3 = Color3.new(1,1,1)
title.TextXAlignment = Enum.TextXAlignment.Left

local arrow = Instance.new("TextButton", header)
arrow.Size = UDim2.fromScale(0.15,1)
arrow.Position = UDim2.fromScale(0.85,0)
arrow.BackgroundTransparency = 1
arrow.Text = "▼"
arrow.Font = Enum.Font.GothamBold
arrow.TextScaled = true
arrow.TextColor3 = Color3.new(1,1,1)

-- CONTENT
local content = Instance.new("ScrollingFrame", frame)
content.Position = UDim2.fromScale(0,0.12)
content.Size = UDim2.fromScale(1,0.88)
content.CanvasSize = UDim2.new(0,0,1.2,0)
content.ScrollBarThickness = 6
content.BackgroundTransparency = 1

local function MakeButton(text, y, callback)
    local b = Instance.new("TextButton", content)
    b.Size = UDim2.fromScale(0.85,0.08)
    b.Position = UDim2.fromScale(0.075,y)
    b.BackgroundColor3 = Color3.fromRGB(35,35,35)
    b.Text = text
    b.Font = Enum.Font.Gotham
    b.TextScaled = true
    b.TextColor3 = Color3.new(1,1,1)
    b.MouseButton1Click:Connect(callback)
end

-- BUTTONS
MakeButton("AUTO FISH", 0.05, function()
    Settings.AutoFish = not Settings.AutoFish
    SaveSettings()
end)

MakeButton("FISH ESP", 0.15, function()
    Settings.FishESP = not Settings.FishESP
    SaveSettings()
end)

MakeButton("ESP COLOR", 0.25, function()
    Settings.ESPColor = {
        math.random(50,255),
        math.random(50,255),
        math.random(50,255)
    }
    SaveSettings()
end)

MakeButton("GUI TRANSPARENCY", 0.35, function()
    Settings.GUITransparency = math.clamp(Settings.GUITransparency + 0.1, 0, 0.6)
    frame.BackgroundTransparency = Settings.GUITransparency
    SaveSettings()
end)

-- COLLAPSE (SMOOTH)
local collapsed = false
arrow.MouseButton1Click:Connect(function()
    collapsed = not collapsed
    arrow.Text = collapsed and "▲" or "▼"
    TweenService:Create(
        frame,
        TweenInfo.new(0.35, Enum.EasingStyle.Quad),
        {Size = collapsed and UDim2.fromScale(0.25,0.12) or UDim2.fromScale(0.25,0.5)}
    ):Play()
    content.Visible = not collapsed
end)

--========================================
-- AUTO FISH (FIXED)
--========================================
task.spawn(function()
    while true do
        if Settings.AutoFish then
            VirtualInput:SendMouseButtonEvent(0,0,0,true,game,0)
            VirtualInput:SendMouseButtonEvent(0,0,0,false,game,0)
            task.wait(3.8) -- НОРМАЛЬНЫЙ ЗАБРОС
        else
            task.wait(0.3)
        end
    end
end)

--========================================
-- FISH ESP (OPTIMIZED)
--========================================
local FishCache = {}
local FishDrawings = {}

task.spawn(function()
    while true do
        FishCache = {}
        if Settings.FishESP then
            for _,o in ipairs(workspace:GetChildren()) do
                if o:IsA("Model") and o.Name:lower():find("fish") then
                    local p = o:FindFirstChildWhichIsA("BasePart")
                    if p then
                        FishCache[o] = p
                    end
                end
            end
        end
        task.wait(1)
    end
end)

RunService.RenderStepped:Connect(function()
    for fish,part in pairs(FishCache) do
        FishDrawings[fish] = FishDrawings[fish] or Drawing.new("Text")
        local d = FishDrawings[fish]

        local pos,on = Camera:WorldToViewportPoint(part.Position)
        if on and Settings.FishESP then
            d.Text = fish.Name
            d.Position = Vector2.new(pos.X,pos.Y)
            d.Size = 12
            d.Center = true
            d.Outline = true
            d.Color = Color3.fromRGB(
                Settings.ESPColor[1],
                Settings.ESPColor[2],
                Settings.ESPColor[3]
            )
            d.Visible = true
        else
            d.Visible = false
        end
    end
end)

--========================================
-- ANTI AFK
--========================================
LocalPlayer.Idled:Connect(function()
    VirtualInput:SendMouseMoveEvent(0,0,game)
end)

print("FONDI FISH SCRIPT LOADED")
