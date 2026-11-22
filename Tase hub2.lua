local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- SETTINGS

local S = {
    HubName = "TASE HUB",

    Aimbot = false,
    FOV = 150,
    Smoothness = 0.20,
    MaxDistance = 500,
    AimPart = "Head",
    TeamCheck = true,
    WallCheck = true,

    ESP = true,
    Box = true,
    Health = true,
    Names = true,

    Tracers = false,
    TracerMode = "Lines",
    TracerOrigin = "Bottom",
    TracerThickness = 2,

    Transparency = 0
}

local Themes = {
    Color3.fromRGB(145, 95, 255),
    Color3.fromRGB(0, 190, 255),
    Color3.fromRGB(40, 210, 145),
    Color3.fromRGB(255, 75, 110),
    Color3.fromRGB(255, 175, 65),
    Color3.fromRGB(240, 240, 255)
}

local ThemeIndex = 1
local function Accent()
    return Themes[ThemeIndex]
end

-- CLEANUP

local old = PlayerGui:FindFirstChild("TaseHub")
if old then old:Destroy() end

local GUI = Instance.new("ScreenGui")
GUI.Name = "TaseHub"
GUI.ResetOnSpawn = false
GUI.IgnoreGuiInset = true
GUI.DisplayOrder = 50
GUI.Parent = PlayerGui

local Overlay = Instance.new("Frame")
Overlay.Size = UDim2.fromScale(1, 1)
Overlay.BackgroundTransparency = 1
Overlay.Parent = GUI

-- UI HELPERS

local function Corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = obj
end

local function MakeStroke(obj, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thickness or 1
    s.Parent = obj
    return s
end

local function Label(parent, text, pos, size, fontSize)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Position = pos
    l.Size = size
    l.Text = text
    l.TextColor3 = Color3.fromRGB(230, 232, 245)
    l.TextSize = fontSize or 12
    l.Font = Enum.Font.Gotham
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = parent
    return l
end

local function Button(parent, text, pos, size)
    local b = Instance.new("TextButton")
    b.Position = pos
    b.Size = size
    b.BackgroundColor3 = Color3.fromRGB(39, 43, 57)
    b.BorderSizePixel = 0
    b.Text = text
    b.TextColor3 = Color3.new(1, 1, 1)
    b.TextSize = 12
    b.Font = Enum.Font.GothamSemibold
    b.AutoButtonColor = true
    b.Parent = parent
    Corner(b, 8)
    return b
end

-- FOV CIRCLE

local FOVCircle = Instance.new("Frame")
FOVCircle.AnchorPoint = Vector2.new(0.5, 0.5)
FOVCircle.Position = UDim2.fromScale(0.5, 0.5)
FOVCircle.Size = UDim2.fromOffset(S.FOV * 2, S.FOV * 2)
FOVCircle.BackgroundTransparency = 1
FOVCircle.Visible = false
FOVCircle.Parent = Overlay
Corner(FOVCircle, 500)

local FOVStroke = MakeStroke(
    FOVCircle,
    Color3.new(1, 1, 1),
    1.5
)

-- MAIN PANEL

local Panel = Instance.new("Frame")
Panel.Size = UDim2.fromOffset(500, 465)
Panel.Position = UDim2.new(0.5, -250, 0.5, -232)
Panel.BackgroundColor3 = Color3.fromRGB(17, 19, 27)
Panel.BackgroundTransparency = S.Transparency
Panel.BorderSizePixel = 0
Panel.Active = true
Panel.Draggable = true
Panel.Parent = GUI
Corner(Panel, 12)

local PanelStroke = MakeStroke(Panel, Accent(), 1.5)

-- HEADER

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 52)
Header.BackgroundColor3 = Color3.fromRGB(25, 28, 39)
Header.BorderSizePixel = 0
Header.Parent = Panel
Corner(Header, 12)

local AccentBar = Instance.new("Frame")
AccentBar.Size = UDim2.new(1, 0, 0, 3)
AccentBar.BackgroundColor3 = Accent()
AccentBar.BorderSizePixel = 0
AccentBar.Parent = Header

local HubTitle = Label(
    Header,
    S.HubName,
    UDim2.fromOffset(17, 0),
    UDim2.fromOffset(350, 52),
    17
)
HubTitle.Font = Enum.Font.GothamBold
HubTitle.TextColor3 = Color3.new(1, 1, 1)

local Minimize = Button(
    Header,
    "_",
    UDim2.new(1, -42, 0, 11),
    UDim2.fromOffset(30, 30)
)

local MiniButton = Button(
    GUI,
    S.HubName,
    UDim2.new(0, 15, 1, -58),
    UDim2.fromOffset(115, 40)
)
MiniButton.Visible = false
MiniButton.ZIndex = 20

Minimize.Activated:Connect(function()
    Panel.Visible = false
    MiniButton.Visible = true
end)

MiniButton.Activated:Connect(function()
    Panel.Visible = true
    MiniButton.Visible = false
end)

-- TABS

local TabBar = Instance.new("Frame")
TabBar.Position = UDim2.fromOffset(10, 60)
TabBar.Size = UDim2.new(1, -20, 0, 36)
TabBar.BackgroundTransparency = 1
TabBar.Parent = Panel

local Content = Instance.new("Frame")
Content.Position = UDim2.fromOffset(10, 105)
Content.Size = UDim2.new(1, -20, 1, -140)
Content.BackgroundColor3 = Color3.fromRGB(23, 26, 36)
Content.BorderSizePixel = 0
Content.Parent = Panel
Corner(Content, 9)

local Footer = Label(
    Panel,
    "TASE HUB",
    UDim2.fromOffset(15, 1)
        + UDim2.new(0, 0, 1, -25),
    UDim2.new(1, -30, 0, 18),
    9
)

Footer.TextColor3 = Color3.fromRGB(125, 130, 150)

local Tabs = {"AIMBOT", "ESP", "TRACERS", "SETTINGS"}
local TabButtons = {}
local CurrentTab = "AIMBOT"

local function UpdateTheme()
    PanelStroke.Color = Accent()
    AccentBar.BackgroundColor3 = Accent()

    for name, b in pairs(TabButtons) do
        b.BackgroundColor3 = name == CurrentTab
            and Accent()
            or Color3.fromRGB(39, 43, 57)
    end

    MiniButton.BackgroundColor3 = Accent()
end

-- CONTENT HELPERS

local function ClearContent()
    for _, child in ipairs(Content:GetChildren()) do
        child:Destroy()
    end
end

local function ToggleRow(y, title, key)
    Label(
        Content,
        title,
        UDim2.fromOffset(15, y),
        UDim2.fromOffset(240, 32),
        12
    )

    local b = Button(
        Content,
        "",
        UDim2.new(1, -128, 0, y + 2),
        UDim2.fromOffset(112, 28)
    )

    local function Refresh()
        b.Text = S[key] and "ON" or "OFF"
        b.BackgroundColor3 = S[key]
            and Accent()
            or Color3.fromRGB(43, 47, 61)
    end

    b.Activated:Connect(function()
        S[key] = not S[key]
        Refresh()
    end)

    Refresh()
end

local function Stepper(y, title, key, step, minimum, maximum, decimal)
    Label(
        Content,
        title,
        UDim2.fromOffset(15, y),
        UDim2.fromOffset(220, 32),
        12
    )

    local minus = Button(
        Content,
        "-",
        UDim2.new(1, -155, 0, y + 2),
        UDim2.fromOffset(30, 28)
    )

    local value = Label(
        Content,
        "",
        UDim2.new(1, -120, 0, y + 2),
        UDim2.fromOffset(80, 28),
        12
    )

    value.TextXAlignment = Enum.TextXAlignment.Center
    value.Font = Enum.Font.GothamBold

    local plus = Button(
        Content,
        "+",
        UDim2.new(1, -42, 0, y + 2),
        UDim2.fromOffset(30, 28)
    )

    local function Refresh()
        if decimal then
            value.Text = string.format("%.2f", S[key])
        else
            value.Text = tostring(S[key])
        end
    end

    minus.Activated:Connect(function()
        S[key] = math.clamp(S[key] - step, minimum, maximum)
        Refresh()
    end)

    plus.Activated:Connect(function()
        S[key] = math.clamp(S[key] + step, minimum, maximum)
        Refresh()
    end)

    Refresh()
end

local function ChoiceRow(y, title, key, choices)
    Label(
        Content,
        title,
        UDim2.fromOffset(15, y),
        UDim2.fromOffset(200, 32),
        12
    )

    local b = Button(
        Content,
        "",
        UDim2.new(1, -155, 0, y + 2),
        UDim2.fromOffset(140, 28)
    )

    local function Refresh()
        b.Text = S[key]
        b.BackgroundColor3 = Accent()
    end

    b.Activated:Connect(function()
        local index = table.find(choices, S[key]) or 1
        index = index % #choices + 1
        S[key] = choices[index]
        Refresh()
    end)

    Refresh()
end

local function InputRow(y, title, initial, callback)
    Label(
        Content,
        title,
        UDim2.fromOffset(15, y),
        UDim2.fromOffset(180, 32),
        12
    )

    local box = Instance.new("TextBox")
    box.Position = UDim2.new(1, -225, 0, y + 2)
    box.Size = UDim2.fromOffset(210, 28)
    box.BackgroundColor3 = Color3.fromRGB(39, 43, 57)
    box.TextColor3 = Color3.new(1, 1, 1)
    box.PlaceholderColor3 = Color3.fromRGB(150, 150, 160)
    box.Text = initial
    box.TextSize = 11
    box.Font = Enum.Font.Gotham
    box.ClearTextOnFocus = false
    box.Parent = Content
    Corner(box, 7)

    box.FocusLost:Connect(function()
        callback(box.Text)
    end)
end

-- RENDER TABS

local function RenderTab(tab)
    CurrentTab = tab
    ClearContent()

    local y = 12

    if tab == "AIMBOT" then
        ToggleRow(y, "Aimbot Enabled", "Aimbot")
        y = y + 43

        Stepper(y, "FOV Radius", "FOV", 10, 40, 500, false)
        y = y + 43

        Stepper(y, "Smoothness", "Smoothness", 0.05, 0.05, 1, true)
        y = y + 43

        Stepper(y, "Max Distance", "MaxDistance", 50, 50, 2000, false)
        y = y + 43

        ChoiceRow(y, "Aim Part", "AimPart", {
            "Head",
            "HumanoidRootPart"
        })
        y = y + 43

        ToggleRow(y, "Team Check", "TeamCheck")
        y = y + 43

        ToggleRow(y, "Wall Check", "WallCheck")

    elseif tab == "ESP" then
        ToggleRow(y, "ESP Enabled", "ESP")
        y = y + 48

        ToggleRow(y, "White Box", "Box")
        y = y + 48

        ToggleRow(y, "Health Bar Left", "Health")
        y = y + 48

        ToggleRow(y, "Player Names", "Names")

    elseif tab == "TRACERS" then
        ToggleRow(y, "Tracers Enabled", "Tracers")
        y = y + 50

        ChoiceRow(y, "Tracer Style", "TracerMode", {
            "Lines",
            "Arrows"
        })
        y = y + 50

        ChoiceRow(y, "Tracer Origin", "TracerOrigin", {
            "Bottom",
            "Center"
        })
        y = y + 50

        Stepper(
            y,
            "Line Thickness",
            "TracerThickness",
            1,
            1,
            6,
            false
        )

    elseif tab == "SETTINGS" then
        InputRow(y, "Hub Name", S.HubName, function(value)
            if value ~= "" then
                S.HubName = value
                HubTitle.Text = value
                MiniButton.Text = value
            end
        end)

        y = y + 48

        Label(
            Content,
            "Interface Color",
            UDim2.fromOffset(15, y),
            UDim2.fromOffset(180, 32),
            12
        )

        local themeButton = Button(
            Content,
            "CHANGE COLOR",
            UDim2.new(1, -155, 0, y + 2),
            UDim2.fromOffset(140, 28)
        )

        themeButton.BackgroundColor3 = Accent()

        themeButton.Activated:Connect(function()
            ThemeIndex = ThemeIndex % #Themes + 1
            UpdateTheme()
            RenderTab("SETTINGS")
        end)

        y = y + 48

        Stepper(
            y,
            "Panel Transparency",
            "Transparency",
            0.05,
            0,
            0.4,
            true
        )
    end

    UpdateTheme()
end

for i, name in ipairs(Tabs) do
    local b = Button(
        TabBar,
        name,
        UDim2.fromOffset((i - 1) * 121, 0),
        UDim2.fromOffset(115, 34)
    )

    TabButtons[name] = b

    b.Activated:Connect(function()
        RenderTab(name)
    end)
end

RenderTab("AIMBOT")

-- PLAYER TARGETING

local function GetAimPart(character)
    local part = character:FindFirstChild(S.AimPart)

    if part and part:IsA("BasePart") then
        return part
    end

    return character:FindFirstChild("HumanoidRootPart")
        or character:FindFirstChild("Head")
end

local function IsVisible(character, part, camera)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude

    local excluded = {}

    if Player.Character then
        table.insert(excluded, Player.Character)
    end

    params.FilterDescendantsInstances = excluded

    local origin = camera.CFrame.Position
    local direction = part.Position - origin

    local result = workspace:Raycast(origin, direction, params)

    return result == nil or result.Instance:IsDescendantOf(character)
end

local function GetBestTarget(camera)
    local bestPart = nil
    local bestDistance = S.FOV
    local center = camera.ViewportSize / 2

    for _, targetPlayer in ipairs(Players:GetPlayers()) do
        if targetPlayer ~= Player then
            local character = targetPlayer.Character

            local humanoid = character
                and character:FindFirstChildOfClass("Humanoid")

            if humanoid and humanoid.Health > 0 then
                local sameTeam = S.TeamCheck
                    and Player.Team ~= nil
                    and Player.Team == targetPlayer.Team

                if not sameTeam then
                    local part = GetAimPart(character)

                    if part then
                        local distance = (
                            part.Position - camera.CFrame.Position
                        ).Magnitude

                        if distance <= S.MaxDistance then
                            local screen, onScreen =
                                camera:WorldToViewportPoint(part.Position)

                            if onScreen and screen.Z > 0 then
                                local screenDistance = (
                                    Vector2.new(screen.X, screen.Y) - center
                                ).Magnitude

                                if screenDistance < bestDistance then
                                    local visible = not S.WallCheck
                                        or IsVisible(character, part, camera)

                                    if visible then
                                        bestDistance = screenDistance
                                        bestPart = part
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    return bestPart
end

-- ESP OBJECTS

local Visuals = {}

local function CreateVisual(targetPlayer)
    local root = Instance.new("Frame")
    root.Name = "PlayerESP_" .. targetPlayer.Name
    root.Size = UDim2.fromScale(1, 1)
    root.BackgroundTransparency = 1
    root.Parent = Overlay

    local box = Instance.new("Frame")
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 0
    box.Parent = root

    local boxStroke = MakeStroke(
        box,
        Color3.new(1, 1, 1),
        1.5
    )

    local hpBack = Instance.new("Frame")
    hpBack.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    hpBack.BorderSizePixel = 0
    hpBack.Parent = root

    local hpFill = Instance.new("Frame")
    hpFill.AnchorPoint = Vector2.new(0, 1)
    hpFill.Position = UDim2.fromScale(0, 1)
    hpFill.Size = UDim2.fromScale(1, 1)
    hpFill.BackgroundColor3 = Color3.fromRGB(50, 220, 100)
    hpFill.BorderSizePixel = 0
    hpFill.Parent = hpBack

    local name = Label(
        root,
        targetPlayer.DisplayName,
        UDim2.fromOffset(0, 0),
        UDim2.fromOffset(180, 18),
        11
    )

    name.TextColor3 = Color3.new(1, 1, 1)
    name.TextStrokeTransparency = 0.2
    name.Font = Enum.Font.GothamBold
    name.TextXAlignment = Enum.TextXAlignment.Center

    local line = Instance.new("Frame")
    line.AnchorPoint = Vector2.new(0.5, 0.5)
    line.BackgroundColor3 = Accent()
    line.BorderSizePixel = 0
    line.Parent = root

    local arrow = Label(
        root,
        "➤",
        UDim2.fromOffset(0, 0),
        UDim2.fromOffset(24, 24),
        20
    )

    arrow.AnchorPoint = Vector2.new(0.5, 0.5)
    arrow.TextColor3 = Accent()
    arrow.TextXAlignment = Enum.TextXAlignment.Center

    return {
        Root = root,
        Box = box,
        BoxStroke = boxStroke,
        HPBack = hpBack,
        HPFill = hpFill,
        Name = name,
        Line = line,
        Arrow = arrow
    }
end

local function UpdateVisual(targetPlayer, visual, camera)
    local character = targetPlayer.Character

    local humanoid = character
        and character:FindFirstChildOfClass("Humanoid")

    if not character or not humanoid or humanoid.Health <= 0 then
        visual.Root.Visible = false
        return
    end

    local success, cf, size = pcall(function()
        return character:GetBoundingBox()
    end)

    if not success then
        visual.Root.Visible = false
        return
    end

    local hx, hy, hz = size.X / 2, size.Y / 2, size.Z / 2

    local corners = {
        Vector3.new(-hx, -hy, -hz),
        Vector3.new(-hx, -hy, hz),
        Vector3.new(-hx, hy, -hz),
        Vector3.new(-hx, hy, hz),
        Vector3.new(hx, -hy, -hz),
        Vector3.new(hx, -hy, hz),
        Vector3.new(hx, hy, -hz),
        Vector3.new(hx, hy, hz)
    }

    local minX, minY = math.huge, math.huge
    local maxX, maxY = -math.huge, -math.huge
    local found = false

    for _, corner in ipairs(corners) do
        local world = cf:PointToWorldSpace(corner)
        local screen = camera:WorldToViewportPoint(world)

        if screen.Z > 0 then
            found = true
            minX = math.min(minX, screen.X)
            minY = math.min(minY, screen.Y)
            maxX = math.max(maxX, screen.X)
            maxY = math.max(maxY, screen.Y)
        end
    end

    if not found then
        visual.Root.Visible = false
        return
    end

    local width = maxX - minX
    local height = maxY - minY

    if width < 2 or height < 2 then
        visual.Root.Visible = false
        return
    end

    visual.Root.Visible = true

    local centerX = (minX + maxX) / 2

    -- WHITE BOX

    visual.Box.Visible = S.ESP and S.Box
    visual.Box.Position = UDim2.fromOffset(minX, minY)
    visual.Box.Size = UDim2.fromOffset(width, height)
    visual.BoxStroke.Color = Color3.new(1, 1, 1)

    -- HEALTH BAR

    visual.HPBack.Visible = S.ESP and S.Health
    visual.HPBack.Position = UDim2.fromOffset(minX - 7, minY)
    visual.HPBack.Size = UDim2.fromOffset(4, height)

    local ratio = math.clamp(
        humanoid.Health / math.max(humanoid.MaxHealth, 1),
        0,
        1
    )

    visual.HPFill.Size = UDim2.new(1, 0, ratio, 0)

    visual.HPFill.BackgroundColor3 = Color3.fromRGB(
        math.floor(255 * (1 - ratio)),
        math.floor(220 * ratio),
        50
    )

    -- NAME

    visual.Name.Visible = S.ESP and S.Names
    visual.Name.Text = targetPlayer.DisplayName
    visual.Name.Position = UDim2.fromOffset(centerX - 90, minY - 20)

    -- TRACERS

    local viewport = camera.ViewportSize

    local startX = viewport.X / 2

    local startY = S.TracerOrigin == "Bottom"
        and viewport.Y - 20
        or viewport.Y / 2

    local endX = centerX
    local endY = maxY

    local dx = endX - startX
    local dy = endY - startY

    local length = math.sqrt(dx * dx + dy * dy)
    local angle = math.deg(math.atan2(dy, dx))

    visual.Line.Visible = S.Tracers
        and S.TracerMode == "Lines"

    visual.Line.BackgroundColor3 = Accent()

    visual.Line.Position = UDim2.fromOffset(
        (startX + endX) / 2,
        (startY + endY) / 2
    )

    visual.Line.Size = UDim2.fromOffset(
        length,
        S.TracerThickness
    )

    visual.Line.Rotation = angle

    visual.Arrow.Visible = S.Tracers
        and S.TracerMode == "Arrows"

    visual.Arrow.Position = UDim2.fromOffset(endX, endY)
    visual.Arrow.TextColor3 = Accent()
    visual.Arrow.Rotation = angle
end

-- MAIN LOOP

RunService:BindToRenderStep(
    "TaseHubRender",
    Enum.RenderPriority.Camera.Value + 1,
    function()
        local camera = workspace.CurrentCamera

        if not camera then return end

        -- UI

        Panel.BackgroundTransparency = S.Transparency

        FOVCircle.Visible = S.Aimbot
        FOVCircle.Size = UDim2.fromOffset(
            S.FOV * 2,
           S.FOV * 2
        )

        FOVStroke.Color = Color3.new(1, 1, 1)

        -- PLAYER ESP

        local activePlayers = {}

        for _, targetPlayer in ipairs(Players:GetPlayers()) do
            if targetPlayer ~= Player then
                activePlayers[targetPlayer] = true

                if not Visuals[targetPlayer] then
                    Visuals[targetPlayer] = CreateVisual(targetPlayer)
                end

                UpdateVisual(
                    targetPlayer,
                    Visuals[targetPlayer],
                    camera
                )
            end
        end

        -- CLEANUP

        for targetPlayer, visual in pairs(Visuals) do
            if not activePlayers[targetPlayer] then
                visual.Root:Destroy()
                Visuals[targetPlayer] = nil
            end
        end

        -- AIMBOT

        if S.Aimbot then
            local target = GetBestTarget(camera)

            if target then
                local goal = CFrame.lookAt(
                    camera.CFrame.Position,
                    target.Position
                )

                camera.CFrame = camera.CFrame:Lerp(
                    goal,
                    math.clamp(S.Smoothness, 0.01, 1)
                )
            end
        end
    end
)

print("TASE HUB loaded!")
         
