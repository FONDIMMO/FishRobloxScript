--==================================================
-- FONDI | FISCH SCRIPT
-- NO KEY | MODERN UI | XENO
--==================================================

if getgenv().FONDI_FISCH then return end
getgenv().FONDI_FISCH = true

-- SERVICES
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local VirtualInput = game:GetService("VirtualInputManager")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

--================ GUI =================
local Gui = Instance.new("ScreenGui", game.CoreGui)
Gui.Name = "FONDI_FISCH_UI"
Gui.ResetOnSpawn = false

local Main = Instance.new("Frame", Gui)
Main.Size = UDim2.fromScale(0.55,0.6)
Main.Position = UDim2.fromScale(0.22,0.2)
Main.BackgroundColor3 = Color3.fromRGB(18,18,30)
Main.Active = true
Main.Draggable = true
Main.ClipsDescendants = true
Instance.new("UICorner", Main).CornerRadius = UDim.new(0,16)

-- SIDE
local Side = Instance.new("Frame", Main)
Side.Size = UDim2.fromScale(0.25,1)
Side.BackgroundColor3 = Color3.fromRGB(22,22,40)
Instance.new("UICorner", Side).CornerRadius = UDim.new(0,16)

local Title = Instance.new("TextLabel", Side)
Title.Size = UDim2.fromScale(1,0.12)
Title.BackgroundTransparency = 1
Title.Text = "Fish Script By FONDI V1.1"
Title.Font = Enum.Font.GothamBold
Title.TextScaled = true
Title.TextColor3 = Color3.fromRGB(180,180,255)

-- TAB LIST
local Tabs = Instance.new("Frame", Side)
Tabs.Position = UDim2.fromScale(0,0.15)
Tabs.Size = UDim2.fromScale(1,0.85)
Tabs.BackgroundTransparency = 1
local TabLayout = Instance.new("UIListLayout", Tabs)
TabLayout.Padding = UDim.new(0,10)
TabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

-- CONTENT
local Content = Instance.new("Frame", Main)
Content.Position = UDim2.fromScale(0.25,0)
Content.Size = UDim2.fromScale(0.75,1)
Content.BackgroundTransparency = 1

local Pages = {}

--================ UI FUNCTIONS =================
local function CreateTab(name)
	local btn = Instance.new("TextButton", Tabs)
	btn.Size = UDim2.fromScale(0.9,0.08)
	btn.Text = name
	btn.Font = Enum.Font.Gotham
	btn.TextScaled = true
	btn.TextColor3 = Color3.new(1,1,1)
	btn.BackgroundColor3 = Color3.fromRGB(35,35,60)
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0,10)

	local page = Instance.new("ScrollingFrame", Content)
	page.Size = UDim2.fromScale(1,1)
	page.CanvasSize = UDim2.new(0,0,0,0)
	page.ScrollBarThickness = 6
	page.Visible = false
	page.BackgroundTransparency = 1
	local layout = Instance.new("UIListLayout", page)
	layout.Padding = UDim.new(0,12)

	btn.MouseButton1Click:Connect(function()
		for _,p in pairs(Pages) do p.Visible = false end
		page.Visible = true
	end)

	Pages[name] = page
	return page
end

local function Toggle(parent,text,callback)
	local b = Instance.new("TextButton", parent)
	b.Size = UDim2.fromScale(0.9,0.08)
	b.Text = text
	b.Font = Enum.Font.Gotham
	b.TextScaled = true
	b.TextColor3 = Color3.new(1,1,1)
	b.BackgroundColor3 = Color3.fromRGB(45,45,80)
	Instance.new("UICorner", b).CornerRadius = UDim.new(0,10)

	local state = false
	b.MouseButton1Click:Connect(function()
		state = not state
		b.BackgroundColor3 = state and Color3.fromRGB(90,90,170) or Color3.fromRGB(45,45,80)
		callback(state)
	end)
end

--================ TABS =================
local Home = CreateTab("Home")
local Fishing = CreateTab("Fishing")
local ESP = CreateTab("ESP")
local Movement = CreateTab("Movement")
local Misc = CreateTab("Misc")

Pages["Home"].Visible = true

--================ FEATURES =================

-- Anti AFK
Toggle(Misc,"Anti AFK",function(v)
	if v then
		for _,c in pairs(getconnections(LocalPlayer.Idled)) do
			c:Disable()
		end
	end
end)

-- Speed / Jump
Toggle(Movement,"Speed Boost",function(v)
	RunService.RenderStepped:Connect(function()
		local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if h then h.WalkSpeed = v and 40 or 16 end
	end)
end)

Toggle(Movement,"Jump Boost",function(v)
	RunService.RenderStepped:Connect(function()
		local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if h then h.JumpPower = v and 80 or 50 end
	end)
end)

-- Fly
local flying = false
Toggle(Movement,"Fly",function(v)
	flying = v
end)

RunService.RenderStepped:Connect(function()
	if flying then
		local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		if hrp then
			hrp.Velocity = Vector3.new(0,30,0)
		end
	end
end)

-- Auto Fish (safe click)
Toggle(Fishing,"Auto Fish",function(v)
	task.spawn(function()
		while v do
			VirtualInput:SendMouseButtonEvent(0,0,0,true,game,0)
			VirtualInput:SendMouseButtonEvent(0,0,0,false,game,0)
			task.wait(0.25)
		end
	end)
end)

print("FONDI FISCH SCRIPT LOADED")
