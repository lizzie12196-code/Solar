--========================================================
-- SOLAR | Made by liz :3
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

local Purple = Color3.fromRGB(165, 85, 255)
local Pink = Color3.fromRGB(255, 105, 195)
local Background = Color3.fromRGB(17, 16, 25)
local Panel = Color3.fromRGB(26, 24, 37)
local PanelLight = Color3.fromRGB(36, 33, 50)
local White = Color3.fromRGB(240, 235, 250)
local Muted = Color3.fromRGB(155, 145, 170)

local Highlights = {}
local GunHighlights = {}

local CurrentTab = "Dashboard"
local SelectedPlayer = nil
local SelectedHighlight = nil
local SelectedBillboard = nil
local SelectedBillboardText = nil

local PlayerDropdownRefresh = nil
local SavedSettings = nil
local Spectating = false

local OriginalCollision = {}

--========================================================
-- GUI CREATION
--========================================================

local old = PlayerGui:FindFirstChild("SolarUI")
if old then old:Destroy() end

local GUI = Instance.new("ScreenGui")
GUI.Name = "SolarUI"
GUI.ResetOnSpawn = false
GUI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
GUI.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(760, 510)
Main.Position = UDim2.new(0.5, -380, 0.5, -255)
Main.BackgroundColor3 = Background
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Parent = GUI

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = Main

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Purple
mainStroke.Transparency = 0.35
mainStroke.Thickness = 1.5
mainStroke.Parent = Main

-- HEADER

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 65)
Header.BackgroundColor3 = Color3.fromRGB(23, 20, 34)
Header.BorderSizePixel = 0
Header.Parent = Main

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 12)
HeaderCorner.Parent = Header

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(0, 250, 0, 35)
Title.Position = UDim2.fromOffset(20, 5)
Title.BackgroundTransparency = 1
Title.Text = "SOLAR"
Title.TextColor3 = White
Title.Font = Enum.Font.GothamBlack
Title.TextSize = 26
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local Creator = Instance.new("TextLabel")
Creator.Size = UDim2.new(0, 200, 0, 18)
Creator.Position = UDim2.fromOffset(22, 38)
Creator.BackgroundTransparency = 1
Creator.Text = "Made by liz :3"
Creator.TextColor3 = Pink
Creator.Font = Enum.Font.Gotham
Creator.TextSize = 11
Creator.TextXAlignment = Enum.TextXAlignment.Left
Creator.Parent = Header

local Status = Instance.new("TextLabel")
Status.Size = UDim2.fromOffset(155, 25)
Status.Position = UDim2.new(1, -180, 0, 20)
Status.BackgroundColor3 = Color3.fromRGB(34, 65, 48)
Status.Text = "● SYSTEM ONLINE"
Status.TextColor3 = Color3.fromRGB(110, 255, 160)
Status.Font = Enum.Font.GothamBold
Status.TextSize = 10
Status.Parent = Header

Instance.new("UICorner", Status).CornerRadius = UDim.new(0, 6)

local function SetStatus(message, good)
    Status.Text = message
    Status.BackgroundColor3 = good
        and Color3.fromRGB(34, 65, 48)
        or Color3.fromRGB(75, 42, 48)

    Status.TextColor3 = good
        and Color3.fromRGB(110, 255, 160)
        or Color3.fromRGB(255, 140, 140)
end

-- SIDEBAR

local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 165, 1, -65)
Sidebar.Position = UDim2.fromOffset(0, 65)
Sidebar.BackgroundColor3 = Color3.fromRGB(21, 19, 30)
Sidebar.BorderSizePixel = 0
Sidebar.Parent = Main

local SidebarList = Instance.new("UIListLayout")
SidebarList.Padding = UDim.new(0, 7)
SidebarList.SortOrder = Enum.SortOrder.LayoutOrder
SidebarList.Parent = Sidebar

local SidebarPadding = Instance.new("UIPadding")
SidebarPadding.PaddingTop = UDim.new(0, 15)
SidebarPadding.PaddingLeft = UDim.new(0, 10)
SidebarPadding.PaddingRight = UDim.new(0, 10)
SidebarPadding.Parent = Sidebar

-- CONTENT

local Content = Instance.new("ScrollingFrame")
Content.Name = "Content"
Content.Size = UDim2.new(1, -180, 1, -85)
Content.Position = UDim2.fromOffset(170, 75)
Content.BackgroundTransparency = 1
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 4
Content.ScrollBarImageColor3 = Purple
Content.CanvasSize = UDim2.new()
Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
Content.Parent = Main

local ContentPadding = Instance.new("UIPadding")
ContentPadding.PaddingLeft = UDim.new(0, 12)
ContentPadding.PaddingRight = UDim.new(0, 12)
ContentPadding.PaddingBottom = UDim.new(0, 15)
ContentPadding.Parent = Content

local ContentList = Instance.new("UIListLayout")
ContentList.Padding = UDim.new(0, 10)
ContentList.SortOrder = Enum.SortOrder.LayoutOrder
ContentList.Parent = Content

--========================================================
-- UI HELPERS
--========================================================

local function Corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 7)
    c.Parent = obj
end

local function Label(parent, text, size, color)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, size or 25)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = color or White
    l.TextSize = 13
    l.Font = Enum.Font.GothamMedium
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = parent
    return l
end

local function Section(title)
    local l = Label(Content, title, 32, Purple)
    l.Font = Enum.Font.GothamBold
    l.TextSize = 17
    return l
end

local function Card(title, description)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 75)
    frame.BackgroundColor3 = Panel
    frame.BorderSizePixel = 0
    frame.Parent = Content
    Corner(frame, 9)

    local stroke = Instance.new("UIStroke")
    stroke.Color = PanelLight
    stroke.Thickness = 1
    stroke.Parent = frame

    local name = Instance.new("TextLabel")
    name.Position = UDim2.fromOffset(14, 10)
    name.Size = UDim2.new(1, -28, 0, 22)
    name.BackgroundTransparency = 1
    name.Text = title
    name.TextColor3 = White
    name.TextSize = 14
    name.Font = Enum.Font.GothamBold
    name.TextXAlignment = Enum.TextXAlignment.Left
    name.Parent = frame

    local desc = Instance.new("TextLabel")
    desc.Position = UDim2.fromOffset(14, 36)
    desc.Size = UDim2.new(1, -28, 0, 25)
    desc.BackgroundTransparency = 1
    desc.Text = description
    desc.TextColor3 = Muted
    desc.TextSize = 11
    desc.Font = Enum.Font.Gotham
    desc.TextXAlignment = Enum.TextXAlignment.Left
    desc.TextWrapped = true
    desc.Parent = frame

    return frame
end

local function Button(parent, text, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 37)
    b.BackgroundColor3 = PanelLight
    b.Text = text
    b.TextColor3 = White
    b.TextSize = 12
    b.Font = Enum.Font.GothamBold
    b.BorderSizePixel = 0
    b.AutoButtonColor = false
    b.Parent = parent
    Corner(b, 7)

    b.MouseEnter:Connect(function()
        TweenService:Create(b, TweenInfo.new(.15), {
            BackgroundColor3 = Purple
        }):Play()
    end)

    b.MouseLeave:Connect(function()
        TweenService:Create(b, TweenInfo.new(.15), {
            BackgroundColor3 = PanelLight
        }):Play()
    end)

    b.MouseButton1Click:Connect(callback)
    return b
end

local function Toggle(title, description, initial, callback)
    local frame = Card(title, description)

    local button = Instance.new("TextButton")
    button.Size = UDim2.fromOffset(48, 25)
    button.Position = UDim2.new(1, -62, 0.5, -12)
    button.BorderSizePixel = 0
    button.Text = ""
    button.BackgroundColor3 = initial and Purple or PanelLight
    button.Parent = frame
    Corner(button, 15)

    local dot = Instance.new("Frame")
    dot.Size = UDim2.fromOffset(19, 19)
    dot.Position = initial and UDim2.new(1, -22, 0, 3)
        or UDim2.fromOffset(3, 3)
    dot.BackgroundColor3 = White
    dot.BorderSizePixel = 0
    dot.Parent = button
    Corner(dot, 12)

    local state = initial

    local function SetState(newState, fireCallback)
        state = newState

        button.BackgroundColor3 = state and Purple or PanelLight
        dot.Position = state and UDim2.new(1, -22, 0, 3)
            or UDim2.fromOffset(3, 3)

        if fireCallback then
            callback(state)
        end
    end

    button.MouseButton1Click:Connect(function()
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
-- MOVEMENT CONTROLS
--========================================================

local function NumericControl(title, description, initial, minimum, maximum, callback)
    local frame = Card(title, description)
    frame.Size = UDim2.new(1, 0, 0, 115)

    local value = initial

    local input = Instance.new("TextBox")
    input.Size = UDim2.fromOffset(75, 28)
    input.Position = UDim2.new(1, -90, 0, 10)
    input.BackgroundColor3 = PanelLight
    input.TextColor3 = White
    input.Text = tostring(value)
    input.Font = Enum.Font.GothamBold
    input.TextSize = 13
    input.ClearTextOnFocus = false
    input.Parent = frame
    Corner(input, 5)

    local slider = Instance.new("Frame")
    slider.Size = UDim2.new(1, -30, 0, 7)
    slider.Position = UDim2.fromOffset(15, 76)
    slider.BackgroundColor3 = PanelLight
    slider.BorderSizePixel = 0
    slider.Parent = frame
    Corner(slider, 5)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = Purple
    fill.Parent = slider
    Corner(fill, 5)

    local knob = Instance.new("TextButton")
    knob.Size = UDim2.fromOffset(17, 17)
    knob.AnchorPoint = Vector2.new(.5, .5)
    knob.Position = UDim2.new(0, 0, .5, 0)
    knob.BackgroundColor3 = White
    knob.Text = ""
    knob.Parent = slider
    Corner(knob, 12)

    local function SetValue(v)
        value = math.clamp(math.floor(v), minimum, maximum)
        input.Text = tostring(value)

        local alpha = (value - minimum) / (maximum - minimum)
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        knob.Position = UDim2.new(alpha, 0, .5, 0)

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

    knob.MouseButton1Down:Connect(function()
        dragging = true
        UpdateFromMouse()
    end)

    slider.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            UpdateFromMouse()
        end
    end)

    UIS.InputChanged:Connect(function(i)
        if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
            UpdateFromMouse()
        end
    end)

    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)

    SetValue(initial)
end

local function ApplySpeed()
    local hum = Player.Character
        and Player.Character:FindFirstChildOfClass("Humanoid")

    if hum then
        hum.WalkSpeed = Config.Speed
    end
end

local function ApplyJumpPower()
    local hum = Player.Character
        and Player.Character:FindFirstChildOfClass("Humanoid")

    if hum then
        hum.UseJumpPower = true
        hum.JumpPower = Config.JumpPower
    end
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
    Innocent = Color3.fromRGB(70, 235, 115),
    Sheriff = Color3.fromRGB(75, 155, 255),
    Murderer = Color3.fromRGB(255, 75, 80),
    Dead = Color3.fromRGB(145, 145, 155),
    Unknown = Color3.fromRGB(175, 175, 190),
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
        if data.Highlight then data.Highlight:Destroy() end
        if data.Billboard then data.Billboard:Destroy() end
    end

    table.clear(Highlights)
end

local function CreateESP(plr)
    if plr == Player or Highlights[plr] then return end

    local char = plr.Character
    if not char then return end

    local highlight = Instance.new("Highlight")
    highlight.Name = "SolarESP"
    highlight.Adornee = char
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
    billboard.Adornee = char:FindFirstChild("Head")
        or char:FindFirstChild("HumanoidRootPart")
    billboard.Enabled = Config.ESP
    billboard.Parent = GUI

    local text = Instance.new("TextLabel")
    text.Size = UDim2.fromScale(1, 1)
    text.BackgroundTransparency = 1
    text.TextColor3 = GetRoleColor(plr)
    text.TextStrokeTransparency = .25
    text.Font = Enum.Font.GothamBold
    text.TextSize = 12
    text.Parent = billboard

    Highlights[plr] = {
        Highlight = highlight,
        Billboard = billboard,
        Text = text
    }
end

--========================================================
-- SELECTED PLAYER MARKER
--========================================================

local function UpdateSelectedPlayerMarker()
    if not SelectedPlayer
        or not SelectedPlayer.Parent
        or not SelectedPlayer.Character then

        if SelectedHighlight then
            SelectedHighlight:Destroy()
            SelectedHighlight = nil
        end

        if SelectedBillboard then
            SelectedBillboard:Destroy()
            SelectedBillboard = nil
        end

        SelectedBillboardText = nil
        return
    end

    local character = SelectedPlayer.Character
    local roleColor = GetRoleColor(SelectedPlayer)

    if not SelectedHighlight
        or SelectedHighlight.Adornee ~= character then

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

    if not SelectedBillboard or SelectedBillboard.Adornee == nil then
        if SelectedBillboard then
            SelectedBillboard:Destroy()
        end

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
-- UPDATE PLAYER ESP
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
                    local myRoot =
                        Player.Character:FindFirstChild("HumanoidRootPart")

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
            data.Highlight:Destroy()
            data.Billboard:Destroy()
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
                    highlight.FillColor = Color3.fromRGB(255, 190, 40)
                    highlight.OutlineColor = Color3.fromRGB(255, 230, 100)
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
-- TELEPORT TO SELECTED PLAYER
--========================================================

local function TeleportToSelectedPlayer()
    if not SelectedPlayer or not SelectedPlayer.Parent then
        SetStatus("SELECT A PLAYER FIRST", false)
        return
    end

    local targetCharacter = SelectedPlayer.Character
    local targetRoot = targetCharacter
        and targetCharacter:FindFirstChild("HumanoidRootPart")

    if not targetRoot then
        SetStatus("TARGET CHARACTER NOT FOUND", false)
        return
    end

    local character = Player.Character
    local myRoot = character
        and character:FindFirstChild("HumanoidRootPart")

    if not character or not myRoot then
        SetStatus("YOUR CHARACTER NOT FOUND", false)
        return
    end

    -- Position beside the selected player.
    local destination = targetRoot.CFrame * CFrame.new(4, 0, 0)

    character:PivotTo(destination)

    SetStatus("TELEPORT REQUESTED", true)
end

--========================================================
-- SETTINGS SAVE / RESTORE
--========================================================

local function SaveSettings()
    SavedSettings = {}

    for key, value in pairs(Config) do
        SavedSettings[key] = value
    end

    SetStatus("● SETTINGS SAVED (SESSION)", true)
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
-- TAB SYSTEM
--========================================================

local Tabs = {
    "Dashboard",
    "Visuals",
    "Movement",
    "Player Tools",
    "Spectate",
    "Combat",
    "Settings"
}

local TabButtons = {}

local function ClearContent()
    for _, child in ipairs(Content:GetChildren()) do
        if not child:IsA("UIListLayout")
            and not child:IsA("UIPadding") then
            child:Destroy()
        end
    end
end

local function RefreshTabs()
    for name, button in pairs(TabButtons) do
        button.BackgroundColor3 =
            name == CurrentTab and Purple or Panel

        button.TextColor3 =
            name == CurrentTab and White or Muted
    end

    ClearContent()

    -- DASHBOARD

    if CurrentTab == "Dashboard" then
        Section("WELCOME TO SOLAR")

        local welcome = Card(
            "Hello, " .. Player.DisplayName,
            "Your personal interface is ready."
        )

        welcome.Size = UDim2.new(1, 0, 0, 90)

        Section("QUICK INFORMATION")

        Card("Username", "@" .. Player.Name)
        Card("User ID", tostring(Player.UserId))
        Card("Active Player Count", tostring(#Players:GetPlayers()) .. " players")

        Section("QUICK ACTIONS")

        Button(Content, "OPEN VISUAL SETTINGS", function()
            CurrentTab = "Visuals"
            RefreshTabs()
        end)

        Button(Content, "OPEN MOVEMENT SETTINGS", function()
            CurrentTab = "Movement"
            RefreshTabs()
        end)

        Button(Content, "OPEN SPECTATE", function()
            CurrentTab = "Spectate"
            RefreshTabs()
        end)

    -- VISUALS

    elseif CurrentTab == "Visuals" then
        Section("PLAYER ESP")

        Toggle(
            "Player ESP",
            "Highlight other players through walls.",
            Config.ESP,
            function(v)
                Config.ESP = v
                UpdateESP()
            end
        )

        Toggle(
            "Show Names",
            "Display player display names.",
            Config.ESPNames,
            function(v)
                Config.ESPNames = v
                UpdateESP()
            end
        )

        Toggle(
            "Show Roles",
            "Display actual MM2 roles and death status.",
            Config.ShowRoles,
            function(v)
                Config.ShowRoles = v
                UpdateESP()
            end
        )

        Toggle(
            "Show Distance",
            "Display distance from your character.",
            Config.ESPDistance,
            function(v)
                Config.ESPDistance = v
                UpdateESP()
            end
        )

        Toggle(
            "Through Walls",
            "Use always-on-top player outlines.",
            Config.ESPThroughWalls,
            function(v)
                Config.ESPThroughWalls = v
                UpdateESP()
            end
        )

        Section("DROPPED GUN ESP")

        Toggle(
            "Gun Chams",
            "Highlight recognized dropped-gun objects through walls.",
            Config.GunChams,
            function(v)
                Config.GunChams = v
                UpdateGunChams()
            end
        )

        Card(
            "Gun Chams Color",
            "Dropped guns use a gold outline and fill."
        )

        Button(Content, "REFRESH ESP", function()
            UpdateESP()
            UpdateGunChams()
        end)

    -- MOVEMENT

    elseif CurrentTab == "Movement" then
        SpeedControl()
        JumpPowerControl()

        Section("MOVEMENT OPTIONS")

        Toggle(
            "Anti-Fling",
            "Reduce sudden physics movement on your character.",
            Config.AntiFling,
            function(v)
                Config.AntiFling = v
            end
        )

        Toggle(
            "Noclip",
            "Locally disable character part collisions.",
            Config.Noclip,
            function(v)
                Config.Noclip = v
            end
        )

        Section("TELEPORT")

        Toggle(
            "Click TP",
            "Click a location in the 3D world to move locally.",
            Config.ClickTP,
            function(v)
                Config.ClickTP = v
            end
        )

        Button(Content, "TELEPORT TO LOBBY", function()
            local char = Player.Character

            if char then
                char:PivotTo(CFrame.new(0, 500, 0))
            end
        end)

    -- PLAYER TOOLS

    elseif CurrentTab == "Player Tools" then
        Section("PLAYER SELECTION")

        local selectedCard = Instance.new("Frame")
        selectedCard.Size = UDim2.new(1, 0, 0, 82)
        selectedCard.BackgroundColor3 = Panel
        selectedCard.BorderSizePixel = 0
        selectedCard.Parent = Content
        Corner(selectedCard, 9)

        local selectedTitle = Instance.new("TextLabel")
        selectedTitle.Position = UDim2.fromOffset(13, 9)
        selectedTitle.Size = UDim2.new(1, -26, 0, 20)
        selectedTitle.BackgroundTransparency = 1
        selectedTitle.Text = "CURRENTLY SELECTED"
        selectedTitle.TextColor3 = Muted
        selectedTitle.Font = Enum.Font.GothamBold
        selectedTitle.TextSize = 10
        selectedTitle.TextXAlignment = Enum.TextXAlignment.Left
        selectedTitle.Parent = selectedCard

        local selectedLabel = Instance.new("TextLabel")
        selectedLabel.Position = UDim2.fromOffset(13, 31)
        selectedLabel.Size = UDim2.new(1, -26, 0, 35)
        selectedLabel.BackgroundTransparency = 1
        selectedLabel.Text = SelectedPlayer
            and (SelectedPlayer.DisplayName .. "  (@" .. SelectedPlayer.Name .. ")")
            or "No player selected"
        selectedLabel.TextColor3 =
            SelectedPlayer and GetRoleColor(SelectedPlayer) or White
        selectedLabel.Font = Enum.Font.GothamBlack
        selectedLabel.TextSize = 16
        selectedLabel.TextXAlignment = Enum.TextXAlignment.Left
        selectedLabel.TextTruncate = Enum.TextTruncate.AtEnd
        selectedLabel.Parent = selectedCard

        local selectedRole = Label(
            Content,
            "Role: " .. (SelectedPlayer and GetRole(SelectedPlayer) or "—"),
            25,
            Muted
        )

        local selectionButton = Button(Content, "SELECT PLAYER  ▼", function() end)

        local dropdown = Instance.new("Frame")
        dropdown.Name = "PlayerDropdown"
        dropdown.Size = UDim2.new(1, 0, 0, 0)
        dropdown.BackgroundColor3 = Panel
        dropdown.BorderSizePixel = 0
        dropdown.ClipsDescendants = true
        dropdown.Visible = false
        dropdown.Parent = Content
        Corner(dropdown, 8)

        local search = Instance.new("TextBox")
        search.Name = "PlayerSearch"
        search.Size = UDim2.new(1, -12, 0, 32)
        search.Position = UDim2.fromOffset(6, 6)
        search.BackgroundColor3 = PanelLight
        search.BorderSizePixel = 0
        search.PlaceholderText = "Search players..."
        search.PlaceholderColor3 = Muted
        search.Text = ""
        search.TextColor3 = White
        search.Font = Enum.Font.Gotham
        search.TextSize = 12
        search.ClearTextOnFocus = false
        search.Parent = dropdown
        Corner(search, 6)

        local playerScroll = Instance.new("ScrollingFrame")
        playerScroll.Name = "PlayerList"
        playerScroll.Position = UDim2.fromOffset(6, 44)
        playerScroll.Size = UDim2.new(1, -12, 1, -50)
        playerScroll.BackgroundTransparency = 1
        playerScroll.BorderSizePixel = 0
        playerScroll.ScrollBarThickness = 4
        playerScroll.ScrollBarImageColor3 = Purple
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
                        choice.BackgroundColor3 = PanelLight
                        choice.BorderSizePixel = 0
                        choice.Text =
                            "  " .. plr.DisplayName
                            .. "  (@" .. plr.Name .. ")  •  " .. role
                        choice.TextColor3 =
                            RoleColors[role] or RoleColors.Unknown
                        choice.Font = Enum.Font.GothamBold
                        choice.TextSize = 11
                        choice.TextXAlignment = Enum.TextXAlignment.Left
                        choice.LayoutOrder = matches
                        choice.Parent = playerScroll
                        Corner(choice, 6)

                        choice.MouseButton1Click:Connect(function()
                            SelectedPlayer = plr

                            selectedLabel.Text =
                                plr.DisplayName .. "  (@" .. plr.Name .. ")"
                            selectedLabel.TextColor3 = GetRoleColor(plr)
                            selectedRole.Text = "Role: " .. GetRole(plr)

                            dropdown.Visible = false
                            dropdown.Size = UDim2.new(1, 0, 0, 0)
                            selectionButton.Text = "SELECT PLAYER  ▼"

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
                empty.TextColor3 = Muted
                empty.Font = Enum.Font.Gotham
                empty.TextSize = 11
                empty.Parent = playerScroll
            end

            dropdown.Size = UDim2.new(
                1, 0, 0,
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
                selectionButton.Text = "SELECT PLAYER  ▲"
            else
                dropdown.Size = UDim2.new(1, 0, 0, 0)
                selectionButton.Text = "SELECT PLAYER  ▼"
            end
        end)

        Button(Content, "TELEPORT TO SELECTED PLAYER", function()
            TeleportToSelectedPlayer()
        end)

        Button(Content, "CLEAR SELECTED PLAYER", function()
            SelectedPlayer = nil
            selectedLabel.Text = "No player selected"
            selectedLabel.TextColor3 = White
            selectedRole.Text = "Role: —"
            UpdateSelectedPlayerMarker()
        end)

        Card(
            "Selection Highlight",
            "The selected player's outline and role label update live."
        )

    -- SPECTATE

    elseif CurrentTab == "Spectate" then
        Section("PLAYER SPECTATING")

        Card(
            "Selected Player",
            SelectedPlayer
                and (SelectedPlayer.DisplayName .. "  (@" .. SelectedPlayer.Name .. ")")
                or "No player selected. Select someone in Player Tools."
        )

        Button(Content, "SPECTATE SELECTED PLAYER", StartSpectating)

        Button(Content, "STOP SPECTATING", StopSpectating)

        Card(
            "How It Works",
            "Choose a player in Player Tools, then press Spectate Selected Player."
        )

    -- COMBAT

    elseif CurrentTab == "Combat" then
        Section("COMBAT")

        Card(
            "Combat Controls",
            "Combat automation and weapon actions are not included."
        )

    -- SETTINGS

    elseif CurrentTab == "Settings" then
        Section("INTERFACE SETTINGS")

        Toggle(
            "Show Creator Credit",
            "Display Made by liz :3.",
            Creator.Visible,
            function(v)
                Creator.Visible = v
            end
        )

        Button(Content, "SAVE SETTINGS", SaveSettings)

        Button(Content, "RESTORE SAVED SETTINGS", RestoreSettings)

        Card(
            "Settings Storage",
            "Saved settings are kept only while this script is running. Permanent storage needs a supported server or data-storage system."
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

        Button(Content, "HIDE SOLAR  (RIGHT CONTROL)", function()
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
-- TAB BUTTONS
--========================================================

for i, name in ipairs(Tabs) do
    local b = Instance.new("TextButton")
    b.Name = name
    b.Size = UDim2.new(1, 0, 0, 40)
    b.BackgroundColor3 = Panel
    b.BorderSizePixel = 0
    b.Text = "   " .. name
    b.TextColor3 = Muted
    b.Font = Enum.Font.GothamSemibold
    b.TextSize = 12
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.LayoutOrder = i
    b.Parent = Sidebar
    Corner(b, 7)

    TabButtons[name] = b

    b.MouseButton1Click:Connect(function()
        CurrentTab = name
        RefreshTabs()
    end)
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
    local char = Player.Character
    if not char then return end

    local shouldDisableCollision =
        Config.Noclip or Config.AntiFling

    for _, part in ipairs(char:GetDescendants()) do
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
    local char = Player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")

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

local function CharacterAdded(char)
    local hum = char:WaitForChild("Humanoid", 10)

    if hum then
        hum.UseJumpPower = true
        hum.WalkSpeed = Config.Speed
        hum.JumpPower = Config.JumpPower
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
    if PlayerDropdownRefresh then
        task.defer(PlayerDropdownRefresh)
    end

    local data = Highlights[plr]

    if data then
        data.Highlight:Destroy()
        data.Billboard:Destroy()
        Highlights[plr] = nil
    end

    if SelectedPlayer == plr then
        SelectedPlayer = nil
        UpdateSelectedPlayerMarker()
    end

    if Spectating and SelectedPlayer == plr then
        StopSpectating()
    end
end)

--========================================================
-- CLEANUP
--========================================================

GUI.Destroying:Connect(function()
    StopSpectating()

    for _, data in pairs(Highlights) do
        if data.Highlight then data.Highlight:Destroy() end
        if data.Billboard then data.Billboard:Destroy() end
    end

    for _, highlight in pairs(GunHighlights) do
        highlight:Destroy()
    end

    if SelectedHighlight then
        SelectedHighlight:Destroy()
    end

    if SelectedBillboard then
        SelectedBillboard:Destroy()
    end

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

print("[SOLAR] Loaded successfully!")
print("[SOLAR] Made by liz :3")
print("[SOLAR] Press RIGHT CONTROL to toggle.")
