
-- [[ SABVERSE MASTER: UNIVERSAL HYBRID EDITION ]] --

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer

-- [[ 1. THE STEALTH CORE ]] --
local function InitializeStealth()
    local hiddenName = "SAB_" .. math.random(1000, 9999)
    script.Name = hiddenName
    local mt = getrawmetatable(game)
    local oldNamecall = mt.__namecall
    local oldIndex = mt.__index
    setreadonly(mt, false)
    mt.__index = newcclosure(function(t, k)
        if not checkcaller() then
            if t:IsA("Humanoid") and (k == "WalkSpeed") then return 16 end
            if t == script or t.Name == hiddenName then return nil end
        end
        return oldIndex(t, k)
    end)
    mt.__namecall = newcclosure(function(self, ...)
        local method = getnamecallmethod()
        if not checkcaller() and (method == "FireServer" or method == "InvokeServer") then
            local name = self.Name:lower()
            if name:find("check") or name:find("kick") or name:find("detect") or name:find("flag") then return nil end
        end
        return oldNamecall(self, ...)
    end)
    setreadonly(mt, true)
end
pcall(InitializeStealth)

-- [[ 2. CONFIG & DATA ]] --
local Config = {
    Binds = { Speed = "Z", Gravity = "X", Jump = "C", Steal = "V", Sticky = "F", Float = "G", ESP = "H", Unwalk = "J", MoveRight = "Q", MoveLeft = "E" },
    Values = { Speed = "25", Gravity = "50", Float = "5", MoveStuds = "10" }
}

-- [[ 3. SHARED FUNCTIONS ]] --
local walking = false
local function walkBurst(direction)
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChild("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hum and hrp and not walking then
        walking = true
        local studs = tonumber(Config.Values.MoveStuds) or 10
        local startPos = hrp.Position
        local connection
        connection = RunService.Heartbeat:Connect(function()
            local currentDist = (hrp.Position - startPos).Magnitude
            if currentDist < studs and walking then
                hum:Move(Vector3.new(direction, 0, 0), true)
            else
                walking = false
                connection:Disconnect()
            end
        end)
    end
end

-- [[ 4. MAIN UI CONSTRUCTION ]] --
local ScreenGui = Instance.new("ScreenGui", CoreGui)
ScreenGui.Name = "SABVERSE_HUB"

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 15)
MainFrame.Position = UDim2.new(0.5, -150, 0.5, -175)
MainFrame.Size = UDim2.new(0, 300, 0, 420)
MainFrame.Visible = false
Instance.new("UICorner", MainFrame)
local mStroke = Instance.new("UIStroke", MainFrame); mStroke.Color = Color3.fromRGB(120, 0, 255); mStroke.Thickness = 2

local FeatureScroll = Instance.new("ScrollingFrame", MainFrame)
FeatureScroll.Size = UDim2.new(1, -20, 0.45, 0); FeatureScroll.Position = UDim2.new(0, 10, 0.53, 0)
FeatureScroll.BackgroundTransparency = 1; FeatureScroll.CanvasSize = UDim2.new(0, 0, 8, 0)
Instance.new("UIListLayout", FeatureScroll).Padding = UDim.new(0, 8)

-- Feature/Toggle Logic
local speedOn, gravOn, stealOn, floatOn = false, false, false, false
local function CreateToggle(name, func)
    local btn = Instance.new("TextButton", FeatureScroll)
    btn.Size = UDim2.new(0, 260, 0, 40); btn.Text = name .. ": OFF"; btn.BackgroundColor3 = Color3.fromRGB(30, 30, 40); btn.TextColor3 = Color3.new(1,1,1)
    Instance.new("UICorner", btn)
    btn.MouseButton1Click:Connect(func)
    return btn
end

local SpeedBtn = CreateToggle("Speed", function() speedOn = not speedOn; SpeedBtn.Text = "Speed: "..(speedOn and "ON" or "OFF") end)
local StealBtn = CreateToggle("Steal", function() stealOn = not stealOn; StealBtn.Text = "Steal: "..(stealOn and "ON" or "OFF") end)
local FloatBtn = CreateToggle("Float", function() floatOn = not floatOn; FloatBtn.Text = "Float: "..(floatOn and "ON" or "OFF") end)

-- Value Inputs
local function CreateInput(val, pos, key)
    local tb = Instance.new("TextBox", MainFrame)
    tb.Size = UDim2.new(0, 40, 0, 20); tb.Position = pos; tb.Text = val; tb.BackgroundColor3 = Color3.fromRGB(30, 30, 40); tb.TextColor3 = Color3.new(1,1,1)
    tb:GetPropertyChangedSignal("Text"):Connect(function() Config.Values[key] = tb.Text end)
end
CreateInput(Config.Values.MoveStuds, UDim2.new(0.74, 0, 0.38, 0), "MoveStuds")

-- [[ 5. MOBILE-ONLY DRAGGABLE SQUARES ]] --
if UserInputService.TouchEnabled then
    local function CreateMobileSquare(text, dir, pos)
        local sq = Instance.new("TextButton", ScreenGui)
        sq.Size = UDim2.new(0, 85, 0, 85); sq.Position = pos
        sq.BackgroundColor3 = Color3.fromRGB(120, 0, 255); sq.Text = text
        sq.TextColor3 = Color3.new(1,1,1); sq.BorderSizePixel = 2
        Instance.new("UICorner", sq)

        -- Draggable Logic
        local drag, startPos, startFramePos
        sq.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch then drag = true; startPos = i.Position; startFramePos = sq.Position end end)
        UserInputService.InputChanged:Connect(function(i) if drag and i.UserInputType == Enum.UserInputType.Touch then local dt = i.Position - startPos; sq.Position = UDim2.new(startFramePos.X.Scale, startFramePos.X.Offset + dt.X, startFramePos.Y.Scale, startFramePos.Y.Offset + dt.Y) end end)
        UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch then drag = false end end)

        sq.MouseButton1Click:Connect(function() walkBurst(dir) end)
    end
    CreateMobileSquare("AUTO LEFT", 1, UDim2.new(0.8, 0, 0.3, 0))
    CreateMobileSquare("AUTO RIGHT", -1, UDim2.new(0.8, 0, 0.45, 0))
end

-- [[ 6. RUNTIME & BINDS ]] --
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode.Name == Config.Binds.MoveRight then walkBurst(-1)
    elseif input.KeyCode.Name == Config.Binds.MoveLeft then walkBurst(1)
    elseif input.KeyCode == Enum.KeyCode.LeftControl then MainFrame.Visible = not MainFrame.Visible end
end)

RunService.Heartbeat:Connect(function()
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    local hrp, hum = char.HumanoidRootPart, char:FindFirstChild("Humanoid")
    if speedOn and hum then hum.WalkSpeed = tonumber(Config.Values.Speed) or 16 end
    if stealOn then pcall(function() for _, v in pairs(workspace:GetDescendants()) do if v:IsA("ProximityPrompt") and (hrp.Position - v.Parent.Position).Magnitude < 15 then fireproximityprompt(v) end end end) end
    if floatOn then hrp.Velocity = Vector3.new(hrp.Velocity.X, 0, hrp.Velocity.Z); hrp.CFrame = hrp.CFrame * CFrame.new(0, 0.05, 0) end
end)

print("SABVERSE FINAL COMBINED: Mobile Squares & PC Binds Active.")
