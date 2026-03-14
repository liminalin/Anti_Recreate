-- ╔══════════════════════════════════════════════════════════════╗
-- ║                  AV4 UI LIBRARY  v1.0                       ║
-- ║           Roblox UI Lib | Toggles, Sliders, etc.            ║
-- ╚══════════════════════════════════════════════════════════════╝

local AV4Lib = {}
AV4Lib.__index = AV4Lib

-- ── Services ──────────────────────────────────────────────────
local Players        = game:GetService("Players")
local TweenService   = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService     = game:GetService("RunService")
local LocalPlayer    = Players.LocalPlayer

-- ── Theme ─────────────────────────────────────────────────────
local Theme = {
    BgDeep      = Color3.fromRGB(13,  13,  18),
    BgPanel     = Color3.fromRGB(19,  19,  26),
    BgCard      = Color3.fromRGB(26,  26,  36),
    BgElement   = Color3.fromRGB(32,  32,  46),
    BgHover     = Color3.fromRGB(38,  38,  58),
    Accent      = Color3.fromRGB(124, 58,  237),
    AccentBright= Color3.fromRGB(155, 92,  246),
    AccentCyan  = Color3.fromRGB(34,  211, 238),
    TextPrimary = Color3.fromRGB(232, 232, 240),
    TextSecond  = Color3.fromRGB(120, 120, 160),
    TextDim     = Color3.fromRGB(68,  68,  90),
    Border      = Color3.fromRGB(40,  40,  55),
    White       = Color3.fromRGB(255, 255, 255),
    Red         = Color3.fromRGB(255, 95,  87),
    Yellow      = Color3.fromRGB(255, 189, 46),
    Green       = Color3.fromRGB(40,  200, 64),
}

local TweenInfo_Fast  = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TweenInfo_Med   = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

-- ── Utility ───────────────────────────────────────────────────
local function Tween(obj, props, ti)
    TweenService:Create(obj, ti or TweenInfo_Fast, props):Play()
end

local function MakeInstance(class, props, parent)
    local inst = Instance.new(class)
    for k, v in pairs(props) do
        inst[k] = v
    end
    if parent then inst.Parent = parent end
    return inst
end

local function MakeCorner(radius, parent)
    return MakeInstance("UICorner", {CornerRadius = UDim.new(0, radius)}, parent)
end

local function MakePadding(t, b, l, r, parent)
    return MakeInstance("UIPadding", {
        PaddingTop    = UDim.new(0, t),
        PaddingBottom = UDim.new(0, b),
        PaddingLeft   = UDim.new(0, l),
        PaddingRight  = UDim.new(0, r),
    }, parent)
end

local function MakeStroke(color, thickness, parent)
    return MakeInstance("UIStroke", {
        Color     = color or Theme.Border,
        Thickness = thickness or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, parent)
end

-- ── Notification ──────────────────────────────────────────────
local function ShowNotif(gui, title, message, duration)
    duration = duration or 3

    local Screen = gui:FindFirstChildOfClass("ScreenGui") or gui
    local NotifHolder = Screen:FindFirstChild("__AV4Notifs") or MakeInstance("Frame", {
        Name = "__AV4Notifs",
        Size = UDim2.new(0, 240, 1, 0),
        Position = UDim2.new(1, -250, 0, 0),
        BackgroundTransparency = 1,
        ZIndex = 999,
    }, Screen)
    MakeInstance("UIListLayout", {
        SortOrder       = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        Padding         = UDim.new(0, 6),
    }, NotifHolder)

    local box = MakeInstance("Frame", {
        Size             = UDim2.new(1, 0, 0, 0),
        AutomaticSize    = Enum.AutomaticSize.Y,
        BackgroundColor3 = Theme.BgCard,
        BorderSizePixel  = 0,
        ClipsDescendants = true,
        ZIndex           = 999,
    }, NotifHolder)
    MakeCorner(6, box)
    MakeStroke(Theme.Accent, 1, box)
    MakePadding(8, 8, 10, 10, box)

    local layout = MakeInstance("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding   = UDim.new(0, 2),
    }, box)

    MakeInstance("TextLabel", {
        Text             = title,
        TextColor3       = Theme.AccentBright,
        TextSize         = 11,
        Font             = Enum.Font.GothamBold,
        AutomaticSize    = Enum.AutomaticSize.Y,
        Size             = UDim2.new(1, 0, 0, 0),
        BackgroundTransparency = 1,
        TextXAlignment   = Enum.TextXAlignment.Left,
        ZIndex           = 999,
        LayoutOrder      = 0,
    }, box)

    if message and message ~= "" then
        MakeInstance("TextLabel", {
            Text             = message,
            TextColor3       = Theme.TextSecond,
            TextSize         = 10,
            Font             = Enum.Font.Gotham,
            AutomaticSize    = Enum.AutomaticSize.Y,
            Size             = UDim2.new(1, 0, 0, 0),
            BackgroundTransparency = 1,
            TextXAlignment   = Enum.TextXAlignment.Left,
            ZIndex           = 999,
            LayoutOrder      = 1,
        }, box)
    end

    -- accent bar
    MakeInstance("Frame", {
        Size             = UDim2.new(0, 3, 1, 0),
        Position         = UDim2.new(0, 0, 0, 0),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel  = 0,
        ZIndex           = 1000,
    }, box)

    task.delay(duration, function()
        Tween(box, {BackgroundTransparency = 1}, TweenInfo_Med)
        task.delay(0.3, function() box:Destroy() end)
    end)
end

-- ═══════════════════════════════════════════════════════════════
-- WINDOW
-- ═══════════════════════════════════════════════════════════════
function AV4Lib:CreateWindow(config)
    config = config or {}
    local Title       = config.Title       or "AV4 UNI"
    local Subtitle     = config.Subtitle    or "v1.0"
    local Size        = config.Size        or UDim2.new(0, 560, 0, 400)
    local Position    = config.Position    or UDim2.new(0.5, -280, 0.5, -200)
    local ToggleKey   = config.ToggleKey   or Enum.KeyCode.Insert

    local Window = {}
    Window._tabs    = {}
    Window._active  = nil

    -- ScreenGui
    local ScreenGui = MakeInstance("ScreenGui", {
        Name             = "AV4UILib",
        ResetOnSpawn     = false,
        ZIndexBehavior   = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset   = true,
    }, (RunService:IsStudio() and LocalPlayer:WaitForChild("PlayerGui") or gethui and gethui() or LocalPlayer:WaitForChild("PlayerGui")))

    -- Main frame
    local MainFrame = MakeInstance("Frame", {
        Name             = "MainFrame",
        Size             = Size,
        Position         = Position,
        BackgroundColor3 = Theme.BgPanel,
        BorderSizePixel  = 0,
        ClipsDescendants = true,
    }, ScreenGui)
    MakeCorner(10, MainFrame)
    MakeStroke(Theme.Border, 1, MainFrame)

    -- Glow
    MakeInstance("ImageLabel", {
        Size             = UDim2.new(1.4, 0, 1.4, 0),
        Position         = UDim2.new(-0.2, 0, -0.2, 0),
        BackgroundTransparency = 1,
        Image            = "rbxassetid://5028857472",
        ImageColor3      = Theme.Accent,
        ImageTransparency = 0.92,
        ZIndex           = 0,
    }, MainFrame)

    -- ── TITLE BAR ──────────────────────────────────────────────
    local TitleBar = MakeInstance("Frame", {
        Name             = "TitleBar",
        Size             = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = Theme.BgDeep,
        BorderSizePixel  = 0,
        ZIndex           = 2,
    }, MainFrame)
    MakeStroke(Theme.Border, 1, TitleBar)

    -- Logo box
    local LogoBox = MakeInstance("Frame", {
        Size             = UDim2.new(0, 26, 0, 26),
        Position         = UDim2.new(0, 8, 0.5, -13),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel  = 0,
    }, TitleBar)
    MakeCorner(6, LogoBox)
    MakeInstance("TextLabel", {
        Size             = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text             = "AV",
        TextColor3       = Theme.White,
        TextSize         = 11,
        Font             = Enum.Font.GothamBold,
    }, LogoBox)

    MakeInstance("TextLabel", {
        Size             = UDim2.new(0, 120, 1, 0),
        Position         = UDim2.new(0, 40, 0, 0),
        BackgroundTransparency = 1,
        Text             = Title,
        TextColor3       = Theme.TextPrimary,
        TextSize         = 13,
        Font             = Enum.Font.GothamBold,
        TextXAlignment   = Enum.TextXAlignment.Left,
    }, TitleBar)

    MakeInstance("TextLabel", {
        Size             = UDim2.new(0, 60, 1, 0),
        Position         = UDim2.new(0, 150, 0, 0),
        BackgroundTransparency = 1,
        Text             = Subtitle,
        TextColor3       = Theme.AccentBright,
        TextSize         = 10,
        Font             = Enum.Font.GothamMedium,
        TextXAlignment   = Enum.TextXAlignment.Left,
        TextTransparency = 0.3,
    }, TitleBar)

    -- Window controls
    local function MakeCtrl(color, xOff, action)
        local btn = MakeInstance("TextButton", {
            Size             = UDim2.new(0, 12, 0, 12),
            Position         = UDim2.new(1, xOff, 0.5, -6),
            BackgroundColor3 = color,
            BorderSizePixel  = 0,
            Text             = "",
            ZIndex           = 3,
        }, TitleBar)
        MakeCorner(6, btn)
        btn.MouseButton1Click:Connect(action)
        btn.MouseEnter:Connect(function() Tween(btn, {BackgroundTransparency = 0.3}) end)
        btn.MouseLeave:Connect(function() Tween(btn, {BackgroundTransparency = 0}) end)
        return btn
    end
    MakeCtrl(Theme.Red,    -14, function() ScreenGui:Destroy() end)
    MakeCtrl(Theme.Yellow, -30, function()
        Tween(MainFrame, {Size = UDim2.new(0, MainFrame.AbsoluteSize.X, 0, 36)}, TweenInfo_Med)
    end)
    MakeCtrl(Theme.Green,  -46, function() end)

    -- Dragging
    local dragging, dragStart, startPos
    TitleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging  = true
            dragStart = input.Position
            startPos  = MainFrame.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            MainFrame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)

    -- Toggle key
    UserInputService.InputBegan:Connect(function(input, gp)
        if not gp and input.KeyCode == ToggleKey then
            MainFrame.Visible = not MainFrame.Visible
        end
    end)

    -- ── SIDEBAR ────────────────────────────────────────────────
    local Sidebar = MakeInstance("Frame", {
        Name             = "Sidebar",
        Size             = UDim2.new(0, 130, 1, -36),
        Position         = UDim2.new(0, 0, 0, 36),
        BackgroundColor3 = Theme.BgDeep,
        BorderSizePixel  = 0,
    }, MainFrame)
    MakeStroke(Theme.Border, 1, Sidebar)

    local SidebarLayout = MakeInstance("UIListLayout", {
        SortOrder       = Enum.SortOrder.LayoutOrder,
        Padding         = UDim.new(0, 2),
    }, Sidebar)
    MakePadding(8, 8, 0, 0, Sidebar)

    -- Watermark
    local Watermark = MakeInstance("TextLabel", {
        Size             = UDim2.new(1, 0, 0, 18),
        Position         = UDim2.new(0, 0, 1, -22),
        BackgroundTransparency = 1,
        Text             = "gg.antiv2",
        TextColor3       = Theme.AccentBright,
        TextSize         = 9,
        Font             = Enum.Font.Code,
        TextTransparency = 0.5,
        TextXAlignment   = Enum.TextXAlignment.Center,
    }, Sidebar)

    -- ── CONTENT AREA ───────────────────────────────────────────
    local ContentArea = MakeInstance("ScrollingFrame", {
        Name             = "ContentArea",
        Size             = UDim2.new(1, -130, 1, -36),
        Position         = UDim2.new(0, 130, 0, 36),
        BackgroundTransparency = 1,
        BorderSizePixel  = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.BgElement,
        CanvasSize       = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, MainFrame)
    MakePadding(8, 8, 8, 8, ContentArea)
    local ContentLayout = MakeInstance("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding   = UDim.new(0, 8),
    }, ContentArea)

    -- ── ADD TAB ────────────────────────────────────────────────
    function Window:AddTab(tabName, icon)
        local Tab = {}
        Tab._sections = {}
        Tab._name     = tabName

        -- Sidebar button
        local SideBtn = MakeInstance("TextButton", {
            Size             = UDim2.new(1, 0, 0, 30),
            BackgroundTransparency = 1,
            BorderSizePixel  = 0,
            Text             = "",
            LayoutOrder      = #Window._tabs + 1,
        }, Sidebar)

        local Indicator = MakeInstance("Frame", {
            Size             = UDim2.new(0, 2, 0, 18),
            Position         = UDim2.new(0, 0, 0.5, -9),
            BackgroundColor3 = Theme.Accent,
            BorderSizePixel  = 0,
            Visible          = false,
        }, SideBtn)
        MakeCorner(2, Indicator)

        local BtnIcon = MakeInstance("TextLabel", {
            Size             = UDim2.new(0, 14, 1, 0),
            Position         = UDim2.new(0, 10, 0, 0),
            BackgroundTransparency = 1,
            Text             = icon or "✦",
            TextColor3       = Theme.TextSecond,
            TextSize         = 13,
            Font             = Enum.Font.Gotham,
        }, SideBtn)

        local BtnLabel = MakeInstance("TextLabel", {
            Size             = UDim2.new(1, -30, 1, 0),
            Position         = UDim2.new(0, 28, 0, 0),
            BackgroundTransparency = 1,
            Text             = tabName,
            TextColor3       = Theme.TextSecond,
            TextSize         = 12,
            Font             = Enum.Font.GothamSemibold,
            TextXAlignment   = Enum.TextXAlignment.Left,
        }, SideBtn)

        -- Content holder for this tab
        local TabContent = MakeInstance("Frame", {
            Name             = tabName .. "Content",
            Size             = UDim2.new(1, 0, 0, 0),
            AutomaticSize    = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            BorderSizePixel  = 0,
            Visible          = false,
        }, ContentArea)
        MakeInstance("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding   = UDim.new(0, 8),
        }, TabContent)

        local function SelectTab()
            -- Deselect all
            for _, t in pairs(Window._tabs) do
                Tween(t._sideBtn.Label, {TextColor3 = Theme.TextSecond})
                Tween(t._sideBtn.Icon,  {TextColor3 = Theme.TextSecond})
                t._sideBtn.Indicator.Visible = false
                t._content.Visible = false
            end
            -- Select this
            Tween(BtnLabel, {TextColor3 = Theme.AccentBright})
            Tween(BtnIcon,  {TextColor3 = Theme.AccentBright})
            Indicator.Visible  = true
            TabContent.Visible = true
            Window._active = Tab
        end

        SideBtn.MouseButton1Click:Connect(SelectTab)
        SideBtn.MouseEnter:Connect(function()
            if Window._active ~= Tab then
                Tween(BtnLabel, {TextColor3 = Theme.TextPrimary})
            end
        end)
        SideBtn.MouseLeave:Connect(function()
            if Window._active ~= Tab then
                Tween(BtnLabel, {TextColor3 = Theme.TextSecond})
            end
        end)

        Tab._sideBtn = { Btn = SideBtn, Label = BtnLabel, Icon = BtnIcon, Indicator = Indicator }
        Tab._content = TabContent
        Tab._select  = SelectTab

        table.insert(Window._tabs, Tab)
        if #Window._tabs == 1 then SelectTab() end

        -- ── ADD SECTION ──────────────────────────────────────────
        function Tab:AddSection(sectionName)
            local Section = {}

            local SectionFrame = MakeInstance("Frame", {
                Size             = UDim2.new(1, 0, 0, 0),
                AutomaticSize    = Enum.AutomaticSize.Y,
                BackgroundColor3 = Theme.BgCard,
                BorderSizePixel  = 0,
                LayoutOrder      = #Tab._sections + 1,
            }, TabContent)
            MakeCorner(8, SectionFrame)
            MakeStroke(Theme.Border, 1, SectionFrame)

            -- Header
            local Header = MakeInstance("Frame", {
                Size             = UDim2.new(1, 0, 0, 26),
                BackgroundColor3 = Color3.fromRGB(0, 0, 0),
                BackgroundTransparency = 0.7,
                BorderSizePixel  = 0,
            }, SectionFrame)
            MakeInstance("UICorner", {CornerRadius = UDim.new(0, 8)}, Header)
            MakePadding(0, 0, 12, 12, Header)
            MakeInstance("TextLabel", {
                Size             = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1,
                Text             = sectionName:upper(),
                TextColor3       = Theme.TextSecond,
                TextSize         = 10,
                Font             = Enum.Font.GothamBold,
                TextXAlignment   = Enum.TextXAlignment.Left,
                LetterSpacing    = 2,
            }, Header)

            -- Divider below header
            MakeInstance("Frame", {
                Size             = UDim2.new(1, 0, 0, 1),
                Position         = UDim2.new(0, 0, 0, 26),
                BackgroundColor3 = Theme.Border,
                BorderSizePixel  = 0,
            }, SectionFrame)

            -- Items holder
            local ItemHolder = MakeInstance("Frame", {
                Size             = UDim2.new(1, 0, 0, 0),
                Position         = UDim2.new(0, 0, 0, 27),
                AutomaticSize    = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                BorderSizePixel  = 0,
            }, SectionFrame)
            MakeInstance("UIListLayout", {
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding   = UDim.new(0, 0),
            }, ItemHolder)
            MakePadding(4, 4, 0, 0, ItemHolder)

            local itemCount = 0
            local function MakeRow(labelText, subText)
                itemCount += 1
                local Row = MakeInstance("Frame", {
                    Size             = UDim2.new(1, 0, 0, subText and 38 or 32),
                    BackgroundTransparency = 1,
                    BorderSizePixel  = 0,
                    LayoutOrder      = itemCount,
                }, ItemHolder)
                MakePadding(0, 0, 12, 12, Row)

                -- hover bg
                local HoverBg = MakeInstance("Frame", {
                    Size             = UDim2.new(1, 0, 1, 0),
                    BackgroundColor3 = Theme.White,
                    BackgroundTransparency = 1,
                    BorderSizePixel  = 0,
                    ZIndex           = 0,
                }, Row)
                MakeCorner(4, HoverBg)

                -- Divider
                if itemCount > 1 then
                    MakeInstance("Frame", {
                        Size             = UDim2.new(1, -24, 0, 1),
                        Position         = UDim2.new(0, 12, 0, 0),
                        BackgroundColor3 = Theme.Border,
                        BorderSizePixel  = 0,
                        ZIndex           = 0,
                    }, Row)
                end

                MakeInstance("TextLabel", {
                    Size             = UDim2.new(0.6, 0, 0, 16),
                    Position         = UDim2.new(0, 0, 0.5, -8),
                    BackgroundTransparency = 1,
                    Text             = labelText,
                    TextColor3       = Theme.TextPrimary,
                    TextSize         = 12,
                    Font             = Enum.Font.GothamMedium,
                    TextXAlignment   = Enum.TextXAlignment.Left,
                }, Row)

                if subText then
                    MakeInstance("TextLabel", {
                        Size             = UDim2.new(0.6, 0, 0, 12),
                        Position         = UDim2.new(0, 0, 0.5, 4),
                        BackgroundTransparency = 1,
                        Text             = subText,
                        TextColor3       = Theme.TextSecond,
                        TextSize         = 9,
                        Font             = Enum.Font.Gotham,
                        TextXAlignment   = Enum.TextXAlignment.Left,
                    }, Row)
                end

                Row.MouseEnter:Connect(function() Tween(HoverBg, {BackgroundTransparency = 0.97}) end)
                Row.MouseLeave:Connect(function() Tween(HoverBg, {BackgroundTransparency = 1}) end)

                return Row
            end

            -- ─────────────────────────────────────────────────────
            -- TOGGLE
            -- ─────────────────────────────────────────────────────
            function Section:AddToggle(config)
                config = config or {}
                local Label    = config.Label    or "Toggle"
                local Default  = config.Default  or false
                local Callback = config.Callback or function() end
                local SubText  = config.SubText

                local Row = MakeRow(Label, SubText)
                local state = Default

                local Track = MakeInstance("Frame", {
                    Size             = UDim2.new(0, 34, 0, 18),
                    Position         = UDim2.new(1, -34, 0.5, -9),
                    BackgroundColor3 = state and Theme.Accent or Theme.BgElement,
                    BorderSizePixel  = 0,
                }, Row)
                MakeCorner(9, Track)
                MakeStroke(state and Theme.Accent or Theme.Border, 1, Track)

                local Knob = MakeInstance("Frame", {
                    Size             = UDim2.new(0, 12, 0, 12),
                    Position         = state and UDim2.new(0, 20, 0.5, -6) or UDim2.new(0, 2, 0.5, -6),
                    BackgroundColor3 = Theme.White,
                    BorderSizePixel  = 0,
                }, Track)
                MakeCorner(6, Knob)

                local Btn = MakeInstance("TextButton", {
                    Size             = UDim2.new(1, 0, 1, 0),
                    BackgroundTransparency = 1,
                    Text             = "",
                    ZIndex           = 5,
                }, Row)

                Btn.MouseButton1Click:Connect(function()
                    state = not state
                    if state then
                        Tween(Track, {BackgroundColor3 = Theme.Accent})
                        Tween(Knob,  {Position = UDim2.new(0, 20, 0.5, -6)})
                        Track:FindFirstChildOfClass("UIStroke").Color = Theme.Accent
                    else
                        Tween(Track, {BackgroundColor3 = Theme.BgElement})
                        Tween(Knob,  {Position = UDim2.new(0, 2, 0.5, -6)})
                        Track:FindFirstChildOfClass("UIStroke").Color = Theme.Border
                    end
                    Callback(state)
                    ShowNotif(ScreenGui, Label, state and "Enabled" or "Disabled")
                end)

                local Toggle = {}
                function Toggle:Set(v)
                    state = v
                    Btn.MouseButton1Click:Fire()
                end
                function Toggle:Get() return state end
                return Toggle
            end

            -- ─────────────────────────────────────────────────────
            -- SLIDER
            -- ─────────────────────────────────────────────────────
            function Section:AddSlider(config)
                config = config or {}
                local Label    = config.Label    or "Slider"
                local Min      = config.Min      or 0
                local Max      = config.Max      or 100
                local Default  = config.Default  or Min
                local Dec      = config.Decimals or 0
                local Callback = config.Callback or function() end

                itemCount += 1
                local Row = MakeInstance("Frame", {
                    Size             = UDim2.new(1, 0, 0, 44),
                    BackgroundTransparency = 1,
                    BorderSizePixel  = 0,
                    LayoutOrder      = itemCount,
                }, ItemHolder)
                MakePadding(4, 4, 12, 12, Row)

                local HoverBg = MakeInstance("Frame", {
                    Size             = UDim2.new(1, 0, 1, 0),
                    BackgroundColor3 = Theme.White,
                    BackgroundTransparency = 1,
                    BorderSizePixel  = 0,
                }, Row)
                MakeCorner(4, HoverBg)
                Row.MouseEnter:Connect(function() Tween(HoverBg, {BackgroundTransparency = 0.97}) end)
                Row.MouseLeave:Connect(function() Tween(HoverBg, {BackgroundTransparency = 1}) end)

                MakeInstance("TextLabel", {
                    Size             = UDim2.new(0.65, 0, 0, 16),
                    BackgroundTransparency = 1,
                    Text             = Label,
                    TextColor3       = Theme.TextPrimary,
                    TextSize         = 12,
                    Font             = Enum.Font.GothamMedium,
                    TextXAlignment   = Enum.TextXAlignment.Left,
                }, Row)

                local ValLabel = MakeInstance("TextLabel", {
                    Size             = UDim2.new(0.35, 0, 0, 16),
                    Position         = UDim2.new(0.65, 0, 0, 0),
                    BackgroundColor3 = Theme.BgElement,
                    BackgroundTransparency = 0,
                    Text             = tostring(Default),
                    TextColor3       = Theme.AccentBright,
                    TextSize         = 10,
                    Font             = Enum.Font.Code,
                    TextXAlignment   = Enum.TextXAlignment.Right,
                }, Row)
                MakeCorner(3, ValLabel)
                MakePadding(0, 0, 0, 4, ValLabel)

                -- Track
                local TrackBg = MakeInstance("Frame", {
                    Size             = UDim2.new(1, 0, 0, 4),
                    Position         = UDim2.new(0, 0, 1, -10),
                    BackgroundColor3 = Theme.BgElement,
                    BorderSizePixel  = 0,
                }, Row)
                MakeCorner(2, TrackBg)

                local pct = (Default - Min) / (Max - Min)
                local Fill = MakeInstance("Frame", {
                    Size             = UDim2.new(pct, 0, 1, 0),
                    BackgroundColor3 = Theme.Accent,
                    BorderSizePixel  = 0,
                }, TrackBg)
                MakeCorner(2, Fill)

                local Thumb = MakeInstance("Frame", {
                    Size             = UDim2.new(0, 12, 0, 12),
                    Position         = UDim2.new(pct, -6, 0.5, -6),
                    BackgroundColor3 = Theme.White,
                    BorderSizePixel  = 0,
                    ZIndex           = 3,
                }, TrackBg)
                MakeCorner(6, Thumb)
                MakeStroke(Theme.Accent, 2, Thumb)

                local Btn = MakeInstance("TextButton", {
                    Size             = UDim2.new(1, 0, 1, 0),
                    Position         = UDim2.new(0, 0, 0, 0),
                    BackgroundTransparency = 1,
                    Text             = "",
                    ZIndex           = 5,
                }, TrackBg)

                local draggingSlider = false
                local function UpdateSlider(x)
                    local abs = TrackBg.AbsoluteSize.X
                    local pos = TrackBg.AbsolutePosition.X
                    local p = math.clamp((x - pos) / abs, 0, 1)
                    local val = Min + p * (Max - Min)
                    val = Dec > 0 and tonumber(string.format("%." .. Dec .. "f", val)) or math.round(val)
                    Fill.Size  = UDim2.new(p, 0, 1, 0)
                    Thumb.Position = UDim2.new(p, -6, 0.5, -6)
                    ValLabel.Text  = tostring(val)
                    Callback(val)
                end

                Btn.MouseButton1Down:Connect(function()
                    draggingSlider = true
                    UpdateSlider(UserInputService:GetMouseLocation().X)
                end)
                UserInputService.InputChanged:Connect(function(inp)
                    if draggingSlider and inp.UserInputType == Enum.UserInputType.MouseMovement then
                        UpdateSlider(inp.Position.X)
                    end
                end)
                UserInputService.InputEnded:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 then
                        draggingSlider = false
                    end
                end)

                local Slider = {}
                function Slider:Set(v)
                    local p = math.clamp((v - Min) / (Max - Min), 0, 1)
                    Fill.Size  = UDim2.new(p, 0, 1, 0)
                    Thumb.Position = UDim2.new(p, -6, 0.5, -6)
                    ValLabel.Text  = tostring(v)
                    Callback(v)
                end
                return Slider
            end

            -- ─────────────────────────────────────────────────────
            -- DROPDOWN
            -- ─────────────────────────────────────────────────────
            function Section:AddDropdown(config)
                config = config or {}
                local Label    = config.Label    or "Dropdown"
                local Options  = config.Options  or {"Option 1", "Option 2"}
                local Default  = config.Default  or Options[1]
                local Callback = config.Callback or function() end

                local Row = MakeRow(Label)
                local selected = Default
                local open = false

                local Btn = MakeInstance("TextButton", {
                    Size             = UDim2.new(0, 130, 0, 24),
                    Position         = UDim2.new(1, -130, 0.5, -12),
                    BackgroundColor3 = Theme.BgElement,
                    BorderSizePixel  = 0,
                    Text             = "",
                    ZIndex           = 10,
                }, Row)
                MakeCorner(5, Btn)
                MakeStroke(Theme.Border, 1, Btn)

                local BtnLabel = MakeInstance("TextLabel", {
                    Size             = UDim2.new(1, -20, 1, 0),
                    Position         = UDim2.new(0, 8, 0, 0),
                    BackgroundTransparency = 1,
                    Text             = Default,
                    TextColor3       = Theme.TextPrimary,
                    TextSize         = 11,
                    Font             = Enum.Font.GothamMedium,
                    TextXAlignment   = Enum.TextXAlignment.Left,
                }, Btn)

                local Arrow = MakeInstance("TextLabel", {
                    Size             = UDim2.new(0, 16, 1, 0),
                    Position         = UDim2.new(1, -18, 0, 0),
                    BackgroundTransparency = 1,
                    Text             = "▼",
                    TextColor3       = Theme.TextSecond,
                    TextSize         = 8,
                }, Btn)

                -- List
                local ListFrame = MakeInstance("Frame", {
                    Size             = UDim2.new(0, 130, 0, 0),
                    Position         = UDim2.new(1, -130, 0, 24),
                    BackgroundColor3 = Theme.BgElement,
                    BorderSizePixel  = 0,
                    ClipsDescendants = true,
                    ZIndex           = 20,
                    Visible          = false,
                }, Row)
                MakeCorner(5, ListFrame)
                MakeStroke(Theme.Accent, 1, ListFrame)

                local ListLayout = MakeInstance("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder}, ListFrame)

                local function BuildOptions()
                    for _, child in pairs(ListFrame:GetChildren()) do
                        if child:IsA("TextButton") then child:Destroy() end
                    end
                    for _, opt in ipairs(Options) do
                        local OptBtn = MakeInstance("TextButton", {
                            Size             = UDim2.new(1, 0, 0, 24),
                            BackgroundTransparency = opt == selected and 0.8 or 1,
                            BackgroundColor3 = opt == selected and Theme.Accent or Theme.White,
                            BorderSizePixel  = 0,
                            Text             = opt,
                            TextColor3       = opt == selected and Theme.AccentBright or Theme.TextSecond,
                            TextSize         = 11,
                            Font             = Enum.Font.GothamMedium,
                            ZIndex           = 21,
                        }, ListFrame)
                        MakePadding(0, 0, 8, 8, OptBtn)
                        OptBtn.TextXAlignment = Enum.TextXAlignment.Left

                        OptBtn.MouseEnter:Connect(function()
                            if opt ~= selected then Tween(OptBtn, {TextColor3 = Theme.TextPrimary}) end
                        end)
                        OptBtn.MouseLeave:Connect(function()
                            if opt ~= selected then Tween(OptBtn, {TextColor3 = Theme.TextSecond}) end
                        end)
                        OptBtn.MouseButton1Click:Connect(function()
                            selected = opt
                            BtnLabel.Text = opt
                            open = false
                            ListFrame.Visible = false
                            Tween(Arrow, {Rotation = 0})
                            BuildOptions()
                            Callback(opt)
                        end)
                    end
                    local totalH = #Options * 24
                    ListFrame.Size = UDim2.new(0, 130, 0, open and totalH or 0)
                end

                BuildOptions()

                Btn.MouseButton1Click:Connect(function()
                    open = not open
                    ListFrame.Visible = open
                    local totalH = #Options * 24
                    Tween(ListFrame, {Size = UDim2.new(0, 130, 0, open and totalH or 0)}, TweenInfo_Med)
                    Tween(Arrow, {Rotation = open and 180 or 0})
                    if open then
                        Tween(Btn, {BackgroundColor3 = Theme.BgHover})
                        Btn:FindFirstChildOfClass("UIStroke").Color = Theme.Accent
                    else
                        Tween(Btn, {BackgroundColor3 = Theme.BgElement})
                        Btn:FindFirstChildOfClass("UIStroke").Color = Theme.Border
                    end
                end)

                local Dropdown = {}
                function Dropdown:Set(v) selected = v; BtnLabel.Text = v; BuildOptions(); Callback(v) end
                function Dropdown:Get() return selected end
                function Dropdown:Refresh(newOpts) Options = newOpts; BuildOptions() end
                return Dropdown
            end

            -- ─────────────────────────────────────────────────────
            -- BUTTON
            -- ─────────────────────────────────────────────────────
            function Section:AddButton(config)
                config = config or {}
                local Label    = config.Label    or "Button"
                local Callback = config.Callback or function() end
                local Style    = config.Style    or "Default" -- "Default" | "Accent"

                itemCount += 1
                local Row = MakeInstance("Frame", {
                    Size             = UDim2.new(1, 0, 0, 34),
                    BackgroundTransparency = 1,
                    BorderSizePixel  = 0,
                    LayoutOrder      = itemCount,
                }, ItemHolder)
                MakePadding(4, 4, 12, 12, Row)

                local Btn = MakeInstance("TextButton", {
                    Size             = UDim2.new(1, 0, 1, 0),
                    BackgroundColor3 = Style == "Accent" and Theme.Accent or Theme.BgElement,
                    BorderSizePixel  = 0,
                    Text             = Label,
                    TextColor3       = Theme.TextPrimary,
                    TextSize         = 12,
                    Font             = Enum.Font.GothamSemibold,
                }, Row)
                MakeCorner(6, Btn)
                MakeStroke(Style == "Accent" and Theme.Accent or Theme.Border, 1, Btn)

                Btn.MouseEnter:Connect(function()
                    Tween(Btn, {BackgroundColor3 = Style == "Accent" and Theme.AccentBright or Theme.BgHover})
                    Tween(Btn:FindFirstChildOfClass("UIStroke"), {Color = Theme.Accent})
                end)
                Btn.MouseLeave:Connect(function()
                    Tween(Btn, {BackgroundColor3 = Style == "Accent" and Theme.Accent or Theme.BgElement})
                    Tween(Btn:FindFirstChildOfClass("UIStroke"), {Color = Style == "Accent" and Theme.Accent or Theme.Border})
                end)
                Btn.MouseButton1Click:Connect(function()
                    Tween(Btn, {Size = UDim2.new(0.97, 0, 0.9, 0)})
                    task.delay(0.1, function() Tween(Btn, {Size = UDim2.new(1, 0, 1, 0)}) end)
                    Callback()
                end)
            end

            -- ─────────────────────────────────────────────────────
            -- COLOR PICKER
            -- ─────────────────────────────────────────────────────
            function Section:AddColorPicker(config)
                config = config or {}
                local Label    = config.Label    or "Color"
                local Default  = config.Default  or Color3.fromRGB(124, 58, 237)
                local Callback = config.Callback or function() end

                local Row = MakeRow(Label)
                local currentColor = Default

                local Swatch = MakeInstance("TextButton", {
                    Size             = UDim2.new(0, 26, 0, 26),
                    Position         = UDim2.new(1, -26, 0.5, -13),
                    BackgroundColor3 = Default,
                    BorderSizePixel  = 0,
                    Text             = "",
                    ZIndex           = 10,
                }, Row)
                MakeCorner(5, Swatch)
                MakeStroke(Theme.Border, 2, Swatch)

                -- Mini picker popup
                local PickerOpen = false
                local PickerFrame = MakeInstance("Frame", {
                    Size             = UDim2.new(0, 180, 0, 180),
                    Position         = UDim2.new(1, -186, 1, 2),
                    BackgroundColor3 = Theme.BgCard,
                    BorderSizePixel  = 0,
                    Visible          = false,
                    ZIndex           = 50,
                }, Row)
                MakeCorner(8, PickerFrame)
                MakeStroke(Theme.Accent, 1, PickerFrame)
                MakePadding(8, 8, 8, 8, PickerFrame)

                -- SV square
                local SVSize = 120
                local SVFrame = MakeInstance("Frame", {
                    Size             = UDim2.new(0, SVSize, 0, SVSize),
                    BackgroundColor3 = Color3.fromHSV(0, 1, 1),
                    BorderSizePixel  = 0,
                    ZIndex           = 51,
                }, PickerFrame)
                MakeCorner(4, SVFrame)

                MakeInstance("UIGradient", {
                    Color            = ColorSequence.new{
                        ColorSequenceKeypoint.new(0, Color3.new(1,1,1)),
                        ColorSequenceKeypoint.new(1, Color3.new(1,1,1))
                    },
                    Transparency     = NumberSequence.new{
                        NumberSequenceKeypoint.new(0, 0),
                        NumberSequenceKeypoint.new(1, 0)
                    },
                    Rotation         = 0,
                }, SVFrame) -- white left->right

                local SatGrad = MakeInstance("Frame", {
                    Size = UDim2.new(1, 0, 1, 0),
                    BackgroundColor3 = Color3.new(0,0,0),
                    BackgroundTransparency = 0,
                    BorderSizePixel = 0,
                    ZIndex = 52,
                }, SVFrame)
                MakeCorner(4, SatGrad)
                MakeInstance("UIGradient", {
                    Transparency = NumberSequence.new{
                        NumberSequenceKeypoint.new(0, 1),
                        NumberSequenceKeypoint.new(1, 0),
                    },
                    Rotation = 90,
                }, SatGrad)

                -- HUE bar
                local HueBar = MakeInstance("Frame", {
                    Size             = UDim2.new(0, SVSize, 0, 12),
                    Position         = UDim2.new(0, 0, 0, SVSize + 8),
                    BorderSizePixel  = 0,
                    ZIndex           = 51,
                }, PickerFrame)
                MakeCorner(4, HueBar)
                MakeInstance("UIGradient", {
                    Color = ColorSequence.new{
                        ColorSequenceKeypoint.new(0,    Color3.fromHSV(0,   1, 1)),
                        ColorSequenceKeypoint.new(0.17, Color3.fromHSV(0.17,1, 1)),
                        ColorSequenceKeypoint.new(0.33, Color3.fromHSV(0.33,1, 1)),
                        ColorSequenceKeypoint.new(0.5,  Color3.fromHSV(0.5, 1, 1)),
                        ColorSequenceKeypoint.new(0.67, Color3.fromHSV(0.67,1, 1)),
                        ColorSequenceKeypoint.new(0.83, Color3.fromHSV(0.83,1, 1)),
                        ColorSequenceKeypoint.new(1,    Color3.fromHSV(1,   1, 1)),
                    },
                    Rotation = 0,
                }, HueBar)

                local HueSlider = MakeInstance("Frame", {
                    Size             = UDim2.new(0, 4, 1, 0),
                    BackgroundColor3 = Theme.White,
                    BorderSizePixel  = 0,
                    ZIndex           = 52,
                }, HueBar)
                MakeCorner(2, HueSlider)

                -- Hex label
                local HexLabel = MakeInstance("TextBox", {
                    Size             = UDim2.new(0, SVSize, 0, 22),
                    Position         = UDim2.new(0, 0, 0, SVSize + 26),
                    BackgroundColor3 = Theme.BgElement,
                    BorderSizePixel  = 0,
                    Text             = "#" .. string.format("%02X%02X%02X",
                        math.round(Default.R*255), math.round(Default.G*255), math.round(Default.B*255)),
                    TextColor3       = Theme.AccentBright,
                    TextSize         = 10,
                    Font             = Enum.Font.Code,
                    ZIndex           = 52,
                    PlaceholderText  = "#FFFFFF",
                }, PickerFrame)
                MakeCorner(4, HexLabel)

                -- SV thumb
                local SVThumb = MakeInstance("Frame", {
                    Size             = UDim2.new(0, 10, 0, 10),
                    BackgroundColor3 = Theme.White,
                    BorderSizePixel  = 0,
                    ZIndex           = 55,
                }, SVFrame)
                MakeCorner(5, SVThumb)
                MakeStroke(Theme.White, 2, SVThumb)

                local h, s, v = Color3.toHSV(Default)

                local function UpdateAll()
                    currentColor = Color3.fromHSV(h, s, v)
                    SVFrame.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
                    Swatch.BackgroundColor3  = currentColor
                    HexLabel.Text = "#" .. string.format("%02X%02X%02X",
                        math.round(currentColor.R*255),
                        math.round(currentColor.G*255),
                        math.round(currentColor.B*255))
                    Callback(currentColor)
                end

                -- SV interaction
                local draggingSV = false
                local SVBtn = MakeInstance("TextButton", {
                    Size = UDim2.new(1,0,1,0), BackgroundTransparency=1, Text="", ZIndex=60
                }, SVFrame)
                SVBtn.MouseButton1Down:Connect(function() draggingSV = true end)
                UserInputService.InputEnded:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 then draggingSV = false end
                end)
                UserInputService.InputChanged:Connect(function(inp)
                    if draggingSV and inp.UserInputType == Enum.UserInputType.MouseMovement then
                        local ap = SVFrame.AbsolutePosition
                        local as = SVFrame.AbsoluteSize
                        s = math.clamp((inp.Position.X - ap.X) / as.X, 0, 1)
                        v = 1 - math.clamp((inp.Position.Y - ap.Y) / as.Y, 0, 1)
                        SVThumb.Position = UDim2.new(s, -5, 1-v, -5)
                        UpdateAll()
                    end
                end)

                -- Hue interaction
                local draggingHue = false
                local HueBtn = MakeInstance("TextButton", {
                    Size = UDim2.new(1,0,1,0), BackgroundTransparency=1, Text="", ZIndex=60
                }, HueBar)
                HueBtn.MouseButton1Down:Connect(function() draggingHue = true end)
                UserInputService.InputEnded:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 then draggingHue = false end
                end)
                UserInputService.InputChanged:Connect(function(inp)
                    if draggingHue and inp.UserInputType == Enum.UserInputType.MouseMovement then
                        local ap = HueBar.AbsolutePosition
                        local as = HueBar.AbsoluteSize
                        h = math.clamp((inp.Position.X - ap.X) / as.X, 0, 1)
                        HueSlider.Position = UDim2.new(h, -2, 0, 0)
                        UpdateAll()
                    end
                end)

                Swatch.MouseButton1Click:Connect(function()
                    PickerOpen = not PickerOpen
                    PickerFrame.Visible = PickerOpen
                end)

                UpdateAll()

                local CP = {}
                function CP:Set(color)
                    h, s, v = Color3.toHSV(color)
                    UpdateAll()
                end
                function CP:Get() return currentColor end
                return CP
            end

            -- ─────────────────────────────────────────────────────
            -- KEYBIND
            -- ─────────────────────────────────────────────────────
            function Section:AddKeybind(config)
                config = config or {}
                local Label    = config.Label    or "Keybind"
                local Default  = config.Default  or Enum.KeyCode.F
                local Callback = config.Callback or function() end

                local Row = MakeRow(Label)
                local bound = Default
                local listening = false

                local Btn = MakeInstance("TextButton", {
                    Size             = UDim2.new(0, 70, 0, 22),
                    Position         = UDim2.new(1, -70, 0.5, -11),
                    BackgroundColor3 = Theme.BgElement,
                    BorderSizePixel  = 0,
                    Text             = tostring(Default.Name),
                    TextColor3       = Theme.AccentBright,
                    TextSize         = 10,
                    Font             = Enum.Font.Code,
                    ZIndex           = 10,
                }, Row)
                MakeCorner(5, Btn)
                MakeStroke(Theme.Border, 1, Btn)

                Btn.MouseButton1Click:Connect(function()
                    listening = true
                    Btn.Text             = "..."
                    Btn.TextColor3       = Theme.AccentCyan
                    Btn:FindFirstChildOfClass("UIStroke").Color = Theme.AccentCyan
                end)

                UserInputService.InputBegan:Connect(function(inp, gp)
                    if gp then return end
                    if listening then
                        if inp.UserInputType == Enum.UserInputType.Keyboard then
                            bound    = inp.KeyCode
                            listening = false
                            Btn.Text  = tostring(inp.KeyCode.Name)
                            Btn.TextColor3 = Theme.AccentBright
                            Btn:FindFirstChildOfClass("UIStroke").Color = Theme.Border
                            ShowNotif(ScreenGui, Label, "Bound to " .. tostring(inp.KeyCode.Name))
                        end
                    else
                        if inp.KeyCode == bound then Callback(bound) end
                    end
                end)

                local KB = {}
                function KB:Get() return bound end
                return KB
            end

            -- ─────────────────────────────────────────────────────
            -- TEXTBOX
            -- ─────────────────────────────────────────────────────
            function Section:AddTextbox(config)
                config = config or {}
                local Label       = config.Label       or "Input"
                local Placeholder = config.Placeholder or "Enter text..."
                local Default     = config.Default     or ""
                local Callback    = config.Callback    or function() end

                local Row = MakeRow(Label)

                local Box = MakeInstance("TextBox", {
                    Size             = UDim2.new(0, 130, 0, 24),
                    Position         = UDim2.new(1, -130, 0.5, -12),
                    BackgroundColor3 = Theme.BgElement,
                    BorderSizePixel  = 0,
                    Text             = Default,
                    PlaceholderText  = Placeholder,
                    TextColor3       = Theme.TextPrimary,
                    PlaceholderColor3 = Theme.TextDim,
                    TextSize         = 11,
                    Font             = Enum.Font.Gotham,
                    ClearTextOnFocus = false,
                    ZIndex           = 10,
                }, Row)
                MakeCorner(5, Box)
                MakeStroke(Theme.Border, 1, Box)
                MakePadding(0, 0, 6, 6, Box)

                Box.Focused:Connect(function()
                    Tween(Box:FindFirstChildOfClass("UIStroke"), {Color = Theme.Accent})
                end)
                Box.FocusLost:Connect(function(enter)
                    Tween(Box:FindFirstChildOfClass("UIStroke"), {Color = Theme.Border})
                    if enter then Callback(Box.Text) end
                end)
                Box:GetPropertyChangedSignal("Text"):Connect(function()
                    Callback(Box.Text)
                end)

                local TB = {}
                function TB:Set(v) Box.Text = v end
                function TB:Get() return Box.Text end
                return TB
            end

            -- ─────────────────────────────────────────────────────
            -- LABEL
            -- ─────────────────────────────────────────────────────
            function Section:AddLabel(text)
                itemCount += 1
                MakeInstance("TextLabel", {
                    Size             = UDim2.new(1, 0, 0, 24),
                    BackgroundTransparency = 1,
                    Text             = text,
                    TextColor3       = Theme.TextSecond,
                    TextSize         = 11,
                    Font             = Enum.Font.Gotham,
                    TextXAlignment   = Enum.TextXAlignment.Left,
                    LayoutOrder      = itemCount,
                }, ItemHolder)
                MakePadding(0, 0, 12, 12, ItemHolder)
            end

            table.insert(Tab._sections, Section)
            return Section
        end

        return Tab
    end

    -- Expose notify
    function Window:Notify(title, message, duration)
        ShowNotif(ScreenGui, title, message, duration)
    end

    return Window
end

return AV4Lib


--[[
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
EXAMPLE USAGE:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

local AV4 = loadstring(game:HttpGet("YOUR_RAW_URL"))()

local Window = AV4:CreateWindow({
    Title      = "AV4 UNI",
    Subtitle   = "v1.0",
    ToggleKey  = Enum.KeyCode.Insert,
})

-- ── TAB ──
local MainTab = Window:AddTab("Main", "✦")

-- ── SECTION ──
local FunSection = MainTab:AddSection("Fun")

FunSection:AddToggle({
    Label    = "Hitbox Expander",
    Default  = false,
    Callback = function(v)
        print("Hitbox Expander:", v)
    end,
})

FunSection:AddSlider({
    Label    = "Hitbox Size",
    Min      = 0,
    Max      = 100,
    Default  = 20,
    Decimals = 1,
    Callback = function(v)
        print("Size:", v)
    end,
})

FunSection:AddDropdown({
    Label    = "Emote",
    Options  = {"Dance", "Floss", "Swim", "Zesty"},
    Default  = "Dance",
    Callback = function(v)
        print("Selected:", v)
    end,
})

FunSection:AddButton({
    Label    = "Rejoin",
    Style    = "Default",
    Callback = function()
        game:GetService("TeleportService"):Teleport(game.PlaceId)
    end,
})

FunSection:AddButton({
    Label    = "FPS Boost",
    Style    = "Accent",
    Callback = function()
        settings().Rendering.QualityLevel = 1
    end,
})

-- ── PLAYER TAB ──
local PlayerTab = Window:AddTab("Player", "✦")
local PlayerSection = PlayerTab:AddSection("Appearance")

PlayerSection:AddColorPicker({
    Label    = "ESP Color",
    Default  = Color3.fromRGB(124, 58, 237),
    Callback = function(c)
        print("Color:", c)
    end,
})

PlayerSection:AddKeybind({
    Label    = "Aimlock",
    Default  = Enum.KeyCode.E,
    Callback = function(key)
        print("Aimlock fired!")
    end,
})

PlayerSection:AddTextbox({
    Label       = "Target Name",
    Placeholder = "Username...",
    Callback    = function(t)
        print("Target:", t)
    end,
})

Window:Notify("AV4 Loaded", "UI Library ready! Press Insert to toggle.", 4)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
]]
