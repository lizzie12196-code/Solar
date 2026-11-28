--========================================================
-- SOLAR | Made by liz :3
-- Galaxy UI Edition
-- Client-side interface
--========================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local TeleportService = game:GetService("TeleportService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

--========================================================
-- MM2 ROLE DATA
--========================================================

local CurrentRoundClient = require(
    ReplicatedStorage:WaitForChild("Modules"):WaitForChild("CurrentRoundClient")
)

local function GetRoundData(plr)
    local data = CurrentRoundClient.PlayerData
    if not data then return nil end
    return data[plr.Name]
end

--========================================================
-- CONFIGURATION
--========================================================

local Config = {
    Speed = 16,
    JumpPower = 50,

    ESP = false,
    ESPNames = true,
    ESPDistance = true,
    ESPThroughWalls = true,
    ShowRoles = true,
    GunChams = false,

    Noclip = false,
    AntiFling = false,
    ClickTP = false,

    UIVisible = true,
}

--========================================================
-- THEME
--========================================================

local Theme = {
    Background = Color3.fromRGB(9, 7, 19),
    Background2 = Color3.fromRGB(17, 11, 34),

    Sidebar = Color3.fromRGB(13, 10, 25),

    Panel = Color3.fromRGB(29, 19, 48),
    Panel2 = Color3.fromRGB(39, 25, 62),
    Panel3 = Color3.fromRGB(51, 32, 79),

    Purple = Color3.fromRGB(177, 91, 255),
    PurpleLight = Color3.fromRGB(205, 139, 255),
    Pink = Color3.fromRGB(255, 91, 190),

    Green = Color3.fromRGB(77, 255, 165),
    Red = Color3.fromRGB(255, 85, 110),
    Blue = Color3.fromRGB(90, 165, 255),
    Gold = Color3.fromRGB(255, 195, 80),

    White = Color3.fromRGB(245, 238, 255),
    Muted = Color3.fromRGB(155, 140, 180),
    DarkMuted = Color3.fromRGB(100, 85, 125),
}

local Highlights = {}
local GunHighlights = {}
local OriginalCollision = {}

local CurrentTab = "Dashboard"
local SelectedPlayer = nil
local Spectating = false

local SelectedHighlight = nil
local SelectedBillboard = nil
local SelectedBillboardText = nil

local PlayerDropdownRefresh = nil
local SavedSettings = nil

--========================================================
-- GUI SETUP
--========================================================

local old = PlayerGui:FindFirstChild("SolarUI")
if old then
    old:Destroy()
end

local GUI = Instance.new("ScreenGui")
GUI.Name = "SolarUI"
GUI.ResetOnSpawn = false
GUI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
GUI.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(850, 570)
Main.Position = UDim2.new(0.5, -425, 0.5, -285)
Main.BackgroundColor3 = Theme.Background
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Parent = GUI

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 16)
MainCorner.Parent = Main

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Theme.Purple
MainStroke.Transparency = 0.25
MainStroke.Thickness = 1.5
MainStroke.Parent = Main

local MainGradient = Instance.new("UIGradient")
MainGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 13, 46)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(12, 10, 27)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(25, 11, 43)),
})
MainGradient.Rotation = 35
MainGradient.Parent = Main

--========================================================
-- GALAXY BACKGROUND
--========================================================

local Galaxy = Instance.new("Frame")
Galaxy.Name = "GalaxyBackground"
Galaxy.Size = UDim2.fromScale(1, 1)
Galaxy.BackgroundTransparency = 1
Galaxy.ZIndex = 0
Galaxy.Parent = Main

local function CreateNebula(position, size, color, transparency)
    local blob = Instance.new("Frame")
    blob.AnchorPoint = Vector2.new(0.5, 0.5)
    blob.Position = position
    blob.Size = size
    blob.BackgroundColor3 = color
    blob.BackgroundTransparency = transparency
    blob.BorderSizePixel = 0
    blob.ZIndex = 0
    blob.Parent = Galaxy

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = blob

    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, color),
        ColorSequenceKeypoint.new(1, Theme.Background),
    })
    gradient.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.35),
        NumberSequenceKeypoint.new(1, 1),
    })
    gradient.Rotation = 45
    gradient.Parent = blob
end

CreateNebula(
    UDim2.new(0.82, 0, 0.85, 0),
    UDim2.fromOffset(430, 250),
    Color3.fromRGB(111, 35, 190),
    0.68
)

CreateNebula(
    UDim2.new(0.34, 0, 0.22, 0),
    UDim2.fromOffset(350, 220),
    Color3.fromRGB(75, 37, 145),
    0.78
)

CreateNebula(
    UDim2.new(0.98, 0, 0.12, 0),
    UDim2.fromOffset(280, 250),
    Color3.fromRGB(135, 40, 170),
    0.82
)

-- Small stars
math.randomseed(os.clock() * 100000)

for i = 1, 95 do
    local star = Instance.new("Frame")
    local size = math.random(1, 3)

    star.Size = UDim2.fromOffset(size, size)
    star.Position = UDim2.new(
        math.random(),
        0,
        math.random(),
        0
    )
    star.BackgroundColor3 = Color3.fromRGB(
        math.random(190, 255),
        math.random(180, 235),
        255
    )
    star.BackgroundTransparency = math.random(20, 65) / 100
    star.BorderSizePixel = 0
    star.ZIndex = 1
    star.Parent = Galaxy

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = star
end

--========================================================
-- FIX GALAXY UI LAYERING
--========================================================

-- Keep galaxy decorations behind every interface element.
Galaxy.ZIndex = 0

for _, object in ipairs(Galaxy:GetDescendants()) do
    if object:IsA("GuiObject") then
        object.ZIndex = 0
    end
end

-- Bring the actual interface above the background.
Header.ZIndex = 5
Sidebar.ZIndex = 3
Content.ZIndex = 3

-- Make sure the content can scroll to all its elements.
Content.AutomaticCanvasSize = Enum.AutomaticSize.None

ContentLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    Content.CanvasSize = UDim2.new(
        0, 0,
        0, ContentLayout.AbsoluteContentSize.Y + 25
    )
end)

--========================================================
-- UI HELPERS
--========================================================

local function Corner(object, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius or 9)
    corner.Parent = object
    return corner
end

local function Stroke(object, color, transparency, thickness)
    local stroke = Instance.new("UIStroke")
    stroke.Color = color or Theme.Purple
    stroke.Transparency = transparency or 0.5
    stroke.Thickness = thickness or 1
    stroke.Parent = object
    return stroke
end

local function Gradient(object, first, second, rotation)
    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, first),
        ColorSequenceKeypoint.new(1, second),
    })
    gradient.Rotation = rotation or 0
    gradient.Parent = object
    return gradient
end

local function Tween(object, properties, duration)
    local tween = TweenService:Create(
        object,
        TweenInfo.new(duration or 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        properties
    )
    tween:Play()
    return tween
end

local function Label(parent, text, height, color, textSize)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, height or 25)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = color or Theme.White
    label.TextSize = textSize or 12
    label.Font = Enum.Font.GothamMedium
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = parent
    return label
end

local function Section(text)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 34)
    holder.BackgroundTransparency = 1
    holder.Parent = Content

    local label = Label(holder, string.upper(text), 30, Theme.PurpleLight, 11)
    label.Font = Enum.Font.GothamBold

    local line = Instance.new("Frame")
    line.Size = UDim2.new(1, -5, 0, 1)
    line.Position = UDim2.new(0, 0, 1, -2)
    line.BackgroundColor3 = Theme.Purple
    line.BackgroundTransparency = 0.65
    line.BorderSizePixel = 0
    line.Parent = holder
end

local function Card(title, description)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 82)
    frame.BackgroundColor3 = Theme.Panel
    frame.BackgroundTransparency = 0.08
    frame.BorderSizePixel = 0
    frame.Parent = Content

    Corner(frame, 11)
    Stroke(frame, Theme.Purple, 0.72, 1)

    local cardGradient = Instance.new("UIGradient")
    cardGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Theme.Panel2),
        ColorSequenceKeypoint.new(1, Theme.Panel),
    })
    cardGradient.Rotation = 20
    cardGradient.Parent = frame

    local accent = Instance.new("Frame")
    accent.Size = UDim2.new(0, 3, 1, -22)
    accent.Position = UDim2.fromOffset(0, 11)
    accent.BackgroundColor3 = Theme.Purple
    accent.BorderSizePixel = 0
    accent.Parent = frame
    Corner(accent, 3)

    local name = Instance.new("TextLabel")
    name.Position = UDim2.fromOffset(15, 12)
    name.Size = UDim2.new(1, -30, 0, 22)
    name.BackgroundTransparency = 1
    name.Text = title
    name.TextColor3 = Theme.White
    name.TextSize = 13
    name.Font = Enum.Font.GothamBold
    name.TextXAlignment = Enum.TextXAlignment.Left
    name.Parent = frame

    local desc = Instance.new("TextLabel")
    desc.Position = UDim2.fromOffset(15, 37)
    desc.Size = UDim2.new(1, -30, 0, 34)
    desc.BackgroundTransparency = 1
    desc.Text = description
    desc.TextColor3 = Theme.Muted
    desc.TextSize = 11
    desc.Font = Enum.Font.Gotham
    desc.TextXAlignment = Enum.TextXAlignment.Left
    desc.TextYAlignment = Enum.TextYAlignment.Top
    desc.TextWrapped = true
    desc.Parent = frame

    return frame
end

local function Button(parent, text, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, 0, 0, 39)
    button.BackgroundColor3 = Theme.Panel2
    button.BackgroundTransparency = 0.05
    button.BorderSizePixel = 0
    button.Text = text
    button.TextColor3 = Theme.White
    button.TextSize = 11
    button.Font = Enum.Font.GothamBold
    button.AutoButtonColor = false
    button.Parent = parent

    Corner(button, 8)
    local outline = Stroke(button, Theme.Purple, 0.75, 1)

    button.MouseEnter:Connect(function()
        Tween(button, {
            BackgroundColor3 = Theme.Panel3,
        }, 0.15)
        Tween(outline, {
            Transparency = 0.25,
        }, 0.15)
    end)

    button.MouseLeave:Connect(function()
        Tween(button, {
            BackgroundColor3 = Theme.Panel2,
        }, 0.15)
        Tween(outline, {
            Transparency = 0.75,
        }, 0.15)
    end)

    button.MouseButton1Click:Connect(callback)
    return button
end

local function Toggle(title, description, initial, callback)
    local frame = Card(title, description)
    local state = initial

    local toggle = Instance.new("TextButton")
    toggle.Size = UDim2.fromOffset(48, 25)
    toggle.Position = UDim2.new(1, -64, 0.5, -12)
    toggle.BackgroundColor3 = state and Theme.Purple or Theme.Panel3
    toggle.BorderSizePixel = 0
    toggle.Text = ""
    toggle.AutoButtonColor = false
    toggle.Parent = frame
    Corner(toggle, 20)

    local dot = Instance.new("Frame")
    dot.Size = UDim2.fromOffset(19, 19)
    dot.Position = state and UDim2.new(1, -22, 0, 3) or UDim2.fromOffset(3, 3)
    dot.BackgroundColor3 = Theme.White
    dot.BorderSizePixel = 0
    dot.Parent = toggle
    Corner(dot, 20)

    local function SetState(value, fireCallback)
        state = value

        Tween(toggle, {
            BackgroundColor3 = state and Theme.Purple or Theme.Panel3,
        }, 0.15)

        Tween(dot, {
            Position = state and UDim2.new(1, -22, 0, 3)
                or UDim2.fromOffset(3, 3),
        }, 0.15)

        if fireCallback then
            callback(state)
        end
    end

    toggle.MouseButton1Click:Connect(function()
        SetState(not state, true)
    end)

    return function(newState)
        if newState == nil then
            return state
        end

        SetState(newState, true)
        return state
    end
end

--========================================================
-- HEADER
--========================================================

local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 70)
Header.BackgroundColor3 = Color3.fromRGB(18, 12, 32)
Header.BackgroundTransparency = 0.05
Header.BorderSizePixel = 0
Header.ZIndex = 5
Header.Parent = Main

Gradient(Header, Color3.fromRGB(37, 17, 61), Color3.fromRGB(15, 12, 28), 0)

local HeaderLine = Instance.new("Frame")
HeaderLine.Size = UDim2.new(1, 0, 0, 1)
HeaderLine.Position = UDim2.new(0, 0, 1, -1)
HeaderLine.BackgroundColor3 = Theme.Purple
HeaderLine.BackgroundTransparency = 0.55
HeaderLine.BorderSizePixel = 0
HeaderLine.Parent = Header

local Logo = Instance.new("Frame")
Logo.Size = UDim2.fromOffset(38, 38)
Logo.Position = UDim2.fromOffset(17, 15)
Logo.BackgroundColor3 = Theme.Panel3
Logo.BorderSizePixel = 0
Logo.Parent = Header
Corner(Logo, 11)
Stroke(Logo, Theme.Purple, 0.2, 1.3)

local LogoText = Instance.new("TextLabel")
LogoText.Size = UDim2.fromScale(1, 1)
LogoText.BackgroundTransparency = 1
LogoText.Text = "✦"
LogoText.TextColor3 = Theme.PurpleLight
LogoText.TextSize = 25
LogoText.Font = Enum.Font.GothamBlack
LogoText.Parent = Logo

local Title = Instance.new("TextLabel")
Title.Size = UDim2.fromOffset(200, 30)
Title.Position = UDim2.fromOffset(65, 10)
Title.BackgroundTransparency = 1
Title.Text = "SOLAR"
Title.TextColor3 = Theme.White
Title.TextSize = 23
Title.Font = Enum.Font.GothamBlack
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local Creator = Instance.new("TextLabel")
Creator.Size = UDim2.fromOffset(200, 18)
Creator.Position = UDim2.fromOffset(67, 39)
Creator.BackgroundTransparency = 1
Creator.Text = "Made by liz :3"
Creator.TextColor3 = Theme.Pink
Creator.TextSize = 10
Creator.Font = Enum.Font.GothamMedium
Creator.TextXAlignment = Enum.TextXAlignment.Left
Creator.Parent = Header

local Status = Instance.new("TextLabel")
Status.Size = UDim2.fromOffset(142, 25)
Status.Position = UDim2.new(1, -190, 0, 22)
Status.BackgroundColor3 = Color3.fromRGB(20, 62, 48)
Status.Text = "● SYSTEM ONLINE"
Status.TextColor3 = Theme.Green
Status.TextSize = 9
Status.Font = Enum.Font.GothamBold
Status.Parent = Header
Corner(Status, 20)
Stroke(Status, Theme.Green, 0.75, 1)

local Minimize = Instance.new("TextButton")
Minimize.Size = UDim2.fromOffset(27, 27)
Minimize.Position = UDim2.new(1, -43, 0, 21)
Minimize.BackgroundTransparency = 1
Minimize.Text = "—"
Minimize.TextColor3 = Theme.Muted
Minimize.TextSize = 17
Minimize.Font = Enum.Font.GothamBold
Minimize.Parent = Header

Minimize.MouseButton1Click:Connect(function()
    Main.Visible = false
    Config.UIVisible = false
end)

local function SetStatus(message, good)
    if not Status or not Status.Parent then return end

    Status.Text = message
    Status.TextColor3 = good and Theme.Green or Theme.Red
    Status.BackgroundColor3 = good
        and Color3.fromRGB(20, 62, 48)
        or Color3.fromRGB(72, 27, 46)
end

--========================================================
-- SIDEBAR
--========================================================

local Sidebar = Instance.new("Frame")
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(0, 65, 1, -70)
Sidebar.Position = UDim2.fromOffset(0, 70)
Sidebar.BackgroundColor3 = Theme.Sidebar
Sidebar.BackgroundTransparency = 0.04
Sidebar.BorderSizePixel = 0
Sidebar.Parent = Main

local SidebarLine = Instance.new("Frame")
SidebarLine.Size = UDim2.new(0, 1, 1, 0)
SidebarLine.Position = UDim2.new(1, -1, 0, 0)
SidebarLine.BackgroundColor3 = Theme.Purple
SidebarLine.BackgroundTransparency = 0.72
SidebarLine.BorderSizePixel = 0
SidebarLine.Parent = Sidebar

local SidebarLayout = Instance.new("UIListLayout")
SidebarLayout.Padding = UDim.new(0, 9)
SidebarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
SidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
SidebarLayout.Parent = Sidebar

local SidebarPadding = Instance.new("UIPadding")
SidebarPadding.PaddingTop = UDim.new(0, 17)
SidebarPadding.Parent = Sidebar

--========================================================
-- CONTENT AREA
--========================================================

local Content = Instance.new("ScrollingFrame")
Content.Name = "Content"
Content.Size = UDim2.new(1, -83, 1, -88)
Content.Position = UDim2.fromOffset(75, 80)
Content.BackgroundTransparency = 1
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 3
Content.ScrollBarImageColor3 = Theme.Purple
Content.CanvasSize = UDim2.new()
Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
Content.Parent = Main

local ContentPadding = Instance.new("UIPadding")
ContentPadding.PaddingLeft = UDim.new(0, 7)
ContentPadding.PaddingRight = UDim.new(0, 10)
ContentPadding.PaddingBottom = UDim.new(0, 18)
ContentPadding.Parent = Content

local ContentLayout = Instance.new("UIListLayout")
ContentLayout.Padding = UDim.new(0, 10)
ContentLayout.SortOrder = Enum.SortOrder.LayoutOrder
ContentLayout.Parent = Content

--========================================================
-- MOVEMENT CONTROLS
--========================================================

local function ApplySpeed()
    local humanoid = Player.Character
        and Player.Character:FindFirstChildOfClass("Humanoid")

    if humanoid then
        humanoid.WalkSpeed = Config.Speed
    end
end

local function ApplyJumpPower()
    local humanoid = Player.Character
        and Player.Character:FindFirstChildOfClass("Humanoid")

    if humanoid then
        humanoid.UseJumpPower = true
        humanoid.JumpPower = Config.JumpPower
    end
end

local function NumericControl(title, description, initial, minimum, maximum, callback)
    local frame = Card(title, description)
    frame.Size = UDim2.new(1, 0, 0, 112)

    local value = initial

    local input = Instance.new("TextBox")
    input.Size = UDim2.fromOffset(65, 27)
    input.Position = UDim2.new(1, -82, 0, 12)
    input.BackgroundColor3 = Theme.Panel3
    input.TextColor3 = Theme.Green
    input.Text = tostring(value)
    input.Font = Enum.Font.GothamBold
    input.TextSize = 12
    input.ClearTextOnFocus = false
    input.Parent = frame
    Corner(input, 7)
    Stroke(input, Theme.Purple, 0.7, 1)

    local slider = Instance.new("Frame")
    slider.Size = UDim2.new(1, -32, 0, 6)
    slider.Position = UDim2.fromOffset(16, 83)
    slider.BackgroundColor3 = Theme.Panel3
    slider.BorderSizePixel = 0
    slider.Parent = frame
    Corner(slider, 5)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = Theme.Purple
    fill.BorderSizePixel = 0
    fill.Parent = slider
    Corner(fill, 5)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(16, 16)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new(0, 0, 0.5, 0)
    knob.BackgroundColor3 = Theme.White
    knob.BorderSizePixel = 0
    knob.Parent = slider
    Corner(knob, 20)
    Stroke(knob, Theme.Purple, 0.2, 1)

    local function SetValue(newValue)
        value = math.clamp(math.floor(newValue), minimum, maximum)
        input.Text = tostring(value)

        local alpha = (value - minimum) / (maximum - minimum)
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        knob.Position = UDim2.new(alpha, 0, 0.5, 0)

        callback(value)
    end

    input.FocusLost:Connect(function()
        SetValue(tonumber(input.Text) or value)
    end)

    local dragging = false

    local function UpdateFromMouse()
        local alpha = math.clamp(
            (UIS:GetMouseLocation().X - slider.AbsolutePosition.X)
                / slider.AbsoluteSize.X,
            0,
            1
        )

        SetValue(minimum + alpha * (maximum - minimum))
    end

    knob.InputBegan:Connect(function(inputObject)
        if inputObject.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            UpdateFromMouse()
        end
    end)

    slider.InputBegan:Connect(function(inputObject)
        if inputObject.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            UpdateFromMouse()
        end
    end)

    UIS.InputChanged:Connect(function(inputObject)
        if dragging and inputObject.UserInputType == Enum.UserInputType.MouseMovement then
            UpdateFromMouse()
        end
    end)

    UIS.InputEnded:Connect(function(inputObject)
        if inputObject.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)

    SetValue(initial)
end

local function SpeedControl()
    Section("MOVEMENT SPEED")

    NumericControl(
        "WalkSpeed",
        "Adjust your character movement speed.",
        Config.Speed,
        16,
        200,
        function(value)
            Config.Speed = value
            ApplySpeed()
        end
    )
end

local function JumpPowerControl()
    Section("JUMP POWER")

    NumericControl(
        "JumpPower",
        "Adjust how high your character jumps.",
        Config.JumpPower,
        25,
        200,
        function(value)
            Config.JumpPower = value
            ApplyJumpPower()
        end
    )
end

--========================================================
-- ROLE DETECTION
--========================================================

local RoleColors = {
    Innocent = Color3.fromRGB(75, 240, 130),
    Sheriff = Color3.fromRGB(80, 165, 255),
    Murderer = Color3.fromRGB(255, 75, 90),
    Dead = Color3.fromRGB(145, 145, 160),
    Unknown = Color3.fromRGB(180, 170, 195),
}

local function GetRole(plr)
    local data = GetRoundData(plr)

    if not data then
        return "Unknown"
    end

    if data.Dead == true then
        return "Dead"
    end

    local role = data.Role

    if role == "Murderer"
        or role == "Sheriff"
        or role == "Innocent" then
        return role
    end

    return "Unknown"
end

local function GetRoleColor(plr)
    return RoleColors[GetRole(plr)] or RoleColors.Unknown
end

--========================================================
-- PLAYER ESP
--========================================================

local function ClearESP()
    for _, data in pairs(Highlights) do
        if data.Highlight then
            data.Highlight:Destroy()
        end

        if data.Billboard then
            data.Billboard:Destroy()
        end
    end

    table.clear(Highlights)
end

local function CreateESP(plr)
    if plr == Player or Highlights[plr] then return end

    local character = plr.Character
    if not character then return end

    local highlight = Instance.new("Highlight")
    highlight.Name = "SolarESP"
    highlight.Adornee = character
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.FillColor = GetRoleColor(plr)
    highlight.FillTransparency = 0.88
    highlight.OutlineColor = GetRoleColor(plr)
    highlight.OutlineTransparency = 0
    highlight.Enabled = Config.ESP
    highlight.Parent = GUI

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "SolarESPLabel"
    billboard.Size = UDim2.fromOffset(180, 55)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.Adornee = character:FindFirstChild("Head")
        or character:FindFirstChild("HumanoidRootPart")
    billboard.Enabled = Config.ESP
    billboard.Parent = GUI

    local text = Instance.new("TextLabel")
    text.Size = UDim2.fromScale(1, 1)
    text.BackgroundTransparency = 1
    text.TextColor3 = GetRoleColor(plr)
    text.TextStrokeTransparency = 0.25
    text.Font = Enum.Font.GothamBold
    text.TextSize = 12
    text.Parent = billboard

    Highlights[plr] = {
        Highlight = highlight,
        Billboard = billboard,
        Text = text,
    }
end

--========================================================
-- SELECTED PLAYER MARKER
--========================================================

local function ClearSelectedMarker()
    if SelectedHighlight then
        SelectedHighlight:Destroy()
        SelectedHighlight = nil
    end

    if SelectedBillboard then
        SelectedBillboard:Destroy()
        SelectedBillboard = nil
    end

    SelectedBillboardText = nil
end

local function UpdateSelectedPlayerMarker()
    if not SelectedPlayer
        or not SelectedPlayer.Parent
        or not SelectedPlayer.Character then

        ClearSelectedMarker()
        return
    end

    local character = SelectedPlayer.Character
    local roleColor = GetRoleColor(SelectedPlayer)

    if not SelectedHighlight or SelectedHighlight.Adornee ~= character then
        if SelectedHighlight then
            SelectedHighlight:Destroy()
        end

        SelectedHighlight = Instance.new("Highlight")
        SelectedHighlight.Name = "SolarSelectedPlayer"
        SelectedHighlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        SelectedHighlight.FillTransparency = 0.82
        SelectedHighlight.OutlineTransparency = 0
        SelectedHighlight.Parent = GUI
        SelectedHighlight.Adornee = character
    end

    SelectedHighlight.FillColor = roleColor
    SelectedHighlight.OutlineColor = roleColor
    SelectedHighlight.Enabled = true

    if not SelectedBillboard or not SelectedBillboard.Parent then
        SelectedBillboard = Instance.new("BillboardGui")
        SelectedBillboard.Name = "SolarSelectedPlayerLabel"
        SelectedBillboard.Size = UDim2.fromOffset(220, 34)
        SelectedBillboard.StudsOffset = Vector3.new(0, 4.2, 0)
        SelectedBillboard.AlwaysOnTop = true
        SelectedBillboard.Parent = GUI

        SelectedBillboardText = Instance.new("TextLabel")
        SelectedBillboardText.Size = UDim2.fromScale(1, 1)
        SelectedBillboardText.BackgroundTransparency = 1
        SelectedBillboardText.Font = Enum.Font.GothamBlack
        SelectedBillboardText.TextSize = 13
        SelectedBillboardText.TextStrokeTransparency = 0.15
        SelectedBillboardText.Parent = SelectedBillboard
    end

    SelectedBillboard.Adornee =
        character:FindFirstChild("Head")
        or character:FindFirstChild("HumanoidRootPart")

    SelectedBillboardText.TextColor3 = roleColor
    SelectedBillboardText.Text =
        "SELECTED  •  "
        .. SelectedPlayer.DisplayName
        .. "  •  "
        .. GetRole(SelectedPlayer)
end

--========================================================
-- UPDATE ESP
--========================================================

local function UpdateESP()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= Player and plr.Character then
            CreateESP(plr)

            local data = Highlights[plr]

            if data then
                local role = GetRole(plr)
                local roleColor = RoleColors[role] or RoleColors.Unknown

                data.Highlight.Enabled = Config.ESP
                data.Highlight.DepthMode = Config.ESPThroughWalls
                    and Enum.HighlightDepthMode.AlwaysOnTop
                    or Enum.HighlightDepthMode.Occluded

                data.Highlight.FillColor = roleColor
                data.Highlight.OutlineColor = roleColor

                local root = plr.Character:FindFirstChild("HumanoidRootPart")
                local distance = ""

                if root and Player.Character then
                    local myRoot = Player.Character:FindFirstChild("HumanoidRootPart")

                    if myRoot then
                        distance = math.floor(
                            (root.Position - myRoot.Position).Magnitude
                        ) .. " studs"
                    end
                end

                local lines = {}

                if Config.ESPNames then
                    table.insert(lines, plr.DisplayName)
                end

                if Config.ShowRoles then
                    table.insert(lines, role)
                end

                if Config.ESPDistance then
                    table.insert(lines, distance)
                end

                data.Text.Text = table.concat(lines, "\n")
                data.Text.TextColor3 = roleColor
                data.Billboard.Enabled = Config.ESP
                data.Billboard.AlwaysOnTop = Config.ESPThroughWalls
                data.Billboard.Adornee =
                    plr.Character:FindFirstChild("Head") or root
            end
        end
    end

    for plr, data in pairs(Highlights) do
        if not plr.Parent or not plr.Character then
            if data.Highlight then data.Highlight:Destroy() end
            if data.Billboard then data.Billboard:Destroy() end
            Highlights[plr] = nil
        end
    end

    UpdateSelectedPlayerMarker()
end

--========================================================
-- DROPPED GUN CHAMS
--========================================================

local GunNames = {
    gundrop = true,
    droppedgun = true,
    gunpickup = true,
    gun_drop = true,
}

local function IsInsideCharacter(object)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.Character and object:IsDescendantOf(plr.Character) then
            return true
        end
    end

    return false
end

local function GetGunAdornee(object)
    if object:IsA("Model") or object:IsA("BasePart") then
        return object
    end

    if object:IsA("Tool") then
        return object:FindFirstChild("Handle")
    end

    return nil
end

local function UpdateGunChams()
    if not Config.GunChams then
        for object, highlight in pairs(GunHighlights) do
            highlight:Destroy()
            GunHighlights[object] = nil
        end
        return
    end

    local found = {}

    for _, object in ipairs(Workspace:GetDescendants()) do
        local name = string.lower(object.Name)

        if GunNames[name] and not IsInsideCharacter(object) then
            local adornee = GetGunAdornee(object)

            if adornee then
                found[object] = true

                if not GunHighlights[object] then
                    local highlight = Instance.new("Highlight")
                    highlight.Name = "SolarGunChams"
                    highlight.Adornee = adornee
                    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    highlight.FillColor = Theme.Gold
                    highlight.OutlineColor = Color3.fromRGB(255, 230, 130)
                    highlight.FillTransparency = 0.35
                    highlight.OutlineTransparency = 0
                    highlight.Parent = GUI

                    GunHighlights[object] = highlight
                else
                    GunHighlights[object].Adornee = adornee
                end
            end
        end
    end

    for object, highlight in pairs(GunHighlights) do
        if not found[object] or not object.Parent then
            highlight:Destroy()
            GunHighlights[object] = nil
        end
    end
end

--========================================================
-- SPECTATING
--========================================================

local function StopSpectating()
    Spectating = false

    local camera = Workspace.CurrentCamera
    local character = Player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")

    if camera and humanoid then
        camera.CameraType = Enum.CameraType.Custom
        camera.CameraSubject = humanoid
    end

    SetStatus("● SYSTEM ONLINE", true)
end

local function StartSpectating()
    if not SelectedPlayer or not SelectedPlayer.Parent then
        SetStatus("SELECT A PLAYER FIRST", false)
        return
    end

    local character = SelectedPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")

    if not humanoid then
        SetStatus("PLAYER CHARACTER NOT FOUND", false)
        return
    end

    local camera = Workspace.CurrentCamera
    if not camera then return end

    Spectating = true
    camera.CameraType = Enum.CameraType.Custom
    camera.CameraSubject = humanoid

    SetStatus("● SPECTATING", true)
end

--========================================================
-- SETTINGS SAVE / RESTORE
--========================================================

local function SaveSettings()
    SavedSettings = {}

    for key, value in pairs(Config) do
        SavedSettings[key] = value
    end

    SetStatus("● SETTINGS SAVED", true)
end

local function RestoreSettings()
    if not SavedSettings then
        SetStatus("NO SAVED SETTINGS", false)
        return
    end

    for key, value in pairs(SavedSettings) do
        Config[key] = value
    end

    ApplySpeed()
    ApplyJumpPower()
    UpdateESP()
    UpdateGunChams()

    SetStatus("● SETTINGS RESTORED", true)
end

--========================================================
-- TAB DEFINITIONS
--========================================================

local Tabs = {
    {Name = "Dashboard", Icon = "⌂"},
    {Name = "Visuals", Icon = "◈"},
    {Name = "Movement", Icon = "✧"},
    {Name = "Player Tools", Icon = "♙"},
    {Name = "Spectate", Icon = "◎"},
    {Name = "Combat", Icon = "✦"},
    {Name = "Settings", Icon = "⚙"},
}

local TabButtons = {}
local TabTitles = {}

local function ClearContent()
    for _, child in ipairs(Content:GetChildren()) do
        if not child:IsA("UIListLayout")
            and not child:IsA("UIPadding") then
            child:Destroy()
        end
    end
end

local function StatCard(title, value, icon, accent)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0.32, -5, 0, 86)
    frame.BackgroundColor3 = Theme.Panel
    frame.BackgroundTransparency = 0.05
    frame.BorderSizePixel = 0
    frame.Parent = Content

    Corner(frame, 11)
    Stroke(frame, accent, 0.65, 1)

    local iconBox = Instance.new("Frame")
    iconBox.Size = UDim2.fromOffset(34, 34)
    iconBox.Position = UDim2.fromOffset(12, 12)
    iconBox.BackgroundColor3 = Theme.Panel3
    iconBox.Parent = frame
    Corner(iconBox, 9)

    local iconLabel = Instance.new("TextLabel")
    iconLabel.Size = UDim2.fromScale(1, 1)
    iconLabel.BackgroundTransparency = 1
    iconLabel.Text = icon
    iconLabel.TextColor3 = accent
    iconLabel.TextSize = 19
    iconLabel.Font = Enum.Font.GothamBold
    iconLabel.Parent = iconBox

    local number = Instance.new("TextLabel")
    number.Position = UDim2.fromOffset(56, 9)
    number.Size = UDim2.new(1, -65, 0, 31)
    number.BackgroundTransparency = 1
    number.Text = tostring(value)
    number.TextColor3 = accent
    number.TextSize = 21
    number.Font = Enum.Font.GothamBlack
    number.TextXAlignment = Enum.TextXAlignment.Left
    number.Parent = frame

    local caption = Instance.new("TextLabel")
    caption.Position = UDim2.fromOffset(57, 43)
    caption.Size = UDim2.new(1, -65, 0, 20)
    caption.BackgroundTransparency = 1
    caption.Text = string.upper(title)
    caption.TextColor3 = Theme.Muted
    caption.TextSize = 8
    caption.Font = Enum.Font.GothamBold
    caption.TextXAlignment = Enum.TextXAlignment.Left
    caption.Parent = frame

    return frame, number
end

--========================================================
-- TAB CONTENT
--========================================================

local function RefreshTabs()
    for name, button in pairs(TabButtons) do
        local active = name == CurrentTab

        button.BackgroundColor3 = active and Theme.Panel3 or Theme.Sidebar
        button.TextColor3 = active and Theme.PurpleLight or Theme.Muted

        local stroke = button:FindFirstChild("ActiveStroke")
        if stroke then
            stroke.Transparency = active and 0.15 or 1
        end

        local indicator = button:FindFirstChild("Indicator")
        if indicator then
            indicator.Visible = active
        end
    end

    ClearContent()

    --====================================================
    -- DASHBOARD
    --====================================================

    if CurrentTab == "Dashboard" then
        local heading = Instance.new("Frame")
        heading.Size = UDim2.new(1, 0, 0, 48)
        heading.BackgroundTransparency = 1
        heading.Parent = Content

        local headingTitle = Label(heading, "Dashboard", 27, Theme.White, 21)
        headingTitle.Font = Enum.Font.GothamBlack

        local subtitle = Instance.new("TextLabel")
        subtitle.Position = UDim2.fromOffset(0, 27)
        subtitle.Size = UDim2.new(1, 0, 0, 17)
        subtitle.BackgroundTransparency = 1
        subtitle.Text = "Overview and quick controls"
        subtitle.TextColor3 = Theme.Muted
        subtitle.TextSize = 10
        subtitle.Font = Enum.Font.Gotham
        subtitle.TextXAlignment = Enum.TextXAlignment.Left
        subtitle.Parent = heading

        Section("LIVE STATISTICS")

        local stats = Instance.new("Frame")
        stats.Size = UDim2.new(1, 0, 0, 86)
        stats.BackgroundTransparency = 1
        stats.Parent = Content

        local statsLayout = Instance.new("UIListLayout")
        statsLayout.FillDirection = Enum.FillDirection.Horizontal
        statsLayout.Padding = UDim.new(0, 9)
        statsLayout.SortOrder = Enum.SortOrder.LayoutOrder
        statsLayout.Parent = stats

        local stat1, playerCount = StatCard(
            "Players",
            #Players:GetPlayers(),
            "♙",
            Theme.Green
        )
        stat1.Parent = stats

        local stat2, roleCount = StatCard(
            "Selected",
            SelectedPlayer and "1" or "0",
            "◎",
            Theme.PurpleLight
        )
        stat2.Parent = stats

        local stat3, modeCount = StatCard(
            "ESP",
            Config.ESP and "ON" or "OFF",
            "◈",
            Theme.Blue
        )
        stat3.Parent = stats

        Section("QUICK ACTIONS")

        Button(Content, "◈   OPEN VISUAL SETTINGS", function()
            CurrentTab = "Visuals"
            RefreshTabs()
        end)

        Button(Content, "✧   OPEN MOVEMENT SETTINGS", function()
            CurrentTab = "Movement"
            RefreshTabs()
        end)

        Button(Content, "◎   OPEN PLAYER TOOLS", function()
            CurrentTab = "Player Tools"
            RefreshTabs()
        end)

        Section("SYSTEM INFORMATION")

        Card(
            "Welcome, " .. Player.DisplayName,
            "SOLAR is running locally. Your interface and visual settings are ready."
        )

        Card(
            "Current Server",
            "Place ID: " .. tostring(game.PlaceId)
                .. "  •  Players: " .. tostring(#Players:GetPlayers())
        )

        Card(
            "Keyboard Shortcut",
            "Press RIGHT CONTROL to hide or show the SOLAR window."
        )

    --====================================================
    -- VISUALS
    --====================================================

    elseif CurrentTab == "Visuals" then
        Section("PLAYER ESP")

        Toggle(
            "Player ESP",
            "Highlight other players.",
            Config.ESP,
            function(value)
                Config.ESP = value
                UpdateESP()
            end
        )

        Toggle(
            "Show Names",
            "Display player display names.",
            Config.ESPNames,
            function(value)
                Config.ESPNames = value
                UpdateESP()
            end
        )

        Toggle(
            "Show Roles",
            "Display detected MM2 roles and death status.",
            Config.ShowRoles,
            function(value)
                Config.ShowRoles = value
                UpdateESP()
            end
        )

        Toggle(
            "Show Distance",
            "Display distance from your character.",
            Config.ESPDistance,
            function(value)
                Config.ESPDistance = value
                UpdateESP()
            end
        )

        Toggle(
            "Through Walls",
            "Use always-on-top player outlines.",
            Config.ESPThroughWalls,
            function(value)
                Config.ESPThroughWalls = value
                UpdateESP()
            end
        )

        Section("DROPPED GUN VISUALS")

        Toggle(
            "Gun Chams",
            "Highlight recognized dropped-gun objects.",
            Config.GunChams,
            function(value)
                Config.GunChams = value
                UpdateGunChams()
            end
        )

        Card(
            "Gun Chams Appearance",
            "Dropped guns use a gold fill and bright gold outline."
        )

        Button(Content, "↻   REFRESH VISUALS", function()
            UpdateESP()
            UpdateGunChams()
            SetStatus("● VISUALS REFRESHED", true)
        end)

    --====================================================
    -- MOVEMENT
    --====================================================

    elseif CurrentTab == "Movement" then
        SpeedControl()
        JumpPowerControl()

        Section("MOVEMENT OPTIONS")

        Toggle(
            "Anti-Fling",
            "Reduce sudden physics movement on your character.",
            Config.AntiFling,
            function(value)
                Config.AntiFling = value
            end
        )

        Toggle(
            "Noclip",
            "Locally disable character part collisions.",
            Config.Noclip,
            function(value)
                Config.Noclip = value
            end
        )

        Section("TELEPORT")

        Toggle(
            "Click TP",
            "Click a location in the 3D world to move locally.",
            Config.ClickTP,
            function(value)
                Config.ClickTP = value
            end
        )

        Button(Content, "RESET MOVEMENT VALUES", function()
            Config.Speed = 16
            Config.JumpPower = 50
            ApplySpeed()
            ApplyJumpPower()

            CurrentTab = "Movement"
            RefreshTabs()
            SetStatus("● MOVEMENT RESET", true)
        end)

    --====================================================
    -- PLAYER TOOLS
    --====================================================

    elseif CurrentTab == "Player Tools" then
        Section("PLAYER SELECTION")

        local selectedCard = Instance.new("Frame")
        selectedCard.Size = UDim2.new(1, 0, 0, 85)
        selectedCard.BackgroundColor3 = Theme.Panel
        selectedCard.BorderSizePixel = 0
        selectedCard.Parent = Content
        Corner(selectedCard, 11)
        Stroke(selectedCard, Theme.Purple, 0.65, 1)

        local selectedTitle = Instance.new("TextLabel")
        selectedTitle.Position = UDim2.fromOffset(14, 10)
        selectedTitle.Size = UDim2.new(1, -28, 0, 18)
        selectedTitle.BackgroundTransparency = 1
        selectedTitle.Text = "CURRENTLY SELECTED"
        selectedTitle.TextColor3 = Theme.Muted
        selectedTitle.Font = Enum.Font.GothamBold
        selectedTitle.TextSize = 9
        selectedTitle.TextXAlignment = Enum.TextXAlignment.Left
        selectedTitle.Parent = selectedCard

        local selectedLabel = Instance.new("TextLabel")
        selectedLabel.Position = UDim2.fromOffset(14, 31)
        selectedLabel.Size = UDim2.new(1, -28, 0, 25)
        selectedLabel.BackgroundTransparency = 1
        selectedLabel.Text = SelectedPlayer
            and (SelectedPlayer.DisplayName .. "  (@" .. SelectedPlayer.Name .. ")")
            or "No player selected"
        selectedLabel.TextColor3 =
            SelectedPlayer and GetRoleColor(SelectedPlayer) or Theme.White
        selectedLabel.Font = Enum.Font.GothamBlack
        selectedLabel.TextSize = 14
        selectedLabel.TextXAlignment = Enum.TextXAlignment.Left
        selectedLabel.TextTruncate = Enum.TextTruncate.AtEnd
        selectedLabel.Parent = selectedCard

        local selectedRole = Label(
            Content,
            "Role: " .. (SelectedPlayer and GetRole(SelectedPlayer) or "—"),
            25,
            Theme.Muted,
            10
        )

        local selectionButton = Button(Content, "SELECT PLAYER   ▼", function() end)

        local dropdown = Instance.new("Frame")
        dropdown.Name = "PlayerDropdown"
        dropdown.Size = UDim2.new(1, 0, 0, 0)
        dropdown.BackgroundColor3 = Theme.Panel
        dropdown.BorderSizePixel = 0
        dropdown.ClipsDescendants = true
        dropdown.Visible = false
        dropdown.Parent = Content
        Corner(dropdown, 9)
        Stroke(dropdown, Theme.Purple, 0.6, 1)

        local search = Instance.new("TextBox")
        search.Name = "PlayerSearch"
        search.Size = UDim2.new(1, -12, 0, 32)
        search.Position = UDim2.fromOffset(6, 6)
        search.BackgroundColor3 = Theme.Panel3
        search.BorderSizePixel = 0
        search.PlaceholderText = "Search players..."
        search.PlaceholderColor3 = Theme.Muted
        search.Text = ""
        search.TextColor3 = Theme.White
        search.Font = Enum.Font.Gotham
        search.TextSize = 11
        search.ClearTextOnFocus = false
        search.Parent = dropdown
        Corner(search, 7)

        local playerScroll = Instance.new("ScrollingFrame")
        playerScroll.Name = "PlayerList"
        playerScroll.Position = UDim2.fromOffset(6, 44)
        playerScroll.Size = UDim2.new(1, -12, 1, -50)
        playerScroll.BackgroundTransparency = 1
        playerScroll.BorderSizePixel = 0
        playerScroll.ScrollBarThickness = 3
        playerScroll.ScrollBarImageColor3 = Theme.Purple
        playerScroll.CanvasSize = UDim2.new()
        playerScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
        playerScroll.Parent = dropdown

        local playerLayout = Instance.new("UIListLayout")
        playerLayout.Padding = UDim.new(0, 5)
        playerLayout.SortOrder = Enum.SortOrder.LayoutOrder
        playerLayout.Parent = playerScroll

        local function RefreshPlayers()
            for _, child in ipairs(playerScroll:GetChildren()) do
                if child:IsA("TextButton") or child:IsA("TextLabel") then
                    child:Destroy()
                end
            end

            local query = string.lower(search.Text)
            local matches = 0

            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= Player then
                    local searchable =
                        string.lower(plr.DisplayName .. " " .. plr.Name)

                    if query == ""
                        or string.find(searchable, query, 1, true) then

                        matches += 1

                        local role = GetRole(plr)

                        local choice = Instance.new("TextButton")
                        choice.Name = "PlayerChoice"
                        choice.Size = UDim2.new(1, -4, 0, 36)
                        choice.BackgroundColor3 = Theme.Panel2
                        choice.BorderSizePixel = 0
                        choice.Text =
                            "  " .. plr.DisplayName
                            .. "  (@" .. plr.Name .. ")  •  " .. role
                        choice.TextColor3 =
                            RoleColors[role] or RoleColors.Unknown
                        choice.Font = Enum.Font.GothamBold
                        choice.TextSize = 10
                        choice.TextXAlignment = Enum.TextXAlignment.Left
                        choice.LayoutOrder = matches
                        choice.Parent = playerScroll
                        Corner(choice, 7)

                        choice.MouseButton1Click:Connect(function()
                            SelectedPlayer = plr

                            selectedLabel.Text =
                                plr.DisplayName .. "  (@" .. plr.Name .. ")"
                            selectedLabel.TextColor3 = GetRoleColor(plr)
                            selectedRole.Text = "Role: " .. GetRole(plr)

                            dropdown.Visible = false
                            dropdown.Size = UDim2.new(1, 0, 0, 0)
                            selectionButton.Text = "SELECT PLAYER   ▼"

                            UpdateSelectedPlayerMarker()
                        end)
                    end
                end
            end

            if matches == 0 then
                local empty = Instance.new("TextLabel")
                empty.Size = UDim2.new(1, -4, 0, 30)
                empty.BackgroundTransparency = 1
                empty.Text = query == ""
                    and "No other players in this server"
                    or "No matching players"
                empty.TextColor3 = Theme.Muted
                empty.Font = Enum.Font.Gotham
                empty.TextSize = 10
                empty.Parent = playerScroll
            end

            dropdown.Size = UDim2.new(
                1,
                0,
                0,
                50 + math.min(math.max(matches, 1), 5) * 40
            )

            playerScroll.CanvasPosition = Vector2.zero
        end

        PlayerDropdownRefresh = RefreshPlayers
        search:GetPropertyChangedSignal("Text"):Connect(RefreshPlayers)

        selectionButton.MouseButton1Click:Connect(function()
            dropdown.Visible = not dropdown.Visible

            if dropdown.Visible then
                search.Text = ""
                RefreshPlayers()
                selectionButton.Text = "SELECT PLAYER   ▲"
            else
                dropdown.Size = UDim2.new(1, 0, 0, 0)
                selectionButton.Text = "SELECT PLAYER   ▼"
            end
        end)

        Button(Content, "CLEAR SELECTED PLAYER", function()
            SelectedPlayer = nil
            selectedLabel.Text = "No player selected"
            selectedLabel.TextColor3 = Theme.White
            selectedRole.Text = "Role: —"
            UpdateSelectedPlayerMarker()
        end)

        Card(
            "Selection Highlight",
            "The selected player's outline and role label update live."
        )

    --====================================================
    -- SPECTATE
    --====================================================

    elseif CurrentTab == "Spectate" then
        Section("PLAYER SPECTATING")

        Card(
            "Selected Player",
            SelectedPlayer
                and (SelectedPlayer.DisplayName .. "  (@" .. SelectedPlayer.Name .. ")")
                or "No player selected. Select someone in Player Tools."
        )

        Button(Content, "◎   SPECTATE SELECTED PLAYER", StartSpectating)
        Button(Content, "■   STOP SPECTATING", StopSpectating)

        Card(
            "How It Works",
            "Choose a player in Player Tools, then press Spectate Selected Player."
        )

    --====================================================
    -- COMBAT
    --====================================================

    elseif CurrentTab == "Combat" then
        Section("COMBAT")

        Card(
            "Combat Controls",
            "Combat automation and weapon actions are not included."
        )

    --====================================================
    -- SETTINGS
    --====================================================

    elseif CurrentTab == "Settings" then
        Section("INTERFACE SETTINGS")

        Toggle(
            "Show Creator Credit",
            "Display Made by liz :3.",
            Creator.Visible,
            function(value)
                Creator.Visible = value
            end
        )

        Button(Content, "SAVE SETTINGS", SaveSettings)
        Button(Content, "RESTORE SAVED SETTINGS", RestoreSettings)

        Card(
            "Settings Storage",
            "Saved settings are kept only while this script is running. Permanent storage needs a supported data-storage system."
        )

        Section("SERVER OPTIONS")

        Button(Content, "REJOIN SERVER", function()
            SetStatus("REJOIN REQUESTED", true)

            local success, err = pcall(function()
                TeleportService:Teleport(game.PlaceId, Player)
            end)

            if not success then
                warn("[SOLAR] Rejoin failed:", err)
                SetStatus("REJOIN NOT AVAILABLE HERE", false)
            end
        end)

        Button(Content, "SERVER HOP", function()
            SetStatus("SERVER HOP NEEDS SERVER ACCESS", false)

            warn(
                "[SOLAR] A true public server browser and server hop "
                .. "cannot be implemented reliably in this LocalScript alone."
            )
        end)

        Card(
            "Server Hop Limitation",
            "Roblox public-server discovery and reliable joining require supported server-side or external access."
        )

        Section("INTERFACE CONTROLS")

        Button(Content, "HIDE SOLAR  •  RIGHT CONTROL", function()
            Main.Visible = false
            Config.UIVisible = false
        end)

        Button(Content, "RESET MOVEMENT", function()
            Config.Speed = 16
            Config.JumpPower = 50
            ApplySpeed()
            ApplyJumpPower()
            SetStatus("● MOVEMENT RESET", true)
        end)

        Button(Content, "CLOSE SOLAR", function()
            GUI:Destroy()
        end)
    end
end

--========================================================
-- SIDEBAR BUTTONS
--========================================================

for index, tab in ipairs(Tabs) do
    local button = Instance.new("TextButton")
    button.Name = tab.Name
    button.Size = UDim2.fromOffset(43, 43)
    button.BackgroundColor3 = Theme.Sidebar
    button.BorderSizePixel = 0
    button.Text = tab.Icon
    button.TextColor3 = Theme.Muted
    button.TextSize = 21
    button.Font = Enum.Font.GothamBold
    button.AutoButtonColor = false
    button.LayoutOrder = index
    button.Parent = Sidebar

    Corner(button, 11)

    local activeStroke = Stroke(button, Theme.Purple, 1, 1.2)
    activeStroke.Name = "ActiveStroke"

    local indicator = Instance.new("Frame")
    indicator.Name = "Indicator"
    indicator.Size = UDim2.new(0, 3, 0, 23)
    indicator.Position = UDim2.new(0, -2, 0.5, -11)
    indicator.BackgroundColor3 = Theme.PurpleLight
    indicator.BorderSizePixel = 0
    indicator.Visible = false
    indicator.Parent = button
    Corner(indicator, 4)

    local tooltip = Instance.new("TextLabel")
    tooltip.Size = UDim2.fromOffset(115, 25)
    tooltip.Position = UDim2.new(1, 9, 0.5, -12)
    tooltip.BackgroundColor3 = Theme.Panel3
    tooltip.Text = tab.Name
    tooltip.TextColor3 = Theme.White
    tooltip.TextSize = 10
    tooltip.Font = Enum.Font.GothamBold
    tooltip.Visible = false
    tooltip.ZIndex = 20
    tooltip.Parent = button
    Corner(tooltip, 6)
    Stroke(tooltip, Theme.Purple, 0.5, 1)

    button.MouseEnter:Connect(function()
        if CurrentTab ~= tab.Name then
            Tween(button, {
                BackgroundColor3 = Theme.Panel2,
                TextColor3 = Theme.PurpleLight,
            }, 0.15)
        end

        tooltip.Visible = true
    end)

    button.MouseLeave:Connect(function()
        if CurrentTab ~= tab.Name then
            Tween(button, {
                BackgroundColor3 = Theme.Sidebar,
                TextColor3 = Theme.Muted,
            }, 0.15)
        end

        tooltip.Visible = false
    end)

    button.MouseButton1Click:Connect(function()
        CurrentTab = tab.Name
        RefreshTabs()
    end)

    TabButtons[tab.Name] = button
end

--========================================================
-- DRAGGING
--========================================================

local dragging = false
local dragStart
local startPosition

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart

        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

--========================================================
-- KEYBINDS
--========================================================

UIS.InputBegan:Connect(function(input, processed)
    if processed then return end

    if input.KeyCode == Enum.KeyCode.RightControl then
        Main.Visible = not Main.Visible
        Config.UIVisible = Main.Visible
    end

    if input.UserInputType == Enum.UserInputType.MouseButton1
        and Config.ClickTP then

        local mouse = Player:GetMouse()
        local hit = mouse.Hit

        if hit and Player.Character then
            Player.Character:PivotTo(
                CFrame.new(hit.Position + Vector3.new(0, 3, 0))
            )
        end
    end
end)

--========================================================
-- LOCAL COLLISION OPTIONS
--========================================================

local function ApplyLocalNoCollision()
    local character = Player.Character
    if not character then return end

    local shouldDisableCollision =
        Config.Noclip or Config.AntiFling

    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            if shouldDisableCollision then
                if OriginalCollision[part] == nil then
                    OriginalCollision[part] = part.CanCollide
                end

                part.CanCollide = false
            elseif OriginalCollision[part] ~= nil then
                part.CanCollide = OriginalCollision[part]
                OriginalCollision[part] = nil
            end
        end
    end

    for part, originalValue in pairs(OriginalCollision) do
        if not part.Parent then
            OriginalCollision[part] = nil
        elseif not shouldDisableCollision then
            part.CanCollide = originalValue
            OriginalCollision[part] = nil
        end
    end
end

RunService.Stepped:Connect(ApplyLocalNoCollision)

RunService.Heartbeat:Connect(function()
    local character = Player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")

    if Config.AntiFling and root then
        if root.AssemblyLinearVelocity.Magnitude > 150 then
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end
    end
end)

--========================================================
-- LIVE ROLE UPDATES
--========================================================

CurrentRoundClient.PlayerDataChanged.Event:Connect(function()
    UpdateESP()
    UpdateSelectedPlayerMarker()

    if PlayerDropdownRefresh then
        PlayerDropdownRefresh()
    end
end)

--========================================================
-- CHARACTER RESPAWN
--========================================================

local function CharacterAdded(character)
    local humanoid = character:WaitForChild("Humanoid", 10)

    if humanoid then
        humanoid.UseJumpPower = true
        humanoid.WalkSpeed = Config.Speed
        humanoid.JumpPower = Config.JumpPower
    end

    if Spectating then
        StopSpectating()
    end

    task.wait(1)
    ClearESP()
    UpdateESP()
end

Player.CharacterAdded:Connect(CharacterAdded)

Players.PlayerAdded:Connect(function(plr)
    if PlayerDropdownRefresh then
        PlayerDropdownRefresh()
    end

    plr.CharacterAdded:Connect(function()
        task.wait(1)
        UpdateESP()
    end)
end)

Players.PlayerRemoving:Connect(function(plr)
    -- Stop spectating before clearing the selected player.
    if Spectating and SelectedPlayer == plr then
        StopSpectating()
    end

    if PlayerDropdownRefresh then
        task.defer(PlayerDropdownRefresh)
    end

    local data = Highlights[plr]

    if data then
        if data.Highlight then data.Highlight:Destroy() end
        if data.Billboard then data.Billboard:Destroy() end
        Highlights[plr] = nil
    end

    if SelectedPlayer == plr then
        SelectedPlayer = nil
        UpdateSelectedPlayerMarker()
    end
end)

--========================================================
-- CLEANUP
--========================================================

GUI.Destroying:Connect(function()
    Spectating = false

    local camera = Workspace.CurrentCamera
    local character = Player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")

    if camera and humanoid then
        camera.CameraType = Enum.CameraType.Custom
        camera.CameraSubject = humanoid
    end

    for _, data in pairs(Highlights) do
        if data.Highlight then data.Highlight:Destroy() end
        if data.Billboard then data.Billboard:Destroy() end
    end

    for _, highlight in pairs(GunHighlights) do
        highlight:Destroy()
    end

    ClearSelectedMarker()

    for part, originalValue in pairs(OriginalCollision) do
        if part and part.Parent then
            part.CanCollide = originalValue
        end
    end
end)

--========================================================
-- STARTUP
--========================================================

CurrentTab = "Dashboard"
RefreshTabs()

for _, plr in ipairs(Players:GetPlayers()) do
    if plr ~= Player then
        CreateESP(plr)
    end
end

task.spawn(function()
    while GUI.Parent do
        if Config.ESP then
            UpdateESP()
        else
            UpdateSelectedPlayerMarker()
        end

        if Config.GunChams then
            UpdateGunChams()
        end

        task.wait(0.5)
    end
end)

print("[SOLAR] Galaxy UI loaded successfully!")
print("[SOLAR] Made by liz :3")
print("[SOLAR] MM2 role detection connected!")
print("[SOLAR] Spectate and movement controls loaded!")
print("[SOLAR] Press RIGHT CONTROL to toggle.")
