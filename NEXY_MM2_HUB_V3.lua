--[[
    NEXY_MM2_HUB_V3.lua  (FINAL BUILD + Key System + Boot Animation)
    Creator: Ivan James Espino
    Premium Black & Crimson UI Hub
    Single-file, no external dependencies.
    Client-side UI + legitimate rendering only.
    Loadstring-compatible.
--]]

--=============================================================================
-- CONFIGURATION
--=============================================================================
local ICON_IMAGE_ID = "109141869707579"         -- Replace with your uploaded decal ID
local REQUIRED_KEY = "NEXYV3"                   -- Set your key here (Keyless Mode always works too)
local ALLOW_KEYLESS = true                      -- Allow skipping key with one click
local SHOW_INTRO_ANIMATION = true               -- Set false to skip boot animation
local DEFAULT_TOGGLE_KEY = Enum.KeyCode.RightShift

--=============================================================================
-- SERVICES
--=============================================================================
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local Stats = game:GetService("Stats")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

--=============================================================================
-- THEMES
--=============================================================================
local Themes = {
    CrimsonNight = {
        Background = Color3.fromRGB(12, 12, 14),
        Panel      = Color3.fromRGB(20, 20, 24),
        Glass      = Color3.fromRGB(26, 26, 30),
        Accent     = Color3.fromRGB(220, 20, 60),
        AccentSoft = Color3.fromRGB(120, 16, 36),
        Text       = Color3.fromRGB(240, 240, 245),
        SubText    = Color3.fromRGB(160, 160, 170),
        Border     = Color3.fromRGB(60, 12, 24),
    },
    BloodMoon = {
        Background = Color3.fromRGB(16, 8, 10),
        Panel      = Color3.fromRGB(26, 12, 14),
        Glass      = Color3.fromRGB(34, 16, 18),
        Accent     = Color3.fromRGB(180, 0, 30),
        AccentSoft = Color3.fromRGB(90, 0, 20),
        Text       = Color3.fromRGB(255, 230, 230),
        SubText    = Color3.fromRGB(200, 150, 150),
        Border     = Color3.fromRGB(90, 10, 20),
    },
    CyberPurple = {
        Background = Color3.fromRGB(14, 10, 22),
        Panel      = Color3.fromRGB(24, 16, 40),
        Glass      = Color3.fromRGB(30, 20, 48),
        Accent     = Color3.fromRGB(150, 60, 255),
        AccentSoft = Color3.fromRGB(80, 30, 140),
        Text       = Color3.fromRGB(240, 230, 255),
        SubText    = Color3.fromRGB(180, 160, 210),
        Border     = Color3.fromRGB(70, 40, 120),
    },
    ArcticBlue = {
        Background = Color3.fromRGB(10, 16, 22),
        Panel      = Color3.fromRGB(16, 26, 36),
        Glass      = Color3.fromRGB(20, 32, 44),
        Accent     = Color3.fromRGB(60, 160, 255),
        AccentSoft = Color3.fromRGB(30, 90, 150),
        Text       = Color3.fromRGB(230, 245, 255),
        SubText    = Color3.fromRGB(150, 180, 200),
        Border     = Color3.fromRGB(30, 70, 110),
    },
    EmeraldShadow = {
        Background = Color3.fromRGB(8, 16, 12),
        Panel      = Color3.fromRGB(14, 26, 18),
        Glass      = Color3.fromRGB(18, 32, 22),
        Accent     = Color3.fromRGB(30, 200, 120),
        AccentSoft = Color3.fromRGB(15, 110, 70),
        Text       = Color3.fromRGB(230, 255, 240),
        SubText    = Color3.fromRGB(150, 200, 170),
        Border     = Color3.fromRGB(20, 80, 50),
    },
}

--=============================================================================
-- STATE
--=============================================================================
local State = {
    ThemeName = "CrimsonNight",
    Transparency = 0.15,
    Animations = true,
    Minimized = false,
    ActiveTab = "HOME",
    SessionStart = os.clock(),
    Toggles = {},
    ESPObjects = {},
    WorldESP = { Coin = {}, Trap = {}, Gun = {}, Map = {} },
    CrosshairObjects = {},
    SessionCoins = 0,
    SessionDistance = 0,
    Notifications = {},
    PerfHistory = {},
    HubVisible = true,
    Unlocked = false,
    ToggleKey = DEFAULT_TOGGLE_KEY,
}

--=============================================================================
-- UTILITIES
--=============================================================================
local function new(class, props)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do inst[k] = v end
    return inst
end

local function corner(parent, radius)
    local c = new("UICorner", { CornerRadius = UDim.new(0, radius or 8) })
    c.Parent = parent
    return c
end

local function stroke(parent, color, thickness)
    local s = new("UIStroke", {
        Color = color or Themes[State.ThemeName].Border,
        Thickness = thickness or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })
    s.Parent = parent
    return s
end

local function padding(parent, amount)
    local p = new("UIPadding", {
        PaddingTop = UDim.new(0, amount or 6),
        PaddingBottom = UDim.new(0, amount or 6),
        PaddingLeft = UDim.new(0, amount or 8),
        PaddingRight = UDim.new(0, amount or 8),
    })
    p.Parent = parent
    return p
end

local function tween(inst, time, props)
    local info = TweenInfo.new(time or 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local t = TweenService:Create(inst, info, props)
    t:Play()
    return t
end

local function formatTime(seconds)
    local s = math.floor(seconds or 0)
    local m = math.floor(s / 60)
    local h = math.floor(m / 60)
    return string.format("%02d:%02d:%02d", h, m % 60, s % 60)
end

local function addNotification(text, duration)
    table.insert(State.Notifications, { text = text, time = os.clock() })
    local ScreenGuiRef = State.ScreenGui
    if ScreenGuiRef then
        local toast = new("TextLabel", {
            Size = UDim2.new(0, 280, 0, 40),
            Position = UDim2.new(0.5, -140, 1, -60 - (#State.Notifications * 44)),
            BackgroundColor3 = Themes[State.ThemeName].Accent,
            BackgroundTransparency = 0.1,
            Text = text,
            TextColor3 = Themes[State.ThemeName].Text,
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            ZIndex = 100,
        })
        toast.Parent = ScreenGuiRef
        corner(toast, 8)
        stroke(toast, Themes[State.ThemeName].Accent, 1)
        task.delay(duration or 2.5, function()
            tween(toast, 0.3, { BackgroundTransparency = 1, TextTransparency = 1 })
            task.wait(0.35)
            toast:Destroy()
        end)
    end
end

--=============================================================================
-- CLEANUP
--=============================================================================
local GUI_NAME = "NEXY_MM2_HUB_V3"
local old = PlayerGui:FindFirstChild(GUI_NAME)
if old then old:Destroy() end
if CoreGui:FindFirstChild(GUI_NAME) then pcall(function() CoreGui[GUI_NAME]:Destroy() end) end
local oldIcon = PlayerGui:FindFirstChild("NEXY_ToggleIcon")
if oldIcon then oldIcon:Destroy() end
local oldBoot = PlayerGui:FindFirstChild("NEXY_BootScreen")
if oldBoot then oldBoot:Destroy() end

--=============================================================================
-- BOOT ANIMATION
--=============================================================================
local function playBootAnimation(onComplete)
    if not SHOW_INTRO_ANIMATION then
        if onComplete then onComplete() end
        return
    end
    local BootGui = new("ScreenGui", {
        Name = "NEXY_BootScreen",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    BootGui.Parent = PlayerGui

    local bg = new("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        ZIndex = 1,
    })
    bg.Parent = BootGui

    local ring = new("Frame", {
        Size = UDim2.new(0, 0, 0, 0),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Themes[State.ThemeName].Accent,
        BackgroundTransparency = 0.3,
        BorderSizePixel = 0,
        ZIndex = 2,
    })
    ring.Parent = BootGui
    corner(ring, 999)

    local ring2 = new("Frame", {
        Size = UDim2.new(0, 0, 0, 0),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 3,
    })
    ring2.Parent = BootGui
    corner(ring2, 999)
    stroke(ring2, Themes[State.ThemeName].Accent, 3)

    local title = new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 60),
        Position = UDim2.new(0.5, 0, 0.5, -30),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Text = "NEXY MM2 HUB V3",
        TextColor3 = Themes[State.ThemeName].Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 30,
        TextTransparency = 1,
        ZIndex = 4,
    })
    title.Parent = BootGui

    local sub = new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 24),
        Position = UDim2.new(0.5, 0, 0.5, 26),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Text = "by Ivan James Espino",
        TextColor3 = Themes[State.ThemeName].SubText,
        Font = Enum.Font.Gotham,
        TextSize = 14,
        TextTransparency = 1,
        ZIndex = 4,
    })
    sub.Parent = BootGui

    local barBack = new("Frame", {
        Size = UDim2.new(0, 260, 0, 6),
        Position = UDim2.new(0.5, 0, 0.5, 70),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Themes[State.ThemeName].Border,
        BorderSizePixel = 0,
        ZIndex = 4,
    })
    barBack.Parent = BootGui
    corner(barBack, 3)

    local barFill = new("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = Themes[State.ThemeName].Accent,
        BorderSizePixel = 0,
        ZIndex = 5,
    })
    barFill.Parent = barBack
    corner(barFill, 3)

    local skipBtn = new("TextButton", {
        Size = UDim2.new(0, 100, 0, 30),
        Position = UDim2.new(1, -120, 1, -50),
        BackgroundColor3 = Themes[State.ThemeName].Panel,
        BackgroundTransparency = 0.2,
        Text = "Skip",
        TextColor3 = Themes[State.ThemeName].SubText,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        ZIndex = 6,
    })
    skipBtn.Parent = BootGui
    corner(skipBtn, 6)
    stroke(skipBtn, Themes[State.ThemeName].Border, 1)

    local finished = false
    local function finish()
        if finished then return end
        finished = true
        tween(BootGui, 0.3, {})
        tween(bg, 0.4, { BackgroundTransparency = 1 })
        if ring and ring.Parent then tween(ring, 0.3, { BackgroundTransparency = 1 }) end
        if ring2 and ring2.Parent then tween(ring2, 0.3, { BackgroundTransparency = 1 }) end
        tween(title, 0.3, { TextTransparency = 1 })
        tween(sub, 0.3, { TextTransparency = 1 })
        tween(barBack, 0.3, { BackgroundTransparency = 1 })
        tween(barFill, 0.3, { BackgroundTransparency = 1 })
        tween(skipBtn, 0.3, { BackgroundTransparency = 1, TextTransparency = 1 })
        task.wait(0.45)
        BootGui:Destroy()
        if onComplete then onComplete() end
    end

    skipBtn.MouseButton1Click:Connect(finish)

    -- Expand ring
    tween(ring, 0.5, {
        Size = UDim2.new(0, 120, 0, 120),
    })
    tween(ring2, 0.6, {
        Size = UDim2.new(0, 240, 0, 240),
    })
    task.delay(0.3, function()
        tween(title, 0.4, { TextTransparency = 0 })
        tween(sub, 0.4, { TextTransparency = 0 })
    end)
    -- Progress fill
    tween(barFill, 1.2, { Size = UDim2.new(1, 0, 1, 0) })
    task.delay(1.6, finish)
end

--=============================================================================
-- KEY SYSTEM MODAL
--=============================================================================
local function showKeyModal(onUnlocked)
    local KeyGui = new("ScreenGui", {
        Name = "NEXY_KeyModal",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    KeyGui.Parent = PlayerGui

    local overlay = new("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        ZIndex = 1,
    })
    overlay.Parent = KeyGui

    local panel = new("Frame", {
        Size = UDim2.new(0, 360, 0, 280),
        Position = UDim2.new(0.5, -180, 0.5, -140),
        BackgroundColor3 = Themes[State.ThemeName].Background,
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
        ZIndex = 2,
    })
    panel.Parent = KeyGui
    corner(panel, 14)
    stroke(panel, Themes[State.ThemeName].Accent, 1.5)

    local title = new("TextLabel", {
        Size = UDim2.new(1, -30, 0, 40),
        Position = UDim2.new(0, 15, 0, 20),
        BackgroundTransparency = 1,
        Text = "NEXY MM2 HUB V3",
        TextColor3 = Themes[State.ThemeName].Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 20,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 3,
    })
    title.Parent = panel

    local subtitle = new("TextLabel", {
        Size = UDim2.new(1, -30, 0, 20),
        Position = UDim2.new(0, 15, 0, 58),
        BackgroundTransparency = 1,
        Text = "Enter your key or continue in Keyless Mode",
        TextColor3 = Themes[State.ThemeName].SubText,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 3,
    })
    subtitle.Parent = panel

    local inputFrame = new("Frame", {
        Size = UDim2.new(1, -30, 0, 40),
        Position = UDim2.new(0, 15, 0, 100),
        BackgroundColor3 = Themes[State.ThemeName].Panel,
        BackgroundTransparency = 0.1,
        BorderSizePixel = 0,
        ZIndex = 3,
    })
    inputFrame.Parent = panel
    corner(inputFrame, 8)
    stroke(inputFrame, Themes[State.ThemeName].Border, 1)

    local keyInput = new("TextBox", {
        Size = UDim2.new(1, -20, 1, 0),
        Position = UDim2.new(0, 10, 0, 0),
        BackgroundTransparency = 1,
        PlaceholderText = "Enter key...",
        Text = "",
        TextColor3 = Themes[State.ThemeName].Text,
        PlaceholderColor3 = Themes[State.ThemeName].SubText,
        Font = Enum.Font.Gotham,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        ZIndex = 4,
    })
    keyInput.Parent = inputFrame

    local statusLabel = new("TextLabel", {
        Size = UDim2.new(1, -30, 0, 20),
        Position = UDim2.new(0, 15, 0, 148),
        BackgroundTransparency = 1,
        Text = "",
        TextColor3 = Color3.fromRGB(255, 80, 80),
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 3,
    })
    statusLabel.Parent = panel

    local unlockBtn = new("TextButton", {
        Size = UDim2.new(1, -30, 0, 40),
        Position = UDim2.new(0, 15, 0, 178),
        BackgroundColor3 = Themes[State.ThemeName].Accent,
        BackgroundTransparency = 0.1,
        Text = "Unlock with Key",
        TextColor3 = Themes[State.ThemeName].Text,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        AutoButtonColor = false,
        ZIndex = 3,
    })
    unlockBtn.Parent = panel
    corner(unlockBtn, 8)
    stroke(unlockBtn, Themes[State.ThemeName].Accent, 1)

    local keylessBtn = new("TextButton", {
        Size = UDim2.new(1, -30, 0, 34),
        Position = UDim2.new(0, 15, 0, 226),
        BackgroundColor3 = Themes[State.ThemeName].Glass,
        BackgroundTransparency = 0.2,
        Text = "Continue in Keyless Mode",
        TextColor3 = Themes[State.ThemeName].SubText,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        AutoButtonColor = false,
        ZIndex = 3,
    })
    keylessBtn.Parent = panel
    corner(keylessBtn, 8)
    stroke(keylessBtn, Themes[State.ThemeName].Border, 1)
    keylessBtn.Visible = ALLOW_KEYLESS

    local function close()
        KeyGui:Destroy()
        if onUnlocked then onUnlocked() end
    end

    unlockBtn.MouseEnter:Connect(function()
        tween(unlockBtn, 0.15, { BackgroundTransparency = 0 })
    end)
    unlockBtn.MouseLeave:Connect(function()
        tween(unlockBtn, 0.15, { BackgroundTransparency = 0.1 })
    end)

    unlockBtn.MouseButton1Click:Connect(function()
        if keyInput.Text == REQUIRED_KEY then
            State.Unlocked = true
            statusLabel.TextColor3 = Color3.fromRGB(80, 255, 120)
            statusLabel.Text = "Access granted!"
            task.delay(0.5, close)
        else
            statusLabel.Text = "Invalid key. Try again."
            tween(panel, 0.1, { Position = UDim2.new(0.5, -180 + 8, 0.5, -140) })
            task.wait(0.08)
            tween(panel, 0.1, { Position = UDim2.new(0.5, -180 - 8, 0.5, -140) })
            task.wait(0.08)
            tween(panel, 0.1, { Position = UDim2.new(0.5, -180, 0.5, -140) })
        end
    end)

    keylessBtn.MouseButton1Click:Connect(function()
        State.Unlocked = true
        close()
    end)
end

--=============================================================================
-- ROOT
--=============================================================================
local ScreenGui = new("ScreenGui", {
    Name = GUI_NAME,
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = true,
})
ScreenGui.Parent = PlayerGui
State.ScreenGui = ScreenGui

local Theme = Themes[State.ThemeName]

--=============================================================================
-- MAIN FRAME
--=============================================================================
local MainFrame = new("Frame", {
    Name = "MainFrame",
    Size = UDim2.new(0, 620, 0, 430),
    Position = UDim2.new(0.5, -310, 0.5, -215),
    BackgroundColor3 = Theme.Background,
    BackgroundTransparency = State.Transparency,
    BorderSizePixel = 0,
    Active = true,
    Visible = false,
})
MainFrame.Parent = ScreenGui
corner(MainFrame, 12)
stroke(MainFrame, Theme.Accent, 1.5)

local function resizeHub()
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    local w = math.clamp(vp.X * 0.92, 320, 620)
    local h = math.clamp(vp.Y * 0.85, 300, 430)
    if not State.Minimized then
        tween(MainFrame, 0.2, {
            Size = UDim2.new(0, w, 0, h),
            Position = UDim2.new(0.5, -w / 2, 0.5, -h / 2),
        })
    end
end
task.defer(resizeHub)
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resizeHub)

local Shadow = new("ImageLabel", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 40, 1, 40),
    Position = UDim2.new(0, -20, 0, -20),
    Image = "rbxassetid://5028857084",
    ImageColor3 = Color3.fromRGB(0, 0, 0),
    ImageTransparency = 0.6,
    ScaleType = Enum.ScaleType.Slice,
    SliceCenter = Rect.new(24, 24, 276, 276),
    ZIndex = 0,
})
Shadow.Parent = MainFrame

local TitleBar = new("Frame", {
    Size = UDim2.new(1, 0, 0, 40),
    BackgroundColor3 = Theme.Panel,
    BackgroundTransparency = 0.1,
    BorderSizePixel = 0,
    ZIndex = 2,
})
TitleBar.Parent = MainFrame
corner(TitleBar, 12)

local TitleLabel = new("TextLabel", {
    Size = UDim2.new(0, 300, 1, 0),
    Position = UDim2.new(0, 14, 0, 0),
    BackgroundTransparency = 1,
    Text = "NEXY MM2 HUB V3",
    TextColor3 = Theme.Accent,
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 3,
})
TitleLabel.Parent = TitleBar

local CreatorLabel = new("TextLabel", {
    Size = UDim2.new(0, 200, 1, 0),
    Position = UDim2.new(1, -260, 0, 0),
    BackgroundTransparency = 1,
    Text = "by Ivan James Espino",
    TextColor3 = Theme.SubText,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Right,
    ZIndex = 3,
})
CreatorLabel.Parent = TitleBar

local function makeWinButton(name, xOffset, symbol, callback)
    local btn = new("TextButton", {
        Name = name,
        Size = UDim2.new(0, 32, 0, 32),
        Position = UDim2.new(1, xOffset - 6, 0.5, -16),
        BackgroundColor3 = Theme.Glass,
        BackgroundTransparency = 0.2,
        Text = symbol,
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        AutoButtonColor = false,
        ZIndex = 4,
    })
    btn.Parent = TitleBar
    corner(btn, 8)
    stroke(btn, Theme.Accent, 1)
    btn.MouseEnter:Connect(function() tween(btn, 0.15, { BackgroundColor3 = Theme.Accent }) end)
    btn.MouseLeave:Connect(function() tween(btn, 0.15, { BackgroundColor3 = Theme.Glass }) end)
    btn.MouseButton1Click:Connect(callback)
    return btn
end

makeWinButton("Minimize", -76, "—", function()
    State.Minimized = not State.Minimized
    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(620, 430)
    local w = math.clamp(vp.X * 0.92, 320, 620)
    local h = math.clamp(vp.Y * 0.85, 300, 430)
    tween(MainFrame, 0.2, {
        Size = State.Minimized and UDim2.new(0, w, 0, 40) or UDim2.new(0, w, 0, h)
    })
end)

makeWinButton("Close", -40, "✕", function()
    State.HubVisible = false
    tween(MainFrame, 0.15, { BackgroundTransparency = 1 })
    task.delay(0.15, function()
        MainFrame.Visible = false
    end)
end)

local dragging, dragStart, startPos
TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

--=============================================================================
-- BODY
--=============================================================================
local Body = new("Frame", {
    Size = UDim2.new(1, 0, 1, -40),
    Position = UDim2.new(0, 0, 0, 40),
    BackgroundTransparency = 1,
    ZIndex = 2,
})
Body.Parent = MainFrame

local Sidebar = new("Frame", {
    Size = UDim2.new(0, 150, 1, 0),
    BackgroundColor3 = Theme.Panel,
    BackgroundTransparency = 0.1,
    BorderSizePixel = 0,
    ZIndex = 3,
})
Sidebar.Parent = Body
corner(Sidebar, 10)

local SidebarList = new("ScrollingFrame", {
    Size = UDim2.new(1, -8, 1, -8),
    Position = UDim2.new(0, 4, 0, 4),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = Theme.Accent,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ZIndex = 4,
})
SidebarList.Parent = Sidebar
padding(SidebarList, 4)

local ListLayout = new("UIListLayout", {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
})
ListLayout.Parent = SidebarList

local ContentArea = new("Frame", {
    Size = UDim2.new(1, -160, 1, 0),
    Position = UDim2.new(0, 160, 0, 0),
    BackgroundColor3 = Theme.Glass,
    BackgroundTransparency = 0.2,
    BorderSizePixel = 0,
    ZIndex = 3,
})
ContentArea.Parent = Body
corner(ContentArea, 10)

local SearchBar = new("Frame", {
    Size = UDim2.new(0.85, 0, 0, 32),
    Position = UDim2.new(0.5, 0, 0, 10),
    AnchorPoint = Vector2.new(0.5, 0),
    BackgroundColor3 = Theme.Background,
    BackgroundTransparency = 0.2,
    BorderSizePixel = 0,
    ZIndex = 5,
})
SearchBar.Parent = ContentArea
corner(SearchBar, 8)
stroke(SearchBar, Theme.Accent, 1)

local SearchInput = new("TextBox", {
    Size = UDim2.new(1, -12, 1, 0),
    Position = UDim2.new(0, 8, 0, 0),
    BackgroundTransparency = 1,
    PlaceholderText = "Search features...",
    TextColor3 = Theme.Text,
    PlaceholderColor3 = Theme.SubText,
    Font = Enum.Font.Gotham,
    TextSize = 13,
    TextXAlignment = Enum.TextXAlignment.Left,
    ClearTextOnFocus = false,
    ZIndex = 6,
})
SearchInput.Parent = SearchBar

local PagesContainer = new("Frame", {
    Size = UDim2.new(1, -20, 1, -60),
    Position = UDim2.new(0, 10, 0, 50),
    BackgroundTransparency = 1,
    ZIndex = 4,
})
PagesContainer.Parent = ContentArea

--=============================================================================
-- TAB REGISTRY
--=============================================================================
local TabButtons, Pages = {}, {}

local TabOrder = {
    "HOME", "AUTOMATION", "VISUALS", "COMBAT", "ANALYTICS",
    "PLAYER", "EXTRAS", "AI ASSISTANT", "PERFORMANCE", "SETTINGS"
}

local function createTabButton(name)
    local btn = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = Theme.Panel,
        BackgroundTransparency = 0.2,
        Text = name,
        TextColor3 = Theme.SubText,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        AutoButtonColor = false,
        ZIndex = 5,
    })
    btn.Parent = SidebarList
    corner(btn, 6)
    btn.MouseEnter:Connect(function()
        if State.ActiveTab ~= name then tween(btn, 0.15, { BackgroundColor3 = Theme.AccentSoft }) end
    end)
    btn.MouseLeave:Connect(function()
        if State.ActiveTab ~= name then tween(btn, 0.15, { BackgroundColor3 = Theme.Panel }) end
    end)
    TabButtons[name] = btn
    return btn
end

local function createPage(name)
    local page = new("ScrollingFrame", {
        Name = name .. "_Page",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
        ZIndex = 5,
    })
    page.Parent = PagesContainer
    local layout = new("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })
    layout.Parent = page
    Pages[name] = page
    return page
end

local function switchTab(name)
    State.ActiveTab = name
    for n, btn in pairs(TabButtons) do
        if n == name then
            tween(btn, 0.15, { BackgroundColor3 = Theme.Accent, TextColor3 = Theme.Text })
        else
            tween(btn, 0.15, { BackgroundColor3 = Theme.Panel, TextColor3 = Theme.SubText })
        end
    end
    for n, page in pairs(Pages) do page.Visible = (n == name) end
end

for _, tabName in ipairs(TabOrder) do
    local btn = createTabButton(tabName)
    createPage(tabName)
    btn.MouseButton1Click:Connect(function() switchTab(tabName) end)
end

--=============================================================================
-- WIDGET BUILDERS
--=============================================================================
local function sectionHeader(parent, text)
    local h = new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 22),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Theme.Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
    })
    h.Parent = parent
    return h
end

local function infoPanel(parent, labelText, valueText)
    local panel = new("Frame", {
        Size = UDim2.new(1, 0, 0, 46),
        BackgroundColor3 = Theme.Panel,
        BackgroundTransparency = 0.15,
        BorderSizePixel = 0,
        ZIndex = 5,
    })
    panel.Parent = parent
    corner(panel, 8)
    stroke(panel, Theme.Border, 1)
    local label = new("TextLabel", {
        Size = UDim2.new(0.5, -12, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1,
        Text = labelText,
        TextColor3 = Theme.SubText,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
    })
    label.Parent = panel
    local value = new("TextLabel", {
        Size = UDim2.new(0.5, -12, 1, 0),
        Position = UDim2.new(0.5, 0, 0, 0),
        BackgroundTransparency = 1,
        Text = valueText or "--",
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 6,
    })
    value.Parent = panel
    return panel, value
end

local function toggleRow(parent, key, labelText, default, callback)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 46),
        BackgroundColor3 = Theme.Panel,
        BackgroundTransparency = 0.15,
        BorderSizePixel = 0,
        ZIndex = 5,
    })
    row.Parent = parent
    corner(row, 8)
    stroke(row, Theme.Border, 1)
    local label = new("TextLabel", {
        Size = UDim2.new(0.7, -12, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1,
        Text = labelText,
        TextColor3 = Theme.Text,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
    })
    label.Parent = row
    local toggleFrame = new("Frame", {
        Size = UDim2.new(0, 50, 0, 26),
        Position = UDim2.new(1, -60, 0.5, -13),
        BackgroundColor3 = Theme.AccentSoft,
        BackgroundTransparency = 0.3,
        BorderSizePixel = 0,
        ZIndex = 6,
    })
    toggleFrame.Parent = row
    corner(toggleFrame, 13)
    local knob = new("Frame", {
        Size = UDim2.new(0, 20, 0, 20),
        Position = UDim2.new(0, 3, 0.5, -10),
        BackgroundColor3 = Theme.Text,
        BorderSizePixel = 0,
        ZIndex = 7,
    })
    knob.Parent = toggleFrame
    corner(knob, 10)
    local isOn = default or false
    State.Toggles[key] = isOn
    local function apply()
        if isOn then
            tween(toggleFrame, 0.15, { BackgroundColor3 = Theme.Accent })
            tween(knob, 0.15, { Position = UDim2.new(1, -23, 0.5, -10) })
        else
            tween(toggleFrame, 0.15, { BackgroundColor3 = Theme.AccentSoft })
            tween(knob, 0.15, { Position = UDim2.new(0, 3, 0.5, -10) })
        end
    end
    apply()
    local btn = new("TextButton", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 8,
    })
    btn.Parent = toggleFrame
    btn.MouseButton1Click:Connect(function()
        isOn = not isOn
        State.Toggles[key] = isOn
        apply()
        if callback then pcall(callback, isOn) end
    end)
    return row, toggleFrame, knob
end

local function statusRow(parent, labelText, initialText)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = Theme.Panel,
        BackgroundTransparency = 0.15,
        BorderSizePixel = 0,
        ZIndex = 5,
    })
    row.Parent = parent
    corner(row, 8)
    stroke(row, Theme.Border, 1)
    local label = new("TextLabel", {
        Size = UDim2.new(0.5, -12, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1,
        Text = labelText,
        TextColor3 = Theme.Text,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
    })
    label.Parent = row
    local status = new("TextLabel", {
        Size = UDim2.new(0.5, -12, 1, 0),
        Position = UDim2.new(0.5, 0, 0, 0),
        BackgroundTransparency = 1,
        Text = initialText or "IDLE",
        TextColor3 = Theme.SubText,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 6,
    })
    status.Parent = row
    return row, status
end

local function actionButton(parent, labelText, callback)
    local btn = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = Theme.Accent,
        BackgroundTransparency = 0.1,
        Text = labelText,
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        AutoButtonColor = false,
        ZIndex = 6,
    })
    btn.Parent = parent
    corner(btn, 8)
    stroke(btn, Theme.Accent, 1)
    btn.MouseEnter:Connect(function() tween(btn, 0.15, { BackgroundTransparency = 0 }) end)
    btn.MouseLeave:Connect(function() tween(btn, 0.15, { BackgroundTransparency = 0.1 }) end)
    btn.MouseButton1Click:Connect(function() pcall(callback) end)
    return btn
end

local function listBox(parent, height)
    local box = new("ScrollingFrame", {
        Size = UDim2.new(1, 0, 0, height or 120),
        BackgroundColor3 = Theme.Background,
        BackgroundTransparency = 0.2,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = 5,
    })
    box.Parent = parent
    corner(box, 8)
    stroke(box, Theme.Border, 1)
    padding(box, 6)
    local layout = new("UIListLayout", {
        Padding = UDim.new(0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })
    layout.Parent = box
    return box, layout
end

local function listEntry(parent, text)
    local entry = new("TextLabel", {
        Size = UDim2.new(1, -8, 0, 24),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Theme.Text,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
    })
    entry.Parent = parent
    return entry
end

local function clearList(box)
    for _, c in ipairs(box:GetChildren()) do
        if c:IsA("TextLabel") then c:Destroy() end
    end
end

--=============================================================================
-- DRAGGABLE FLOATING TOGGLE ICON
--=============================================================================
local IconGui = new("ScreenGui", {
    Name = "NEXY_ToggleIcon",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
IconGui.Parent = PlayerGui

local ICON_SIZE = 54
local IconButton = new("TextButton", {
    Name = "ToggleIcon",
    Size = UDim2.new(0, ICON_SIZE, 0, ICON_SIZE),
    Position = UDim2.new(0, 80, 0, 120),
    BackgroundColor3 = Theme.Accent,
    BackgroundTransparency = 0.05,
    Text = "",
    AutoButtonColor = false,
    Active = true,
    ZIndex = 200,
    Visible = false,
})
IconButton.Parent = IconGui
corner(IconButton, ICON_SIZE / 2)
stroke(IconButton, Theme.Text, 2)

local IconImage = new("ImageLabel", {
    Name = "IconImage",
    Size = UDim2.new(1, -4, 1, -4),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundTransparency = 1,
    Image = ICON_IMAGE_ID,
    ImageTransparency = 0,
    ScaleType = Enum.ScaleType.Crop,
    ZIndex = 201,
})
IconImage.Parent = IconButton
corner(IconImage, (ICON_SIZE - 4) / 2)

IconImage.ImageFailed:Connect(function()
    IconImage.Image = ""
    IconImage.Text = "N"
    IconImage.TextColor3 = Theme.Text
    IconImage.Font = Enum.Font.GothamBold
    IconImage.TextSize = 22
end)

local IconGlow = new("ImageLabel", {
    Name = "Glow",
    Size = UDim2.new(1, 24, 1, 24),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundTransparency = 1,
    Image = "rbxassetid://5028857084",
    ImageColor3 = Theme.Accent,
    ImageTransparency = 0.55,
    ScaleType = Enum.ScaleType.Slice,
    SliceCenter = Rect.new(24, 24, 276, 276),
    ZIndex = 199,
})
IconGlow.Parent = IconButton

IconButton.MouseEnter:Connect(function()
    tween(IconButton, 0.15, { BackgroundTransparency = 0 })
    tween(IconGlow, 0.15, { ImageTransparency = 0.35 })
end)
IconButton.MouseLeave:Connect(function()
    tween(IconButton, 0.15, { BackgroundTransparency = 0.05 })
    tween(IconGlow, 0.15, { ImageTransparency = 0.55 })
end)

local iconDragging = false
local iconDragStart = nil
local iconStartPos = nil
local iconMoved = false
local DRAG_THRESHOLD = 6

local function setHubVisible(visible)
    State.HubVisible = visible
    if visible then
        MainFrame.Visible = true
        MainFrame.BackgroundTransparency = 1
        tween(MainFrame, 0.15, { BackgroundTransparency = State.Transparency })
    else
        tween(MainFrame, 0.15, { BackgroundTransparency = 1 })
        task.delay(0.15, function()
            if not State.HubVisible then MainFrame.Visible = false end
        end)
    end
end

IconButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        iconDragging = true
        iconDragStart = input.Position
        iconStartPos = IconButton.Position
        iconMoved = false

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                iconDragging = false
                if not iconMoved then
                    setHubVisible(not State.HubVisible)
                end
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not iconDragging then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        local delta = input.Position - iconDragStart
        if delta.Magnitude > DRAG_THRESHOLD then iconMoved = true end
        IconButton.Position = UDim2.new(
            iconStartPos.X.Scale, iconStartPos.X.Offset + delta.X,
            iconStartPos.Y.Scale, iconStartPos.Y.Offset + delta.Y
        )
    end
end)

local function clampIcon()
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local viewport = cam.ViewportSize
    local x = IconButton.Position.X.Offset
    local y = IconButton.Position.Y.Offset
    x = math.clamp(x, 0, viewport.X - ICON_SIZE)
    y = math.clamp(y, 0, viewport.Y - ICON_SIZE)
    IconButton.Position = UDim2.new(0, x, 0, y)
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(clampIcon)
task.defer(clampIcon)

--=============================================================================
-- PLAYER ESP SYSTEM
--=============================================================================
local function makeESPForPlayer(player)
    if player == LocalPlayer then return end
    local char = player.Character
    if not char then return end
    local head = char:FindFirstChild("Head")
    if not head then return end
    if State.ESPObjects[player] then return end

    local billboard = new("BillboardGui", {
        Name = "NEXY_ESP_" .. player.Name,
        Size = UDim2.new(0, 120, 0, 40),
        StudsOffset = Vector3.new(0, 2.5, 0),
        AlwaysOnTop = true,
        Adornee = head,
        Parent = head,
    })
    State.ESPObjects[player] = billboard

    local theme = Themes[State.ThemeName]

    local nameLabel = new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 16),
        BackgroundTransparency = 1,
        Text = player.DisplayName,
        TextColor3 = theme.Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextStrokeTransparency = 0.4,
        TextStrokeColor3 = Color3.new(0, 0, 0),
        Visible = State.Toggles.espPlayer or false,
    })
    nameLabel.Parent = billboard

    local distLabel = new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 14),
        Position = UDim2.new(0, 0, 0, 16),
        BackgroundTransparency = 1,
        Text = "0 studs",
        TextColor3 = theme.Text,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextStrokeTransparency = 0.4,
        TextStrokeColor3 = Color3.new(0, 0, 0),
        Visible = State.Toggles.espDistance or false,
    })
    distLabel.Parent = billboard

    local healthBack = new("Frame", {
        Size = UDim2.new(0.6, 0, 0, 4),
        Position = UDim2.new(0.2, 0, 0, 32),
        BackgroundColor3 = Color3.fromRGB(40, 40, 40),
        BorderSizePixel = 0,
        Visible = State.Toggles.espHealth or false,
    })
    healthBack.Parent = billboard

    local healthFill = new("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(0, 220, 100),
        BorderSizePixel = 0,
    })
    healthFill.Parent = healthBack

    local highlight = new("Highlight", {
        Name = "NEXY_HL_" .. player.Name,
        Adornee = char,
        FillColor = theme.Accent,
        FillTransparency = 0.7,
        OutlineColor = theme.Accent,
        OutlineTransparency = 0,
        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
        Parent = char,
    })

    State.ESPObjects[player]._name = nameLabel
    State.ESPObjects[player]._dist = distLabel
    State.ESPObjects[player]._healthBack = healthBack
    State.ESPObjects[player]._healthFill = healthFill
    State.ESPObjects[player]._highlight = highlight
    State.ESPObjects[player]._char = char
end

local function removeESPForPlayer(player)
    local obj = State.ESPObjects[player]
    if obj then
        if obj._highlight and obj._highlight.Parent then obj._highlight:Destroy() end
        if obj.Parent then obj:Destroy() end
        State.ESPObjects[player] = nil
    end
end

local function cleanupAllESP()
    for player, _ in pairs(State.ESPObjects) do
        removeESPForPlayer(player)
    end
end

Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function()
        task.wait(0.5)
        if State.Toggles.espPlayer or State.Toggles.espHealth
            or State.Toggles.espDistance then
            makeESPForPlayer(p)
        end
    end)
end)
Players.PlayerRemoving:Connect(function(p)
    removeESPForPlayer(p)
end)

RunService.Heartbeat:Connect(function()
    if not (State.Toggles.espPlayer or State.Toggles.espHealth or State.Toggles.espDistance) then
        return
    end
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    for player, obj in pairs(State.ESPObjects) do
        local char = player.Character
        if not char then
            removeESPForPlayer(player)
        else
            local head = char:FindFirstChild("Head")
            local humanoid = char:FindFirstChildOfClass("Humanoid")
            if obj._name then obj._name.Visible = State.Toggles.espPlayer end
            if obj._dist then obj._dist.Visible = State.Toggles.espDistance end
            if obj._healthBack then
                obj._healthBack.Visible = State.Toggles.espHealth
                if humanoid and obj._healthFill then
                    local pct = math.clamp(humanoid.Health / humanoid.MaxHealth, 0, 1)
                    obj._healthFill.Size = UDim2.new(pct, 0, 1, 0)
                    obj._healthFill.BackgroundColor3 = Color3.fromRGB(
                        math.floor((1 - pct) * 255), math.floor(pct * 255), 0
                    )
                end
            end
            if obj._dist and myRoot and head then
                local dist = math.floor((myRoot.Position - head.Position).Magnitude)
                obj._dist.Text = tostring(dist) .. " studs"
            end
            if obj._highlight then
                obj._highlight.Enabled = State.Toggles.espPlayer
            end
        end
    end
end)

--=============================================================================
-- WORLD ESP SYSTEM (Coin / Trap / Gun / Map)
--=============================================================================
local function matchesKeyword(name, keywords)
    local n = string.lower(name or "")
    for _, kw in ipairs(keywords) do
        if string.find(n, kw, 1, true) then return true end
    end
    return false
end

local function makeWorldESPObject(inst, category, label, color)
    if not inst then return end
    if not (inst:IsA("BasePart") or inst:IsA("Model")) then return end
    if State.WorldESP[category][inst] then return end
    local theme = Themes[State.ThemeName]
    local hl = new("Highlight", {
        Name = "NEXY_WESP_" .. category,
        Adornee = inst,
        FillColor = color or theme.Accent,
        FillTransparency = 0.75,
        OutlineColor = color or theme.Accent,
        OutlineTransparency = 0,
        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
        Parent = inst,
    })
    local part = inst:IsA("BasePart") and inst or inst:FindFirstChildWhichIsA("BasePart", true)
    local bb
    if part then
        bb = new("BillboardGui", {
            Name = "NEXY_WESP_LABEL_" .. category,
            Size = UDim2.new(0, 100, 0, 20),
            StudsOffset = Vector3.new(0, 2, 0),
            AlwaysOnTop = true,
            Adornee = part,
            Parent = part,
        })
        local lbl = new("TextLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = label or category,
            TextColor3 = color or theme.Accent,
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            TextStrokeTransparency = 0.4,
            TextStrokeColor3 = Color3.new(0, 0, 0),
        })
        lbl.Parent = bb
    end
    State.WorldESP[category][inst] = { hl = hl, bb = bb }
end

local function clearWorldESP(category)
    for inst, data in pairs(State.WorldESP[category]) do
        if data.hl and data.hl.Parent then data.hl:Destroy() end
        if data.bb and data.bb.Parent then data.bb:Destroy() end
    end
    State.WorldESP[category] = {}
end

local function refreshWorldESP(category, keywords, label, color)
    clearWorldESP(category)
    local toggleKey = "esp" .. category
    if not State.Toggles[toggleKey] then return end
    local count = 0
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if (obj:IsA("BasePart") or obj:IsA("Model")) and matchesKeyword(obj.Name, keywords) then
            makeWorldESPObject(obj, category, label, color)
            count = count + 1
            if count >= 200 then break end
        end
    end
end

local worldESPConfig = {
    Coin = { keywords = { "coin" }, label = "COIN", color = Color3.fromRGB(255, 200, 0) },
    Trap = { keywords = { "trap", "bear" }, label = "TRAP", color = Color3.fromRGB(255, 60, 60) },
    Gun  = { keywords = { "gun", "weapon", "knife" }, label = "GUN", color = Color3.fromRGB(80, 255, 80) },
    Map  = { keywords = { "door", "exit", "map" }, label = "MAP", color = Color3.fromRGB(60, 160, 255) },
}

task.spawn(function()
    while true do
        task.wait(1)
        for category, cfg in pairs(worldESPConfig) do
            local toggleKey = "esp" .. category
            if State.Toggles[toggleKey] then
                refreshWorldESP(category, cfg.keywords, cfg.label, cfg.color)
            end
        end
    end
end)

--=============================================================================
-- SPAWN-AWARE AUTO COLLECT (Legit ProximityPrompt)
--=============================================================================
local AutoCollect = { Tracked = {} }

local function isCoinObject(obj)
    if not obj then return false end
    if not (obj:IsA("BasePart") or obj:IsA("Model")) then return false end
    local n = string.lower(obj.Name or "")
    return string.find(n, "coin", 1, true) ~= nil
end

local function findPrompt(obj)
    if obj:IsA("BasePart") then
        return obj:FindFirstChildOfClass("ProximityPrompt")
    elseif obj:IsA("Model") then
        return obj:FindFirstChildWhichIsA("ProximityPrompt", true)
    end
    return nil
end

local function findCoinPart(obj)
    if obj:IsA("BasePart") then return obj end
    if obj:IsA("Model") then
        return obj:FindFirstChildWhichIsA("BasePart", true)
    end
    return nil
end

local function trackCoin(obj)
    if not isCoinObject(obj) then return end
    if AutoCollect.Tracked[obj] then return end
    local hl = new("Highlight", {
        Name = "NEXY_AUTO_HL",
        Adornee = obj,
        FillColor = Color3.fromRGB(255, 200, 0),
        FillTransparency = 0.7,
        OutlineColor = Color3.fromRGB(255, 200, 0),
        OutlineTransparency = 0,
        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
        Parent = obj,
    })
    AutoCollect.Tracked[obj] = {
        prompt = findPrompt(obj),
        hl = hl,
        part = findCoinPart(obj),
    }
end

local function untrackCoin(obj)
    local data = AutoCollect.Tracked[obj]
    if data then
        if data.hl and data.hl.Parent then data.hl:Destroy() end
        AutoCollect.Tracked[obj] = nil
    end
end

local function scanExistingCoins()
    for _, obj in ipairs(Workspace:GetDescendants()) do
        trackCoin(obj)
    end
end

Workspace.DescendantAdded:Connect(function(obj)
    if isCoinObject(obj) then
        task.defer(function() trackCoin(obj) end)
    end
end)

Workspace.DescendantRemoving:Connect(function(obj)
    untrackCoin(obj)
end)

task.defer(scanExistingCoins)

task.spawn(function()
    while true do
        task.wait(0.25)
        if State.Toggles.autoCollect then
            local char = LocalPlayer.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local humanoid = char and char:FindFirstChildOfClass("Humanoid")
            if root and humanoid then
                for coin, data in pairs(AutoCollect.Tracked) do
                    if coin and coin.Parent then
                        local part = data.part
                        if not part or not part.Parent then
                            part = findCoinPart(coin)
                            data.part = part
                        end
                        if part then
                            local dist = (root.Position - part.Position).Magnitude
                            if dist <= 60 then
                                if data.prompt and data.prompt.Enabled then
                                    if dist <= (data.prompt.MaxActivationDistance or 8) then
                                        pcall(function() data.prompt:InputHoldBegin() end)
                                        task.wait(0.05)
                                        pcall(function() data.prompt:InputHoldEnd() end)
                                    else
                                        humanoid:MoveTo(part.Position)
                                    end
                                else
                                    if dist > 4 then
                                        humanoid:MoveTo(part.Position)
                                    end
                                end
                            end
                        end
                    else
                        AutoCollect.Tracked[coin] = nil
                    end
                end
            end
        end
    end
end)

--=============================================================================
-- CROSSHAIR
--=============================================================================
local CrosshairGui = new("ScreenGui", {
    Name = "NEXY_Crosshair",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
CrosshairGui.Parent = PlayerGui

local function buildCrosshair(style)
    for _, c in ipairs(State.CrosshairObjects) do c:Destroy() end
    State.CrosshairObjects = {}
    local theme = Themes[State.ThemeName]
    local centerX, centerY = 0.5, 0.5

    local function makeBar(size, pos)
        local b = new("Frame", {
            Size = size,
            Position = pos,
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = theme.Accent,
            BorderSizePixel = 0,
            ZIndex = 10,
        })
        b.Parent = CrosshairGui
        table.insert(State.CrosshairObjects, b)
        return b
    end

    if style == "Dot" then
        makeBar(UDim2.new(0, 4, 0, 4), UDim2.new(centerX, 0, centerY, 0))
    elseif style == "Cross" then
        makeBar(UDim2.new(0, 2, 0, 14), UDim2.new(centerX, 0, centerY, -10))
        makeBar(UDim2.new(0, 2, 0, 14), UDim2.new(centerX, 0, centerY, 10))
        makeBar(UDim2.new(0, 14, 0, 2), UDim2.new(centerX, -10, centerY, 0))
        makeBar(UDim2.new(0, 14, 0, 2), UDim2.new(centerX, 10, centerY, 0))
    elseif style == "Circle" then
        local circle = new("Frame", {
            Size = UDim2.new(0, 20, 0, 20),
            Position = UDim2.new(centerX, 0, centerY, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1,
            ZIndex = 10,
        })
        circle.Parent = CrosshairGui
        corner(circle, 10)
        stroke(circle, theme.Accent, 2)
        table.insert(State.CrosshairObjects, circle)
        makeBar(UDim2.new(0, 3, 0, 3), UDim2.new(centerX, 0, centerY, 0))
    elseif style == "Chevron" then
        makeBar(UDim2.new(0, 2, 0, 12), UDim2.new(centerX, -6, centerY, 0))
        makeBar(UDim2.new(0, 2, 0, 12), UDim2.new(centerX, 6, centerY, 0))
    end
end

--=============================================================================
-- COIN SCANNER
--=============================================================================
local function scanForCoins()
    local count = 0
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") or obj:IsA("Model") then
            local n = string.lower(obj.Name)
            if string.find(n, "coin", 1, true) and not obj:GetAttribute("NEXY_Seen") then
                obj:SetAttribute("NEXY_Seen", true)
                count = count + 1
            end
        end
    end
    return count
end

--=============================================================================
-- TAB BUILDERS
--=============================================================================

-- HOME
local homePage = Pages["HOME"]
sectionHeader(homePage, "DASHBOARD")
local _, sessionVal = infoPanel(homePage, "Session Time", "00:00:00")
local _, matchVal = infoPanel(homePage, "Match State", "Waiting...")
local _, mapVal = infoPanel(homePage, "Current Map", "Unknown")
local _, roleVal = infoPanel(homePage, "Your Role", "Unknown")
local _, playersVal = infoPanel(homePage, "Players in Server", tostring(#Players:GetPlayers()))

sectionHeader(homePage, "UPDATE NOTIFICATIONS")
local updateBox = listBox(homePage, 100)
listEntry(updateBox, "• NEXY MM2 HUB V3 initialized.")
listEntry(updateBox, "• Key System + Keyless Mode available.")
listEntry(updateBox, "• Boot animation enabled.")
listEntry(updateBox, "• Player ESP, World ESP, Crosshair, FPS/Ping active.")
listEntry(updateBox, "• Auto-collect uses ProximityPrompt only.")

RunService.Heartbeat:Connect(function()
    if homePage.Visible then
        sessionVal.Text = formatTime(os.clock() - State.SessionStart)
        playersVal.Text = tostring(#Players:GetPlayers())
        local currentMap = Workspace.Name ~= "Workspace" and Workspace.Name or "Unknown"
        mapVal.Text = currentMap
    end
end)

-- AUTOMATION
local autoPage = Pages["AUTOMATION"]
sectionHeader(autoPage, "AUTO COLLECT COINS")
toggleRow(autoPage, "autoCollect", "Auto Collect Coins (ProximityPrompt)", false, function(on)
    addNotification("Auto Collect Coins: " .. (on and "ON" or "OFF"))
end)
local _, coinCounter = infoPanel(autoPage, "Coins Collected", "0")
local _, coinRemaining = infoPanel(autoPage, "Coins Remaining", "0")
local _, collectStatus = statusRow(autoPage, "Collection Status", "IDLE")

sectionHeader(autoPage, "REWARDS & CRATES")
toggleRow(autoPage, "autoClaim", "Auto Claim Rewards", false, function(on)
    addNotification("Auto Claim Rewards: " .. (on and "ON" or "OFF"))
end)
toggleRow(autoPage, "autoCrate", "Auto Open Crates", false, function(on)
    addNotification("Auto Open Crates: " .. (on and "ON" or "OFF"))
end)
toggleRow(autoPage, "autoCraft", "Auto Crafting", false, function(on)
    addNotification("Auto Crafting: " .. (on and "ON" or "OFF"))
end)

actionButton(autoPage, "Scan Workspace for Coins", function()
    local found = scanForCoins()
    State.SessionCoins = State.SessionCoins + found
    coinCounter.Text = tostring(State.SessionCoins)
    collectStatus.Text = "SCANNED " .. found
    addNotification("Scanned workspace: " .. found .. " coin-like objects found.")
end)

actionButton(autoPage, "Reset Counters", function()
    State.SessionCoins = 0
    coinCounter.Text = "0"
    coinRemaining.Text = "0"
    collectStatus.Text = "RESET"
end)

-- VISUALS
local visPage = Pages["VISUALS"]
sectionHeader(visPage, "PLAYER ESP")
toggleRow(visPage, "espPlayer", "Player ESP", false, function(on)
    if on then
        for _, p in ipairs(Players:GetPlayers()) do makeESPForPlayer(p) end
        addNotification("Player ESP: ON")
    else
        cleanupAllESP()
        addNotification("Player ESP: OFF")
    end
end)
toggleRow(visPage, "espHealth", "Health Bars", false, function(on)
    addNotification("Health Bars: " .. (on and "ON" or "OFF"))
    if on then
        for _, p in ipairs(Players:GetPlayers()) do makeESPForPlayer(p) end
    end
end)
toggleRow(visPage, "espDistance", "Distance ESP", false, function(on)
    addNotification("Distance ESP: " .. (on and "ON" or "OFF"))
    if on then
        for _, p in ipairs(Players:GetPlayers()) do makeESPForPlayer(p) end
    end
end)
toggleRow(visPage, "espCoin", "Coin ESP", false, function(on)
    if on then
        refreshWorldESP("Coin", worldESPConfig.Coin.keywords, "COIN", worldESPConfig.Coin.color)
    else
        clearWorldESP("Coin")
    end
    addNotification("Coin ESP: " .. (on and "ON" or "OFF"))
end)

sectionHeader(visPage, "WORLD ESP")
toggleRow(visPage, "espGun", "Dropped Gun Indicator", false, function(on)
    if on then
        refreshWorldESP("Gun", worldESPConfig.Gun.keywords, "GUN", worldESPConfig.Gun.color)
    else
        clearWorldESP("Gun")
    end
    addNotification("Dropped Gun Indicator: " .. (on and "ON" or "OFF"))
end)
toggleRow(visPage, "espTrap", "Trap ESP", false, function(on)
    if on then
        refreshWorldESP("Trap", worldESPConfig.Trap.keywords, "TRAP", worldESPConfig.Trap.color)
    else
        clearWorldESP("Trap")
    end
    addNotification("Trap ESP: " .. (on and "ON" or "OFF"))
end)
toggleRow(visPage, "espMap", "Map ESP", false, function(on)
    if on then
        refreshWorldESP("Map", worldESPConfig.Map.keywords, "MAP", worldESPConfig.Map.color)
    else
        clearWorldESP("Map")
    end
    addNotification("Map ESP: " .. (on and "ON" or "OFF"))
end)
toggleRow(visPage, "fogRemoval", "Fog Removal", false, function(on)
    if on then
        State._origFog = Lighting.FogEnd
        State._origFogStart = Lighting.FogStart
        Lighting.FogEnd = 100000
        Lighting.FogStart = 100000
    else
        Lighting.FogEnd = State._origFog or 10000
        Lighting.FogStart = State._origFogStart or 0
    end
    addNotification("Fog Removal: " .. (on and "ON" or "OFF"))
end)

sectionHeader(visPage, "HIGHLIGHT COLORS")
local colorPresets = {
    { name = "Crimson", color = Color3.fromRGB(220, 20, 60) },
    { name = "Blood Red", color = Color3.fromRGB(180, 0, 30) },
    { name = "Neon Pink", color = Color3.fromRGB(255, 60, 200) },
    { name = "Cyan", color = Color3.fromRGB(0, 220, 255) },
    { name = "Lime", color = Color3.fromRGB(80, 255, 80) },
}
local colorState = 1
local _, colorValue = infoPanel(visPage, "Active Highlight", colorPresets[colorState].name)
actionButton(visPage, "Cycle Highlight Color", function()
    colorState = colorState % #colorPresets + 1
    colorValue.Text = colorPresets[colorState].name
    for _, obj in pairs(State.ESPObjects) do
        if obj._highlight then
            obj._highlight.FillColor = colorPresets[colorState].color
            obj._highlight.OutlineColor = colorPresets[colorState].color
        end
    end
    addNotification("Highlight color: " .. colorPresets[colorState].name)
end)

-- COMBAT
local combatPage = Pages["COMBAT"]
sectionHeader(combatPage, "TRAINING MODULES")
toggleRow(combatPage, "aimTrain", "Aim Training", false, function(on)
    addNotification("Aim Training: " .. (on and "ON" or "OFF"))
end)
toggleRow(combatPage, "knifeTrain", "Knife Throw Training", false, function(on)
    addNotification("Knife Throw Training: " .. (on and "ON" or "OFF"))
end)
toggleRow(combatPage, "gunTrain", "Gun Accuracy Training", false, function(on)
    addNotification("Gun Accuracy Training: " .. (on and "ON" or "OFF"))
end)
toggleRow(combatPage, "dodgeTrain", "Bullet Dodge Training", false, function(on)
    addNotification("Bullet Dodge Training: " .. (on and "ON" or "OFF"))
end)
toggleRow(combatPage, "moveTrain", "Movement Training", false, function(on)
    addNotification("Movement Training: " .. (on and "ON" or "OFF"))
end)

sectionHeader(combatPage, "CROSSHAIR")
local crosshairStyles = { "Dot", "Cross", "Circle", "Chevron" }
local crossState = 1

toggleRow(combatPage, "crosshair", "Custom Crosshair", false, function(on)
    if on then
        buildCrosshair(crosshairStyles[crossState])
        addNotification("Crosshair: ON (" .. crosshairStyles[crossState] .. ")")
    else
        for _, c in ipairs(State.CrosshairObjects) do c:Destroy() end
        State.CrosshairObjects = {}
        addNotification("Crosshair: OFF")
    end
end)

local _, crossValue = infoPanel(combatPage, "Crosshair Style", crosshairStyles[crossState])
actionButton(combatPage, "Cycle Crosshair Style", function()
    crossState = crossState % #crosshairStyles + 1
    crossValue.Text = crosshairStyles[crossState]
    if State.Toggles.crosshair then
        buildCrosshair(crosshairStyles[crossState])
    end
end)

-- ANALYTICS
local analyticsPage = Pages["ANALYTICS"]
sectionHeader(analyticsPage, "MATCH HISTORY")
local matchHistBox = listBox(analyticsPage, 90)
listEntry(matchHistBox, "• No matches recorded this session.")

sectionHeader(analyticsPage, "ROLE HISTORY")
local roleHistBox = listBox(analyticsPage, 90)
listEntry(roleHistBox, "• No roles recorded this session.")

sectionHeader(analyticsPage, "STATISTICS")
local _, matchCount = infoPanel(analyticsPage, "Matches Played", "0")
local _, coinTotal = infoPanel(analyticsPage, "Total Coins", "0")
local _, roundTimer = infoPanel(analyticsPage, "Round Timer", "00:00")
local _, moveTrack = infoPanel(analyticsPage, "Distance Moved", "0 studs")

local lastPos
RunService.Heartbeat:Connect(function()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if root then
        if lastPos then
            local d = (root.Position - lastPos).Magnitude
            if d < 100 then
                State.SessionDistance = State.SessionDistance + d
            end
        end
        lastPos = root.Position
    end
    if analyticsPage.Visible then
        roundTimer.Text = formatTime(os.clock() % 3600)
        moveTrack.Text = string.format("%d studs", math.floor(State.SessionDistance))
    end
end)

-- PLAYER
local playerPage = Pages["PLAYER"]
sectionHeader(playerPage, "CHARACTER INFORMATION")
local _, charName = infoPanel(playerPage, "Character Name", LocalPlayer.Name)
local _, charHealth = infoPanel(playerPage, "Health", "100 / 100")
local _, charWalk = infoPanel(playerPage, "Walk Speed", "16")

sectionHeader(playerPage, "MOVEMENT STATISTICS")
local _, moveSpeed = infoPanel(playerPage, "Current Speed", "0")
local _, moveJump = infoPanel(playerPage, "Jump Power", "50")

sectionHeader(playerPage, "ANIMATION CUSTOMIZER")
toggleRow(playerPage, "customAnim", "Enable Custom Animations", false, function(on)
    addNotification("Custom Animations: " .. (on and "ON" or "OFF"))
end)
local animPresets = { "Default", "Fast", "Slow", "Cinematic" }
local animState = 1
local _, animValue = infoPanel(playerPage, "Animation Preset", animPresets[animState])
actionButton(playerPage, "Cycle Animation Preset", function()
    animState = animState % #animPresets + 1
    animValue.Text = animPresets[animState]
end)

RunService.Heartbeat:Connect(function()
    if playerPage.Visible then
        local char = LocalPlayer.Character
        if char then
            local humanoid = char:FindFirstChildOfClass("Humanoid")
            if humanoid then
                charHealth.Text = string.format("%d / %d", math.floor(humanoid.Health), math.floor(humanoid.MaxHealth))
                charWalk.Text = tostring(math.floor(humanoid.WalkSpeed))
                moveSpeed.Text = tostring(math.floor(humanoid.WalkSpeed))
                moveJump.Text = tostring(math.floor(humanoid.JumpPower))
            end
        end
    end
end)

-- EXTRAS
local extrasPage = Pages["EXTRAS"]
sectionHeader(extrasPage, "SMART EXTRAS")
toggleRow(extrasPage, "smartExtras", "Smart Extras", false, function(on)
    addNotification("Smart Extras: " .. (on and "ON" or "OFF"))
end)

sectionHeader(extrasPage, "SERVER BROWSER")
local serverBox = listBox(extrasPage, 130)
local function refreshServer()
    clearList(serverBox)
    listEntry(serverBox, "Server ID: " .. (game.JobId ~= "" and game.JobId or "Local"))
    listEntry(serverBox, "Players: " .. tostring(#Players:GetPlayers()))
    for _, p in ipairs(Players:GetPlayers()) do
        listEntry(serverBox, string.format("• %s (@%s)", p.DisplayName, p.Name))
    end
end
refreshServer()
actionButton(extrasPage, "Refresh Server Info", function()
    refreshServer()
    addNotification("Server info refreshed.")
end)

sectionHeader(extrasPage, "INVENTORY VIEWER")
local invBox = listBox(extrasPage, 90)
toggleRow(extrasPage, "invView", "Enable Inventory Viewer", false, function(on)
    if on then
        clearList(invBox)
        local char = LocalPlayer.Character
        if char then
            listEntry(invBox, "Character: " .. char.Name)
            for _, c in ipairs(char:GetChildren()) do
                if c:IsA("Tool") then
                    listEntry(invBox, "• Tool: " .. c.Name)
                elseif c:IsA("Accessory") then
                    listEntry(invBox, "• Accessory: " .. c.Name)
                end
            end
        else
            listEntry(invBox, "• No character loaded.")
        end
    else
        clearList(invBox)
        listEntry(invBox, "• Inventory viewer disabled.")
    end
end)

sectionHeader(extrasPage, "WEAPON SKIN VIEWER")
toggleRow(extrasPage, "skinView", "Enable Weapon Skin Viewer", false, function(on)
    addNotification("Weapon Skin Viewer: " .. (on and "ON" or "OFF"))
end)

sectionHeader(extrasPage, "SOUND CUSTOMIZER")
toggleRow(extrasPage, "soundCust", "Enable Sound Customizer", false, function(on)
    addNotification("Sound Customizer: " .. (on and "ON" or "OFF"))
end)
local soundPresets = { "Default", "Bass Boost", "Muted", "Crisp" }
local soundState = 1
local _, soundValue = infoPanel(extrasPage, "Sound Preset", soundPresets[soundState])
actionButton(extrasPage, "Cycle Sound Preset", function()
    soundState = soundState % #soundPresets + 1
    soundValue.Text = soundPresets[soundState]
end)

sectionHeader(extrasPage, "NOTIFICATION CENTER")
local notifBox = listBox(extrasPage, 120)
local function refreshNotifBox()
    clearList(notifBox)
    if #State.Notifications == 0 then
        listEntry(notifBox, "• No notifications.")
    else
        for i = #State.Notifications, math.max(1, #State.Notifications - 9), -1 do
            local n = State.Notifications[i]
            listEntry(notifBox, "• " .. n.text)
        end
    end
end
refreshNotifBox()
actionButton(extrasPage, "Clear Notifications", function()
    State.Notifications = {}
    refreshNotifBox()
end)
RunService.Heartbeat:Connect(function()
    if extrasPage.Visible then
        refreshNotifBox()
    end
end)

-- AI ASSISTANT
local aiPage = Pages["AI ASSISTANT"]
sectionHeader(aiPage, "FEATURE EXPLANATIONS")
local aiBox = listBox(aiPage, 150)
listEntry(aiBox, "• Ask about any feature name.")
listEntry(aiBox, "• Try: ESP, Training, Crosshair, Theme, Coin, Key, Icon")

local aiInputFrame = new("Frame", {
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundColor3 = Theme.Background,
    BackgroundTransparency = 0.2,
    BorderSizePixel = 0,
    ZIndex = 5,
})
aiInputFrame.Parent = aiPage
corner(aiInputFrame, 8)
stroke(aiInputFrame, Theme.Accent, 1)

local aiInput = new("TextBox", {
    Size = UDim2.new(1, -12, 1, 0),
    Position = UDim2.new(0, 8, 0, 0),
    BackgroundTransparency = 1,
    PlaceholderText = "Ask about a feature...",
    TextColor3 = Theme.Text,
    PlaceholderColor3 = Theme.SubText,
    Font = Enum.Font.Gotham,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
    ClearTextOnFocus = false,
    ZIndex = 6,
})
aiInput.Parent = aiInputFrame

local function aiRespond(query)
    local q = string.lower(query)
    if string.find(q, "esp") then
        return "ESP creates billboard labels and Highlights on player characters and world objects. Toggle in VISUALS. Client-side rendering only."
    elseif string.find(q, "train") then
        return "Training modules are UI toggles for practice sessions."
    elseif string.find(q, "crosshair") then
        return "Custom Crosshair is a ScreenGui overlay. Toggle in COMBAT. Styles: Dot, Cross, Circle, Chevron."
    elseif string.find(q, "theme") then
        return "Themes are in SETTINGS: Crimson Night, Blood Moon, Cyber Purple, Arctic Blue, Emerald Shadow."
    elseif string.find(q, "coin") then
        return "Coin ESP highlights parts with 'coin' in the name. Auto Collect uses ProximityPrompts only and triggers when coins spawn."
    elseif string.find(q, "key") then
        return "Key System supports both a custom key and Keyless Mode. Toggle key default is RightShift, changeable in SETTINGS."
    elseif string.find(q, "perform") then
        return "Performance shows live FPS, Ping, Memory, Session timer, and a real-time graph."
    elseif string.find(q, "notif") then
        return "Notifications appear as toasts and are logged in the EXTRAS Notification Center."
    elseif string.find(q, "fog") then
        return "Fog Removal adjusts Lighting.FogStart/FogEnd. Toggle in VISUALS."
    elseif string.find(q, "icon") then
        return "The floating circular icon is draggable and toggles the hub. It clamps to screen bounds."
    end
    return "I'm not sure about that. Try: ESP, Training, Crosshair, Theme, Coin, Key, Fog, Server, Icon."
end

actionButton(aiPage, "Ask AI Assistant", function()
    local q = aiInput.Text
    if q == "" then q = "help" end
    listEntry(aiBox, "You: " .. q)
    listEntry(aiBox, "AI: " .. aiRespond(q))
    aiInput.Text = ""
end)

-- PERFORMANCE
local perfPage = Pages["PERFORMANCE"]
sectionHeader(perfPage, "PERFORMANCE MONITOR")
local _, fpsVal = infoPanel(perfPage, "FPS (avg)", "0")
local _, pingVal = infoPanel(perfPage, "Ping (ms)", "0")
local _, sessVal2 = infoPanel(perfPage, "Session Time", "00:00:00")
local _, memVal = infoPanel(perfPage, "Memory (MB)", "0")

local graphFrame = new("Frame", {
    Size = UDim2.new(1, 0, 0, 80),
    BackgroundColor3 = Theme.Background,
    BackgroundTransparency = 0.2,
    BorderSizePixel = 0,
    ZIndex = 5,
})
graphFrame.Parent = perfPage
corner(graphFrame, 8)
stroke(graphFrame, Theme.Border, 1)

local graphBars = {}
local NUM_BARS = 30
for i = 1, NUM_BARS do
    local bar = new("Frame", {
        Size = UDim2.new(0, 8, 0, 0),
        Position = UDim2.new(0, (i - 1) * 18 + 6, 1, 0),
        AnchorPoint = Vector2.new(0, 1),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        ZIndex = 6,
    })
    bar.Parent = graphFrame
    table.insert(graphBars, bar)
end

local frameCount = 0
local lastTime = os.clock()
RunService.RenderStepped:Connect(function()
    frameCount = frameCount + 1
end)

RunService.Heartbeat:Connect(function()
    local now = os.clock()
    if now - lastTime >= 0.5 then
        local fps = math.floor(frameCount / (now - lastTime))
        frameCount = 0
        lastTime = now
        if perfPage.Visible then
            fpsVal.Text = tostring(fps)
            local ping = 0
            pcall(function()
                ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
            end)
            pingVal.Text = tostring(ping)
            sessVal2.Text = formatTime(now - State.SessionStart)
            local mem = 0
            pcall(function()
                mem = math.floor(Stats:GetTotalMemoryUsageMb())
            end)
            memVal.Text = tostring(mem)
            table.insert(State.PerfHistory, fps)
            if #State.PerfHistory > NUM_BARS then
                table.remove(State.PerfHistory, 1)
            end
            local maxFPS = 60
            for i, bar in ipairs(graphBars) do
                local val = State.PerfHistory[i] or 0
                local h = math.clamp(val / maxFPS, 0, 1) * 60
                bar.Size = UDim2.new(0, 8, 0, h)
                bar.BackgroundColor3 = val > 45 and Color3.fromRGB(0, 220, 100)
                    or val > 25 and Color3.fromRGB(255, 200, 0)
                    or Color3.fromRGB(220, 20, 60)
            end
        end
    end
end)

-- SETTINGS
local settingsPage = Pages["SETTINGS"]
sectionHeader(settingsPage, "THEMES")
local themeNames = { "Crimson Night", "Blood Moon", "Cyber Purple", "Arctic Blue", "Emerald Shadow" }
local themeKeys = { "CrimsonNight", "BloodMoon", "CyberPurple", "ArcticBlue", "EmeraldShadow" }

local function applyTheme(key)
    State.ThemeName = key
    local t = Themes[key]
    tween(MainFrame, 0.3, { BackgroundColor3 = t.Background })
    tween(TitleBar, 0.3, { BackgroundColor3 = t.Panel })
    tween(Sidebar, 0.3, { BackgroundColor3 = t.Panel })
    tween(ContentArea, 0.3, { BackgroundColor3 = t.Glass })
    tween(TitleLabel, 0.3, { TextColor3 = t.Accent })
    tween(CreatorLabel, 0.3, { TextColor3 = t.SubText })
    for _, obj in pairs(State.ESPObjects) do
        if obj._highlight then
            obj._highlight.FillColor = t.Accent
            obj._highlight.OutlineColor = t.Accent
        end
    end
    if State.Toggles.crosshair then
        buildCrosshair(crosshairStyles[crossState])
    end
    tween(IconButton, 0.25, { BackgroundColor3 = t.Accent })
    tween(IconGlow, 0.25, { ImageColor3 = t.Accent })
end

for i, tName in ipairs(themeNames) do
    actionButton(settingsPage, "Theme: " .. tName, function()
        applyTheme(themeKeys[i])
        addNotification("Theme: " .. tName)
    end)
end

sectionHeader(settingsPage, "UI OPTIONS")
toggleRow(settingsPage, "animations", "Animations", State.Animations, function(on)
    State.Animations = on
end)

local transFrame = new("Frame", {
    Size = UDim2.new(1, 0, 0, 42),
    BackgroundColor3 = Theme.Panel,
    BackgroundTransparency = 0.15,
    BorderSizePixel = 0,
    ZIndex = 5,
})
transFrame.Parent = settingsPage
corner(transFrame, 8)
stroke(transFrame, Theme.Border, 1)
local transLabel = new("TextLabel", {
    Size = UDim2.new(0.5, -12, 1, 0),
    Position = UDim2.new(0, 12, 0, 0),
    BackgroundTransparency = 1,
    Text = "UI Transparency",
    TextColor3 = Theme.Text,
    Font = Enum.Font.Gotham,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 6,
})
transLabel.Parent = transFrame
local transValLabel = new("TextLabel", {
    Size = UDim2.new(0.2, 0, 1, 0),
    Position = UDim2.new(0.8, -10, 0, 0),
    BackgroundTransparency = 1,
    Text = string.format("%d%%", math.floor(State.Transparency * 100)),
    TextColor3 = Theme.Accent,
    Font = Enum.Font.GothamMedium,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Right,
    ZIndex = 6,
})
transValLabel.Parent = transFrame
local transSlider = new("Frame", {
    Size = UDim2.new(1, -20, 0, 4),
    Position = UDim2.new(0, 10, 1, -8),
    BackgroundColor3 = Theme.Border,
    BorderSizePixel = 0,
    ZIndex = 6,
})
transSlider.Parent = transFrame
corner(transSlider, 2)
local transFill = new("Frame", {
    Size = UDim2.new(State.Transparency, 0, 1, 0),
    BackgroundColor3 = Theme.Accent,
    BorderSizePixel = 0,
    ZIndex = 7,
})
transFill.Parent = transSlider
corner(transFill, 2)
local transBtn = new("TextButton", {
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    Text = "",
    ZIndex = 8,
})
transBtn.Parent = transSlider
transBtn.MouseButton1Click:Connect(function()
    State.Transparency = (State.Transparency + 0.1) % 1.0
    transFill.Size = UDim2.new(State.Transparency, 0, 1, 0)
    transValLabel.Text = string.format("%d%%", math.floor(State.Transparency * 100))
    tween(MainFrame, 0.2, { BackgroundTransparency = State.Transparency })
end)

sectionHeader(settingsPage, "KEYBINDS")
local keybindValue = infoPanel(settingsPage, "Toggle Hub Key", State.ToggleKey.Name)
actionButton(settingsPage, "Change Toggle Keybind", function()
    keybindValue.Text = "Press a key..."
    local conn
    conn = UserInputService.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Keyboard then
            State.ToggleKey = input.KeyCode
            keybindValue.Text = input.KeyCode.Name
            setHubVisible(not State.HubVisible)
            conn:Disconnect()
            addNotification("Toggle Keybind set to: " .. input.KeyCode.Name)
        end
    end)
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if State.ToggleKey and input.KeyCode == State.ToggleKey then
        if State.Unlocked then
            setHubVisible(not State.HubVisible)
        end
    end
end)

sectionHeader(settingsPage, "CONFIGURATION")
actionButton(settingsPage, "Save Configuration", function()
    ScreenGui:SetAttribute("ThemeName", State.ThemeName)
    ScreenGui:SetAttribute("Transparency", State.Transparency)
    ScreenGui:SetAttribute("Animations", State.Animations)
    for k, v in pairs(State.Toggles) do
        ScreenGui:SetAttribute("T_" .. k, v)
    end
    addNotification("Configuration saved.")
end)

actionButton(settingsPage, "Load Configuration", function()
    local t = ScreenGui:GetAttribute("ThemeName")
    if t and Themes[t] then applyTheme(t) end
    local tr = ScreenGui:GetAttribute("Transparency")
    if tr then
        State.Transparency = tr
        transValLabel.Text = string.format("%d%%", math.floor(tr * 100))
        transFill.Size = UDim2.new(tr, 0, 1, 0)
        tween(MainFrame, 0.2, { BackgroundTransparency = tr })
    end
    addNotification("Configuration loaded.")
end)

--=============================================================================
-- SEARCH
--=============================================================================
SearchInput:GetPropertyChangedSignal("Text"):Connect(function()
    local text = string.lower(SearchInput.Text)
    if text == "" then
        for tabName, page in pairs(Pages) do
            page.Visible = (tabName == State.ActiveTab)
        end
        return
    end
    for _, page in pairs(Pages) do page.Visible = false end
    for _, page in pairs(Pages) do
        for _, child in ipairs(page:GetChildren()) do
            if child:IsA("Frame") or child:IsA("TextLabel") or child:IsA("TextButton") then
                local label = ""
                if child:IsA("TextLabel") or child:IsA("TextButton") then
                    label = child.Text or ""
                end
                for _, sub in ipairs(child:GetChildren()) do
                    if sub:IsA("TextLabel") then
                        label = label .. " " .. (sub.Text or "")
                    end
                end
                if string.find(string.lower(label), text, 1, true) then
                    page.Visible = true
                    break
                end
            end
        end
    end
end)

--=============================================================================
-- INITIALIZE
--=============================================================================
switchTab("HOME")
applyTheme(State.ThemeName)

-- Boot animation -> Key modal -> Hub reveal
local function startHub()
    playBootAnimation(function()
        showKeyModal(function()
            MainFrame.Visible = true
            MainFrame.BackgroundTransparency = 1
            tween(MainFrame, 0.4, { BackgroundTransparency = State.Transparency })
            IconButton.Visible = true
            IconButton.Size = UDim2.new(0, 0, 0, 0)
            tween(IconButton, 0.3, { Size = UDim2.new(0, ICON_SIZE, 0, ICON_SIZE) })
            task.delay(0.5, function()
                addNotification("Welcome to NEXY MM2 HUB V3, Ivan James Espino!", 3)
            end)
            print("[NEXY_MM2_HUB_V3] FINAL build loaded. Creator: Ivan James Espino.")
        end)
    end)
end

task.defer(startHub)
