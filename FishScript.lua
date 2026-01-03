--==================================================
-- FONDI | FISCH SCRIPT
-- SAVE SETTINGS + FISH ESP
--==================================================

if getgenv().FONDI_FISCH then return end
getgenv().FONDI_FISCH = true

--================ SERVICES =================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local VirtualInput = game:GetService("VirtualInputManager")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

--================ SAVE SYSTEM =================
local SETTINGS_FILE = "fondi_fisch_settings.json"

local Settings = {
	AutoFish = false,
	PlayerESP = false,
	FishESP = false,
	Speed = false,
	Jump = false,
	Fly = false,
	Noclip = false,
	AntiAFK = true
}

local function SaveSettings()
	if writefile then
		writefile(SETTINGS_FILE, HttpService:JSONEncode(Settings))
	end
end

local function LoadSettings()
	if readfile and isfile and isfile(SETTINGS_FILE) then
		local data = HttpService:JSONDecode(readfile(SETTINGS_FILE))
		for k,v in pairs(data) do
			if Settings[k] ~= nil then
				Settings[k] = v
			end
		end
	end
end

LoadSettings()

--================ GUI =================
local Gui = Instance.new("ScreenGui", game.CoreGui)
Gui.Name = "FONDI_FISCH_UI"
Gui.ResetOnSpawn = false

local Main = Instance.new("Frame", Gui)
Main.Size = UDim2.fromScale(0.56,0.62)
Main.Position = UDim2.fromScale(0.22,0.18)
Main.BackgroundColor3 = Color3.fromRGB(18,18,30)
Main.Active = true
Main.Draggable = true
Main.ClipsDescendants = true
Instance.new("UICorner", Main).CornerRadius = UDim.new(0,16)

--================ SIDE =================
local Side = Instance.new("Frame", Main)
Side.Size = UDim2.fromScale(0.25,1)
Side.BackgroundColor3 = Color3.fromRGB(22,22,40)
Instance.new("UICorner", Side).CornerRadius = UDim.new(0,16)

local Title = Instance.new("TextLabel", Side)
Title.Size = UDim2.fromScale(1,0.12)
Title.BackgroundTransparency = 1
Title.Text = "FISCH SCRIPT BY FONDI V1.0"
Title.Font = Enum.Font.GothamBold
Title.TextScaled = true
Title.TextColor3 = Color3.fromRGB(180,180,255)

--================ TABS =================
local Tabs = Instance.new("Frame", Side)
Tabs.Position = UDim2.fromScale(0,0.15)
Tabs.Size = UDim2.fromScale(1,0.85)
Tabs.BackgroundTransparency = 1
local TabsLayout = Instance.new("UIListLayout", Tabs)
TabsLayout.Padding = UDim.new(0,10)
TabsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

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
	page.ScrollBarThickness = 6
	page.BackgroundTransparency = 1
	page.Visible = false

	local layout = Instance.new("UIListLayout", page)
	layout.Padding = UDim.new(0,12)
	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		page.CanvasSize = UDim2.new(0,0,0,layout.AbsoluteContentSize.Y + 20)
	end)

	btn.MouseButton1Click:Connect(function()
		for _,p in pairs(Pages) do p.Visible = false end
		page.Visible = true
	end)

	Pages[name] = page
	return page
end

local function Toggle(parent,text,key,callback)
	local b = Instance.new("TextButton", parent)
	b.Size = UDim2.fromScale(0.9,0.08)
	b.Text = text
	b.Font = Enum.Font.Gotham
	b.TextScaled = true
	b.TextColor3 = Color3.new(1,1,1)
	Instance.new("UICorner", b).CornerRadius = UDim.new(0,10)

	local function Refresh()
		b.BackgroundColor3 = Settings[key] and Color3.fromRGB(90,90,170) or Color3.fromRGB(45,45,80)
	end

	Refresh()

	b.MouseButton1Click:Connect(function()
		Settings[key] = not Settings[key]
		Refresh()
		SaveSettings()
		callback(Settings[key])
	end)
end

--================ TABS =================
local Fishing = CreateTab("Fishing")
local ESPTab = CreateTab("ESP")
local Movement = CreateTab("Movement")
local Misc = CreateTab("Misc")
Pages["Fishing"].Visible = true

--================ AUTO FISH =================
Toggle(Fishing,"Auto Fish","AutoFish",function(v) end)

task.spawn(function()
	while true do
		if Settings.AutoFish then
			VirtualInput:SendMouseButtonEvent(0,0,0,true,game,0)
			VirtualInput:SendMouseButtonEvent(0,0,0,false,game,0)
		end
		task.wait(0.25)
	end
end)

--================ PLAYER ESP =================
local PlayerESPObjects = {}

Toggle(ESPTab,"Player ESP","PlayerESP",function(v)
	if not v then
		for _,d in pairs(PlayerESPObjects) do d:Remove() end
		PlayerESPObjects = {}
	end
end)

--================ FISH ESP =================
local FishESPObjects = {}

Toggle(ESPTab,"Fish ESP","FishESP",function(v)
	if not v then
		for _,d in pairs(FishESPObjects) do d:Remove() end
		FishESPObjects = {}
	end
end)

RunService.RenderStepped:Connect(function()
	-- PLAYER ESP
	if Settings.PlayerESP then
		for _,p in pairs(Players:GetPlayers()) do
			if p ~= LocalPlayer then
				local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
				if hrp then
					if not PlayerESPObjects[p] then
						local t = Drawing.new("Text")
						t.Size = 13
						t.Center = true
						t.Outline = true
						PlayerESPObjects[p] = t
					end
					local pos,on = Camera:WorldToViewportPoint(hrp.Position)
					local d = PlayerESPObjects[p]
					if on then
						d.Text = p.Name
						d.Position = Vector2.new(pos.X,pos.Y-30)
						d.Color = Color3.fromRGB(0,255,255)
						d.Visible = true
					else d.Visible=false end
				end
			end
		end
	end

	-- FISH ESP
	if Settings.FishESP then
		for _,obj in pairs(workspace:GetDescendants()) do
			if obj:IsA("Model") and obj.Name:lower():find("fish") then
				local part = obj:FindFirstChildWhichIsA("BasePart")
				if part then
					if not FishESPObjects[obj] then
						local t = Drawing.new("Text")
						t.Size = 12
						t.Center = true
						t.Outline = true
						FishESPObjects[obj] = t
					end
					local pos,on = Camera:WorldToViewportPoint(part.Position)
					local d = FishESPObjects[obj]
					if on then
						d.Text = obj.Name
						d.Position = Vector2.new(pos.X,pos.Y)
						d.Color = Color3.fromRGB(255,215,0) -- золотой
						d.Visible = true
					else d.Visible=false end
				end
			end
		end
	end
end)

--================ MOVEMENT =================
Toggle(Movement,"Speed Boost","Speed",function(v) end)
Toggle(Movement,"Jump Boost","Jump",function(v) end)
Toggle(Movement,"Fly","Fly",function(v) end)
Toggle(Movement,"Noclip","Noclip",function(v) end)

RunService.RenderStepped:Connect(function()
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if hum then
		hum.WalkSpeed = Settings.Speed and 40 or 16
		hum.JumpPower = Settings.Jump and 80 or 50
	end
	if Settings.Fly and hrp then
		hrp.Velocity = Vector3.new(0,30,0)
	end
end)

RunService.Stepped:Connect(function()
	if Settings.Noclip then
		local char = LocalPlayer.Character
		if char then
			for _,p in pairs(char:GetDescendants()) do
				if p:IsA("BasePart") then p.CanCollide = false end
			end
		end
	end
end)

--================ MISC =================
Toggle(Misc,"Anti AFK","AntiAFK",function(v)
	if v then
		for _,c in pairs(getconnections(LocalPlayer.Idled)) do
			c:Disable()
		end
	end
end)

UIS.InputBegan:Connect(function(i,g)
	if not g and i.KeyCode == Enum.KeyCode.Insert then
		Main.Visible = not Main.Visible
	end
end)

print("FONDI | FISCH SCRIPT LOADED + SAVE + FISH ESP")
