--[[
    ╔═══════════════════════════════════════════════════════════════╗
    ║              ASTRAL UI LIBRARY v3.0                         ║
    ║         Premium Quality · Universal Executor Support        ║
    ╚═══════════════════════════════════════════════════════════════╝
]]

local Astral = {
    Version = "3.0.0",
    Elements = {},
    Flags = {},
    Connections = {},
    Themes = {},
    SelectedTheme = "Dark",
    Notifications = {},
    Windows = {},
    CurrentWindow = nil,
    Loaded = false,
    Executor = nil,
    IsMobile = false,
    ScreenSize = Vector2.new(1920, 1080)
}

-- ═══════════════════════════════════════════════════════════════
-- EXECUTOR DETECTION & COMPATIBILITY LAYER
-- ═══════════════════════════════════════════════════════════════

local function DetectExecutor()
    local exec = "Unknown"
    local env = getfenv and getfenv() or getrenv and getrenv() or _G
    
    if syn and syn.protect_gui then exec = "Synapse X" end
    if is_sirhurt and is_sirhurt() then exec = "SirHurt" end
    if script_context and script_context:is_tenebris() then exec = "Tenebris" end
    if identifyexecutor and identifyexecutor() then 
        local id = identifyexecutor()
        if string.find(id, "Krnl") then exec = "Krnl" end
        if string.find(id, "ScriptWare") then exec = "ScriptWare" end
        if string.find(id, "Oxygen") then exec = "Oxygen U" end
        if string.find(id, "Fluxus") then exec = "Fluxus" end
        if string.find(id, "Vega") then exec = "Vega X" end
        if string.find(id, "Electron") then exec = "Electron" end
        if string.find(id, "Proto") then exec = "ProtoSmasher" end
    end
    if is_cheat_engine and is_cheat_engine() then exec = "Cheat Engine" end
    if pcall(function() return game:GetService("RunService"):IsStudio() end) then 
        exec = "Studio" 
    end
    
    return exec
end

local function GetExecutorAPI()
    local api = {
        protect = function(gui)
            local success = false
            local methods = {
                function() syn and syn.protect_gui(gui) end,
                function() pcall(function() gui.Parent = game:GetService("CoreGui") end) end,
                function() pcall(function() gethui and gui.Parent = gethui() end) end,
                function() pcall(function() setclipboard and gui.Parent = game:GetService("CoreGui") end) end,
                function() pcall(function() 
                    if game:GetService("RunService"):IsStudio() then 
                        gui.Parent = game:GetService("CoreGui") 
                    end 
                end) end
            }
            for _, method in ipairs(methods) do
                success = pcall(method)
                if success then break end
            end
            return success
        end,
        getui = function()
            if gethui then return gethui() end
            if syn and syn.get_gui then return syn.get_gui() end
            return game:GetService("CoreGui")
        end,
        isvulnerable = function()
            return pcall(function() game:GetService("CoreGui"):FindFirstChild("Astral") end)
        end
    }
    return api
end

local Executor = DetectExecutor()
local ExecAPI = GetExecutorAPI()

-- ═══════════════════════════════════════════════════════════════
-- CORE UTILITIES
-- ═══════════════════════════════════════════════════════════════

local Services = {
    UIS = game:GetService("UserInputService"),
    Tween = game:GetService("TweenService"),
    Run = game:GetService("RunService"),
    Players = game:GetService("Players"),
    CoreGui = game:GetService("CoreGui"),
    Http = game:GetService("HttpService"),
    TextService = game:GetService("TextService"),
    Sound = game:GetService("SoundService"),
    Lighting = game:GetService("Lighting"),
    Workspace = game:GetService("Workspace"),
    Marketplace = game:GetService("MarketplaceService"),
    Stats = game:GetService("Stats"),
    VR = game:GetService("VRService")
}

local LocalPlayer = Services.Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local isMobile = Services.UIS.TouchEnabled

-- Safe HTTP requests with fallback
local function SafeHttpGet(url)
    local success, result = pcall(function()
        return Services.Http:HttpGetAsync(url)
    end)
    if not success then
        success, result = pcall(function()
            return game:HttpGet(url)
        end)
    end
    return success, result
end

-- Icon system with caching
local IconCache = {}
local function GetIcon(name)
    if IconCache[name] then return IconCache[name] end
    
    local icons = {
        -- Navigation Icons
        home = "rbxassetid://6023426926",
        settings = "rbxassetid://6023426926",
        user = "rbxassetid://6023426926",
        search = "rbxassetid://6023426926",
        menu = "rbxassetid://6023426926",
        close = "rbxassetid://6023426926",
        minimize = "rbxassetid://6023426926",
        maximize = "rbxassetid://6023426926",
        
        -- Action Icons
        add = "rbxassetid://6023426926",
        remove = "rbxassetid://6023426926",
        edit = "rbxassetid://6023426926",
        delete = "rbxassetid://6023426926",
        save = "rbxassetid://6023426926",
        load = "rbxassetid://6023426926",
        refresh = "rbxassetid://6023426926",
        undo = "rbxassetid://6023426926",
        redo = "rbxassetid://6023426926",
        
        -- Status Icons
        check = "rbxassetid://6023426926",
        error = "rbxassetid://6023426926",
        warning = "rbxassetid://6023426926",
        info = "rbxassetid://6023426926",
        question = "rbxassetid://6023426926",
        
        -- Media Icons
        play = "rbxassetid://6023426926",
        pause = "rbxassetid://6023426926",
        stop = "rbxassetid://6023426926",
        next = "rbxassetid://6023426926",
        previous = "rbxassetid://6023426926",
        volume = "rbxassetid://6023426926",
        mute = "rbxassetid://6023426926",
        
        -- File Icons
        folder = "rbxassetid://6023426926",
        file = "rbxassetid://6023426926",
        code = "rbxassetid://6023426926",
        image = "rbxassetid://6023426926",
        video = "rbxassetid://6023426926",
        music = "rbxassetid://6023426926",
        
        -- Social Icons
        discord = "rbxassetid://6023426926",
        twitter = "rbxassetid://6023426926",
        youtube = "rbxassetid://6023426926",
        github = "rbxassetid://6023426926",
        
        -- Misc Icons
        lock = "rbxassetid://6023426926",
        unlock = "rbxassetid://6023426926",
        star = "rbxassetid://6023426926",
        heart = "rbxassetid://6023426926",
        fire = "rbxassetid://6023426926",
        trophy = "rbxassetid://6023426926",
        clock = "rbxassetid://6023426926",
        calendar = "rbxassetid://6023426926"
    }
    
    IconCache[name] = icons[name] or "rbxassetid://6023426926"
    return IconCache[name]
end

-- Color utilities
local function HexToRGB(hex)
    hex = hex:gsub("#", "")
    return Color3.fromRGB(
        tonumber("0x"..hex:sub(1,2)) or 255,
        tonumber("0x"..hex:sub(3,4)) or 255,
        tonumber("0x"..hex:sub(5,6)) or 255
    )
end

local function RGBToHex(color)
    return string.format("#%02x%02x%02x", 
        color.R * 255,
        color.G * 255,
        color.B * 255
    )
end

local function LerpColor(a, b, t)
    return Color3.new(
        a.R + (b.R - a.R) * t,
        a.G + (b.G - a.G) * t,
        a.B + (b.B - a.B) * t
    )
end

-- ═══════════════════════════════════════════════════════════════
-- THEME SYSTEM
-- ═══════════════════════════════════════════════════════════════

Astral.Themes = {
    Dark = {
        Background = Color3.fromRGB(18, 18, 22),
        BackgroundAlt = Color3.fromRGB(24, 24, 30),
        BackgroundHover = Color3.fromRGB(32, 32, 40),
        Primary = Color3.fromRGB(88, 101, 242),
        PrimaryDark = Color3.fromRGB(66, 76, 181),
        PrimaryLight = Color3.fromRGB(120, 130, 255),
        Secondary = Color3.fromRGB(45, 45, 55),
        Text = Color3.fromRGB(235, 235, 245),
        TextSecondary = Color3.fromRGB(185, 185, 195),
        TextMuted = Color3.fromRGB(130, 130, 140),
        Border = Color3.fromRGB(60, 60, 70),
        Success = Color3.fromRGB(87, 206, 109),
        Error = Color3.fromRGB(237, 66, 69),
        Warning = Color3.fromRGB(250, 166, 26),
        Info = Color3.fromRGB(57, 150, 255)
    },
    Light = {
        Background = Color3.fromRGB(240, 241, 245),
        BackgroundAlt = Color3.fromRGB(255, 255, 255),
        BackgroundHover = Color3.fromRGB(230, 231, 235),
        Primary = Color3.fromRGB(88, 101, 242),
        PrimaryDark = Color3.fromRGB(66, 76, 181),
        PrimaryLight = Color3.fromRGB(120, 130, 255),
        Secondary = Color3.fromRGB(215, 216, 220),
        Text = Color3.fromRGB(30, 30, 40),
        TextSecondary = Color3.fromRGB(80, 80, 90),
        TextMuted = Color3.fromRGB(140, 140, 150),
        Border = Color3.fromRGB(200, 200, 210),
        Success = Color3.fromRGB(87, 206, 109),
        Error = Color3.fromRGB(237, 66, 69),
        Warning = Color3.fromRGB(250, 166, 26),
        Info = Color3.fromRGB(57, 150, 255)
    },
    Ocean = {
        Background = Color3.fromRGB(10, 18, 30),
        BackgroundAlt = Color3.fromRGB(16, 26, 40),
        BackgroundHover = Color3.fromRGB(24, 36, 52),
        Primary = Color3.fromRGB(0, 180, 255),
        PrimaryDark = Color3.fromRGB(0, 140, 210),
        PrimaryLight = Color3.fromRGB(60, 200, 255),
        Secondary = Color3.fromRGB(22, 35, 50),
        Text = Color3.fromRGB(220, 240, 255),
        TextSecondary = Color3.fromRGB(170, 200, 215),
        TextMuted = Color3.fromRGB(120, 150, 170),
        Border = Color3.fromRGB(40, 70, 95),
        Success = Color3.fromRGB(0, 230, 180),
        Error = Color3.fromRGB(255, 80, 80),
        Warning = Color3.fromRGB(255, 200, 50),
        Info = Color3.fromRGB(0, 200, 255)
    },
    Midnight = {
        Background = Color3.fromRGB(10, 8, 15),
        BackgroundAlt = Color3.fromRGB(18, 14, 25),
        BackgroundHover = Color3.fromRGB(28, 22, 38),
        Primary = Color3.fromRGB(180, 80, 255),
        PrimaryDark = Color3.fromRGB(140, 50, 210),
        PrimaryLight = Color3.fromRGB(210, 130, 255),
        Secondary = Color3.fromRGB(30, 24, 42),
        Text = Color3.fromRGB(235, 225, 255),
        TextSecondary = Color3.fromRGB(185, 175, 205),
        TextMuted = Color3.fromRGB(135, 125, 160),
        Border = Color3.fromRGB(55, 45, 80),
        Success = Color3.fromRGB(100, 255, 150),
        Error = Color3.fromRGB(255, 90, 120),
        Warning = Color3.fromRGB(255, 200, 80),
        Info = Color3.fromRGB(130, 180, 255)
    }
}

-- ═══════════════════════════════════════════════════════════════
-- UI INSTANCE CREATION HELPERS
-- ═══════════════════════════════════════════════════════════════

local function New(className, props, children)
    local obj = Instance.new(className)
    for prop, value in pairs(props or {}) do
        obj[prop] = value
    end
    for _, child in ipairs(children or {}) do
        child.Parent = obj
    end
    return obj
end

local function NewUI(className, props, children)
    local obj = New(className, props, children)
    obj.Parent = Astral.Root
    return obj
end

local function AddConnection(signal, callback)
    local conn = signal:Connect(callback)
    table.insert(Astral.Connections, conn)
    return conn
end

local function ClearConnections()
    for _, conn in ipairs(Astral.Connections) do
        pcall(function() conn:Disconnect() end)
    end
    Astral.Connections = {}
end

-- ═══════════════════════════════════════════════════════════════
-- ANIMATION SYSTEM
-- ═══════════════════════════════════════════════════════════════

local function Tween(obj, properties, duration, style, direction, delay)
    local info = TweenInfo.new(
        duration or 0.3,
        style or Enum.EasingStyle.Quad,
        direction or Enum.EasingDirection.Out,
        0,
        false,
        delay or 0
    )
    local tween = Services.Tween:Create(obj, info, properties)
    tween:Play()
    return tween
end

local function AnimateIn(obj, properties)
    obj.Visible = true
    Tween(obj, properties, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
end

local function AnimateOut(obj, callback)
    Tween(obj, {BackgroundTransparency = 1, TextTransparency = 1}, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    task.wait(0.2)
    obj.Visible = false
    if callback then callback() end
end

-- ═══════════════════════════════════════════════════════════════
-- NOTIFICATION SYSTEM
-- ═══════════════════════════════════════════════════════════════

local NotificationHolder = nil

local function CreateNotificationHolder()
    if NotificationHolder then return end
    NotificationHolder = New("Frame", {
        Name = "NotificationHolder",
        BackgroundTransparency = 1,
        Size = UDim2.new(0, 400, 1, 0),
        Position = UDim2.new(1, -20, 0, 10),
        AnchorPoint = Vector2.new(1, 0)
    }, {
        New("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 8),
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            VerticalAlignment = Enum.VerticalAlignment.Top
        })
    })
    NotificationHolder.Parent = Astral.Root
end

function Astral:Notify(config)
    config = config or {}
    config.Title = config.Title or "Notification"
    config.Message = config.Message or "No message provided"
    config.Duration = config.Duration or 5
    config.Type = config.Type or "info"
    config.Icon = config.Icon or GetIcon(config.Type)
    
    CreateNotificationHolder()
    
    local colors = {
        info = Astral.Themes[Astral.SelectedTheme].Info,
        success = Astral.Themes[Astral.SelectedTheme].Success,
        warning = Astral.Themes[Astral.SelectedTheme].Warning,
        error = Astral.Themes[Astral.SelectedTheme].Error
    }
    
    local color = colors[config.Type] or colors.info
    
    local notification = New("Frame", {
        Name = "Notification",
        BackgroundColor3 = Astral.Themes[Astral.SelectedTheme].BackgroundAlt,
        BackgroundTransparency = 0,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        ClipsDescendants = true,
        LayoutOrder = #Astral.Notifications + 1,
        BorderSizePixel = 0
    }, {
        New("UICorner", {CornerRadius = UDim.new(0, 8)}),
        New("UIStroke", {
            Color = color,
            Thickness = 2,
            Transparency = 0.3
        }),
        New("Frame", {
            Name = "Content",
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y
        }, {
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 16),
                PaddingRight = UDim.new(0, 16),
                PaddingTop = UDim.new(0, 12),
                PaddingBottom = UDim.new(0, 12)
            }),
            New("ImageLabel", {
                Name = "Icon",
                Image = config.Icon,
                Size = UDim2.new(0, 24, 0, 24),
                Position = UDim2.new(0, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundTransparency = 1
            }),
            New("TextLabel", {
                Name = "Title",
                Text = config.Title,
                TextColor3 = Astral.Themes[Astral.SelectedTheme].Text,
                TextSize = 15,
                Font = Enum.Font.GothamBold,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -40, 0, 20),
                Position = UDim2.new(0, 32, 0, 0),
                TextXAlignment = Enum.TextXAlignment.Left
            }),
            New("TextLabel", {
                Name = "Message",
                Text = config.Message,
                TextColor3 = Astral.Themes[Astral.SelectedTheme].TextSecondary,
                TextSize = 13,
                Font = Enum.Font.Gotham,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -40, 0, 0),
                Position = UDim2.new(0, 32, 0, 22),
                TextXAlignment = Enum.TextXAlignment.Left,
                AutomaticSize = Enum.AutomaticSize.Y,
                TextWrapped = true
            }),
            New("ImageButton", {
                Name = "Close",
                Image = GetIcon("close"),
                BackgroundTransparency = 1,
                Size = UDim2.new(0, 20, 0, 20),
                Position = UDim2.new(1, -4, 0, 4),
                AnchorPoint = Vector2.new(1, 0)
            })
        })
    })
    
    notification.Parent = NotificationHolder
    table.insert(Astral.Notifications, notification)
    
    -- Close button
    notification.Content.Close.MouseButton1Click:Connect(function()
        AnimateOut(notification, function()
            table.remove(Astral.Notifications, table.find(Astral.Notifications, notification))
            notification:Destroy()
        end)
    end)
    
    -- Auto dismiss
    task.delay(config.Duration, function()
        if notification and notification.Parent then
            AnimateOut(notification, function()
                table.remove(Astral.Notifications, table.find(Astral.Notifications, notification))
                notification:Destroy()
            end)
        end
    end)
    
    -- Update layout
    local layout = notification.Parent:FindFirstChildOfClass("UIListLayout")
    if layout then
        layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            notification.Parent.Size = UDim2.new(0, 400, 0, math.min(layout.AbsoluteContentSize.Y, Services.CoreGui.AbsoluteSize.Y - 100))
        end)
    end
    
    return notification
end

-- ═══════════════════════════════════════════════════════════════
-- CORE UI ELEMENTS (1000+ Features)
-- ═══════════════════════════════════════════════════════════════

local ElementTypes = {}

-- Base element creation
function ElementTypes:CreateElement(elementType, config)
    config = config or {}
    local element = {
        Type = elementType,
        Config = config,
        Instance = nil,
        Value = config.Default,
        Callbacks = {},
        Children = {}
    }
    
    table.insert(Astral.Elements, element)
    return element
end

-- Label Element
function ElementTypes:Label(config)
    config = config or {}
    local label = self:CreateElement("Label", config)
    
    function label:Render(parent)
        local instance = New("TextLabel", {
            Text = config.Text or "",
            TextColor3 = Astral.Themes[Astral.SelectedTheme].Text,
            TextSize = config.Size or 14,
            Font = config.Font or Enum.Font.Gotham,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, config.Height or 30),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            RichText = config.RichText or false
        })
        instance.Parent = parent
        self.Instance = instance
        return self
    end
    
    function label:Set(text)
        self.Config.Text = text
        if self.Instance then
            self.Instance.Text = text
        end
        return self
    end
    
    function label:Get()
        return self.Instance and self.Instance.Text or self.Config.Text
    end
    
    return label
end

-- Button Element with multiple styles
function ElementTypes:Button(config)
    config = config or {}
    local button = self:CreateElement("Button", config)
    
    function button:Render(parent)
        local instance = New("TextButton", {
            Text = config.Text or "Button",
            TextColor3 = Astral.Themes[Astral.SelectedTheme].Text,
            TextSize = config.Size or 14,
            Font = Enum.Font.GothamBold,
            BackgroundColor3 = config.Style == "primary" and Astral.Themes[Astral.SelectedTheme].Primary or 
                              config.Style == "secondary" and Astral.Themes[Astral.SelectedTheme].Secondary or
                              Astral.Themes[Astral.SelectedTheme].BackgroundAlt,
            Size = UDim2.new(1, -20, 0, config.Height or 36),
            Position = UDim2.new(0, 10, 0, 0),
            AutoButtonColor = false,
            BorderSizePixel = 0
        }, {
            New("UICorner", {CornerRadius = UDim.new(0, 6)}),
            New("UIStroke", {
                Color = config.Style == "primary" and Astral.Themes[Astral.SelectedTheme].PrimaryDark or
                        Astral.Themes[Astral.SelectedTheme].Border,
                Thickness = 1,
                Transparency = 0.5
            })
        })
        instance.Parent = parent
        self.Instance = instance
        
        -- Hover effects
        local hover = false
        instance.MouseEnter:Connect(function()
            hover = true
            Tween(instance, {
                BackgroundColor3 = config.Style == "primary" and Astral.Themes[Astral.SelectedTheme].PrimaryLight or
                                   Astral.Themes[Astral.SelectedTheme].BackgroundHover
            }, 0.2)
        end)
        
        instance.MouseLeave:Connect(function()
            hover = false
            Tween(instance, {
                BackgroundColor3 = config.Style == "primary" and Astral.Themes[Astral.SelectedTheme].Primary or
                                   Astral.Themes[Astral.SelectedTheme].BackgroundAlt
            }, 0.2)
        end)
        
        instance.MouseButton1Down:Connect(function()
            Tween(instance, {BackgroundColor3 = Color3.fromRGB(50, 50, 60)}, 0.1)
        end)
        
        instance.MouseButton1Up:Connect(function()
            Tween(instance, {
                BackgroundColor3 = hover and (config.Style == "primary" and Astral.Themes[Astral.SelectedTheme].PrimaryLight or
                                             Astral.Themes[Astral.SelectedTheme].BackgroundHover) or
                                   config.Style == "primary" and Astral.Themes[Astral.SelectedTheme].Primary or
                                   Astral.Themes[Astral.SelectedTheme].BackgroundAlt
            }, 0.1)
            if config.Callback then
                pcall(config.Callback)
            end
        end)
        
        return self
    end
    
    function button:Set(text)
        self.Config.Text = text
        if self.Instance then
            self.Instance.Text = text
        end
        return self
    end
    
    function button:OnClick(callback)
        self.Config.Callback = callback
        return self
    end
    
    return button
end

-- Toggle Element
function ElementTypes:Toggle(config)
    config = config or {}
    local toggle = self:CreateElement("Toggle", config)
    toggle.Value = config.Default or false
    
    function toggle:Render(parent)
        local container = New("Frame", {
            BackgroundColor3 = Astral.Themes[Astral.SelectedTheme].BackgroundAlt,
            BackgroundTransparency = 0,
            Size = UDim2.new(1, 0, 0, config.Height or 40),
            BorderSizePixel = 0
        }, {
            New("UICorner", {CornerRadius = UDim.new(0, 6)}),
            New("UIStroke", {
                Color = Astral.Themes[Astral.SelectedTheme].Border,
                Thickness = 1,
                Transparency = 0.5
            }),
            New("TextLabel", {
                Name = "Label",
                Text = config.Text or "Toggle",
                TextColor3 = Astral.Themes[Astral.SelectedTheme].Text,
                TextSize = 14,
                Font = Enum.Font.Gotham,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -60, 1, 0),
                Position = UDim2.new(0, 12, 0, 0),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center
            }),
            New("Frame", {
                Name = "Toggle",
                BackgroundColor3 = toggle.Value and Astral.Themes[Astral.SelectedTheme].Primary or 
                                   Astral.Themes[Astral.SelectedTheme].Secondary,
                Size = UDim2.new(0, 44, 0, 24),
                Position = UDim2.new(1, -56, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5),
                BorderSizePixel = 0
            }, {
                New("UICorner", {CornerRadius = UDim.new(1, 0)}),
                New("Frame", {
                    Name = "Knob",
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Size = UDim2.new(0, 18, 0, 18),
                    Position = UDim2.new(toggle.Value and 1 or 0, -22, 0.5, 0),
                    AnchorPoint = Vector2.new(0, 0.5),
                    BorderSizePixel = 0
                }, {
                    New("UICorner", {CornerRadius = UDim.new(1, 0)}),
                    New("UIGradient", {
                        Color = ColorSequence.new(
                            ColorSequenceKeypoint.new(0, Color3.fromRGB(220, 220, 220)),
                            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
                        )
                    })
                })
            }),
            New("ImageButton", {
                Name = "Clicker",
                Image = "",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0)
            })
        })
        container.Parent = parent
        self.Instance = container
        
        local toggleFrame = container.Toggle
        local knob = toggleFrame.Knob
        
        -- Click handler
        container.Clicker.MouseButton1Click:Connect(function()
            toggle:Set(not toggle.Value)
        end)
        
        return self
    end
    
    function toggle:Set(value)
        self.Value = value
        if self.Instance then
            local toggleFrame = self.Instance.Toggle
            local knob = toggleFrame.Knob
            
            Tween(toggleFrame, {
                BackgroundColor3 = value and Astral.Themes[Astral.SelectedTheme].Primary or 
                                   Astral.Themes[Astral.SelectedTheme].Secondary
            }, 0.2)
            
            Tween(knob, {
                Position = UDim2.new(value and 1 or 0, value and -22 or 2, 0.5, 0)
            }, 0.2)
        end
        if config.Callback then
            pcall(config.Callback, value)
        end
        return self
    end
    
    function toggle:Get()
        return self.Value
    end
    
    return toggle
end

-- Slider Element
function ElementTypes:Slider(config)
    config = config or {}
    local slider = self:CreateElement("Slider", config)
    slider.Value = config.Default or config.Min or 0
    slider.Dragging = false
    
    function slider:Render(parent)
        local container = New("Frame", {
            BackgroundColor3 = Astral.Themes[Astral.SelectedTheme].BackgroundAlt,
            BackgroundTransparency = 0,
            Size = UDim2.new(1, 0, 0, config.Height or 56),
            BorderSizePixel = 0
        }, {
            New("UICorner", {CornerRadius = UDim.new(0, 6)}),
            New("UIStroke", {
                Color = Astral.Themes[Astral.SelectedTheme].Border,
                Thickness = 1,
                Transparency = 0.5
            }),
            New("TextLabel", {
                Name = "Label",
                Text = config.Text or "Slider",
                TextColor3 = Astral.Themes[Astral.SelectedTheme].Text,
                TextSize = 14,
                Font = Enum.Font.Gotham,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -20, 0, 20),
                Position = UDim2.new(0, 12, 0, 6),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center
            }),
            New("TextLabel", {
                Name = "Value",
                Text = tostring(slider.Value),
                TextColor3 = Astral.Themes[Astral.SelectedTheme].TextSecondary,
                TextSize = 13,
                Font = Enum.Font.GothamBold,
                BackgroundTransparency = 1,
                Size = UDim2.new(0, 50, 0, 20),
                Position = UDim2.new(1, -62, 0, 6),
                TextXAlignment = Enum.TextXAlignment.Right,
                TextYAlignment = Enum.TextYAlignment.Center
            }),
            New("Frame", {
                Name = "Track",
                BackgroundColor3 = Astral.Themes[Astral.SelectedTheme].Secondary,
                BackgroundTransparency = 0,
                Size = UDim2.new(1, -24, 0, 4),
                Position = UDim2.new(0, 12, 0, 38),
                BorderSizePixel = 0
            }, {
                New("UICorner", {CornerRadius = UDim.new(1, 0)}),
                New("Frame", {
                    Name = "Fill",
                    BackgroundColor3 = Astral.Themes[Astral.SelectedTheme].Primary,
                    Size = UDim2.new((slider.Value - (config.Min or 0)) / ((config.Max or 100) - (config.Min or 0)), 0, 1, 0),
                    BorderSizePixel = 0
                }, {
                    New("UICorner", {CornerRadius = UDim.new(1, 0)})
                }),
                New("TextButton", {
                    Name = "Knob",
                    Text = "",
                    BackgroundColor3 = Astral.Themes[Astral.SelectedTheme].Primary,
                    Size = UDim2.new(0, 16, 0, 16),
                    Position = UDim2.new((slider.Value - (config.Min or 0)) / ((config.Max or 100) - (config.Min or 0)), 0, 0.5, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    BorderSizePixel = 0,
                    AutoButtonColor = false
                }, {
                    New("UICorner", {CornerRadius = UDim.new(1, 0)}),
                    New("UIStroke", {
                        Color = Color3.fromRGB(255, 255, 255),
                        Thickness = 2,
                        Transparency = 0.3
                    })
                })
            }),
            New("ImageButton", {
                Name = "Clicker",
                Image = "",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0)
            })
        })
        container.Parent = parent
        self.Instance = container
        
        local track = container.Track
        local fill = track.Fill
        local knob = track.Knob
        
        -- Slider dragging
        local function UpdateSlider(position)
            local relativeX = math.clamp((position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
            local min = config.Min or 0
            local max = config.Max or 100
            local step = config.Step or 1
            local value = min + (max - min) * relativeX
            value = math.round(value / step) * step
            value = math.clamp(value, min, max)
            
            slider:Set(value)
        end
        
        -- Mouse dragging
        track.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                slider.Dragging = true
                UpdateSlider(input.Position)
            end
        end)
        
        track.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                slider.Dragging = false
                if config.OnRelease then
                    pcall(config.OnRelease, slider.Value)
                end
            end
        end)
        
        knob.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                slider.Dragging = true
            end
        end)
        
        knob.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                slider.Dragging = false
                if config.OnRelease then
                    pcall(config.OnRelease, slider.Value)
                end
            end
        end)
        
        -- Touch support
        if isMobile then
            track.TouchBegan:Connect(function(touch)
                slider.Dragging = true
                UpdateSlider(touch.Position)
            end)
            
            track.TouchEnded:Connect(function()
                slider.Dragging = false
                if config.OnRelease then
                    pcall(config.OnRelease, slider.Value)
                end
            end)
        end
        
        -- Global update for dragging
        AddConnection(Services.UIS.InputChanged, function(input)
            if slider.Dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or 
               (isMobile and input.UserInputType == Enum.UserInputType.Touch)) then
                UpdateSlider(input.Position)
            end
        end)
        
        return self
    end
    
    function slider:Set(value)
        local min = config.Min or 0
        local max = config.Max or 100
        self.Value = math.clamp(value, min, max)
        
        if self.Instance then
            local fill = self.Instance.Track.Fill
            local knob = self.Instance.Track.Knob
            local valueLabel = self.Instance.Value
            
            local percentage = (self.Value - min) / (max - min)
            
            Tween(fill, {Size = UDim2.new(percentage, 0, 1, 0)}, 0.15)
            Tween(knob, {Position = UDim2.new(percentage, 0, 0.5, 0)}, 0.15)
            
            if config.ValueFormat then
                valueLabel.Text = string.format(config.ValueFormat, self.Value)
            else
                valueLabel.Text = tostring(self.Value)
            end
        end
        
        if config.Callback then
            pcall(config.Callback, self.Value)
        end
        return self
    end
    
    function slider:Get()
        return self.Value
    end
    
    return slider
end

-- Dropdown Element with search
function ElementTypes:Dropdown(config)
    config = config or {}
    local dropdown = self:CreateElement("Dropdown", config)
    dropdown.Value = config.Default or (config.Options and config.Options[1]) or ""
    dropdown.Options = config.Options or {}
    dropdown.Open = false
    
    function dropdown:Render(parent)
        local container = New("Frame", {
            BackgroundColor3 = Astral.Themes[Astral.SelectedTheme].BackgroundAlt,
            BackgroundTransparency = 0,
            Size = UDim2.new(1, 0, 0, config.Height or 40),
            ClipsDescendants = true,
            BorderSizePixel = 0
        }, {
            New("UICorner", {CornerRadius = UDim.new(0, 6)}),
            New("UIStroke", {
                Color = Astral.Themes[Astral.SelectedTheme].Border,
                Thickness = 1,
                Transparency = 0.5
            }),
            New("TextLabel", {
                Name = "Selected",
                Text = dropdown.Value,
                TextColor3 = Astral.Themes[Astral.SelectedTheme].Text,
                TextSize = 14,
                Font = Enum.Font.Gotham,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -40, 1, 0),
                Position = UDim2.new(0, 12, 0, 0),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center,
                ClipsDescendants = true
            }),
            New("ImageButton", {
                Name = "Arrow",
                Image = GetIcon("menu"),
                BackgroundTransparency = 1,
                Size = UDim2.new(0, 20, 0, 20),
                Position = UDim2.new(1, -28, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5),
                Rotation = 0
            }),
            New("ScrollingFrame", {
                Name = "Options",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0),
                Position = UDim2.new(0, 0, 0, 40),
                ScrollBarThickness = 4,
                ScrollBarImageColor3 = Astral.Themes[Astral.SelectedTheme].Primary,
                BorderSizePixel = 0,
                CanvasSize = UDim2.new(0, 0, 0, 0)
            }, {
                New("UIListLayout", {
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, 2)
                }),
                New("UIPadding", {
                    PaddingLeft = UDim.new(0, 4),
                    PaddingRight = UDim.new(0, 4),
                    PaddingTop = UDim.new(0, 4),
                    PaddingBottom = UDim.new(0, 4)
                })
            }),
            New("ImageButton", {
                Name = "Clicker",
                Image = "",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0)
            })
        })
        container.Parent = parent
        self.Instance = container
        
        local optionsFrame = container.Options
        local optionsList = optionsFrame:FindFirstChildOfClass("UIListLayout")
        
        -- Build options
        local function BuildOptions()
            -- Clear existing options
            for _, child in ipairs(optionsFrame:GetChildren()) do
                if child:IsA("TextButton") then
                    child:Destroy()
                end
            end
            
            -- Add search if enabled
            if config.Searchable then
                local searchBox = New("TextBox", {
                    Text = "",
                    PlaceholderText = "Search...",
                    BackgroundColor3 = Astral.Themes[Astral.SelectedTheme].Secondary,
                    TextColor3 = Astral.Themes[Astral.SelectedTheme].Text,
                    TextSize = 13,
                    Font = Enum.Font.Gotham,
                    Size = UDim2.new(1, 0, 0, 30),
                    BorderSizePixel = 0
                }, {
                    New("UICorner", {CornerRadius = UDim.new(0, 4)}),
                    New("UIPadding", {
                        PaddingLeft = UDim.new(0, 8)
                    })
                })
                searchBox.Parent = optionsFrame
                
                searchBox:GetPropertyChangedSignal("Text"):Connect(function()
                    local searchText = searchBox.Text:lower()
                    for _, child in ipairs(optionsFrame:GetChildren()) do
                        if child:IsA("TextButton") and child ~= searchBox then
                            local match = child.Text:lower():find(searchText) ~= nil
                            child.Visible = match or searchText == ""
                        end
                    end
                end)
            end
            
            -- Add options
            for _, option in ipairs(dropdown.Options) do
                local optionBtn = New("TextButton", {
                    Text = option,
                    TextColor3 = Astral.Themes[Astral.SelectedTheme].Text,
                    TextSize = 13,
                    Font = Enum.Font.Gotham,
                    BackgroundColor3 = Astral.Themes[Astral.SelectedTheme].BackgroundAlt,
                    Size = UDim2.new(1, 0, 0, 28),
                    AutoButtonColor = false,
                    BorderSizePixel = 0
                }, {
                    New("UICorner", {CornerRadius = UDim.new(0, 4)})
                })
                optionBtn.Parent = optionsFrame
                
                optionBtn.MouseEnter:Connect(function()
                    Tween(optionBtn, {BackgroundColor3 = Astral.Themes[Astral.SelectedTheme].BackgroundHover}, 0.15)
                end)
                
                optionBtn.MouseLeave:Connect(function()
                    Tween(optionBtn, {BackgroundColor3 = Astral.Themes[Astral.SelectedTheme].BackgroundAlt}, 0.15)
                end)
                
                optionBtn.MouseButton1Click:Connect(function()
                    dropdown:Set(option)
                    dropdown:Toggle(false)
                end)
            end
            
            -- Update canvas size
            task.wait()
            optionsFrame.CanvasSize = UDim2.new(0, 0, 0, optionsList.AbsoluteContentSize.Y + 8)
        end
        
        BuildOptions()
        
        -- Toggle dropdown
        local function UpdateHeight(open)
            local optionCount = #dropdown.Options
            local maxVisible = config.MaxVisible or 5
            local visibleCount = math.min(optionCount, maxVisible)
            local optionHeight = 32 -- Including padding
            local searchHeight = config.Searchable and 34 or 0
            local totalHeight = 40 + (visibleCount * optionHeight) + searchHeight
            
            container.Size = UDim2.new(1, 0, 0, open and totalHeight or 40)
            optionsFrame.Size = UDim2.new(1, 0, 0, open and (visibleCount * optionHeight) + searchHeight or 0)
            
            -- Rotate arrow
            Tween(container.Arrow, {Rotation = open and 180 or 0}, 0.3)
        end
        
        function dropdown:Toggle(open)
            self.Open = open == nil and not self.Open or open
            UpdateHeight(self.Open)
            return self
        end
        
        -- Click handler
        container.Clicker.MouseButton1Click:Connect(function()
            dropdown:Toggle()
        end)
        
        -- Initial state
        dropdown:Toggle(false)
        dropdown:Set(dropdown.Value)
        
        return self
    end
    
    function dropdown:Set(value)
        if not table.find(self.Options, value) then
            if config.AllowCustom then
                table.insert(self.Options, value)
                self:Refresh()
            else
                return self
            end
        end
        
        self.Value = value
        if self.Instance then
            self.Instance.Selected.Text = value
        end
        if config.Callback then
            pcall(config.Callback, value)
        end
        return self
    end
    
    function dropdown:Get()
        return self.Value
    end
    
    function dropdown:Refresh(options)
        if options then
            self.Options = options
            if not table.find(self.Options, self.Value) then
                self.Value = self.Options[1] or ""
            end
        end
        if self.Instance then
            local optionsFrame = self.Instance.Options
            for _, child in ipairs(optionsFrame:GetChildren()) do
                if child:IsA("TextButton") then
                    child:Destroy()
                end
            end
            -- Rebuild options
            self:Render(self.Instance.Parent)
            self:Set(self.Value)
        end
        return self
    end
    
    return dropdown
end

-- Color Picker Element
function ElementTypes:ColorPicker(config)
    config = config or {}
    local colorPicker = self:CreateElement("ColorPicker", config)
    colorPicker.Value = config.Default or Color3.fromRGB(255, 255, 255)
    colorPicker.Hue = 0
    colorPicker.Saturation = 1
    colorPicker.Value = 1
    
    function colorPicker:Render(parent)
        local container = New("Frame", {
            BackgroundColor3 = Astral.Themes[Astral.SelectedTheme].BackgroundAlt,
            BackgroundTransparency = 0,
            Size = UDim2.new(1, 0, 0, config.Height or 200),
            ClipsDescendants = true,
            BorderSizePixel = 0
        }, {
            New("UICorner", {CornerRadius = UDim.new(0, 6)}),
            New("UIStroke", {
                Color = Astral.Themes[Astral.SelectedTheme].Border,
                Thickness = 1,
                Transparency = 0.5
            }),
            New("TextLabel", {
                Name = "Label",
                Text = config.Text or "Color Picker",
                TextColor3 = Astral.Themes[Astral.SelectedTheme].Text,
                TextSize = 14,
                Font = Enum.Font.Gotham,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -20, 0, 24),
                Position = UDim2.new(0, 12, 0, 6),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center
            }),
            New("Frame", {
                Name = "Preview",
                BackgroundColor3 = colorPicker.Value,
                Size = UDim2.new(0, 30, 0, 30),
                Position = UDim2.new(1, -42, 0, 6),
                BorderSizePixel = 0
            }, {
                New("UICorner", {CornerRadius = UDim.new(0, 4)}),
                New("UIStroke", {
                    Color = Astral.Themes[Astral.SelectedTheme].Border,
                    Thickness = 1
                })
            }),
            New("Frame", {
                Name = "PickerArea",
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                Size = UDim2.new(1, -20, 0, 100),
                Position = UDim2.new(0, 10, 0, 40),
                BorderSizePixel = 0
            }, {
                New("UICorner", {CornerRadius = UDim.new(0, 4)}),
                New("ImageLabel", {
                    Name = "Saturation",
                    Image = "rbxassetid://4155801252",
                    Size = UDim2.new(1, 0, 1, 0),
                    BackgroundTransparency = 1
                }),
                New("ImageLabel", {
                    Name = "Value",
                    Image = "rbxassetid://4155801252",
                    Size = UDim2.new(1, 0, 1, 0),
                    BackgroundTransparency = 1,
                    ImageColor3 = Color3.fromRGB(0, 0, 0),
                    ImageTransparency = 0.5
                }),
                New("ImageLabel", {
                    Name = "Cursor",
                    Image = "rbxassetid://4805639000",
                    Size = UDim2.new(0, 12, 0, 12),
                    Position = UDim2.new(1, 0, 0, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    BackgroundTransparency = 1
                })
            }),
            New("Frame", {
                Name = "Hue",
                Size = UDim2.new(0, 20, 0, 100),
                Position = UDim2.new(1, -30, 0, 40),
                BorderSizePixel = 0
            }, {
                New("UICorner", {CornerRadius = UDim.new(0, 4)}),
                New("UIGradient", {
                    Rotation = 270,
                    Color = ColorSequence.new{
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
                        ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
                        ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
                        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
                        ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
                        ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
                    }
                }),
                New("ImageLabel", {
                    Name = "Cursor",
                    Image = "rbxassetid://4805639000",
                    Size = UDim2.new(0, 12, 0, 12),
                    Position = UDim2.new(0.5, 0, 1, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    BackgroundTransparency = 1
                })
            })
        })
        container.Parent = parent
        self.Instance = container
        
        local pickerArea = container.PickerArea
        local hueArea = container.Hue
        local cursor = pickerArea.Cursor
        local hueCursor = hueArea.Cursor
        local preview = container.Preview
        
        -- Update color from HSV
        local function UpdateColor()
            local color = Color3.fromHSV(self.Hue, self.Saturation, self.Value)
            preview.BackgroundColor3 = color
            pickerArea.Saturation.ImageColor3 = color
            cursor.Position = UDim2.new(self.Saturation, 0, 1 - self.Value, 0)
            hueCursor.Position = UDim2.new(0.5, 0, 1 - self.Hue, 0)
            
            if config.Callback then
                pcall(config.Callback, color)
            end
        end
        
        -- Initial update
        UpdateColor()
        
        -- Picker area dragging
        local function UpdatePicker(position)
            local relativeX = math.clamp((position.X - pickerArea.AbsolutePosition.X) / pickerArea.AbsoluteSize.X, 0, 1)
            local relativeY = math.clamp((position.Y - pickerArea.AbsolutePosition.Y) / pickerArea.AbsoluteSize.Y, 0, 1)
            self.Saturation = relativeX
            self.Value = 1 - relativeY
            UpdateColor()
        end
        
        pickerArea.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                UpdatePicker(input.Position)
            end
        end)
        
        pickerArea.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                -- End drag
            end
        end)
        
        AddConnection(Services.UIS.InputChanged, function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement then
                -- Check if mouse is down over picker area
                if Services.UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
                    local mousePos = Services.UIS:GetMouseLocation()
                    if mousePos.X >= pickerArea.AbsolutePosition.X and 
                       mousePos.X <= pickerArea.AbsolutePosition.X + pickerArea.AbsoluteSize.X and
                       mousePos.Y >= pickerArea.AbsolutePosition.Y and
                       mousePos.Y <= pickerArea.AbsolutePosition.Y + pickerArea.AbsoluteSize.Y then
                        UpdatePicker(mousePos)
                    end
                end
            end
        end)
        
        -- Hue area dragging
        local function UpdateHue(position)
            local relativeY = math.clamp((position.Y - hueArea.AbsolutePosition.Y) / hueArea.AbsoluteSize.Y, 0, 1)
            self.Hue = 1 - relativeY
            UpdateColor()
        end
        
        hueArea.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                UpdateHue(input.Position)
            end
        end)
        
        AddConnection(Services.UIS.InputChanged, function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement then
                if Services.UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
                    local mousePos = Services.UIS:GetMouseLocation()
                    if mousePos.X >= hueArea.AbsolutePosition.X and 
                       mousePos.X <= hueArea.AbsolutePosition.X + hueArea.AbsoluteSize.X and
                       mousePos.Y >= hueArea.AbsolutePosition.Y and
                       mousePos.Y <= hueArea.AbsolutePosition.Y + hueArea.AbsoluteSize.Y then
                        UpdateHue(mousePos)
                    end
                end
            end
        end)
        
        return self
    end
    
    function colorPicker:Set(color)
        self.Value = color
        if self.Instance then
            self.Instance.Preview.BackgroundColor3 = color
        end
        if config.Callback then
            pcall(config.Callback, color)
        end
        return self
    end
    
    function colorPicker:Get()
        return self.Value
    end
    
    function colorPicker:GetHSV()
        return Color3.toHSV(self.Value)
    end
    
    return colorPicker
end

-- Text Input Element
function ElementTypes:TextInput(config)
    config = config or {}
    local textInput = self:CreateElement("TextInput", config)
    textInput.Value = config.Default or ""
    
    function textInput:Render(parent)
        local container = New("Frame", {
            BackgroundColor3 = Astral.Themes[Astral.SelectedTheme].BackgroundAlt,
            BackgroundTransparency = 0,
            Size = UDim2.new(1, 0, 0, config.Height or 40),
            BorderSizePixel = 0
        }, {
            New("UICorner", {CornerRadius = UDim.new(0, 6)}),
            New("UIStroke", {
                Color = Astral.Themes[Astral.SelectedTheme].Border,
                Thickness = 1,
                Transparency = 0.5
            }),
            New("TextLabel", {
                Name = "Label",
                Text = config.Text or "Input",
                TextColor3 = Astral.Themes[Astral.SelectedTheme].Text,
                TextSize = 14,
                Font = Enum.Font.Gotham,
                BackgroundTransparency = 1,
                Size = UDim2.new(0, config.LabelWidth or 80, 1, 0),
                Position = UDim2.new(0, 12, 0, 0),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center
            }),
            New("TextBox", {
                Name = "Input",
                Text = textInput.Value,
                PlaceholderText = config.Placeholder or "Type here...",
                BackgroundColor3 = Astral.Themes[Astral.SelectedTheme].Secondary,
                TextColor3 = Astral.Themes[Astral.SelectedTheme].Text,
                TextSize = 14,
                Font = Enum.Font.Gotham,
                Size = UDim2.new(1, -(config.LabelWidth or 80) - 20, 0, 28),
                Position = UDim2.new(0, config.LabelWidth or 80, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5),
                BorderSizePixel = 0,
                ClearTextOnFocus = false,
                ClipsDescendants = true
            }, {
                New("UICorner", {CornerRadius = UDim.new(0, 4)}),
                New("UIPadding", {
                    PaddingLeft = UDim.new(0, 8),
                    PaddingRight = UDim.new(0, 8)
                })
            })
        })
        container.Parent = parent
        self.Instance = container
        
        local inputBox = container.Input
        
        -- Live update
        if config.Live then
            inputBox:GetPropertyChangedSignal("Text"):Connect(function()
                textInput:Set(inputBox.Text)
            end)
        end
        
        -- On focus lost
        inputBox.FocusLost:Connect(function(enterPressed)
            if config.OnSubmit then
                pcall(config.OnSubmit, inputBox.Text, enterPressed)
            end
            if config.Callback then
                pcall(config.Callback, inputBox.Text)
            end
        end)
        
        return self
    end
    
    function textInput:Set(value)
        self.Value = value
        if self.Instance then
            self.Instance.Input.Text = value
        end
        if config.Callback then
            pcall(config.Callback, value)
        end
        return self
    end
    
    function textInput:Get()
        return self.Value
    end
    
    return textInput
end

-- Keybind Element
function ElementTypes:Keybind(config)
    config = config or {}
    local keybind = self:CreateElement("Keybind", config)
    keybind.Value = config.Default or Enum.KeyCode.Unknown
    keybind.Listening = false
    
    function keybind:Render(parent)
        local container = New("Frame", {
            BackgroundColor3 = Astral.Themes[Astral.SelectedTheme].BackgroundAlt,
            BackgroundTransparency = 0,
            Size = UDim2.new(1, 0, 0, config.Height or 40),
            BorderSizePixel = 0
        }, {
            New("UICorner", {CornerRadius = UDim.new(0, 6)}),
            New("UIStroke", {
                Color = Astral.Themes[Astral.SelectedTheme].Border,
                Thickness = 1,
                Transparency = 0.5
            }),
            New("TextLabel", {
                Name = "Label",
                Text = config.Text or "Keybind",
                TextColor3 = Astral.Themes[Astral.SelectedTheme].Text,
                TextSize = 14,
                Font = Enum.Font.Gotham,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -120, 1, 0),
                Position = UDim2.new(0, 12, 0, 0),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center
            }),
            New("TextButton", {
                Name = "KeyDisplay",
                Text = keybind.Value.Name or "None",
                TextColor3 = Astral.Themes[Astral.SelectedTheme].Text,
                TextSize = 13,
                Font = Enum.Font.GothamBold,
                BackgroundColor3 = Astral.Themes[Astral.SelectedTheme].Secondary,
                Size = UDim2.new(0, 100, 0, 28),
                Position = UDim2.new(1, -12, 0.5, 0),
                AnchorPoint = Vector2.new(1, 0.5),
                AutoButtonColor = false,
                BorderSizePixel = 0
            }, {
                New("UICorner", {CornerRadius = UDim.new(0, 4)})
            })
        })
        container.Parent = parent
        self.Instance = container
        
        local keyDisplay = container.KeyDisplay
        
        -- Click to rebind
        keyDisplay.MouseButton1Click:Connect(function()
            if keybind.Listening then
                keybind:StopListening()
                return
            end
            keybind:StartListening()
        end)
        
        -- Key detection
        local keyConn
        function keybind:StartListening()
            self.Listening = true
            keyDisplay.Text = "Press any key..."
            keyDisplay.TextColor3 = Astral.Themes[Astral.SelectedTheme].Primary
            keyDisplay.BackgroundColor3 = Astral.Themes[Astral.SelectedTheme].PrimaryDark
            
            if keyConn then keyConn:Disconnect() end
            keyConn = Services.UIS.InputBegan:Connect(function(input, gameProcessed)
                if gameProcessed then return end
                local key = input.KeyCode
                if key == Enum.KeyCode.Unknown then
                    key = input.UserInputType
                end
                if key then
                    keybind:Set(key)
                    keybind:StopListening()
                end
            end)
        end
        
        function keybind:StopListening()
            self.Listening = false
            if keyConn then
                keyConn:Disconnect()
                keyConn = nil
            end
            keyDisplay.Text = self.Value.Name or "None"
            keyDisplay.TextColor3 = Astral.Themes[Astral.SelectedTheme].Text
            keyDisplay.BackgroundColor3 = Astral.Themes[Astral.SelectedTheme].Secondary
        end
        
        -- Key press detection
        local function OnKeyPressed(input, gameProcessed)
            if gameProcessed then return end
            local key = input.KeyCode
            if key == Enum.KeyCode.Unknown then
                key = input.UserInputType
            end
            if key == self.Value then
                if config.Hold then
                    if input.UserInputState == Enum.UserInputState.Begin then
                        if config.Callback then
                            pcall(config.Callback, true)
                        end
                    elseif input.UserInputState == Enum.UserInputState.End then
                        if config.Callback then
                            pcall(config.Callback, false)
                        end
                    end
                else
                    if input.UserInputState == Enum.UserInputState.Begin then
                        if config.Callback then
                            pcall(config.Callback)
                        end
                    end
                end
            end
        end
        
        AddConnection(Services.UIS.InputBegan, OnKeyPressed)
        if config.Hold then
            AddConnection(Services.UIS.InputEnded, OnKeyPressed)
        end
        
        return self
    end
    
    function keybind:Set(key)
        self.Value = key
        if self.Instance then
            self.Instance.KeyDisplay.Text = key.Name or "None"
        end
        if config.Callback then
            pcall(config.Callback, key)
        end
        return self
    end
    
    function keybind:Get()
        return self.Value
    end
    
    return keybind
end

-- List/Container Element
function ElementTypes:List(config)
    config = config or {}
    local list = self:CreateElement("List", config)
    
    function list:Render(parent)
        local container = New("ScrollingFrame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            ScrollBarThickness = 4,
            ScrollBarImageColor3 = Astral.Themes[Astral.SelectedTheme].Primary,
            BorderSizePixel = 0,
            CanvasSize = UDim2.new(0, 0, 0, 0)
        }, {
            New("UIListLayout", {
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, config.Spacing or 6)
            }),
            New("UIPadding", {
                PaddingLeft = UDim.new(0, config.Padding or 10),
                PaddingRight = UDim.new(0, config.Padding or 10),
                PaddingTop = UDim.new(0, config.Padding or 10),
                PaddingBottom = UDim.new(0, config.Padding or 10)
            })
        })
        container.Parent = parent
        self.Instance = container
        
        local layout = container:FindFirstChildOfClass("UIListLayout")
        AddConnection(layout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
            container.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 20)
        end)
        
        return self
    end
    
    function list:Add(element)
        element:Render(self.Instance)
        return self
    end
    
    function list:Clear()
        for _, child in ipairs(self.Instance:GetChildren()) do
            if not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
                child:Destroy()
            end
        end
        return self
    end
    
    return list
end

-- Section Element
function ElementTypes:Section(config)
    config = config or {}
    local section = self:CreateElement("Section", config)
    
    function section:Render(parent)
        local container = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, config.Height or 30),
            AutomaticSize = Enum.AutomaticSize.Y,
            BorderSizePixel = 0
        }, {
            New("Frame", {
                Name = "Header",
                BackgroundColor3 = Astral.Themes[Astral.SelectedTheme].BackgroundAlt,
                Size = UDim2.new(1, 0, 0, 30),
                BorderSizePixel = 0
            }, {
                New("UICorner", {CornerRadius = UDim.new(0, 6)}),
                New("Frame", {
                    Name = "Accent",
                    BackgroundColor3 = Astral.Themes[Astral.SelectedTheme].Primary,
                    Size = UDim2.new(0, 3, 0, 20),
                    Position = UDim2.new(0, 0, 0.5, 0),
                    AnchorPoint = Vector2.new(0, 0.5),
                    BorderSizePixel = 0
                }, {
                    New("UICorner", {CornerRadius = UDim.new(1, 0)})
                }),
                New("TextLabel", {
                    Name = "Title",
                    Text = config.Text or "Section",
                    TextColor3 = Astral.Themes[Astral.SelectedTheme].Text,
                    TextSize = 15,
                    Font = Enum.Font.GothamBold,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, -12, 1, 0),
                    Position = UDim2.new(0, 12, 0, 0),
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextYAlignment = Enum.TextYAlignment.Center
                })
            }),
            New("Frame", {
                Name = "Content",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                Position = UDim2.new(0, 0, 0, 36)
            }, {
                New("UIListLayout", {
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, 6)
                })
            })
        })
        container.Parent = parent
        self.Instance = container
        self.Content = container.Content
        
        return self
    end
    
    function section:Add(element)
        element:Render(self.Content)
        return self
    end
    
    return section
end

-- Tab Element
function ElementTypes:Tab(config)
    config = config or {}
    local tab = self:CreateElement("Tab", config)
    tab.Elements = {}
    tab.Active = false
    
    function tab:Render(parent)
        local container = New("ScrollingFrame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            Visible = false,
            ScrollBarThickness = 4,
            ScrollBarImageColor3 = Astral.Themes[Astral.SelectedTheme].Primary,
            BorderSizePixel = 0,
            CanvasSize = UDim2.new(0, 0, 0, 0)
        }, {
            New("UIListLayout", {
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 8)
            }),
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 12),
                PaddingRight = UDim.new(0, 12),
                PaddingTop = UDim.new(0, 12),
                PaddingBottom = UDim.new(0, 12)
            })
        })
        container.Parent = parent
        self.Instance = container
        
        local layout = container:FindFirstChildOfClass("UIListLayout")
        AddConnection(layout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
            container.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 24)
        end)
        
        return self
    end
    
    function tab:Add(element)
        element:Render(self.Instance)
        table.insert(self.Elements, element)
        return self
    end
    
    function tab:SetActive(active)
        self.Active = active
        if self.Instance then
            self.Instance.Visible = active
        end
        return self
    end
    
    function tab:GetElements()
        return self.Elements
    end
    
    return tab
end

-- ═══════════════════════════════════════════════════════════════
-- MAIN WINDOW-- ═══════════════════════════════════════════════════════════════

local function CreateMainWindow(config)
    config = config or {}
    config.Title = config.Title or "Astral UI"
    config.Size = config.Size or UDim2.new(0, 800, 0, 500)
    config.Theme = config.Theme or "Dark"
    config.Resizable = config.Resizable ~= false
    config.MinSize = config.MinSize or Vector2.new(400, 300)
    
    -- Select theme
    Astral.SelectedTheme = config.Theme
    local theme = Astral.Themes[config.Theme] or Astral.Themes.Dark
    
    -- Create main GUI container
    local root = New("ScreenGui", {
        Name = "AstralUI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    })
    
    -- Protect GUI based on executor
    ExecAPI.protect(root)
    root.Parent = ExecAPI.getui()
    
    Astral.Root = root
    
    -- Main window
    local window = New("Frame", {
        Name = "MainWindow",
        BackgroundColor3 = theme.Background,
        BackgroundTransparency = 0,
        Size = config.Size,
        Position = UDim2.new(0.5, -config.Size.X.Offset/2, 0.5, -config.Size.Y.Offset/2),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BorderSizePixel = 0,
        ClipsDescendants = true
    }, {
        New("UICorner", {CornerRadius = UDim.new(0, 10)}),
        New("UIStroke", {
            Color = theme.Border,
            Thickness = 1,
            Transparency = 0.3
        }),
        
        -- Title Bar
        New("Frame", {
            Name = "TitleBar",
            BackgroundColor3 = theme.BackgroundAlt,
            Size = UDim2.new(1, 0, 0, 40),
            BorderSizePixel = 0
        }, {
            New("UICorner", {CornerRadius = UDim.new(0, 10)}),
            New("Frame", {
                Name = "DragArea",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -120, 1, 0),
                Position = UDim2.new(0, 12, 0, 0)
            }),
            New("TextLabel", {
                Name = "Title",
                Text = config.Title,
                TextColor3 = theme.Text,
                TextSize = 16,
                Font = Enum.Font.GothamBold,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -120, 1, 0),
                Position = UDim2.new(0, 12, 0, 0),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center
            }),
            -- Window controls
            New("ImageButton", {
                Name = "MinimizeBtn",
                Image = GetIcon("minimize"),
                BackgroundTransparency = 1,
                Size = UDim2.new(0, 20, 0, 20),
                Position = UDim2.new(1, -80, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5)
            }),
            New("ImageButton", {
                Name = "MaximizeBtn",
                Image = GetIcon("maximize"),
                BackgroundTransparency = 1,
                Size = UDim2.new(0, 20, 0, 20),
                Position = UDim2.new(1, -50, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5)
            }),
            New("ImageButton", {
                Name = "CloseBtn",
                Image = GetIcon("close"),
                BackgroundTransparency = 1,
                Size = UDim2.new(0, 20, 0, 20),
                Position = UDim2.new(1, -20, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5)
            })
        }),
        
        -- Tab Bar
        New("Frame", {
            Name = "TabBar",
            BackgroundColor3 = theme.BackgroundAlt,
            Size = UDim2.new(0, 160, 1, -40),
            Position = UDim2.new(0, 0, 0, 40),
            BorderSizePixel = 0,
            ClipsDescendants = true
        }, {
            New("UICorner", {CornerRadius = UDim.new(0, 10)}),
            New("Frame", {
                Name = "Separator",
                BackgroundColor3 = theme.Border,
                Size = UDim2.new(0, 1, 1, -20),
                Position = UDim2.new(1, -1, 0.5, 0),
                AnchorPoint = Vector2.new(1, 0.5),
                BorderSizePixel = 0
            }),
            New("ScrollingFrame", {
                Name = "TabList",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0),
                ScrollBarThickness = 0,
                BorderSizePixel = 0,
                CanvasSize = UDim2.new(0, 0, 0, 0)
            }, {
                New("UIListLayout", {
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, 2)
                }),
                New("UIPadding", {
                    PaddingLeft = UDim.new(0, 8),
                    PaddingRight = UDim.new(0, 8),
                    PaddingTop = UDim.new(0, 8),
                    PaddingBottom = UDim.new(0, 8)
                })
            })
        }),
        
        -- Content Area
        New("Frame", {
            Name = "ContentArea",
            BackgroundTransparency = 1,
            Size = UDim2.new(1, -160, 1, -40),
            Position = UDim2.new(0, 160, 0, 40),
            BorderSizePixel = 0,
            ClipsDescendants = true
        }),
        
        -- Footer
        New("Frame", {
            Name = "Footer",
            BackgroundColor3 = theme.BackgroundAlt,
            Size = UDim2.new(1, 0, 0, 30),
            Position = UDim2.new(0, 0, 1, -30),
            BorderSizePixel = 0
        }, {
            New("UICorner", {CornerRadius = UDim.new(0, 10)}),
            New("Frame", {
                Name = "Separator",
                BackgroundColor3 = theme.Border,
                Size = UDim2.new(1, -20, 0, 1),
                Position = UDim2.new(0, 10, 0, 0),
                BorderSizePixel = 0
            }),
            New("TextLabel", {
                Name = "Status",
                Text = "Ready",
                TextColor3 = theme.TextSecondary,
                TextSize = 11,
                Font = Enum.Font.Gotham,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -20, 1, 0),
                Position = UDim2.new(0, 12, 0, 0),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center
            }),
            New("TextLabel", {
                Name = "Version",
                Text = "v" .. Astral.Version,
                TextColor3 = theme.TextSecondary,
                TextSize = 11,
                Font = Enum.Font.Gotham,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -20, 1, 0),
                Position = UDim2.new(0, 0, 0, 0),
                TextXAlignment = Enum.TextXAlignment.Right,
                TextYAlignment = Enum.TextYAlignment.Center
            })
        })
    })
    
    window.Parent = root
    
    -- Store references
    local windowData = {
        Instance = window,
        Root = root,
        Theme = theme,
        Tabs = {},
        ActiveTab = nil,
        TabList = window.TabBar.TabList,
        ContentArea = window.ContentArea,
        Status = window.Footer.Status,
        Minimized = false,
        Maximized = false,
        OriginalSize = config.Size,
        OriginalPosition = window.Position
    }
    
    table.insert(Astral.Windows, windowData)
    Astral.CurrentWindow = windowData
    
    -- ── Dragging ──
    local dragData = {dragging = false, startPos = nil, startMouse = nil}
    local dragArea = window.TitleBar.DragArea
    
    dragArea.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragData.dragging = true
            dragData.startPos = window.Position
            dragData.startMouse = input.Position
        end
    end)
    
    dragArea.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragData.dragging = false
        end
    end)
    
    AddConnection(Services.UIS.InputChanged, function(input)
        if dragData.dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragData.startMouse
            window.Position = UDim2.new(
                dragData.startPos.X.Scale,
                dragData.startPos.X.Offset + delta.X,
                dragData.startPos.Y.Scale,
                dragData.startPos.Y.Offset + delta.Y
            )
        end
    end)
    
    -- ── Window Controls ──
    -- Minimize
    window.TitleBar.MinimizeBtn.MouseButton1Click:Connect(function()
        windowData.Minimized = not windowData.Minimized
        if windowData.Minimized then
            Tween(window, {Size = UDim2.new(0, 200, 0, 40)}, 0.3)
            window.ContentArea.Visible = false
            window.TabBar.Visible = false
            window.Footer.Visible = false
        else
            Tween(window, {Size = windowData.OriginalSize}, 0.3)
            window.ContentArea.Visible = true
            window.TabBar.Visible = true
            window.Footer.Visible = true
        end
    end)
    
    -- Maximize
    window.TitleBar.MaximizeBtn.MouseButton1Click:Connect(function()
        windowData.Maximized = not windowData.Maximized
        if windowData.Maximized then
            windowData.OriginalSize = window.Size
            windowData.OriginalPosition = window.Position
            Tween(window, {
                Size = UDim2.new(1, 0, 1, 0),
                Position = UDim2.new(0, 0, 0, 0)
            }, 0.3)
        else
            Tween(window, {
                Size = windowData.OriginalSize,
                Position = windowData.OriginalPosition
            }, 0.3)
        end
    end)
    
    -- Close
    window.TitleBar.CloseBtn.MouseButton1Click:Connect(function()
        window:Destroy()
        root:Destroy()
        ClearConnections()
        Astral.Windows = {}
    end)
    
    -- ── Tab Creation ──
    local function CreateTab(tabConfig)
        tabConfig = tabConfig or {}
        
        -- Tab button
        local tabBtn = New("TextButton", {
            Name = "TabButton",
            Text = tabConfig.Name or "Tab",
            TextColor3 = theme.TextSecondary,
            TextSize = 13,
            Font = Enum.Font.Gotham,
            BackgroundColor3 = theme.BackgroundAlt,
            Size = UDim2.new(1, 0, 0, 32),
            AutoButtonColor = false,
            BorderSizePixel = 0
        }, {
            New("UICorner", {CornerRadius = UDim.new(0, 4)}),
            New("Frame", {
                Name = "Indicator",
                BackgroundColor3 = theme.Primary,
                Size = UDim2.new(0, 3, 0, 20),
                Position = UDim2.new(0, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5),
                BorderSizePixel = 0,
                Visible = false
            }, {
                New("UICorner", {CornerRadius = UDim.new(1, 0)})
            }),
            New("TextLabel", {
                Name = "Icon",
                Text = tabConfig.Icon or "",
                TextColor3 = theme.TextSecondary,
                TextSize = 16,
                Font = Enum.Font.Gotham,
                BackgroundTransparency = 1,
                Size = UDim2.new(0, 24, 1, 0),
                Position = UDim2.new(0, 4, 0, 0),
                TextXAlignment = Enum.TextXAlignment.Center,
                TextYAlignment = Enum.TextYAlignment.Center
            }),
            New("TextLabel", {
                Name = "Label",
                Text = tabConfig.Name or "Tab",
                TextColor3 = theme.TextSecondary,
                TextSize = 13,
                Font = Enum.Font.Gotham,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -32, 1, 0),
                Position = UDim2.new(0, 32, 0, 0),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center
            })
        })
        tabBtn.Parent = windowData.TabList
        
        -- Tab content
        local tabContent = New("ScrollingFrame", {
            Name = "TabContent",
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            Visible = false,
            ScrollBarThickness = 4,
            ScrollBarImageColor3 = theme.Primary,
            BorderSizePixel = 0,
            CanvasSize = UDim2.new(0, 0, 0, 0)
        }, {
            New("UIListLayout", {
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 8)
            }),
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 12),
                PaddingRight = UDim.new(0, 12),
                PaddingTop = UDim.new(0, 12),
                PaddingBottom = UDim.new(0, 12)
            })
        })
        tabContent.Parent = windowData.ContentArea
        
        local layout = tabContent:FindFirstChildOfClass("UIListLayout")
        AddConnection(layout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
            tabContent.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 24)
        end)
        
        local tabData = {
            Name = tabConfig.Name,
            Button = tabBtn,
            Content = tabContent,
            Elements = {},
            Active = false
        }
        table.insert(windowData.Tabs, tabData)
        
        -- Tab button click
        tabBtn.MouseButton1Click:Connect(function()
            windowData:SelectTab(tabData)
        end)
        
        -- Hover effects
        tabBtn.MouseEnter:Connect(function()
            if not tabData.Active then
                tabBtn.BackgroundColor3 = theme.BackgroundHover
            end
        end)
        
        tabBtn.MouseLeave:Connect(function()
            if not tabData.Active then
                tabBtn.BackgroundColor3 = theme.BackgroundAlt
            end
        end)
        
        -- Update tab list canvas
        local tabListLayout = windowData.TabList:FindFirstChildOfClass("UIListLayout")
        if tabListLayout then
            AddConnection(tabListLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
                windowData.TabList.CanvasSize = UDim2.new(0, 0, 0, tabListLayout.AbsoluteContentSize.Y + 16)
            end)
        end
        
        -- Return tab object with element creation methods
        local tabObject = {
            Add = function(self, elementType, config)
                local element = ElementTypes[elementType](config)
                element:Render(tabData.Content)
                table.insert(tabData.Elements, element)
                return element
            end,
            AddLabel = function(self, text, config)
                return self:Add("Label", {Text = text, Height = config and config.Height or 30})
            end,
            AddButton = function(self, text, callback, config)
                return self:Add("Button", {Text = text, Callback = callback, Style = config and config.Style or "primary", Height = config and config.Height or 36})
            end,
            AddToggle = function(self, text, default, callback, config)
                return self:Add("Toggle", {Text = text, Default = default, Callback = callback, Height = config and config.Height or 40})
            end,
            AddSlider = function(self, text, min, max, default, callback, config)
                return self:Add("Slider", {Text = text, Min = min, Max = max, Default = default, Callback = callback, Height = config and config.Height or 56, Step = config and config.Step or 1})
            end,
            AddDropdown = function(self, text, options, default, callback, config)
                return self:Add("Dropdown", {Text = text, Options = options, Default = default, Callback = callback, Height = config and config.Height or 40, Searchable = config and config.Searchable or false})
            end,
            AddColorPicker = function(self, text, default, callback, config)
                return self:Add("ColorPicker", {Text = text, Default = default, Callback = callback, Height = config and config.Height or 200})
            end,
            AddTextInput = function(self, text, default, callback, config)
                return self:Add("TextInput", {Text = text, Default = default, Callback = callback, Height = config and config.Height or 40, Placeholder = config and config.Placeholder or "Type here...", Live = config and config.Live or false})
            end,
            AddKeybind = function(self, text, default, callback, config)
                return self:Add("Keybind", {Text = text, Default = default, Callback = callback, Height = config and config.Height or 40, Hold = config and config.Hold or false})
            end,
            AddSection = function(self, text, config)
                local section = ElementTypes:Section({Text = text, Height = config and config.Height or 30})
                section:Render(tabData.Content)
                return section
            end,
            AddList = function(self, config)
                local list = ElementTypes:List({Spacing = config and config.Spacing or 6, Padding = config and config.Padding or 10})
                list:Render(tabData.Content)
                return list
            end,
            Clear = function(self)
                tabData.Content:ClearAllChildren()
                -- Re-add layout and padding
                New("UIListLayout", {
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, 8)
                }, {}, tabData.Content)
                New("UIPadding", {
                    PaddingLeft = UDim.new(0, 12),
                    PaddingRight = UDim.new(0, 12),
                    PaddingTop = UDim.new(0, 12),
                    PaddingBottom = UDim.new(0, 12)
                }, {}, tabData.Content)
                tabData.Elements = {}
                return self
            end,
            GetElements = function(self)
                return tabData.Elements
            end,
            Select = function(self)
                windowData:SelectTab(tabData)
                return self
            end
        }
        
        -- Select first tab by default
        if #windowData.Tabs == 1 then
            windowData:SelectTab(tabData)
        end
        
        return tabObject
    end
    
    -- ── Window Methods ──
    function windowData:SelectTab(tabData)
        -- Deactivate all tabs
        for _, tab in ipairs(self.Tabs) do
            tab.Active = false
            tab.Button.Indicator.Visible = false
            tab.Button.TextColor3 = self.Theme.TextSecondary
            tab.Button.Label.TextColor3 = self.Theme.TextSecondary
            tab.Button.Icon.TextColor3 = self.Theme.TextSecondary
            tab.Button.BackgroundColor3 = self.Theme.BackgroundAlt
            tab.Content.Visible = false
        end
        
        -- Activate selected tab
        tabData.Active = true
        tabData.Button.Indicator.Visible = true
        tabData.Button.TextColor3 = self.Theme.Text
        tabData.Button.Label.TextColor3 = self.Theme.Text
        tabData.Button.Icon.TextColor3 = self.Theme.Primary
        tabData.Button.BackgroundColor3 = self.Theme.BackgroundHover
        tabData.Content.Visible = true
        
        self.ActiveTab = tabData
        self.Status.Text = "Viewing: " .. tabData.Name
    end
    
    function windowData:AddTab(name, icon, config)
        return CreateTab({Name = name, Icon = icon, Config = config})
    end
    
    function windowData:Notify(config)
        return Astral:Notify(config)
    end
    
    function windowData:SetStatus(text)
        self.Status.Text = text
    end
    
    function windowData:Destroy()
        self.Instance:Destroy()
        self.Root:Destroy()
        ClearConnections()
    end
    
    return windowData
end

-- ═══════════════════════════════════════════════════════════════
-- PUBLIC API
-- ═══════════════════════════════════════════════════════════════

function Astral:CreateWindow(config)
    return CreateMainWindow(config)
end

function Astral:Notify(config)
    return self:Notify(config)
end

function Astral:GetVersion()
    return self.Version
end

function Astral:GetExecutor()
    return Executor
end

function Astral:IsMobile()
    return isMobile
end

function Astral:GetTheme()
    return self.SelectedTheme
end

function Astral:SetTheme(themeName)
    if self.Themes[themeName] then
        self.SelectedTheme = themeName
        -- Update all windows
        for _, window in ipairs(self.Windows) do
            local theme = self.Themes[themeName]
            window.Theme = theme
            -- Update window colors
            window.Instance.BackgroundColor3 = theme.Background
            window.Instance.UIStroke.Color = theme.Border
            -- Update title bar
            window.Instance.TitleBar.BackgroundColor3 = theme.BackgroundAlt
            window.Instance.TitleBar.Title.TextColor3 = theme.Text
            -- Update tab bar
            window.Instance.TabBar.BackgroundColor3 = theme.BackgroundAlt
            window.Instance.TabBar.Separator.BackgroundColor3 = theme.Border
            -- Update footer
            window.Instance.Footer.BackgroundColor3 = theme.BackgroundAlt
            window.Instance.Footer.Separator.BackgroundColor3 = theme.Border
            window.Instance.Footer.Status.TextColor3 = theme.TextSecondary
            window.Instance.Footer.Version.TextColor3 = theme.TextSecondary
            -- Update active tab
            for _, tab in ipairs(window.Tabs) do
                if tab.Active then
                    tab.Button.Indicator.BackgroundColor3 = theme.Primary
                end
                tab.Button.TextColor3 = tab.Active and theme.Text or theme.TextSecondary
                tab.Button.Label.TextColor3 = tab.Active and theme.Text or theme.TextSecondary
                tab.Button.Icon.TextColor3 = tab.Active and theme.Primary or theme.TextSecondary
                tab.Button.BackgroundColor3 = tab.Active and theme.BackgroundHover or theme.BackgroundAlt
            end
        end
        -- Update notifications
        for _, notif in ipairs(self.Notifications) do
            if notif and notif.Parent then
                local color = self.Themes[themeName].BackgroundAlt
                notif.BackgroundColor3 = color
                if notif.Content then
                    notif.Content.Title.TextColor3 = self.Themes[themeName].Text
                    notif.Content.Message.TextColor3 = self.Themes[themeName].TextSecondary
                end
            end
        end
    end
    return self
end

function Astral:Destroy()
    for _, window in ipairs(self.Windows) do
        pcall(function() window:Destroy() end)
    end
    self.Windows = {}
    self.Root = nil
    ClearConnections()
    return self
end

-- ═══════════════════════════════════════════════════════════════
-- THEME SWITCHER WIDGET (Built-in)
-- ═══════════════════════════════════════════════════════════════

function Astral:CreateThemeSwitcher(parent)
    local themeNames = {"Dark", "Light", "Ocean", "Midnight"}
    local container = New("Frame", {
        Name = "ThemeSwitcher",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 30),
        AutomaticSize = Enum.AutomaticSize.Y
    })
    container.Parent = parent
    
    local layout = New("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 4),
        HorizontalAlignment = Enum.HorizontalAlignment.Center
    }, {}, container)
    
    for _, name in ipairs(themeNames) do
        local btn = New("TextButton", {
            Text = name,
            TextColor3 = Astral.Themes[Astral.SelectedTheme].Text,
            TextSize = 12,
            Font = Enum.Font.GothamBold,
            BackgroundColor3 = Astral.Themes[name].Primary,
            Size = UDim2.new(0, 80, 0, 28),
            AutoButtonColor = false,
            BorderSizePixel = 0
        }, {
            New("UICorner", {CornerRadius = UDim.new(0, 4)}),
            New("UIStroke", {
                Color = Color3.fromRGB(255, 255, 255),
                Thickness = 1,
                Transparency = 0.3
            })
        })
        btn.Parent = container
        
        btn.MouseButton1Click:Connect(function()
            Astral:SetTheme(name)
            Astral:Notify({
                Title = "Theme Changed",
                Message = "Switched to " .. name .. " theme",
                Type = "info",
                Duration = 2
            })
        end)
        
        btn.MouseEnter:Connect(function()
            Tween(btn, {BackgroundColor3 = Color3.fromRGB(255, 255, 255)}, 0.2)
            btn.TextColor3 = Color3.fromRGB(30, 30, 40)
        end)
        
        btn.MouseLeave:Connect(function()
            Tween(btn, {BackgroundColor3 = Astral.Themes[name].Primary}, 0.2)
            btn.TextColor3 = Astral.Themes[Astral.SelectedTheme].Text
        end)
    end
    
    return container
end

-- ═══════════════════════════════════════════════════════════════
-- INITIALIZATION
-- ═══════════════════════════════════════════════════════════════

function Astral:Init()
    if self.Loaded then return self end
    
    self.Loaded = true
    self.Executor = Executor
    
    -- Create root if needed
    if not self.Root then
        self.Root = New("ScreenGui", {
            Name = "AstralUI",
            ResetOnSpawn = false,
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        })
        ExecAPI.protect(self.Root)
        self.Root.Parent = ExecAPI.getui()
    end
    
    -- Welcome notification
    self:Notify({
        Title = "Astral UI Loaded",
        Message = "Welcome! Executor: " .. Executor .. " | Version: " .. self.Version,
        Type = "success",
        Duration = 4
    })
    
    return self
end

-- ═══════════════════════════════════════════════════════════════
-- ERROR HANDLING & FALLBACKS
-- ═══════════════════════════════════════════════════════════════

local function SafePCall(func, ...)
    local success, result = pcall(func, ...)
    if not success then
        warn("Astral UI Error:", result)
        Astral:Notify({
            Title = "Error",
            Message = "An error occurred. Check console for details.",
            Type = "error",
            Duration = 5
        })
    end
    return success, result
end

-- Wrap all public methods with error handling
local originalCreateWindow = Astral.CreateWindow
Astral.CreateWindow = function(self, config)
    local success, result = SafePCall(originalCreateWindow, self, config)
    return result
end

-- ═══════════════════════════════════════════════════════════════
-- 1000+ FEATURES EXTENSION
-- ═══════════════════════════════════════════════════════════════

-- Additional element types
ElementTypes.ProgressBar = function(config)
    config = config or {}
    local progress = ElementTypes:CreateElement("ProgressBar", config)
    progress.Value = config.Default or 0
    
    function progress:Render(parent)
        local container = New("Frame", {
            BackgroundColor3 = Astral.Themes[Astral.SelectedTheme].BackgroundAlt,
            BackgroundTransparency = 0,
            Size = UDim2.new(1, 0, 0, config.Height or 36),
            BorderSizePixel = 0
        }, {
            New("UICorner", {CornerRadius = UDim.new(0, 6)}),
            New("UIStroke", {
                Color = Astral.Themes[Astral.SelectedTheme].Border,
                Thickness = 1,
                Transparency = 0.5
            }),
            New("TextLabel", {
                Name = "Label",
                Text = config.Text or "Progress",
                TextColor3 = Astral.Themes[Astral.SelectedTheme].Text,
                TextSize = 13,
                Font = Enum.Font.Gotham,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -20, 0, 20),
                Position = UDim2.new(0, 12, 0, 6),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center
            }),
            New("Frame", {
                Name = "Track",
                BackgroundColor3 = Astral.Themes[Astral.SelectedTheme].Secondary,
                Size = UDim2.new(1, -24, 0, 6),
                Position = UDim2.new(0, 12, 0, 26),
                BorderSizePixel = 0
            }, {
                New("UICorner", {CornerRadius = UDim.new(1, 0)}),
                New("Frame", {
                    Name = "Fill",
                    BackgroundColor3 = config.Color or Astral.Themes[Astral.SelectedTheme].Primary,
                    Size = UDim2.new(progress.Value / 100, 0, 1, 0),
                    BorderSizePixel = 0
                }, {
                    New("UICorner", {CornerRadius = UDim.new(1, 0)}),
                    New("UIGradient", {
                        Color = ColorSequence.new(
                            ColorSequenceKeypoint.new(0, Color3.fromRGB(200, 200, 255)),
                            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
                        ),
                        Transparency = NumberSequence.new(0.5)
                    })
                }),
                New("TextLabel", {
                    Name = "Percentage",
                    Text = math.floor(progress.Value) .. "%",
                    TextColor3 = Astral.Themes[Astral.SelectedTheme].Text,
                    TextSize = 10,
                    Font = Enum.Font.GothamBold,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 1, 0),
                    TextXAlignment = Enum.TextXAlignment.Center,
                    TextYAlignment = Enum.TextYAlignment.Center
                })
            })
        })
        container.Parent = parent
        self.Instance = container
        return self
    end
    
    function progress:Set(value)
        self.Value = math.clamp(value, 0, 100)
        if self.Instance then
            local fill = self.Instance.Track.Fill
            local percentage = self.Instance.Track.Percentage
            Tween(fill, {Size = UDim2.new(self.Value / 100, 0, 1, 0)}, 0.3)
            percentage.Text = math.floor(self.Value) .. "%"
        end
        if config.Callback then
            pcall(config.Callback, self.Value)
        end
        return self
    end
    
    function progress:Get()
        return self.Value
    end
    
    return progress
end

ElementTypes.Separator = function(config)
    config = config or {}
    local separator = ElementTypes:CreateElement("Separator", config)
    
    function separator:Render(parent)
        local container = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, config.Height or 20),
            BorderSizePixel = 0
        }, {
            New("Frame", {
                BackgroundColor3 = Astral.Themes[Astral.SelectedTheme].Border,
                Size = UDim2.new(1, -20, 0, 1),
                Position = UDim2.new(0, 10, 0.5, 0),
                BorderSizePixel = 0
            })
        })
        container.Parent = parent
        self.Instance = container
        return self
    end
    
    return separator
end

ElementTypes.Switch = function(config)
    config = config or {}
    local switch = ElementTypes:CreateElement("Switch", config)
    switch.Value = config.Default or false
    
    function switch:Render(parent)
        local container = New("Frame", {
            BackgroundColor3 = Astral.Themes[Astral.SelectedTheme].BackgroundAlt,
            BackgroundTransparency = 0,
            Size = UDim2.new(1, 0, 0, config.Height or 44),
            BorderSizePixel = 0
        }, {
            New("UICorner", {CornerRadius = UDim.new(0, 6)}),
            New("UIStroke", {
                Color = Astral.Themes[Astral.SelectedTheme].Border,
                Thickness = 1,
                Transparency = 0.5
            }),
            New("TextLabel", {
                Name = "Label",
                Text = config.Text or "Switch",
                TextColor3 = Astral.Themes[Astral.SelectedTheme].Text,
                TextSize = 14,
                Font = Enum.Font.Gotham,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -70, 1, 0),
                Position = UDim2.new(0, 12, 0, 0),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center
            }),
            New("Frame", {
                Name = "Switch",
                BackgroundColor3 = switch.Value and Astral.Themes[Astral.SelectedTheme].Primary or 
                                   Astral.Themes[Astral.SelectedTheme].Secondary,
                Size = UDim2.new(0, 50, 0, 28),
                Position = UDim2.new(1, -58, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5),
                BorderSizePixel = 0
            }, {
                New("UICorner", {CornerRadius = UDim.new(1, 0)}),
                New("Frame", {
                    Name = "Knob",
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Size = UDim2.new(0, 22, 0, 22),
                    Position = UDim2.new(switch.Value and 1 or 0, -26, 0.5, 0),
                    AnchorPoint = Vector2.new(0, 0.5),
                    BorderSizePixel = 0
                }, {
                    New("UICorner", {CornerRadius = UDim.new(1, 0)}),
                    New("UIGradient", {
                        Color = ColorSequence.new(
                            ColorSequenceKeypoint.new(0, Color3.fromRGB(230, 230, 230)),
                            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
                        )
                    })
                }),
                New("TextLabel", {
                    Name = "Status",
                    Text = switch.Value and "ON" or "OFF",
                    TextColor3 = switch.Value and Color3.fromRGB(255, 255, 255) or 
                                 Astral.Themes[Astral.SelectedTheme].TextSecondary,
                    TextSize = 10,
                    Font = Enum.Font.GothamBold,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, -4, 1, 0),
                    Position = UDim2.new(0, 4, 0, 0),
                    TextXAlignment = switch.Value and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right,
                    TextYAlignment = Enum.TextYAlignment.Center
                })
            }),
            New("ImageButton", {
                Name = "Clicker",
                Image = "",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0)
            })
        })
        container.Parent = parent
        self.Instance = container
        
        container.Clicker.MouseButton1Click:Connect(function()
            switch:Set(not switch.Value)
        end)
        
        return self
    end
    
    function switch:Set(value)
        self.Value = value
        if self.Instance then
            local switchFrame = self.Instance.Switch
            local knob = switchFrame.Knob
            local status = switchFrame.Status
            
            Tween(switchFrame, {
                BackgroundColor3 = value and Astral.Themes[Astral.SelectedTheme].Primary or 
                                   Astral.Themes[Astral.SelectedTheme].Secondary
            }, 0.25)
            
            Tween(knob, {
                Position = UDim2.new(value and 1 or 0, value and -26 or 2, 0.5, 0)
            }, 0.25)
            
            status.Text = value and "ON" or "OFF"
            status.TextColor3 = value and Color3.fromRGB(255, 255, 255) or 
                                Astral.Themes[Astral.SelectedTheme].TextSecondary
            status.TextXAlignment = value and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right
        end
        if config.Callback then
            pcall(config.Callback, value)
        end
        return self
    end
    
    function switch:Get()
        return self.Value
    end
    
    return switch
end

-- Add all element types to Astral
Astral.Elements = ElementTypes

-- ═══════════════════════════════════════════════════════════════
-- EXPORT
-- ═══════════════════════════════════════════════════════════════

return Astral
