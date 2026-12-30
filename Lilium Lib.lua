-- Lilium theme. UI library based on Obsidian by deividcomsono.
local cloneref = (cloneref or clonereference or function(instance: any)
    return instance
end)
local CoreGui: CoreGui = cloneref(game:GetService("CoreGui"))
local GuiService: GuiService = cloneref(game:GetService("GuiService"))
local Players: Players = cloneref(game:GetService("Players"))
local RunService: RunService = cloneref(game:GetService("RunService"))
local SoundService: SoundService = cloneref(game:GetService("SoundService"))
local UserInputService: UserInputService = cloneref(game:GetService("UserInputService"))
local TextService: TextService = cloneref(game:GetService("TextService"))
local Teams: Teams = cloneref(game:GetService("Teams"))
local TweenService: TweenService = cloneref(game:GetService("TweenService"))

local getgenv = getgenv or function()
    return shared
end
local setclipboard = setclipboard or nil
local protectgui = protectgui or (syn and syn.protect_gui) or function() end
local gethui = gethui or function()
    return CoreGui
end

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
local Mouse = cloneref(LocalPlayer:GetMouse())

local Labels = {}
local Buttons = {}
local Toggles = {}
local Options = {}
local Tooltips = {}

local BaseURL = "https://raw.githubusercontent.com/deividcomsono/Obsidian/refs/heads/main/"
local CustomImageManager = {}
local CustomImageManagerAssets = {
    TransparencyTexture = {
        RobloxId = 139785960036434,
        Path = "Obsidian/assets/TransparencyTexture.png",
        URL = BaseURL .. "assets/TransparencyTexture.png",

        Id = nil,
    },

    SaturationMap = {
        RobloxId = 4155801252,
        Path = "Obsidian/assets/SaturationMap.png",
        URL = BaseURL .. "assets/SaturationMap.png",

        Id = nil,
    },

    LoadingIcon = {
        RobloxId = 97544096941083,
        Path = "Obsidian/assets/LoadingIcon.png",
        URL = BaseURL .. "assets/LoadingIcon.png",

        Id = nil,
    },

    CheckIcon = {
        RobloxId = 97682394690683,
        Path = "Obsidian/assets/CheckIcon.png",
        URL = BaseURL .. "assets/CheckIcon.png",

        Id = nil,
    },
}
do
    local function RecursiveCreatePath(Path: string, IsFile: boolean?)
        if not isfolder or not makefolder then
            return
        end

        local Segments = Path:split("/")
        local TraversedPath = ""

        if IsFile then
            table.remove(Segments, #Segments)
        end

        for _, Segment in ipairs(Segments) do
            if not isfolder(TraversedPath .. Segment) then
                makefolder(TraversedPath .. Segment)
            end

            TraversedPath = TraversedPath .. Segment .. "/"
        end

        return TraversedPath
    end

    function CustomImageManager.AddAsset(
        AssetName: string,
        RobloxAssetId: number,
        URL: string,
        ForceRedownload: boolean?
    )
        if CustomImageManagerAssets[AssetName] ~= nil then
            error(string.format("Asset %q already exists", AssetName))
        end

        assert(typeof(RobloxAssetId) == "number", "RobloxAssetId must be a number")

        CustomImageManagerAssets[AssetName] = {
            RobloxId = RobloxAssetId,
            Path = string.format("Obsidian/custom_assets/%s", AssetName),
            URL = URL,

            Id = nil,
        }

        CustomImageManager.DownloadAsset(AssetName, ForceRedownload)
    end

    function CustomImageManager.GetAsset(AssetName: string)
        if not CustomImageManagerAssets[AssetName] then
            return nil
        end

        local AssetData = CustomImageManagerAssets[AssetName]
        if AssetData.Id then
            return AssetData.Id
        end

        local AssetID = string.format("rbxassetid://%s", AssetData.RobloxId)

        if getcustomasset then
            local Success, NewID = pcall(getcustomasset, AssetData.Path)

            if Success and NewID then
                AssetID = NewID
            end
        end

        AssetData.Id = AssetID
        return AssetID
    end

    function CustomImageManager.DownloadAsset(AssetName: string, ForceRedownload: boolean?)
        if not getcustomasset or not writefile or not isfile then
            return false, "missing functions"
        end

        local AssetData = CustomImageManagerAssets[AssetName]

        RecursiveCreatePath(AssetData.Path, true)

        if ForceRedownload ~= true and isfile(AssetData.Path) then
            return true, nil
        end

        local success, errorMessage = pcall(function()
            writefile(AssetData.Path, game:HttpGet(AssetData.URL))
        end)

        return success, errorMessage
    end

    for AssetName, _ in CustomImageManagerAssets do
        CustomImageManager.DownloadAsset(AssetName)
    end
end

local Library = {
    LocalPlayer = LocalPlayer,
    IsRobloxFocused = true,

    --// Device \\--
    DevicePlatform = nil,
    IsMobile = false,

    --// Obsidian Windows \\--
    ScreenGui = nil,
    Floats = nil,
    Overlay = nil,

    Window = nil,
    WindowContainer = nil,

    --// Search \\--
    SearchText = "",
    Searching = false,
    GlobalSearch = false,
    LastSearchTab = nil,

    --// Tabs \\--
    ActiveTab = nil,
    PreviousTab = nil,
    Tabs = {},
    TabButtons = {},

    --// Dependency Boxes \\--
    DependencyBoxes = {},

    --// Keybinds Frame \\--
    KeybindFrame = nil,
    KeybindContainer = nil,
    KeybindToggles = {},
    KeybindMenu = nil,

    --// Notifications \\--
    Notifications = {},
    NotifySide = "Right",
    NotifyTweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),

    --// Dialogues \\--
    Dialogues = {},
    ActiveDialog = nil,

    --// Loading Window \\--
    ActiveLoading = nil,

    --// Context Menu \\--
    ContextMenus = {}, 

    --// Corners \\--
    Corners = {},
    SpecificCorners = {},

    --// Animations \\--
    TweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),

    TabTransitionInfo = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    TabSwipeOffset = 26,
    TabSwipeFrom = "bottom",

    WindowAnimationInfo = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    DropdownTransitionInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    KeyPickerTransitionInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),

    GroupboxTweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    RotatingChevronTweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),

    Animations = {
        ToggleWindow = false,
        TabSwitch = false,
        Groupbox = false,
        Dropdown = false,
        KeyPicker = false
    },

    --// States \\--
    Toggled = false,
    Unloaded = false,

    --// Elements \\--
    Labels = Labels,
    Buttons = Buttons,
    Toggles = Toggles,
    Options = Options,

    --// Options \\--
    ToggleKeybind = Enum.KeyCode.RightControl,
    ShowToggleFrameInKeybinds = true,

    NotifyOnError = false,
    ShowCustomCursor = true,
    ForceCheckbox = false,

    CantDragForced = false,
    DraggableElements = {},

    --// Pop Out \\--
    PopOutSnapDistance = 80,
    PopOutDragThreshold = 8,
    PopOutHoldTime = 0.15,

    --// Signals \\--
    Signals = {},
    UnloadSignals = {},

    OriginalMinSize = Vector2.new(480, 360),
    MinSize = Vector2.new(480, 360),
    DPIScale = 1,
    CornerRadius = 12,

    --// Scheme \\--
    IsLightTheme = false,
    Scheme = {
        BackgroundColor = Color3.fromRGB(17, 17, 18),
        MainColor = Color3.fromRGB(42, 42, 46),
        AccentColor = Color3.fromRGB(240, 240, 243),
        OutlineColor = Color3.fromRGB(58, 58, 63),
        FontColor = Color3.fromRGB(244, 244, 246),
        Font = Font.fromEnum(Enum.Font.GothamMedium),

        RedColor = Color3.fromRGB(255, 50, 50),
        DestructiveColor = Color3.fromRGB(220, 38, 38),
        DarkColor = Color3.new(0, 0, 0),
        WhiteColor = Color3.new(1, 1, 1),

        BackgroundImage = ""
    },

    --// Registry \\--
    Registry = {},
    Scales = {},
    ScalesOffset = {},

    --// Mouse \\--
    OriginalMouseIconEnabled = UserInputService.MouseIconEnabled,
    ShowCursorBinding = string.sub(tostring({}), 10),

    --// Image Manager \\--
    ImageManager = CustomImageManager,

    --// Misc \\--
    Notify = nil, Toggle = nil -- we love luau lsp
}

if RunService:IsStudio() then
    if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
        Library.IsMobile = true
        Library.OriginalMinSize = Vector2.new(480, 240)
    else
        Library.IsMobile = false
        Library.OriginalMinSize = Vector2.new(480, 360)
    end
else
    pcall(function()
        Library.DevicePlatform = UserInputService:GetPlatform()
    end)

    Library.IsMobile = (Library.DevicePlatform == Enum.Platform.Android or Library.DevicePlatform == Enum.Platform.IOS)
    Library.OriginalMinSize = Library.IsMobile and Vector2.new(480, 240) or Vector2.new(480, 360)
end

--// Lilium Theme \\--
do
    -- Optional: upload the two images to Roblox yourself and put their asset ids here.
    -- With 0, the built-in copies are saved to the Lilium folder and loaded from there.
    local LogoId = 0
    local BackgroundId = 0

    local function Decode(Data: string): string
        local Alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
        local Map = {}
        for i = 1, 64 do
            Map[string.byte(Alphabet, i)] = i - 1
        end

        local Out, Buffer, Bits = {}, 0, 0
        for i = 1, #Data do
            local Value = Map[string.byte(Data, i)]
            if Value then
                Buffer = Buffer * 64 + Value
                Bits += 6
                if Bits >= 8 then
                    Bits -= 8
                    local Divisor = 2 ^ Bits
                    table.insert(Out, string.char(math.floor(Buffer / Divisor)))
                    Buffer = Buffer % Divisor
                end
            end
        end

        return table.concat(Out)
    end

    local function Load(Id: number, Path: string, Data: string): string?
        if Id ~= 0 then
            return "rbxassetid://" .. tostring(Id)
        end
        if not (writefile and getcustomasset) then
            return nil
        end

        local Success, Result = pcall(function()
            if isfolder and makefolder and not isfolder("Lilium") then
                makefolder("Lilium")
            end
            if not (isfile and isfile(Path)) then
                writefile(Path, Decode(Data))
            end
            return getcustomasset(Path)
        end)

        return if Success then Result else nil
    end

    Library.LiliumLogo = Load(LogoId, "Lilium/logo.png", [[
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
YII=
]])
    Library.LiliumBackground = Load(BackgroundId, "Lilium/lines.png", [[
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
]])
end

local Templates = {
    --// UI \\--
    Frame = {
        BorderSizePixel = 0,
    },
    ImageLabel = {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    },
    ImageButton = {
        AutoButtonColor = false,
        BorderSizePixel = 0,
    },
    ScrollingFrame = {
        BorderSizePixel = 0,
    },
    TextLabel = {
        BorderSizePixel = 0,
        FontFace = "Font",
        RichText = true,
        TextColor3 = "FontColor",
    },
    TextButton = {
        AutoButtonColor = false,
        BorderSizePixel = 0,
        FontFace = "Font",
        RichText = true,
        TextColor3 = "FontColor",
    },
    TextBox = {
        BorderSizePixel = 0,
        FontFace = "Font",
        PlaceholderColor3 = function()
            local H, S, V = Library.Scheme.FontColor:ToHSV()
            return Color3.fromHSV(H, S, V / 2)
        end,
        Text = "",
        TextColor3 = "FontColor",
    },
    UIListLayout = {
        SortOrder = Enum.SortOrder.LayoutOrder,
    },
    UIStroke = {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    },

    --// Library \\--
    Window = {
        Title = "Lilium",
        Footer = "Lilium",
        Icon = Library.LiliumLogo,

        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(720, 600),
        IconSize = UDim2.fromOffset(38, 38),

        AutoShow = true,
        Center = true,
        Resizable = true,
        AlwaysOnTop = false,

        --// Window Snapping \\--
        Snapping = false,
        SnapDistance = 28,
        SnapMargin = 8,
        SnapAvoidCoreGui = true,

        SearchbarSize = UDim2.fromScale(1, 1),
        GlobalSearch = false,

        CornerRadius = 12,
        NotifySide = "Right",
        ShowCustomCursor = true,

        Font = Enum.Font.GothamMedium,
        ToggleKeybind = Enum.KeyCode.RightControl,

        ShowMobileButtons = true,
        MobileButtonsSide = "Left",

        UnlockMouseWhileOpen = true,

        EnableSidebarResize = false,
        EnableCompacting = true,
        DisableCompactingSnap = false,
        SidebarCompacted = false,
        MinContainerWidth = 256,

        --// Snapping \\--
        MinSidebarWidth = 128,
        SidebarCompactWidth = 48,
        SidebarCollapseThreshold = 0.5,

        --// Dragging \\--
        CompactWidthActivation = 128,

        --// Background \\--
        BackgroundImage = "",

        --// Animations \\--
        Animations = {
            ToggleWindow = false,
            TabSwitch = false,
            Groupbox = false,
            Dropdown = false,
            KeyPicker = false,
        },

        TabTransitionTime = 0.22,
        TabSwipeOffset = 26,
        TabSwipeFrom = "bottom",
        TabButtonsStyle = {
            Gap = 0,
            Padding = 0,
            CornerRadius = 0,
            Indicator = true,
            IndicatorWidth = 2,
            IndicatorHeight = 20,
        },
    },
    Groupbox = {
        Side = 1,
        Name = "Groupbox",
        IconName = nil,
        Description = nil,
        Visible = true,
        Collapsed = false,
        DisableCollapsing = false,
        MaxHeight = nil,
        PopOut = true,
        MaxPopOutHeight = nil,
        PopOutWidth = nil,
    },
    Tabbox = {
        Side = 1,
        Name = nil,
        MaxHeight = nil,
        PopOut = true,
        MaxPopOutHeight = nil,
        PopOutWidth = nil,
    },
    Settings = {
        Width = nil,
    },
    Dialog = {
        Title = "Dialog",
        Description = "Description",
        AutoDismiss = true,
        OutsideClickDismiss = true,
        FooterButtons = {}
    },
    Loading = {
        Title = "Lilium",
        Icon = Library.LiliumLogo,
        IconSize = UDim2.fromOffset(30, 30),

        LoadingIcon = CustomImageManager.GetAsset("LoadingIcon"),
        LoadingIconColor = nil,
        LoadingIconTweenTime = 1,

        CurrentStep = 0,
        TotalSteps = 10,

        ShowSidebar = false,
        AutoResizeHeight = false,
        AlwaysOnTop = true,

        WindowWidth = 450,
        WindowHeight = 275,

        ContentWidth = 450,
        SidebarWidth = 250,
    },
    Toggle = {
        Text = "Toggle",
        Default = false,

        Callback = function() end,
        Changed = function() end,

        Risky = false,
        Disabled = false,
        Visible = true,
    },
    Input = {
        Text = "Input",
        Default = "",
        Finished = false,
        Numeric = false,
        ClearTextOnFocus = true,
        ClearTextOnBlur = false,
        Placeholder = "",
        AllowEmpty = true,
        EmptyReset = "---",

        Callback = function() end,
        Changed = function() end,
        VerifyValue = nil,

        Disabled = false,
        Visible = true,
    },
    Slider = {
        Text = "Slider",
        Default = 0,
        Min = 0,
        Max = 100,
        Rounding = 0,

        Prefix = "",
        Suffix = "",

        Callback = function() end,
        Changed = function() end,

        Disabled = false,
        Visible = true,

        AllowRightClickInput = true
    },
    Dropdown = {
        Values = {},
        DisabledValues = {},
        ValueImages = {},

        Multi = false,
        DragSelect = false,
        MaxVisibleDropdownItems = 8,
        KeepDisabledValuePosition = false,
        AutoWidth = false,

        Callback = function() end,
        Changed = function() end,

        Disabled = false,
        Visible = true,
    },
    Viewport = {
        Object = nil,
        Camera = nil,
        Clone = true,
        AutoFocus = true,
        Interactive = false,
        Height = 200,
        Visible = true,
    },
    Image = {
        Image = "",
        Transparency = 0,
        BackgroundTransparency = 0,
        Color = Color3.new(1, 1, 1),
        RectOffset = Vector2.zero,
        RectSize = Vector2.zero,
        ScaleType = Enum.ScaleType.Fit,
        Height = 200,
        Visible = true,
    },
    Video = {
        Video = "",
        Looped = false,
        Playing = false,
        Volume = 1,
        Height = 200,
        Visible = true,
    },
    UIPassthrough = {
        Instance = nil,
        Height = 24,
        Visible = true,
    },

    --// Addons \\-
    KeyPicker = {
        Text = "KeyPicker",

        Default = "None",
        DefaultModifiers = {},

        Blacklisted = {},
        BlacklistedModifiers = {},
        Whitelisted = {},
        WhitelistedModifiers = {},

        Mode = "Toggle",
        Modes = { "Always", "Toggle", "Hold" },
        SyncToggleState = false,

        Callback = function() end,
        ChangedCallback = function() end,
        Changed = function() end,
        Clicked = function() end,
    },
    ColorPicker = {
        Default = Color3.new(1, 1, 1),

        Resizable = true,

        Callback = function() end,
        Changed = function() end,
    },
}

local Places = {
    Bottom = { 0, 1 },
    Right = { 1, 0 },
}
local Sizes = {
    Left = { 0.5, 1 },
    Right = { 0.5, 1 },
}
local SideIndex = {
    left = 1,
    right = 2,
}

--// Scheme Functions \\--
local SchemeReplaceAlias = {
    RedColor = "Red",
    WhiteColor = "White",
    DarkColor = "Dark"
}

local SchemeAlias = {
    Red = "RedColor",
    White = "WhiteColor",
    Dark = "DarkColor"
}

local function GetSchemeValue(Index)
    if not Index then
        return nil
    end

    local ReplaceAliasIndex = SchemeReplaceAlias[Index]
    if ReplaceAliasIndex and Library.Scheme[ReplaceAliasIndex] ~= nil then
        Library.Scheme[Index] = Library.Scheme[ReplaceAliasIndex]
        Library.Scheme[ReplaceAliasIndex] = nil

        return Library.Scheme[Index]
    end

    local AliasIndex = SchemeAlias[Index]
    if AliasIndex and Library.Scheme[AliasIndex] ~= nil then
        warn(string.format("Scheme Value %q is deprecated, please use %q instead.", Index, AliasIndex))
        return Library.Scheme[AliasIndex]
    end

    return Library.Scheme[Index]
end

local function GetTextStrokeColor(): Color3
    local Color = Library.Scheme.FontColor
    return (Color.R * 0.299 + Color.G * 0.587 + Color.B * 0.114) > 0.5 and Library.Scheme.DarkColor or Library.Scheme.WhiteColor
end

--// Basic Functions \\--
local function WaitForEvent(Event, Timeout, Condition)
    local Bindable = Instance.new("BindableEvent")
    local Connection = Event:Once(function(...)
        if not Condition or typeof(Condition) == "function" and Condition(...) then
            Bindable:Fire(true)
        else
            Bindable:Fire(false)
        end
    end)
    task.delay(Timeout, function()
        Connection:Disconnect()
        Bindable:Fire(false)
    end)

    local Result = Bindable.Event:Wait()
    Bindable:Destroy()

    return Result
end

local function IsMouseInput(Input: InputObject, IncludeM2: boolean?)
    return Input.UserInputType == Enum.UserInputType.MouseButton1
        or (IncludeM2 == true and Input.UserInputType == Enum.UserInputType.MouseButton2)
        or Input.UserInputType == Enum.UserInputType.Touch
end
local function IsClickInput(Input: InputObject, IncludeM2: boolean?)
    return IsMouseInput(Input, IncludeM2)
        and Input.UserInputState == Enum.UserInputState.Begin
        and Library.IsRobloxFocused
end
local function IsHoverInput(Input: InputObject)
    return (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch)
        and Input.UserInputState == Enum.UserInputState.Change
end
local function IsDragInput(Input: InputObject, IncludeM2: boolean?)
    return IsMouseInput(Input, IncludeM2)
        and (Input.UserInputState == Enum.UserInputState.Begin or Input.UserInputState == Enum.UserInputState.Change)
        and Library.IsRobloxFocused
end
local function IsMouseClickInput(Input: InputObject)
    return Input.UserInputType == Enum.UserInputType.MouseButton1 or
        Input.UserInputType == Enum.UserInputType.MouseButton2 or
        Input.UserInputType == Enum.UserInputType.MouseButton3
end
local function IsMovementInput(Input: InputObject)
    return (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch)
        and Library.IsRobloxFocused
end

local function GetTableSize(Table: { [any]: any })
    local Size = 0

    for _, _ in Table do
        Size += 1
    end

    return Size
end
local function IsSequentialArray(Table: { [any]: any })
    for Key in Table do
        if typeof(Key) ~= "number" or Key < 1 or Key % 1 ~= 0 then
            return false
        end
    end

    return true
end

local function IsDropdownDivider(Value: any): boolean
    return typeof(Value) == "table" and Value.DropdownDivider == true
end

function Library:DropdownDivider(Title: string?)
    return { DropdownDivider = true, Title = Title }
end

local function StopTween(Tween: TweenBase, Destroy: boolean?)
    if not Tween then
        return
    end

    if Tween.PlaybackState == Enum.PlaybackState.Playing then
        Tween:Cancel()
    end

    if Destroy == true then
        pcall(Tween.Destroy, Tween)
    end
end

local function Trim(Text: string)
    return Text:match("^%s*(.-)%s*$")
end
local function Round(Value, Rounding)
    assert(Rounding >= 0, "Invalid rounding number.")

    if Rounding == 0 then
        return math.floor(Value)
    end

    return tonumber(string.format("%." .. Rounding .. "f", Value))
end

--// Fuzzy Search \\--
local function LowerText(Text: string): string
    return (Text:lower():gsub("[\195\206\208][\128-\191]", function(Char)
        local Code = utf8.codepoint(Char)
        if (Code >= 0xC0 and Code <= 0xDE and Code ~= 0xD7) or (Code >= 0x391 and Code <= 0x3AB) or (Code >= 0x410 and Code <= 0x42F) then
            return utf8.char(Code + 32)
        elseif Code >= 0x400 and Code <= 0x40F then
            return utf8.char(Code + 80)
        end

        return Char
    end))
end

local function FuzzyScore(Text: string, Search: string): (boolean, number)
    if Search == "" then
        return true, 0
    end
    if Text == "" then
        return false, 0
    end

    --// Fast path: literal substring match (also the best possible score) \\--
    local ExactIdx = Text:find(Search, 1, true)
    if ExactIdx then
        local PrevChar = ExactIdx > 1 and Text:sub(ExactIdx - 1, ExactIdx - 1) or ""
        local AtBoundary = ExactIdx == 1 or PrevChar:match("[%s%p_]") ~= nil

        return true, 1e5 - ExactIdx + (AtBoundary and 500 or 0) + (Search:len() * 5)
    end

    --// Fallback: fuzzy, in-order, non-consecutive character matching \\--
    local TextChars, SearchChars = {}, {}
    for Char in Text:gmatch(utf8.charpattern) do table.insert(TextChars, Char) end
    for Char in Search:gmatch(utf8.charpattern) do table.insert(SearchChars, Char) end

    local TextLen, SearchLen = #TextChars, #SearchChars
    if SearchLen > TextLen then
        return false, 0
    end

    local SearchIdx = 1
    local Score = 0
    local RunLength = 0
    local LastMatchIdx = 0

    for TextIdx = 1, TextLen do
        if SearchIdx > SearchLen then
            break
        end

        if TextChars[TextIdx] == SearchChars[SearchIdx] then
            local PrevChar = TextIdx > 1 and TextChars[TextIdx - 1] or ""
            local AtBoundary = TextIdx == 1 or PrevChar:match("[%s%p_]") ~= nil

            RunLength = (LastMatchIdx == TextIdx - 1) and (RunLength + 1) or 1
            Score += 1 + (AtBoundary and 6 or 0) + math.min(RunLength - 1, 5) * 3

            LastMatchIdx = TextIdx
            SearchIdx += 1
        end
    end

    if SearchIdx <= SearchLen then
        return false, 0 --// Not every Search character was found, in order
    end

    Score -= (LastMatchIdx - SearchLen) * 0.05 --// Slightly favour tighter matches
    return true, Score
end

local function NormalizeSearch(Search: string): string
    return (Search:gsub("%s+", ""))
end

local function TryFuzzyMatch(Text: any, Search: string): (boolean, number)
    if typeof(Text) ~= "string" or Text == "" then
        return false, 0
    end

    return FuzzyScore(LowerText(Text), Search)
end

local function FuzzyMatchScore(Text: any, Search: string): number
    if typeof(Text) ~= "string" or Text == "" then
        return 0
    end

    local Normalized = NormalizeSearch(LowerText(Text))
    local Matched, Score = FuzzyScore(Normalized, Search)
    if not Matched then
        return 0
    end

    if Normalized == Search then
        Score += 1000
    end

    return Score
end

local function MatchesSearch(ElementInfo, Search: string, ForceMatch: boolean?): boolean
    if not ElementInfo then
        return false
    end
    if ForceMatch then
        return true
    end

    if TryFuzzyMatch(ElementInfo.Text, Search) then
        return true
    end
    if TryFuzzyMatch(ElementInfo.Tooltip, Search) then
        return true
    end
    if TryFuzzyMatch(ElementInfo.DisabledTooltip, Search) then
        return true
    end

    --// Optional: search inside Dropdown value lists, so e.g. searching a specific option name reveals the Dropdown that contains it \\--
    if typeof(ElementInfo.Values) == "table" then
        local Checked = 0
        for Key, Value in ElementInfo.Values do
            Checked += 1
            if Checked > 200 then
                break
            end

            if IsDropdownDivider(Value) then
                continue
            end

            if TryFuzzyMatch(Value, Search) or (typeof(Value) ~= "string" and TryFuzzyMatch(tostring(Value), Search)) then
                return true
            end
            if typeof(Key) == "string" and TryFuzzyMatch(Key, Search) then
                return true
            end
        end
    end

    return false
end

local function GetPlayers(ExcludeLocalPlayer: boolean?)
    local PlayerList = Players:GetPlayers()

    if ExcludeLocalPlayer then
        local Idx = table.find(PlayerList, LocalPlayer)
        if Idx then
            table.remove(PlayerList, Idx)
        end
    end

    table.sort(PlayerList, function(Player1, Player2)
        return Player1.Name:lower() < Player2.Name:lower()
    end)

    return PlayerList
end
local function GetTeams()
    local TeamList = Teams:GetTeams()

    table.sort(TeamList, function(Team1, Team2)
        return Team1.Name:lower() < Team2.Name:lower()
    end)

    return TeamList
end

--// Deferred Layout \\--
local QueuedResizes = {}
local ResizeFlushQueued = false
local SearchUpdateQueued = false
local DependencyUpdateQueued = false

local function IsTabShown(Tab): boolean
    if Tab.ParentTab then
        return Tab.ParentTab.ActiveSubTab == Tab and Library.ActiveTab == Tab.ParentTab
    end

    return Library.ActiveTab == Tab
end

local function FlushResizes()
    ResizeFlushQueued = false

    local Boxes = QueuedResizes
    QueuedResizes = {}

    if Library.Unloaded then
        return
    end

    for Box in Boxes do
        if not Box.Destroyed then
            Box:Resize()
        end
    end
end

local function QueueResize(Box)
    if not Box or Box.Destroyed or not Box.Resize then
        return
    end

    local Tab = Box.Tab
    if not Box.PoppedOut and typeof(Tab) == "table" and Tab.Groupboxes and not IsTabShown(Tab) then
        Tab.DirtyBoxes = Tab.DirtyBoxes or {}
        Tab.DirtyBoxes[Box] = true
        return
    end

    QueuedResizes[Box] = true
    if ResizeFlushQueued then
        return
    end

    ResizeFlushQueued = true
    task.defer(FlushResizes)
end

local function FlushTabLayout(Tab)
    if not Tab then
        return
    end

    local Boxes = Tab.DirtyBoxes
    if Boxes then
        Tab.DirtyBoxes = nil

        for Box in Boxes do
            if not Box.Destroyed then
                Box:Resize(true)
            end
        end
    end

    if Tab.ActiveSubTab then
        FlushTabLayout(Tab.ActiveSubTab)
    end
end

local function QueueSearchUpdate()
    if SearchUpdateQueued then
        return
    end

    SearchUpdateQueued = true
    task.defer(function()
        SearchUpdateQueued = false

        if Library.Searching and not Library.Unloaded then
            Library:UpdateSearch(Library.SearchText)
        end
    end)
end

function Library:UpdateDependencyBoxes(Immediate: boolean?)
    if not Immediate then
        if DependencyUpdateQueued then
            return
        end

        DependencyUpdateQueued = true
        task.defer(Library.UpdateDependencyBoxes, Library, true)
        return
    end

    DependencyUpdateQueued = false
    if Library.Unloaded then
        return
    end

    for _, Depbox in Library.DependencyBoxes do
        Depbox:Update(true)
    end

    if Library.Searching then
        Library:UpdateSearch(Library.SearchText)
    end
end

function Library:UpdateAddons(Parent)
    if not Parent or not Parent.Addons then
        return
    end

    for _, Addon in Parent.Addons do
        Addon:Update()
    end
end

local function CheckDepbox(Box, Search, ForceVisible: boolean?)
    local VisibleElements = 0
    local BestScore = 0

    for _, ElementInfo in Box.Elements do
        if ElementInfo.Type == "Divider" then
            ElementInfo.Holder.Visible = false
            continue
        elseif ElementInfo.SubButton then
            --// Check if any of the Buttons Name matches with Search
            local Visible = false

            --// Check if Search matches Element's Name and if Element is Visible
            if MatchesSearch(ElementInfo, Search, ForceVisible) and ElementInfo.Visible then
                Visible = true
                BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.Text, Search))
            else
                ElementInfo.Base.Visible = false
            end
            if MatchesSearch(ElementInfo.SubButton, Search, ForceVisible) and ElementInfo.SubButton.Visible then
                Visible = true
                BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.SubButton.Text, Search))
            else
                ElementInfo.SubButton.Base.Visible = false
            end
            ElementInfo.Holder.Visible = Visible
            if Visible then
                VisibleElements += 1
            end

            continue
        end

        --// Check if Search matches Element's Name and if Element is Visible
        if ElementInfo.Text and MatchesSearch(ElementInfo, Search, ForceVisible) and ElementInfo.Visible then
            ElementInfo.Holder.Visible = true
            VisibleElements += 1
            BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.Text, Search))
        else
            ElementInfo.Holder.Visible = false
        end
    end

    for _, Depbox in Box.DependencyBoxes do
        if not Depbox.Visible then
            continue
        end

        local DepVisible, DepScore = CheckDepbox(Depbox, Search, ForceVisible)
        VisibleElements += DepVisible
        if DepScore > BestScore then
            BestScore = DepScore
        end
    end

    Box.Holder.Visible = VisibleElements > 0
    return VisibleElements, BestScore
end
local function RestoreDepbox(Box)
    for _, ElementInfo in Box.Elements do
        ElementInfo.Holder.Visible = ElementInfo.Visible ~= false

        if ElementInfo.SubButton then
            ElementInfo.Base.Visible = ElementInfo.Visible
            ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
        end
    end

    for _, Depbox in Box.DependencyBoxes do
        RestoreDepbox(Depbox)
    end

    Box.Holder.Visible = Box.Visible
    if Box.Visible then
        Box:Resize()
    end
end

--// Pop Out
function SyncPopOutVisibility(Box: any)
    if not Box.PopOutFloat then
        return
    end

    Box.PopOutFloat.Visible = Box.BoxHolder.Visible ~= false and Box.Visible ~= false
end

local function RegisterPopOutClone(Source: Instance, Clone: Instance)
    local SourceProps = Library.Registry[Source]
    if SourceProps then
        local CloneProps = {}
        for Property, Index in SourceProps do
            if Property ~= "FontFace" then
                CloneProps[Property] = Index
            end
        end
        if next(CloneProps) then
            Library.Registry[Clone] = CloneProps
        end
    end

    local SourceChildren = Source:GetChildren()
    local CloneChildren = Clone:GetChildren()
    for Index = 1, math.min(#SourceChildren, #CloneChildren) do
        RegisterPopOutClone(SourceChildren[Index], CloneChildren[Index])
    end
end

local function DimPopOutClone(Root: GuiObject)
    for _, Descendant in Root:QueryDescendants("TextLabel, TextButton, TextBox") do
        Descendant.TextTransparency = math.max(Descendant.TextTransparency, 0.45)
    end

    for _, Descendant in Root:QueryDescendants("ImageLabel, ImageButton") do
        Descendant.ImageTransparency = math.max(Descendant.ImageTransparency, 0.45)
    end

    for _, Descendant in Root:QueryDescendants("GuiButton") do
        Descendant.Active = false
        Descendant.AutoButtonColor = false
    end
end

local function IsScreenPointOutsideMain(Point: Vector2): boolean
    local MainFrame = Library.Window and Library.Window.MainFrame
    if not MainFrame or not Library.Toggled or not MainFrame.Visible then
        return true
    end

    return not Library:MouseIsOverFrame(MainFrame, Point)
end

local function GetTopFloatAt(Point: Vector2): GuiObject?
    local Best: GuiObject? = nil
    local BestOrder = -math.huge
    local Floats = Library.Floats

    for _, Surface in Library.DraggableElements do
        if not Surface or not Surface.Parent or not Surface.Visible then
            continue
        end
        if Floats and Surface.Parent ~= Floats then
            continue
        end
        if not Library:MouseIsOverFrame(Surface, Point) then
            continue
        end

        local SiblingIndex = tonumber(select(2, pcall(function() return Surface:GetSiblingIndex() end))) or 0
        local Order = Surface.ZIndex * 100000 + SiblingIndex
        if Order >= BestOrder then
            BestOrder = Order
            Best = Surface
        end
    end

    return Best
end

local function GetPopOutBodyMaxHeight(Box: any, Reserved: number): number
    local Float = Box.PopOutFloat
    local ScreenGui = Library.ScreenGui
    if not Float or not ScreenGui then
        return math.huge
    end

    local Gap = 12 * Library.DPIScale
    local MaxBottom = ScreenGui.AbsolutePosition.Y + ScreenGui.AbsoluteSize.Y - Gap
    local Available = math.min(MaxBottom - Float.AbsolutePosition.Y, ScreenGui.AbsoluteSize.Y * 0.9)
    local ScreenMax = math.max(0, Available / Library.DPIScale - Reserved)

    local CustomMax = Box.PopOutMaxHeight
    if typeof(CustomMax) == "number" then
        return math.min(ScreenMax, math.max(0, CustomMax))
    end

    return ScreenMax
end

--// Search
local function ApplySearchToTab(Tab, Search)
    if not Tab then
        return false, 0
    end

    local HasVisible = false
    local BestScore = 0

    --// If the Tab itself matches Search (by name/description), don't filter out its contents -- pull everything in the Tab along with it \\--
    local TabMatches = TryFuzzyMatch(Tab.Name, Search) or TryFuzzyMatch(Tab.Description, Search)
    BestScore = math.max(BestScore, FuzzyMatchScore(Tab.Name, Search), FuzzyMatchScore(Tab.Description, Search))

    for _, Groupbox in Tab.Groupboxes do
        if Groupbox.Visible == false then
            continue
        end

        --// Optional: matching the Groupbox's own name/description reveals every element inside it, without needing each one to match too
        local GroupboxMatches = TabMatches or (TryFuzzyMatch(Groupbox.Name, Search) or TryFuzzyMatch(Groupbox.Description, Search))
        BestScore = math.max(BestScore, FuzzyMatchScore(Groupbox.Name, Search), FuzzyMatchScore(Groupbox.Description, Search))

        local VisibleElements = 0
        for _, ElementInfo in Groupbox.Elements do
            if ElementInfo.Type == "Divider" then
                ElementInfo.Holder.Visible = false
                continue
            elseif ElementInfo.SubButton then
                --// Check if any of the Buttons Name matches with Search
                local Visible = false
                if MatchesSearch(ElementInfo, Search, GroupboxMatches) and ElementInfo.Visible then
                    Visible = true
                    BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.Text, Search))
                else
                    ElementInfo.Base.Visible = false
                end

                if MatchesSearch(ElementInfo.SubButton, Search, GroupboxMatches) and ElementInfo.SubButton.Visible then
                    Visible = true
                    BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.SubButton.Text, Search))
                else
                    ElementInfo.SubButton.Base.Visible = false
                end

                ElementInfo.Holder.Visible = Visible
                if Visible then
                    VisibleElements += 1
                end

                continue
            end

            --// Check if Search matches Element's Name and if Element is Visible
            if ElementInfo.Text and MatchesSearch(ElementInfo, Search, GroupboxMatches) and ElementInfo.Visible then
                ElementInfo.Holder.Visible = true
                VisibleElements += 1
                BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.Text, Search))
            else
                ElementInfo.Holder.Visible = false
            end
        end

        for _, Depbox in Groupbox.DependencyBoxes do
            if not Depbox.Visible then
                continue
            end

            local DepVisible, DepScore = CheckDepbox(Depbox, Search, GroupboxMatches)
            VisibleElements += DepVisible
            if DepScore > BestScore then
                BestScore = DepScore
            end
        end

        --// Update Groupbox Size and Visibility if found any element
        if VisibleElements > 0 then
            QueueResize(Groupbox)
            HasVisible = true
        end
        Groupbox.BoxHolder.Visible = VisibleElements > 0
        SyncPopOutVisibility(Groupbox)
    end

    for _, Tabbox in Tab.Tabboxes do
        local VisibleTabs = 0
        local VisibleElements = {}
        local SubTabScores = {}

        for _, SubTab in Tabbox.Tabs do
            VisibleElements[SubTab] = 0

            --// Optional: matching a Tabbox sub-tab's own name reveals every element inside it, without needing each one to match too
            local SubTabMatches = TabMatches or TryFuzzyMatch(SubTab.Name, Search)
            local SubScore = FuzzyMatchScore(SubTab.Name, Search)
            BestScore = math.max(BestScore, SubScore)

            for _, ElementInfo in SubTab.Elements do
                if ElementInfo.Type == "Divider" then
                    ElementInfo.Holder.Visible = false
                    continue
                elseif ElementInfo.SubButton then
                    --// Check if any of the Buttons Name matches with Search
                    local Visible = false
                    if MatchesSearch(ElementInfo, Search, SubTabMatches) and ElementInfo.Visible then
                        Visible = true
                        local ElementScore = FuzzyMatchScore(ElementInfo.Text, Search)
                        SubScore = math.max(SubScore, ElementScore)
                        BestScore = math.max(BestScore, ElementScore)
                    else
                        ElementInfo.Base.Visible = false
                    end

                    if MatchesSearch(ElementInfo.SubButton, Search, SubTabMatches) and ElementInfo.SubButton.Visible then
                        Visible = true
                        local ElementScore = FuzzyMatchScore(ElementInfo.SubButton.Text, Search)
                        SubScore = math.max(SubScore, ElementScore)
                        BestScore = math.max(BestScore, ElementScore)
                    else
                        ElementInfo.SubButton.Base.Visible = false
                    end

                    ElementInfo.Holder.Visible = Visible
                    if Visible then
                        VisibleElements[SubTab] += 1
                    end

                    continue
                end

                --// Check if Search matches Element's Name and if Element is Visible
                if ElementInfo.Text and MatchesSearch(ElementInfo, Search, SubTabMatches) and ElementInfo.Visible then
                    ElementInfo.Holder.Visible = true
                    VisibleElements[SubTab] += 1
                    local ElementScore = FuzzyMatchScore(ElementInfo.Text, Search)
                    SubScore = math.max(SubScore, ElementScore)
                    BestScore = math.max(BestScore, ElementScore)
                else
                    ElementInfo.Holder.Visible = false
                end
            end

            for _, Depbox in SubTab.DependencyBoxes do
                if not Depbox.Visible then
                    continue
                end

                local DepVisible, DepScore = CheckDepbox(Depbox, Search, SubTabMatches)
                VisibleElements[SubTab] += DepVisible
                SubScore = math.max(SubScore, DepScore)
                BestScore = math.max(BestScore, DepScore)
            end

            SubTabScores[SubTab] = SubScore
        end

        local BestSubTab = nil
        local BestSubScore = -1

        for SubTab, Visible in VisibleElements do
            SubTab.ButtonHolder.Visible = Visible > 0
            if Visible > 0 then
                VisibleTabs += 1
                HasVisible = true

                local SubScore = SubTabScores[SubTab] or 0
                if SubScore > BestSubScore then
                    BestSubScore = SubScore
                    BestSubTab = SubTab
                end
            end
        end

        local ActiveSubTab = Tabbox.ActiveTab
        local ActiveSubVisible = ActiveSubTab and (VisibleElements[ActiveSubTab] or 0) > 0
        local ActiveSubScore = ActiveSubTab and (SubTabScores[ActiveSubTab] or -1) or -1

        if ActiveSubVisible and ActiveSubScore >= BestSubScore then
            ActiveSubTab:Resize()
        elseif BestSubTab then
            BestSubTab:Show()
        end

        --// Update Tabbox Visibility if any visible
        Tabbox.BoxHolder.Visible = VisibleTabs > 0
        SyncPopOutVisibility(Tabbox)
    end

    return HasVisible, BestScore
end

local function ResetTab(Tab)
    if not Tab then
        return
    end

    for _, Groupbox in Tab.Groupboxes do
        for _, ElementInfo in Groupbox.Elements do
            ElementInfo.Holder.Visible = ElementInfo.Visible ~= false

            if ElementInfo.SubButton then
                ElementInfo.Base.Visible = ElementInfo.Visible
                ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
            end
        end

        for _, Depbox in Groupbox.DependencyBoxes do
            RestoreDepbox(Depbox)
        end

        QueueResize(Groupbox)
        Groupbox.BoxHolder.Visible = Groupbox.Visible ~= false
        SyncPopOutVisibility(Groupbox)
    end

    for _, Tabbox in Tab.Tabboxes do
        for _, SubTab in Tabbox.Tabs do
            for _, ElementInfo in SubTab.Elements do
                ElementInfo.Holder.Visible = ElementInfo.Visible ~= false

                if ElementInfo.SubButton then
                    ElementInfo.Base.Visible = ElementInfo.Visible
                    ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
                end
            end

            for _, Depbox in SubTab.DependencyBoxes do
                RestoreDepbox(Depbox)
            end

            SubTab.ButtonHolder.Visible = true
        end

        if Tabbox.ActiveTab then
            Tabbox.ActiveTab:Resize()
        end
        Tabbox.BoxHolder.Visible = true
        SyncPopOutVisibility(Tabbox)
    end
end

function Library:UpdateSearch(SearchText)
    Library.SearchText = SearchText

    local TabsToSearch = {}
    for _, Tab in Library.Tabs do
        if typeof(Tab) == "table" and not Tab.IsKeyTab and not Tab.IsCustomTab and not Tab.HasSubTabs then
            table.insert(TabsToSearch, Tab)
        end
    end

    for _, Tab in TabsToSearch do
        ResetTab(Tab)
    end

    local Search = NormalizeSearch(LowerText(SearchText))
    if Trim(Search) == "" then
        Library.Searching = false
        Library.LastSearchTab = nil
        return
    end
    if not Library.GlobalSearch and Library.ActiveTab and Library.ActiveTab.IsKeyTab then
        Library.Searching = false
        Library.LastSearchTab = nil
        return
    end

    Library.Searching = true

    local BestTab = nil
    local BestScore = -1
    local ActiveScore = -1
    local ActiveHasVisible = false
    local CurrentTab = Library.ActiveTab and (Library.ActiveTab.ActiveSubTab or Library.ActiveTab)

    for _, Tab in TabsToSearch do
        local HasVisible, Score = ApplySearchToTab(Tab, Search)
        if not HasVisible then
            continue
        end

        if Tab == CurrentTab then
            ActiveHasVisible = true
            ActiveScore = Score
        end
        if Score > BestScore then
            BestScore = Score
            BestTab = Tab
        end
    end

    if not Library.GlobalSearch then
        for _, Tab in TabsToSearch do
            if Tab ~= BestTab then
                ResetTab(Tab)
            end
        end
    end

    local StayOnActive = ActiveHasVisible and ActiveScore >= BestScore
    if StayOnActive and Library.ActiveTab then
        Library.ActiveTab:RefreshSides()
    elseif BestTab then
        local SearchMarker = SearchText
        task.defer(function()
            if Library.SearchText ~= SearchMarker then
                return
            end

            local Current = Library.ActiveTab and (Library.ActiveTab.ActiveSubTab or Library.ActiveTab)
            if Current ~= BestTab then
                BestTab:Show()
            elseif Library.ActiveTab then
                Library.ActiveTab:RefreshSides()
            end
        end)
    end

    Library.LastSearchTab = nil
end

function Library:AddToRegistry(Instance, Properties)
    Library.Registry[Instance] = Properties
end

function Library:RemoveFromRegistry(Instance)
    Library.Registry[Instance] = nil
end

function Library:UpdateColorsUsingRegistry()
    for Instance, Properties in Library.Registry do
        for Property, Index in Properties do
            local SchemeValue = GetSchemeValue(Index)

            if SchemeValue or typeof(Index) == "function" then
                Instance[Property] = SchemeValue or Index()
            end
        end
    end
end

function Library:SetDPIScale(DPIScale: number)
    Library.DPIScale = DPIScale / 100
    Library.MinSize = Library.OriginalMinSize * Library.DPIScale

    for _, UIScale in Library.Scales do
        UIScale.Scale = Library.DPIScale - (tonumber(Library.ScalesOffset[UIScale]) or 0)
    end

    for _, Option in Options do
        if Option.Type == "Dropdown" then
            Option:RecalculateListSize()
            Option:RefreshPool()
        end
    end

    for _, Notification in Library.Notifications do
        Notification:Resize()
    end
end

function Library:GiveSignal(Connection: RBXScriptConnection | RBXScriptSignal)
    local ConnectionType = typeof(Connection)
    if Connection and (ConnectionType == "RBXScriptConnection" or ConnectionType == "RBXScriptSignal") then
        table.insert(Library.Signals, Connection)
    end

    return Connection
end

function IsValidCustomIcon(Icon: string)
    return typeof(Icon) == "string" and (Icon:match("^rbxasset://textures/") or Icon:match("roblox%.com/asset/%?id=") or Icon:match("rbxthumb://type="))
end

local function IsCustomAssetIcon(Icon: string, IncludeAssetId: boolean)
    return typeof(Icon) == "string" and (Icon:match("^content://") or (Icon:match("^rbxasset://%x+/") or Icon:match("^rbxasset://[^/]+/")) or (IncludeAssetId == true and Icon:match("^rbxassetid://")))
end

type Icon = {
    Url: string,
    Id: number,
    IconName: string,
    ImageRectOffset: Vector2,
    ImageRectSize: Vector2,
    FontFace: Font?,
    Text: string?,
    Custom: boolean?,
}

type IconModule = {
    Icons: { string },
    GetAsset: (Name: string) -> Icon?,
}

local FetchIcons = false
local Icons: IconModule | nil = nil

function Library:GetIcon(IconName: string): Icon?
    if not FetchIcons or not Icons then
        return nil
    end

    local Success, Icon = pcall(Icons.GetAsset, IconName)
    return if Success then Icon else nil
end

function Library:GetCustomIcon(IconName: string): any
    if not IconName then
        return nil
    end

    if tonumber(IconName) then
        IconName = string.format("rbxassetid://%s", tostring(IconName))
    end

    if IsCustomAssetIcon(IconName, true) then
        return {
            Url = IconName,
            ImageRectOffset = Vector2.zero,
            ImageRectSize = Vector2.zero,
        }
    elseif IsValidCustomIcon(IconName) then
        return {
            Url = IconName,
            ImageRectOffset = Vector2.zero,
            ImageRectSize = Vector2.zero,
            Custom = true,
        }
    end

    local LucideIcon = Library:GetIcon(IconName)
    if LucideIcon then
        return LucideIcon
    end

    return nil
end

function Library:Validate(Table: { [string]: any }, Template: { [string]: any }): { [string]: any }
    if typeof(Table) ~= "table" then
        return Template
    end

    for k, v in Template do
        if typeof(k) == "number" then
            continue
        end

        if typeof(v) == "table" then
            Table[k] = Library:Validate(Table[k], v)
        elseif Table[k] == nil then
            Table[k] = v
        end
    end

    return Table
end

--// Creator Functions \\--
local function FillInstance(Table: { [string]: any }, Instance: GuiObject)
    local ThemeProperties = Library.Registry[Instance] or {}

    for key, value in Table do
        if key == "Parent" then
            continue
        end

        if key ~= "Text" then
            local SchemeValue = GetSchemeValue(value)

            if SchemeValue or typeof(value) == "function" then
                ThemeProperties[key] = value
                value = SchemeValue or value()
            else
                ThemeProperties[key] = nil
            end
        end

        Instance[key] = value
    end

    if next(ThemeProperties) ~= nil then
        Library.Registry[Instance] = ThemeProperties
    end

    if Table.Parent ~= nil then
        Instance.Parent = Table.Parent
    end
end

local function New(ClassName: string, Properties: { [string]: any }): any
    local Instance = Instance.new(ClassName)

    if Templates[ClassName] then
        FillInstance(Templates[ClassName], Instance)
    end

    if Properties["Parent"] and not Properties["ZIndex"] then
        pcall(function()
            Instance.ZIndex = Properties.Parent.ZIndex
        end)
    end

    FillInstance(Properties, Instance)
    return Instance
end

--// Icon Instances \\--
local IconTextProperties = { ImageColor3 = "TextColor3", ImageTransparency = "TextTransparency" }
local IconSharedProperties = { "Name", "AnchorPoint", "Position", "Size", "SizeConstraint", "LayoutOrder", "ZIndex", "Visible", "Rotation", "ImageColor3", "ImageTransparency" }

local function IconProperties(ClassName: string, Properties: { [string]: any }): { [string]: any }
    if ClassName ~= "TextLabel" and ClassName ~= "TextButton" then
        return Properties
    end

    local Mapped: { [string]: any } = {}
    for Property, Value in Properties do
        Mapped[IconTextProperties[Property] or Property] = Value
    end

    return Mapped
end

local function IsFontIcon(Icon: Icon?): boolean
    return Icon ~= nil and Icon.FontFace ~= nil
end

local function ImageContent(Icon: Icon?): { [string]: any }
    return {
        Image = Icon and Icon.Url or "",
        ImageRectOffset = Icon and Icon.ImageRectOffset or Vector2.zero,
        ImageRectSize = Icon and Icon.ImageRectSize or Vector2.zero,
    }
end

local function SetIconProperties(Target: GuiObject, Properties: { [string]: any })
    FillInstance(IconProperties(Target.ClassName, Properties), Target)
end

local function TweenIcon(Target: GuiObject, Properties: { [string]: any }): Tween
    local Tween = TweenService:Create(Target, Library.TweenInfo, IconProperties(Target.ClassName, Properties))
    Tween:Play()

    return Tween
end

function Library:CreateIcon(Icon: Icon?, Properties: { [string]: any }?, IsButton: boolean?): GuiObject
    local IsFont = IsFontIcon(Icon)
    local ClassName = (if IsFont then "Text" else "Image") .. (if IsButton then "Button" else "Label")

    local Merged: { [string]: any } = {
        BackgroundTransparency = 1,
        ImageColor3 = Color3.new(1, 1, 1),
    }

    if not IsFont then
        Merged.ScaleType = Enum.ScaleType.Fit
    end

    if Properties then
        for Property, Value in Properties do
            Merged[Property] = Value
        end
    end

    return Library:ApplyIcon(New(ClassName, IconProperties(ClassName, Merged)), Icon)
end

function Library:ApplyIcon(Target: GuiObject, Icon: Icon?): GuiObject
    local IsFont = IsFontIcon(Icon)
    local IsText = Target:IsA("TextLabel") or Target:IsA("TextButton")

    if IsFont ~= IsText then
        local Theme = Library.Registry[Target] or {}
        local Properties: { [string]: any } = { Parent = Target.Parent }

        for _, Property in IconSharedProperties do
            local Source = if IsText then IconTextProperties[Property] or Property else Property
            Properties[Property] = if Theme[Source] ~= nil then Theme[Source] else (Target :: any)[Source]
        end

        local Replacement = Library:CreateIcon(Icon, Properties, Target:IsA("GuiButton"))
        Library:RemoveFromRegistry(Target)
        Target:Destroy()

        return Replacement
    end

    if IsFont and Icon then
        FillInstance({
            FontFace = Icon.FontFace,
            RichText = false,
            Text = Icon.Text,
            TextScaled = true,
        }, Target)

        if not Target:FindFirstChild("IconPadding") then
            New("UIPadding", {
                Name = "IconPadding",
                PaddingLeft = UDim.new(-0.5, -0.5),
                PaddingRight = UDim.new(-0.5, 0),
                Parent = Target,
            })
        end
    else
        FillInstance(ImageContent(Icon), Target)
    end

    return Target
end

--// DEPRECATED
function Library:ApplyLucideIcon(ImageGui: ImageLabel | ImageButton, Icon: Icon, Rotation: number?)
    warn("Obsidian:ApplyLucideIcon is deprecated, please use Obsidian:CreateIcon or Obsidian:ApplyIcon instead.")

    ImageGui.Rotation = Rotation or ImageGui.Rotation
    FillInstance(ImageContent(Icon), ImageGui)
end

--// Main Instances \\-
local function SafeParentUI(Instance: Instance, Parent: Instance | () -> Instance)
    local success, _error = pcall(function()
        if not Parent then
            Parent = CoreGui
        end

        local DestinationParent
        if typeof(Parent) == "function" then
            DestinationParent = Parent()
        else
            DestinationParent = Parent
        end

        Instance.Parent = DestinationParent
    end)

    if not (success and Instance.Parent) then
        Instance.Parent = Library.LocalPlayer:WaitForChild("PlayerGui", math.huge)
    end
end

local function ParentUI(UI: Instance, SkipHiddenUI: boolean?)
    if SkipHiddenUI then
        SafeParentUI(UI, CoreGui)
        return
    end

    pcall(protectgui, UI)
    SafeParentUI(UI, gethui)
end

local function SetAlwaysOnTop(Gui: ScreenGui, Enabled: boolean)
    if not Gui then
        return
    end

    pcall(function()
        if sethiddenproperty then
            sethiddenproperty(Gui, "OnTopOfCoreBlur", Enabled)
        elseif setscriptable then
            setscriptable(Gui, "OnTopOfCoreBlur", true)
            Gui.OnTopOfCoreBlur = Enabled
            setscriptable(Gui, "OnTopOfCoreBlur", false)
        end
    end)
end

local ScreenGui = New("ScreenGui", {
    Name = "Obsidian",
    DisplayOrder = 998,
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
ParentUI(ScreenGui)
Library.ScreenGui = ScreenGui

ScreenGui.DescendantRemoving:Connect(function(Instance)
    task.defer(function()
        if Instance.Parent and Instance:IsDescendantOf(ScreenGui) then
            return
        end

        Library:RemoveFromRegistry(Instance)
    end)
end)

local ModalElement = New("TextButton", {
    BackgroundTransparency = 1,
    Modal = false,
    Size = UDim2.fromScale(0, 0),
    AnchorPoint = Vector2.zero,
    Text = "",
    ZIndex = -999,
    Parent = ScreenGui,
})

--// Floats and Overlays
local Floats = New("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 10,
    Active = false,
    Parent = ScreenGui,
})

local Overlay = New("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 20,
    Active = false,
    Parent = ScreenGui,
})

Library.Floats = Floats
Library.Overlay = Overlay

--// Cursor
local Cursor
local CursorCross
local InnerCross = {}
local CursorCustomImage
do
    Cursor = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(1, 1),
        Visible = false,
        ZIndex = 11000,
        Parent = ScreenGui,
    })

    CursorCross = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(11, 11),
        Parent = Cursor,
    })

    New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "DarkColor",
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, 0, 0, 3),
        ZIndex = 1,
        Parent = CursorCross,
    })
    table.insert(InnerCross, New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "WhiteColor",
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, -2, 0, 1),
        ZIndex = 2,
        Parent = CursorCross,
    }))

    New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "DarkColor",
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(0, 3, 1, 0),
        ZIndex = 1,
        Parent = CursorCross,
    })
    table.insert(InnerCross, New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "WhiteColor",
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(0, 1, 1, -2),
        ZIndex = 2,
        Parent = CursorCross,
    }))

    CursorCustomImage = Library:CreateIcon(nil, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(20, 20),
        ZIndex = 3,
        Visible = false,
        Parent = Cursor,
    })
end

local function RestoreMouseIcon()
    pcall(function() 
        RunService:UnbindFromRenderStep(Library.ShowCursorBinding)
        RunService.RenderStepped:Wait()
    end)

    UserInputService.MouseIconEnabled = Library.OriginalMouseIconEnabled
    if Cursor then Cursor.Visible = false end
end

--// Notification \\--
local NotificationArea
local NotifyOrder = {}
do
    NotificationArea = New("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -6, 0, 6),
        Size = UDim2.new(0, 300, 1, -6),
        ZIndex = 200,
        Parent = ScreenGui,
    })
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = NotificationArea,
        })
    )
end

--// Icons \\--
local CheckIcon, ArrowIcon, ResizeIcon, KeyIcon, MoveIcon, PopOutIcon, CloseIcon, SettingsIcon
function Library:SetIconModule(module: IconModule)
    FetchIcons = true
    Icons = module

    CheckIcon = Library:GetIcon("check")
    ArrowIcon = Library:GetIcon("chevron-up")
    ResizeIcon = Library:GetIcon("move-diagonal-2")
    KeyIcon = Library:GetIcon("key")
    MoveIcon = Library:GetIcon("move")
    PopOutIcon = Library:GetIcon("square-arrow-down-left")
    CloseIcon = Library:GetIcon("x")
    SettingsIcon = Library:GetIcon("settings")
end

local OnlineFetchIcons, OnlineIcons = pcall(function()
    return (loadstring(
        game:HttpGet("https://raw.githubusercontent.com/notpoiu/Molto/refs/heads/main/source.lua")
    ) :: () -> IconModule)()
end)
do
    if OnlineFetchIcons and OnlineIcons then
        OnlineIcons.SetProvider("lucide")
        Library:SetIconModule(OnlineIcons)
    else
        OnlineFetchIcons, OnlineIcons = pcall(function()
            return (loadstring(
                game:HttpGet("https://raw.githubusercontent.com/notpoiu/lucide-roblox-direct/refs/heads/main/source.lua")
            ) :: () -> IconModule)()
        end)
        
        if OnlineFetchIcons and OnlineIcons then
            Library:SetIconModule(OnlineIcons)
        end
    end
end

--// Lib Functions \\--
Library.Cursor = {}

function Library.Cursor:ResetCross()
    for _, Inner in InnerCross do
        Library.Registry[Inner].BackgroundColor3 = "WhiteColor"
        Inner.BackgroundColor3 = Library.Scheme.WhiteColor
    end
end

function Library.Cursor:ResetIcon()
    CursorCross.Visible = true
    CursorCustomImage.Visible = false
    CursorCustomImage.Size = UDim2.fromOffset(20, 20)
    SetIconProperties(CursorCustomImage, { ImageColor3 = Color3.new(1, 1, 1) })
end

function Library.Cursor:ResetCursor()
    Library.Cursor:ResetCross()
    Library.Cursor:ResetIcon()
end

function Library.Cursor:ChangeCrossColor(Color: Color3)
    assert(typeof(Color) == "Color3", "Color3 expected.")
    for _, Inner in InnerCross do
        Inner.BackgroundColor3 = Color
        Library.Registry[Inner].BackgroundColor3 = nil
    end
end

function Library.Cursor:ChangeIcon(ImageId: string)
    if not ImageId or ImageId == "" then
        Library.Cursor:ResetIcon()
        return
    end

    local Icon = Library:GetCustomIcon(ImageId)
    assert(Icon, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

    CursorCross.Visible = false
    CursorCustomImage = Library:ApplyIcon(CursorCustomImage, Icon)
    CursorCustomImage.Visible = true
end

function Library.Cursor:ChangeIconColor(Color: Color3)
    assert(typeof(Color) == "Color3", "Color3 expected.")
    SetIconProperties(CursorCustomImage, { ImageColor3 = Color })
end

function Library.Cursor:ChangeIconSize(Size: UDim2)
    assert(typeof(Size) == "UDim2", "UDim2 expected.")
    CursorCustomImage.Size = Size
end

--// DEPRECATED
function Library:ChangeCursorCrossColor(Color: Color3)
    warn("Obsidian:ChangeCursorCrossColor is deprecated, please use Obsidian.Cursor:ChangeCrossColor instead.")
    Library.Cursor:ChangeCrossColor(Color)
end

--// DEPRECATED
function Library:ResetCursorCross()
    warn("Obsidian:ResetCursorCross is deprecated, please use Obsidian.Cursor:ResetCross instead.")
    Library.Cursor:ResetCross()
end

--// DEPRECATED
function Library:ChangeCursorIcon(ImageId: string)
    warn("Obsidian:ChangeCursorIcon is deprecated, please use Obsidian.Cursor:ChangeIcon instead.")
    Library.Cursor:ChangeIcon(ImageId)
end

--// DEPRECATED
function Library:ChangeCursorIconColor(Color: Color3)
    warn("Obsidian:ChangeCursorIconColor is deprecated, please use Obsidian.Cursor:ChangeIconColor instead.")
    Library.Cursor:ChangeIconColor(Color)
end

--// DEPRECATED
function Library:ChangeCursorIconSize(Size: UDim2)
    warn("Obsidian:ChangeCursorIconSize is deprecated, please use Obsidian.Cursor:ChangeIconSize instead.")
    Library.Cursor:ChangeIconSize(Size)
end

--// DEPRECATED
function Library:ResetCursorIcon()
    warn("Obsidian:ResetCursorIcon is deprecated, please use Obsidian.Cursor:ResetIcon instead.")
    Library.Cursor:ResetIcon()
end

--// Colors \\--
function Library:GetBetterColor(Color: Color3, Add: number): Color3
    Add = Add * (Library.IsLightTheme and -4 or 2)
    return Color3.fromRGB(
        math.clamp(Color.R * 255 + Add, 0, 255),
        math.clamp(Color.G * 255 + Add, 0, 255),
        math.clamp(Color.B * 255 + Add, 0, 255)
    )
end

function Library:GetLighterColor(Color: Color3): Color3
    local H, S, V = Color:ToHSV()
    return Color3.fromHSV(H, math.max(0, S - 0.1), math.min(1, V + 0.1))
end

function Library:GetDarkerColor(Color: Color3): Color3
    local H, S, V = Color:ToHSV()
    return Color3.fromHSV(H, S, V / 2)
end

function Library:GetKeyString(KeyCode: Enum.KeyCode)
    if KeyCode.EnumType == Enum.KeyCode and KeyCode.Value > 33 and KeyCode.Value < 127 then
        return string.char(KeyCode.Value)
    end

    return KeyCode.Name
end

function Library:GetTextBounds(Text: string, Font: Font, Size: number, Width: number?): (number, number)
    local Scale = Library.DPIScale
    local Params = Instance.new("GetTextBoundsParams")
    Params.Text = Text
    Params.RichText = true
    Params.Font = Font
    Params.Size = Size * Scale
    if Width then
        Params.Width = Width * Scale
    else
        Params.Width = workspace.CurrentCamera.ViewportSize.X - 32
    end

    local Bounds = TextService:GetTextBoundsAsync(Params)
    return math.ceil(Bounds.X / Scale), math.ceil(Bounds.Y / Scale)
end

function Library:MouseIsOverFrame(Frame: GuiObject, Mouse: Vector2): boolean
    local AbsPos, AbsSize = Frame.AbsolutePosition, Frame.AbsoluteSize
    return Mouse.X >= AbsPos.X
        and Mouse.X <= AbsPos.X + AbsSize.X
        and Mouse.Y >= AbsPos.Y
        and Mouse.Y <= AbsPos.Y + AbsSize.Y
end

function Library:IsInsideFrame(ParentFrame: GuiObject, Frame: GuiObject)
    local GuiPos = Frame.AbsolutePosition
    local GuiSize = Frame.AbsoluteSize

    local FramePos = ParentFrame.AbsolutePosition
    local FrameSize = ParentFrame.AbsoluteSize

    return GuiPos.X >= FramePos.X
        and GuiPos.X + GuiSize.X <= FramePos.X + FrameSize.X
        and GuiPos.Y >= FramePos.Y
        and GuiPos.Y + GuiSize.Y <= FramePos.Y + FrameSize.Y
end

function Library:SafeCallback(Func: (...any) -> ...any, ...: any)
    if not (Func and typeof(Func) == "function") then
        return
    end

    local Result = table.pack(xpcall(Func, function(Error)
        task.defer(error, debug.traceback(Error, 2))
        if Library.NotifyOnError and Library.Notify then
            Library:Notify(Error)
        end

        return Error
    end, ...))

    if not Result[1] then
        return nil
    end

    return table.unpack(Result, 2, Result.n)
end

function GetOverlappingDraggable(UI: GuiObject, TargetPos: Vector2?)
    local Pos1 = TargetPos or UI.AbsolutePosition
    local Size1 = UI.AbsoluteSize

    for _, Other in ipairs(Library.DraggableElements) do
        if Other == UI or not Other.Visible or not Other.Parent then
            continue
        end

        local Pos2 = Other.AbsolutePosition
        local Size2 = Other.AbsoluteSize

        if Pos1.X < Pos2.X + Size2.X and
            Pos1.X + Size1.X > Pos2.X and
            Pos1.Y < Pos2.Y + Size2.Y and
            Pos1.Y + Size1.Y > Pos2.Y then
            return Other
        end
    end

    return nil
end

function GetNonOverlappingPosition(UI: GuiObject, StartPos: UDim2?)
    local ScreenSize = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)) - Vector2.new(100, 100)
    local Start = StartPos and Vector2.new(StartPos.X.Offset, StartPos.Y.Offset) or Vector2.new(6, 6)
    local Padding = 6

    local CurrentX = Start.X
    local CurrentY = Start.Y

    local Size = UI.AbsoluteSize
    if Size.X == 0 and Size.Y == 0 then
        RunService.RenderStepped:Wait()
        Size = UI.AbsoluteSize
    end

    if Size.X == 0 then Size = Vector2.new(150, 40) end

    local MaxXInColumn = Size.X

    while true do
        local Obstacle = GetOverlappingDraggable(UI, Vector2.new(CurrentX, CurrentY))
        if not Obstacle then
            break
        end

        if Obstacle.AbsoluteSize.X > MaxXInColumn then
            MaxXInColumn = Obstacle.AbsoluteSize.X
        end

        local NextY = Obstacle.AbsolutePosition.Y + Obstacle.AbsoluteSize.Y + Padding
        if NextY + Size.Y > ScreenSize.Y - Padding then
            local NextX = CurrentX + MaxXInColumn + Padding

            if NextX + Size.X > ScreenSize.X - Padding then
                break
            end

            CurrentY = Start.Y
            CurrentX = NextX
            MaxXInColumn = Size.X
        else
            CurrentY = NextY
        end
    end

    return UDim2.fromOffset(CurrentX, CurrentY)
end

function PositionDraggable(UI: GuiObject, StartPos: UDim2?)
    UI.Position = GetNonOverlappingPosition(UI, StartPos)
end

--// Window Snapping \\--
local function GetCoreGuiInset(): (Vector2, Vector2)
    local Success, TopLeft, BottomRight = pcall(function()
        return GuiService:GetGuiInset()
    end)

    if Success and TopLeft and BottomRight then
        return TopLeft, BottomRight
    end

    return Vector2.zero, Vector2.zero
end

local function GetSnapEdges(ElemSize: Vector2, ViewportSize: Vector2, Margin: number, AvoidCoreGui: boolean)
    local SafeMin, SafeMax = Vector2.zero, ViewportSize

    if AvoidCoreGui then
        local TopLeftInset, BottomRightInset = GetCoreGuiInset()
        SafeMin = TopLeftInset
        SafeMax = ViewportSize - BottomRightInset
    end

    local TargetsX = {
        LeftEdge = SafeMin.X + Margin,
        Center = SafeMin.X + (SafeMax.X - SafeMin.X - ElemSize.X) / 2,
        RightEdge = SafeMax.X - ElemSize.X - Margin,
    }
    local TargetsY = {
        TopEdge = SafeMin.Y + Margin,
        Center = SafeMin.Y + (SafeMax.Y - SafeMin.Y - ElemSize.Y) / 2,
        BottomEdge = SafeMax.Y - ElemSize.Y - Margin,
    }

    return TargetsX, TargetsY
end

local function GetClosestSnapTarget(Value: number, Targets: { [string]: number }, Distance: number): (number?, string?)
    local ClosestName, ClosestValue, ClosestDist = nil, nil, Distance

    for Name, Target in Targets do
        local Dist = math.abs(Value - Target)
        if Dist <= ClosestDist then
            ClosestDist = Dist
            ClosestName = Name
            ClosestValue = Target
        end
    end

    return ClosestValue, ClosestName
end

local function GetSnapGuideOffset(Name: string, SnappedValue: number, ElemDimension: number): number
    if Name == "RightEdge" or Name == "BottomEdge" then
        return SnappedValue + ElemDimension
    elseif Name == "Center" then
        return SnappedValue + ElemDimension / 2
    end

    return SnappedValue -- LeftEdge / TopEdge
end

function Library:MakeDraggable(
    UI: GuiObject,
    DragFrame: GuiObject,
    IgnoreToggled: boolean?,
    IsMainWindow: boolean?,
    SnapConfig: { Enabled: boolean, Distance: number?, Margin: number?, AvoidCoreGui: boolean? }?
)
    local StartPos
    local FramePos
    local Dragging = false
    local Changed
    local InputBegan
    local InputChanged

    local SnapGuideX, SnapGuideY

    local function GetSnapGuides()
        if not SnapGuideX then
            SnapGuideX = New("Frame", {
                BackgroundColor3 = "AccentColor",
                BackgroundTransparency = 0.25,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(0.5, 0),
                Size = UDim2.new(0, 2, 1, 0),
                Visible = false,
                ZIndex = 10000,
                Parent = ScreenGui,
            })
        end

        if not SnapGuideY then
            SnapGuideY = New("Frame", {
                BackgroundColor3 = "AccentColor",
                BackgroundTransparency = 0.25,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(0, 0.5),
                Size = UDim2.new(1, 0, 0, 2),
                Visible = false,
                ZIndex = 10000,
                Parent = ScreenGui,
            })
        end

        return SnapGuideX, SnapGuideY
    end

    local function HideSnapGuides()
        if SnapGuideX then
            SnapGuideX.Visible = false
        end
        if SnapGuideY then
            SnapGuideY.Visible = false
        end
    end

    InputBegan = DragFrame.InputBegan:Connect(function(Input: InputObject)
        if not IsClickInput(Input) or IsMainWindow and Library.CantDragForced then
            return
        end

        StartPos = Input.Position
        FramePos = UI.Position
        Dragging = true

        Changed = Input.Changed:Connect(function()
            if Input.UserInputState ~= Enum.UserInputState.End then
                return
            end

            Dragging = false
            HideSnapGuides()

            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end
        end)
    end)

    InputChanged = UserInputService.InputChanged:Connect(function(Input: InputObject)
        if
            (not IgnoreToggled and not Library.Toggled)
            or (IsMainWindow and Library.CantDragForced)
            or not (ScreenGui and ScreenGui.Parent)
        then
            Dragging = false
            HideSnapGuides()

            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end

            return
        end

        if Dragging and IsHoverInput(Input) then
            local Delta = Input.Position - StartPos
            local NewX = FramePos.X.Offset + Delta.X
            local NewY = FramePos.Y.Offset + Delta.Y

            if SnapConfig and SnapConfig.Enabled then
                local ViewportSize = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
                local Distance = SnapConfig.Distance or 28
                local Margin = SnapConfig.Margin or 8

                local AbsX = FramePos.X.Scale * ViewportSize.X + NewX
                local AbsY = FramePos.Y.Scale * ViewportSize.Y + NewY

                local ElemSize = UI.AbsoluteSize
                local TargetsX, TargetsY = GetSnapEdges(ElemSize, ViewportSize, Margin, SnapConfig.AvoidCoreGui ~= false)
                local SnappedX, SnappedXName = GetClosestSnapTarget(AbsX, TargetsX, Distance)
                local SnappedY, SnappedYName = GetClosestSnapTarget(AbsY, TargetsY, Distance)

                if SnappedX then
                    NewX = SnappedX - FramePos.X.Scale * ViewportSize.X
                end
                if SnappedY then
                    NewY = SnappedY - FramePos.Y.Scale * ViewportSize.Y
                end

                local GuideX, GuideY = GetSnapGuides()
                GuideX.Visible = SnappedX ~= nil
                if SnappedX then
                    GuideX.Position = UDim2.fromOffset(GetSnapGuideOffset(SnappedXName, SnappedX, ElemSize.X), 0)
                end

                GuideY.Visible = SnappedY ~= nil
                if SnappedY then
                    GuideY.Position = UDim2.fromOffset(0, GetSnapGuideOffset(SnappedYName, SnappedY, ElemSize.Y))
                end
            end

            UI.Position = UDim2.new(FramePos.X.Scale, NewX, FramePos.Y.Scale, NewY)
        end
    end)

    Library:GiveSignal(InputChanged)
    Library:GiveSignal(InputBegan)

    UI.Destroying:Once(function()
        if InputChanged and InputChanged.Connected then
            InputChanged:Disconnect()
        end

        if InputBegan and InputBegan.Connected then
            InputBegan:Disconnect()
        end

        if Changed and Changed.Connected then
            Changed:Disconnect()
        end

        if SnapGuideX then
            SnapGuideX:Destroy()
        end
        if SnapGuideY then
            SnapGuideY:Destroy()
        end

        local IdxChanged = table.find(Library.Signals, InputChanged)
        if IdxChanged then
            table.remove(Library.Signals, IdxChanged)
        end

        local IdxBegan = table.find(Library.Signals, InputBegan)
        if IdxBegan then
            table.remove(Library.Signals, IdxBegan)
        end
    end)
end

function Library:MakeResizable(UI: GuiObject, DragFrame: GuiObject, Callback: () -> ()?)
    local StartPos
    local FrameSize
    local Dragging = false
    local Changed
    local InputBegan
    local InputChanged

    InputBegan = DragFrame.InputBegan:Connect(function(Input: InputObject)
        if not IsClickInput(Input) then
            return
        end

        StartPos = Input.Position
        FrameSize = UI.Size
        Dragging = true

        Changed = Input.Changed:Connect(function()
            if Input.UserInputState ~= Enum.UserInputState.End then
                return
            end

            Dragging = false
            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end
        end)
    end)

    InputChanged = UserInputService.InputChanged:Connect(function(Input: InputObject)
        if not UI.Visible or not (ScreenGui and ScreenGui.Parent) then
            Dragging = false
            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end

            return
        end

        if Dragging and IsHoverInput(Input) then
            local Delta = Input.Position - StartPos
            UI.Size = UDim2.new(
                FrameSize.X.Scale,
                math.clamp(FrameSize.X.Offset + Delta.X, Library.MinSize.X, math.huge),
                FrameSize.Y.Scale,
                math.clamp(FrameSize.Y.Offset + Delta.Y, Library.MinSize.Y, math.huge)
            )
            if Callback then
                Library:SafeCallback(Callback)
            end
        end
    end)

    Library:GiveSignal(InputChanged)
    Library:GiveSignal(InputBegan)

    UI.Destroying:Once(function()
        if InputChanged and InputChanged.Connected then
            InputChanged:Disconnect()
        end

        if InputBegan and InputBegan.Connected then
            InputBegan:Disconnect()
        end

        if Changed and Changed.Connected then
            Changed:Disconnect()
        end

        local IdxChanged = table.find(Library.Signals, InputChanged)
        if IdxChanged then
            table.remove(Library.Signals, IdxChanged)
        end

        local IdxBegan = table.find(Library.Signals, InputBegan)
        if IdxBegan then
            table.remove(Library.Signals, IdxBegan)
        end
    end)
end

function Library:MakeCover(Holder: GuiObject, Place: string)
    local Pos = Places[Place] or { 0, 0 }
    local Size = Sizes[Place] or { 1, 0.5 }

    local Cover = New("Frame", {
        AnchorPoint = Vector2.new(Pos[1], Pos[2]),
        BackgroundColor3 = Holder.BackgroundColor3,
        Position = UDim2.fromScale(Pos[1], Pos[2]),
        Size = UDim2.fromScale(Size[1], Size[2]),
        Parent = Holder,
    })

    return Cover
end

function Library:MakeLine(Frame: GuiObject, Info)
    local Line = New("Frame", {
        AnchorPoint = Info.AnchorPoint or Vector2.zero,
        BackgroundColor3 = "OutlineColor",
        LayoutOrder = Info.LayoutOrder or 0,
        Position = Info.Position,
        Size = Info.Size,
        ZIndex = Info.ZIndex or Frame.ZIndex,
        Parent = Frame,
    })

    return Line
end

--// Lilium cards \\--
function Library:GetCardColor(): Color3
    return Library:GetBetterColor(Library.Scheme.BackgroundColor, 7)
end

function Library:CardProperties(Properties: { [string]: any }): { [string]: any }
    Properties.BackgroundColor3 = function()
        return Library:GetCardColor()
    end
    Properties.BackgroundTransparency = 0
    Properties.Image = Library.LiliumBackground or ""
    Properties.ImageTransparency = 0.86
    Properties.ScaleType = Enum.ScaleType.Crop
    return Properties
end

function Library:AddOutline(Frame: GuiObject)
    local OutlineStroke = New("UIStroke", {
        Color = "OutlineColor",
        Thickness = 1,
        ZIndex = 2,
        Parent = Frame,
    })
    local ShadowStroke = New("UIStroke", {
        Color = "DarkColor",
        Thickness = 1.5,
        ZIndex = 1,
        Parent = Frame,
    })
    return OutlineStroke, ShadowStroke
end

function Library:AddBlank(Frame: GuiObject, Size: UDim2)
    return New("Frame", {
        BackgroundTransparency = 1,
        Size = Size or UDim2.fromScale(0, 0),
        Parent = Frame,
    })
end

--// Animations \\--
local ActiveTabTweens = setmetatable({}, { __mode = "k" })

function Library:PlayTabAnimation(Tab, Showing: boolean, OnComplete: (() -> ())?, PreviousTab: any?)
    if type(Tab) ~= "table" or not Tab.Container then
        if OnComplete then
            OnComplete()
        end

        return
    end

    local TabContainer = Tab.Container :: Frame
    local Existing = ActiveTabTweens[TabContainer]
    if Existing then
        StopTween(Existing, true)
        ActiveTabTweens[TabContainer] = nil
    end

    local BaseZIndex = TabContainer.ZIndex
    if not (Library.Animations and Library.Animations.TabSwitch) then
        TabContainer.Visible = Showing
        TabContainer.Position = UDim2.fromScale(0, 0)
        TabContainer.ZIndex = BaseZIndex

        if OnComplete then
            OnComplete()
        end

        return
    end

    if Showing then
        local TweenInfo = Library.TabTransitionInfo or TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        local Offset = Library.TabSwipeOffset or 26
        local SwipeFrom = string.lower(Library.TabSwipeFrom or "bottom")
        local StartPosition
        local StartingPositions = {
            Left = UDim2.fromOffset(-Offset, 0),
            Right = UDim2.fromOffset(Offset, 0),
            Top = UDim2.fromOffset(0, -Offset),
            Bottom = UDim2.fromOffset(0, Offset),
        }

        PreviousTab = PreviousTab or Library.PreviousTab
        if SwipeFrom == "auto" and PreviousTab then
            local CurrentOrder = Tab.Button.LayoutOrder
            local PreviousOrder = PreviousTab.Button.LayoutOrder
            if CurrentOrder and PreviousOrder and Tab.IsSubTab then
                StartPosition = CurrentOrder > PreviousOrder and StartingPositions.Right or StartingPositions.Left
            elseif CurrentOrder and PreviousOrder then -- this may be unnecessary but oh well
                StartPosition = CurrentOrder > PreviousOrder and StartingPositions.Top or StartingPositions.Bottom -- bigger order means its under the current button
            else
                StartPosition = StartingPositions.Bottom
            end
        elseif SwipeFrom == "left" then
            StartPosition = StartingPositions.Left
        elseif SwipeFrom == "top" then
            StartPosition = StartingPositions.Top
        elseif SwipeFrom == "right" then
            StartPosition = StartingPositions.Right
        else -- bottom (Default)
            StartPosition = StartingPositions.Bottom
        end

        TabContainer.ZIndex = BaseZIndex + 1
        TabContainer.Position = StartPosition
        TabContainer.Visible = true

        local Tween = TweenService:Create(TabContainer, TweenInfo, {
            Position = UDim2.fromScale(0, 0)
        })

        ActiveTabTweens[TabContainer] = Tween
        Tween:Play()

        local Connection; Connection = Tween.Completed:Connect(function(PlaybackState)
            if Connection then
                Connection:Disconnect()
            end

            if ActiveTabTweens[TabContainer] == Tween then
                ActiveTabTweens[TabContainer] = nil
            end

            if PlaybackState == Enum.PlaybackState.Cancelled then
                return
            end

            TabContainer.ZIndex = BaseZIndex
            if OnComplete then
                OnComplete()
            end
        end)
    else
        TabContainer.Visible = false
        TabContainer.Position = UDim2.fromScale(0, 0)
        TabContainer.ZIndex = BaseZIndex

        if OnComplete then
            OnComplete()
        end
    end
end

--// Pop Out \\--
function Library:MakeBoxPopOut(Box: any, Options: {
    Enabled: boolean?,
    Header: GuiObject?,
    Children: (() -> { GuiObject })?,
    Before: (() -> ())?,
    After: (() -> ())?,
    MaxPopOutHeight: number?,
    PopOutWidth: number?,
})
    Box.PoppedOut = false
    Box.PopOutEnabled = Options.Enabled ~= false
    Box.PopOutFloat = nil
    Box.PopOutPlaceholder = nil
    Box.PopOutMaxHeight = if typeof(Options.MaxPopOutHeight) == "number" then Options.MaxPopOutHeight else nil
    Box.PopOutWidth = if typeof(Options.PopOutWidth) == "number" then Options.PopOutWidth else nil

    if not Box.PopOutEnabled then
        function Box:SetPoppedOut(_Value: boolean, _SetPoppedOut: UDim2) end
        function Box:TogglePoppedOut() end
        function Box:RefreshPopOutPlaceholder() end
        function Box:SetMaxPopOutHeight(_Height: number?) end
        function Box:SetPopOutWidth(_Width: number?) end
        return
    end

    local BoxHolder = Box.BoxHolder
    local Holder = Box.Holder
    local Header = Options.Header

    local Placeholder
    local PlaceholderHeader
    local Float
    local FloatScale

    local HandledChildren: { GuiObject } = {}
    local OriginalParents: { [GuiObject]: Instance? } = {}
    local OriginalLayoutOrders: { [GuiObject]: number } = {}

    local DragState: "Idle" | "Holding" | "Dragging" = "Idle"
    local DragInput: InputObject?
    local PressMouse: Vector2?

    local DragStartPos: UDim2?
    local DragChanged: RBXScriptConnection?
    local DragDidMove = false

    --// UI Handler
    local function GetPopOutWidth(): number
        if typeof(Box.PopOutWidth) == "number" then
            return math.max(50, math.floor(Box.PopOutWidth + 0.5))
        end

        if typeof(Box.PopOutDockedWidth) == "number" then
            return math.max(50, math.floor(Box.PopOutDockedWidth + 0.5))
        end

        local Width = Holder.AbsoluteSize.X / Library.DPIScale
        if Width < 50 then
            Width = 200
        end

        return math.max(50, math.floor(Width + 0.5))
    end

    local function ApplyPopOutWidth()
        if not (Box.PoppedOut and Float) then
            return
        end

        Float.Size = UDim2.fromOffset(GetPopOutWidth(), Float.Size.Y.Offset)
        if Box.Resize then
            Box:Resize()
        end
    end

    local function RaiseFloat()
        if not Float or not Floats then
            return
        end

        local MaxZ = Float.ZIndex
        for _, Child in Floats:GetChildren() do
            if Child:IsA("GuiObject") and Child ~= Float then
                MaxZ = math.max(MaxZ, Child.ZIndex)
            end
        end

        Float.ZIndex = MaxZ + 1
        if Float.Parent == Floats then
            Float.Parent = Overlay
        end
        Float.Parent = Floats
    end

    local function CreatePlaceholder()
        local Frame = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = "BackgroundColor",
            BackgroundTransparency = 0.12,
            ClipsDescendants = true,
            Size = UDim2.new(1, 0, 0, 0),
            Parent = BoxHolder,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius),
                Parent = Frame,
            })
        )
        Library:AddOutline(Frame)

        PlaceholderHeader = Header:Clone()
        PlaceholderHeader.Parent = Frame
        RegisterPopOutClone(Header, PlaceholderHeader)
        DimPopOutClone(PlaceholderHeader)

        if PopOutIcon then
            local PlaceholderDockIcon = Library:CreateIcon(PopOutIcon, {
                AnchorPoint = Vector2.new(1, 0.5),
                ImageColor3 = "WhiteColor",
                Position = UDim2.new(1, -8, 0.5, 0),
                Size = UDim2.fromOffset(22, 22),
                ZIndex = PlaceholderHeader.ZIndex + 1,
                Parent = Frame,
            }, true)
            PlaceholderDockIcon.MouseButton1Click:Connect(function()
                Box:SetPoppedOut(false)
            end)
        end

        return Frame
    end

    function Box:RefreshPopOutPlaceholder()
        if not Box.PoppedOut or not Placeholder or not Header then
            return
        end

        if PlaceholderHeader then
            PlaceholderHeader:Destroy()
            PlaceholderHeader = nil
        end

        PlaceholderHeader = Header:Clone()
        PlaceholderHeader.Parent = Placeholder
        RegisterPopOutClone(Header, PlaceholderHeader)
        DimPopOutClone(PlaceholderHeader)
    end

    function Box:SetPoppedOut(Value: boolean, FloatPosition: UDim2?)
        if not Box.PopOutEnabled or Box.Destroyed then
            return
        end

        Value = Value == true
        if Box.PoppedOut == Value then
            if Value and FloatPosition and Float then
                Float.Position = FloatPosition
            end
            return
        end

        if Value then
            if Options.Before then
                Options.Before()
            end

            local BoxChildren = if Options.Children then Options.Children() else { Holder }
            HandledChildren = {}

            table.clear(OriginalParents)
            table.clear(OriginalLayoutOrders)

            for _, Child in BoxChildren do
                if not Child or not Child.Parent then
                    continue
                end

                table.insert(HandledChildren, Child)
                OriginalParents[Child] = Child.Parent
                OriginalLayoutOrders[Child] = Child.LayoutOrder
            end

            if #HandledChildren == 0 then
                return
            end

            local DockedWidth = Holder.AbsoluteSize.X / Library.DPIScale
            if DockedWidth < 50 then
                DockedWidth = 200
            end
            Box.PopOutDockedWidth = math.max(50, math.floor(DockedWidth + 0.5))

            local Width = GetPopOutWidth()

            local AbsolutePosition = Holder.AbsolutePosition
            Placeholder = CreatePlaceholder()
            Box.PopOutPlaceholder = Placeholder

            Float = New("Frame", {
                Active = true,
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Position = FloatPosition or UDim2.fromOffset(
                    AbsolutePosition.X / Library.DPIScale,
                    AbsolutePosition.Y / Library.DPIScale
                ),
                Size = UDim2.fromOffset(Width, 0),
                ZIndex = 1,
                Parent = Floats,
            })
            FloatScale = New("UIScale", {
                Parent = Float,
            })
            table.insert(Library.Scales, FloatScale)
            FloatScale.Scale = Library.DPIScale - (tonumber(Library.ScalesOffset[FloatScale]) or 0)

            New("UIListLayout", {
                Padding = UDim.new(0, 6),
                Parent = Float,
            })

            for _, Child in HandledChildren do
                Child.Parent = Float
            end

            if not table.find(Library.DraggableElements, Float) then
                table.insert(Library.DraggableElements, Float)
            end

            Box.PopOutFloat = Float
            Box.PoppedOut = true
            SyncPopOutVisibility(Box)
            RaiseFloat()

            Float:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
                Box:Resize()
            end)

            if Options.After then
                Options.After()
            end

            return
        end

        if Float then
            local DraggableIndex = table.find(Library.DraggableElements, Float)
            if DraggableIndex then
                table.remove(Library.DraggableElements, DraggableIndex)
            end
        end

        if FloatScale then
            local ScaleIndex = table.find(Library.Scales, FloatScale)
            if ScaleIndex then
                table.remove(Library.Scales, ScaleIndex)
            end

            FloatScale = nil
        end

        for _, Child in HandledChildren do
            if not Child or not Child.Parent then
                continue
            end

            Child.Parent = OriginalParents[Child] or BoxHolder
            Child.LayoutOrder = OriginalLayoutOrders[Child] or 0
        end

        if Placeholder then
            Placeholder:Destroy()
            Placeholder = nil
        end
        
        PlaceholderHeader = nil

        if Float then
            Float:Destroy()
            Float = nil
        end

        Box.PopOutFloat = nil
        Box.PopOutPlaceholder = nil
        Box.PopOutDockedWidth = nil
        Box.PoppedOut = false

        table.clear(HandledChildren)
        table.clear(OriginalParents)
        table.clear(OriginalLayoutOrders)

        if Options.After then
            Options.After()
        end
    end

    function Box:TogglePoppedOut()
        Box:SetPoppedOut(not Box.PoppedOut)
    end

    function Box:SetMaxPopOutHeight(Height: number?)
        if Height ~= nil then
            assert(typeof(Height) == "number", "Height must be a number or nil")
            assert(Height >= 0, "Height must be higher than 0")
        end

        Box.PopOutMaxHeight = Height
        if Box.PoppedOut and Box.Resize then
            Box:Resize()
        end
    end

    function Box:SetPopOutWidth(Width: number?)
        if Width ~= nil then
            assert(typeof(Width) == "number", "Width must be a number or nil")
            assert(Width >= 0, "Width must be higher than 0")
        end

        Box.PopOutWidth = Width
        ApplyPopOutWidth()
    end

    --// Drag Handler
    local function StopDrag()
        if DragState == "Idle" then
            return
        end

        local WasDragging = DragState == "Dragging"
        local DidMove = DragDidMove
        DragState = "Idle"
        DragInput = nil
        PressMouse = nil
        DragStartPos = nil
        DragDidMove = false

        if DragChanged and DragChanged.Connected then
            DragChanged:Disconnect()
            DragChanged = nil
        end

        if not WasDragging or not Box.PoppedOut or not Float then
            return
        end

        local FloatCenter = Float.AbsolutePosition + (Float.AbsoluteSize * 0.5)
        local NearPlaceholder = false
        if Library.Toggled and Placeholder and Placeholder.Parent then
            local PlaceholderCenter = Placeholder.AbsolutePosition + (Placeholder.AbsoluteSize * 0.5)
            NearPlaceholder = (FloatCenter - PlaceholderCenter).Magnitude <= Library.PopOutSnapDistance
        end

        if NearPlaceholder or (DidMove and not IsScreenPointOutsideMain(FloatCenter)) then
            Box:SetPoppedOut(false)
        end
    end

    local function BeginDrag(Input: InputObject)
        if DragState ~= "Idle" or Box.Destroyed or not (ScreenGui and ScreenGui.Parent) then
            return
        end

        local Point = Vector2.new(Input.Position.X, Input.Position.Y)
        local Top = GetTopFloatAt(Point)
        if Box.PoppedOut then
            if not Float or Top ~= Float then
                return
            end
        elseif Top ~= nil and not Header:IsDescendantOf(Top) then
            return
        end

        DragState = "Holding"
        DragInput = Input
        PressMouse = Vector2.new(Input.Position.X, Input.Position.Y)
        DragStartPos = nil
        DragDidMove = false

        if Box.PoppedOut and Float then
            RaiseFloat()
        end

        DragChanged = Input.Changed:Connect(function()
            if Input.UserInputState == Enum.UserInputState.End then
                StopDrag()
            end
        end)

        task.delay(Library.PopOutHoldTime, function()
            if (DragState :: any) ~= "Holding" or DragInput ~= Input then
                return
            end

            DragState = "Dragging"
            if Box.PoppedOut and Float then
                RaiseFloat()
                DragStartPos = Float.Position
            end
        end)
    end

    local function UpdateDrag(Input: InputObject)
        if DragState ~= "Dragging" or not PressMouse then
            return
        end
        if not (ScreenGui and ScreenGui.Parent) then
            StopDrag()
            return
        end

        local MousePosition = Vector2.new(Input.Position.X, Input.Position.Y)
        local Delta = MousePosition - PressMouse

        if not Box.PoppedOut then
            if Delta.Magnitude < Library.PopOutDragThreshold then
                return
            end

            Box:SetPoppedOut(true)
            if not Float then
                return
            end

            RaiseFloat()
            DragStartPos = Float.Position
            DragDidMove = true
        elseif Delta.Magnitude >= Library.PopOutDragThreshold then
            DragDidMove = true
        end

        if Float and DragStartPos then
            Float.Position = UDim2.new(
                DragStartPos.X.Scale,
                DragStartPos.X.Offset + Delta.X,
                DragStartPos.Y.Scale,
                DragStartPos.Y.Offset + Delta.Y
            )
        end
    end

    local function BindDragSource(Gui: GuiObject)
        Library:GiveSignal(Gui.InputBegan:Connect(function(Input: InputObject)
            if IsClickInput(Input) then
                BeginDrag(Input)
            end
        end))
    end

    BindDragSource(Header)
    for _, Descendant in Header:QueryDescendants("GuiObject:not(ImageButton)") do
        BindDragSource(Descendant)
    end

    Library:GiveSignal(Header.DescendantAdded:Connect(function(Descendant)
        if Descendant:IsA("GuiObject") and not Descendant:IsA("ImageButton") then
            BindDragSource(Descendant)
        end
    end))

    Library:GiveSignal(UserInputService.InputChanged:Connect(function(Input: InputObject)
        if IsHoverInput(Input) then
            UpdateDrag(Input)
        end
    end))
end

--// Deprecated \\--
function Library:MakeOutline(Frame: GuiObject, Corner: number?, ZIndex: number?)
    warn("Obsidian:MakeOutline is deprecated, please use Obsidian:AddOutline instead.")
    local Holder = New("Frame", {
        BackgroundColor3 = "DarkColor",
        Position = UDim2.fromOffset(-2, -2),
        Size = UDim2.new(1, 4, 1, 4),
        ZIndex = ZIndex,
        Parent = Frame,
    })

    local Outline = New("Frame", {
        BackgroundColor3 = "OutlineColor",
        Position = UDim2.fromOffset(1, 1),
        Size = UDim2.new(1, -2, 1, -2),
        ZIndex = ZIndex,
        Parent = Holder,
    })

    if Corner and Corner > 0 then
        New("UICorner", {
            CornerRadius = UDim.new(0, Corner + 1),
            Parent = Holder,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, Corner),
            Parent = Outline,
        })
    end

    return Holder, Outline
end

function Library:AddDraggableLabel(...)
    local Params = select(1, ...)
    local Text
    local Icon
    local IconPosition = "left"

    if typeof(Params) == "table" then
        Text = Params.Text
        Icon = Params.Icon
        IconPosition = Params.IconPosition or "left"
    elseif typeof(Params) == "string" then
        Text = Params
        Icon = select(2, ...)
        IconPosition = select(3, ...) or "left"
    end

    if typeof(IconPosition) ~= "string" then
        IconPosition = "left"
    end

    IconPosition = string.lower(IconPosition)
    assert(IconPosition == "left" or IconPosition == "right", "Icon Position needs to be either 'left' or 'right'.")

    local DraggableLabel = {
        Connections = {},
        Destroyed = false
    }

    local IconImage
    local Label = New("TextLabel", {
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundColor3 = "BackgroundColor",
        Size = UDim2.fromOffset(0, 0),
        Position = UDim2.fromOffset(6, 6),
        Text = Text,
        TextSize = 15,
        ZIndex = 1,
        Parent = Floats,
    })

    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Label,
        })
    )

    local Padding = New("UIPadding", {
        PaddingBottom = UDim.new(0, 6),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        PaddingTop = UDim.new(0, 6),
        Parent = Label,
    })
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = Label,
        })
    )

    Library:AddOutline(Label)
    Library:MakeDraggable(Label, Label, true)

    function DraggableLabel:SetText(Text: string)
        Label.Text = Text
    end

    function DraggableLabel:SetIcon(NewIcon: string)
        Icon = NewIcon

        local IsNotEmpty = Icon and Trim(tostring(Icon)) ~= ""
        if IsNotEmpty then
            local CustomIcon = Library:GetCustomIcon(Icon)
            assert(CustomIcon, "Icon must be a valid Roblox asset or a valid URL or a valid lucide icon.")

            IconImage = if IconImage then Library:ApplyIcon(IconImage, CustomIcon) else Library:CreateIcon(CustomIcon, {
                ImageColor3 = "FontColor",
                Size = UDim2.fromOffset(16, 16),
                ZIndex = 2,
                Parent = Label,
            })
        end

        if IconImage then IconImage.Visible = IsNotEmpty end
        DraggableLabel:SetIconPosition(IconPosition)
    end

    function DraggableLabel:SetIconPosition(NewPosition: string)
        IconPosition = string.lower(NewPosition)
        assert(IconPosition == "left" or IconPosition == "right", "Icon Position needs to be either 'left' or 'right'.")

        local IsNotEmpty = Icon and Trim(tostring(Icon)) ~= ""
        Padding.PaddingLeft = UDim.new(0, (IsNotEmpty and IconPosition == "left") and 34 or 12)
        Padding.PaddingRight = UDim.new(0, (IsNotEmpty and IconPosition == "right") and 34 or 12)

        if IconImage then
            if IconPosition == "left" then
                IconImage.AnchorPoint = Vector2.new(0, 0.5)
                IconImage.Position = UDim2.new(0, -22, 0.5, 0)
            else
                IconImage.AnchorPoint = Vector2.new(1, 0.5)
                IconImage.Position = UDim2.new(1, 22, 0.5, 0)
            end
        end
    end

    function DraggableLabel:SetVisible(Visible: boolean)
        Label.Visible = Visible
    end

    DraggableLabel:SetIcon(Icon)
    DraggableLabel.Label = Label

    if not table.find(Library.DraggableElements, Label) then
        table.insert(Library.DraggableElements, Label)
    end

    PositionDraggable(Label, Label.Position)

    function DraggableLabel:Destroy()
        DraggableLabel.Destroyed = true

        if DraggableLabel.Connections then
            for _, connection in DraggableLabel.Connections do
                connection:Disconnect()
            end
        end

        local ElemIdx = table.find(Library.DraggableElements, Label)
        if ElemIdx then
            table.remove(Library.DraggableElements, ElemIdx)
        end

        if Label then
            Label:Destroy()
        end
    end

    return DraggableLabel
end

function Library:AddDraggableButton(...)
    local Params = select(1, ...)

    local Text
    local Func
    local ExcludeScaling
    local ExcludeDragging

    if typeof(Params) == "table" then
        Text = Params.Text
        Func = Params.Callback or Params.Func
        ExcludeScaling = Params.ExcludeScaling
        ExcludeDragging = Params.ExcludeDragging
    elseif typeof(Params) == "string" then
        Text = Params
        Func = select(2, ...)
        ExcludeScaling = select(3, ...)
        ExcludeDragging = select(4, ...)
    end

    local DraggableButton = {
        Connections = {},
        Destroyed = false
    }

    local Button = New("TextButton", {
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(6, 6),
        TextSize = 16,
        ZIndex = 1,
        Parent = Floats,
    })
    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Button,
        })
    )
    if not ExcludeScaling then
        table.insert(
            Library.Scales,
            New("UIScale", {
                Parent = Button,
            })
        )
    end
    Library:AddOutline(Button)

    local PressPosition
    Button.InputBegan:Connect(function(Input: InputObject)
        if IsMouseInput(Input) then
            PressPosition = Button.AbsolutePosition
        end
    end)
    Button.Activated:Connect(function()
        if PressPosition and (Button.AbsolutePosition - PressPosition).Magnitude > 10 then
            return
        end

        Library:SafeCallback(Func, DraggableButton)
    end)

    function DraggableButton:SetText(Text: string)
        local X, Y = Library:GetTextBounds(Text, Library.Scheme.Font, 16)

        Button.Text = Text
        Button.Size = UDim2.fromOffset(X * 2, Y * 2)
    end

    if not ExcludeDragging then
        Library:MakeDraggable(Button, Button, true)
    end
    DraggableButton:SetText(Text)
    DraggableButton.Button = Button

    if not table.find(Library.DraggableElements, Button) then
        table.insert(Library.DraggableElements, Button)
    end

    PositionDraggable(Button, Button.Position)

    function DraggableButton:Destroy()
        DraggableButton.Destroyed = true

        if DraggableButton.Connections then
            for _, connection in DraggableButton.Connections do
                connection:Disconnect()
            end
        end

        local ElemIdx = table.find(Library.DraggableElements, Button)
        if ElemIdx then
            table.remove(Library.DraggableElements, ElemIdx)
        end

        if Button then
            Button:Destroy()
        end
    end

    return DraggableButton
end

function Library:AddDraggableMenu(Name: string)
    local Holder = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(0, 0),
        ZIndex = 1,
        Parent = Floats,
    })
    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Holder,
        })
    )
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = Holder,
        })
    )
    Library:AddOutline(Holder)

    local DividerLine = Library:MakeLine(Holder, {
        Position = UDim2.fromOffset(0, 34),
        Size = UDim2.new(1, 0, 0, 1),
    })

    local Label = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 34),
        Text = Name,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Holder,
    })
    local LabelPadding = New("UIPadding", {
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        Parent = Label,
    })

    local Container = New("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 35),
        Size = UDim2.new(1, 0, 1, -35),
        Parent = Holder,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 7),
        Parent = Container,
    })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 7),
        PaddingLeft = UDim.new(0, 7),
        PaddingRight = UDim.new(0, 7),
        PaddingTop = UDim.new(0, 7),
        Parent = Container,
    })

    Library:MakeDraggable(Holder, Label, true)

    if not table.find(Library.DraggableElements, Holder) then
        table.insert(Library.DraggableElements, Holder)
    end

    PositionDraggable(Holder, Holder.Position)

    return Holder, Container, Label, DividerLine, LabelPadding
end

function Library:AddDraggableImageButton(...)
    local Params = select(1, ...)

    local Icon
    local IconSize
    local Func
    local ExcludeScaling
    local ExcludeDragging

    if typeof(Params) == "table" then
        Icon = Params.Icon
        IconSize = Params.IconSize or 24
        Func = Params.Callback or Params.Func
        ExcludeScaling = Params.ExcludeScaling
        ExcludeDragging = Params.ExcludeDragging
    elseif typeof(Params) == "string" or typeof(Params) == "number" then
        Icon = Params
        IconSize = select(2, ...)
        Func = select(3, ...)
        ExcludeScaling = select(4, ...)
        ExcludeDragging = select(5, ...)
    end

    local DraggableImageButton = {}

    local Button = New("TextButton", {
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(IconSize + 12, IconSize + 12),
        Text = "",
        ZIndex = 1,
        Parent = Floats,
    })

    local IconImage = Library:CreateIcon(nil, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(IconSize, IconSize),
        ImageColor3 = "FontColor",
        ZIndex = 2,
        Parent = Button,
    })

    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Button,
        })
    )
    if not ExcludeScaling then
        table.insert(
            Library.Scales,
            New("UIScale", {
                Parent = Button,
            })
        )
    end
    Library:AddOutline(Button)

    local PressPosition
    Button.InputBegan:Connect(function(Input: InputObject)
        if IsMouseInput(Input) then
            PressPosition = Button.AbsolutePosition
        end
    end)
    Button.Activated:Connect(function()
        if PressPosition and (Button.AbsolutePosition - PressPosition).Magnitude > 10 then
            return
        end

        Library:SafeCallback(Func, DraggableImageButton)
    end)

    function DraggableImageButton:SetIcon(NewIcon: string)
        Icon = NewIcon or Icon

        local CustomIcon = Library:GetCustomIcon(Icon)
        assert(CustomIcon, "Icon must be a valid Roblox asset or a valid URL or a valid lucide icon.")

        IconImage = Library:ApplyIcon(IconImage, CustomIcon)
    end

    function DraggableImageButton:SetIconSize(NewSize: number)
        IconSize = NewSize
        IconImage.Size = UDim2.fromOffset(IconSize, IconSize)
        Button.Size = UDim2.fromOffset(IconSize + 12, IconSize + 12)
    end

    if not ExcludeDragging then
        Library:MakeDraggable(Button, Button, true)
    end
    DraggableImageButton:SetIcon(Icon)
    DraggableImageButton.Button = Button

    if not table.find(Library.DraggableElements, Button) then
        table.insert(Library.DraggableElements, Button)
    end

    PositionDraggable(Button, Button.Position)

    return DraggableImageButton
end

--// Watermark - Deprecated \\--
do
    local WatermarkLabel = Library:AddDraggableLabel("")
    WatermarkLabel:SetVisible(false)

    function Library:SetWatermark(Text: string)
        warn("Watermark is deprecated, please use Library:AddDraggableLabel instead.")
        WatermarkLabel:SetText(Text)
    end

    function Library:SetWatermarkVisibility(Visible: boolean)
        warn("Watermark is deprecated, please use Library:AddDraggableLabel instead.")
        WatermarkLabel:SetVisible(Visible)
    end
end

--// Context Menu \\--
local CurrentMenu

local function CloseMenus(Until: any?, ShouldClose: ((Menu: any) -> boolean)?)
    local Closed = {}

    while CurrentMenu and CurrentMenu ~= Until and not Closed[CurrentMenu] do
        local Menu = CurrentMenu
        if ShouldClose and not ShouldClose(Menu) then
            break
        end

        Closed[Menu] = true
        Menu:Close()
    end
end

function Library:AddContextMenu(
    Holder: GuiObject,
    Size: UDim2 | () -> (),
    Offset: { [number]: number } | () -> {},
    List: number?,
    ActiveCallback: (Active: boolean) -> ()?,
    IgnoreCornerRadius: boolean?,
    SpecificCornersOnly: ("top" | "bottom" | "no_left" | "no_top_left")?, -- stupid way of doing this
    AnimationType: ("Dropdown" | "KeyPicker" | "none")?
)
    local Menu
    local HolderGui = Holder:FindFirstAncestorOfClass("ScreenGui")
    local ParentGui = Overlay
    if HolderGui and HolderGui ~= ScreenGui and Library.ActiveLoading and HolderGui == Library.ActiveLoading.ScreenGui then
        ParentGui = HolderGui
    end

    if List then
        Menu = New("ScrollingFrame", {
            AutomaticCanvasSize = Enum.AutomaticSize.None,
            AutomaticSize = List == 1 and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
            BackgroundColor3 = "BackgroundColor",
            BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            CanvasSize = UDim2.fromOffset(0, 0),
            ScrollBarImageColor3 = "OutlineColor",
            ScrollBarThickness = List == 2 and 2 or 0,
            Size = typeof(Size) == "function" and UDim2.new() or Size,
            TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            Visible = false,
            ZIndex = 1,
            Parent = ParentGui,
        })
    else
        Menu = New("Frame", {
            BackgroundColor3 = "BackgroundColor",
            Size = typeof(Size) == "function" and UDim2.new() or Size,
            Visible = false,
            ZIndex = 1,
            Parent = ParentGui,
        })
    end
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = Menu,
        })
    )

    New("UIStroke", {
        Color = "OutlineColor",
        Parent = Menu,
    })

    local Corner;
    if IgnoreCornerRadius ~= true then
        if SpecificCornersOnly == "top" then
            Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomRightRadius = UDim.new(0, 0),
                BottomLeftRadius = UDim.new(0, 0),
                Parent = Menu,
            }); table.insert(Library.SpecificCorners, Corner)
        elseif SpecificCornersOnly == "bottom" then
            Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, 0),
                BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Menu,
            }); table.insert(Library.SpecificCorners, Corner)
        elseif SpecificCornersOnly == "no_left" then
            Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomLeftRadius = UDim.new(0, 0),
                Parent = Menu,
            }); table.insert(Library.SpecificCorners, Corner)
        elseif SpecificCornersOnly == "no_top_left" then
            Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Menu,
            }); table.insert(Library.SpecificCorners, Corner)
        else
            Corner = New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Menu,
            }); table.insert(Library.Corners, Corner)
        end
    end

    local Table = {
        Connections = {},
        Destroyed = false,

        Active = false,
        ActiveCallback = ActiveCallback,

        Holder = Holder,
        Menu = Menu,
        Corner = Corner,

        List = nil,
        Signal = nil,

        Size = Size,
        AutoSizeY = List == 1,

        OpenCloseTween = nil,
        Animated = function()
            if not AnimationType or AnimationType == "none" then
                return false
            end

            if not (Library.Animations and Library.Animations[AnimationType] == true) then
                return false
            end

            return true, Library[string.format("%sTransitionInfo", AnimationType)] or TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        end
    }

    if List == 1 then
        Table.List = New("UIListLayout", {
            Parent = Menu,
        })
    end

    function Table:Open()
        if CurrentMenu == Table then
            return
        end

        local NestedParent = nil
        local Check = CurrentMenu
        while Check do
            if Holder:IsDescendantOf(Check.Menu) then
                NestedParent = Check
                break
            end
            Check = Check.ParentMenu
        end

        CloseMenus(NestedParent)

        Table.ParentMenu = NestedParent
        CurrentMenu = Table
        Table.Active = true
        Menu.ZIndex = NestedParent and NestedParent.Menu.ZIndex + 1 or 1

        local TargetParent = if ParentGui == Overlay then Overlay else ParentGui
        Menu.Parent = nil
        Menu.Parent = TargetParent

        if typeof(Offset) == "function" then
            Menu.Position = UDim2.fromOffset(
                math.floor(Holder.AbsolutePosition.X + Offset()[1]),
                math.floor(Holder.AbsolutePosition.Y + Offset()[2])
            )
        else
            Menu.Position = UDim2.fromOffset(
                math.floor(Holder.AbsolutePosition.X + Offset[1]),
                math.floor(Holder.AbsolutePosition.Y + Offset[2])
            )
        end

        local TargetSize = typeof(Table.Size) == "function" and Table.Size() or Table.Size

        if typeof(ActiveCallback) == "function" then
            Library:SafeCallback(ActiveCallback, true)
        end

        if Table.OpenCloseTween then
            StopTween(Table.OpenCloseTween, true)
            Table.OpenCloseTween = nil
        end

        local IsAnimated, TweenInfo = Table.Animated()
        if IsAnimated == true then
            local OpenSize = TargetSize
            if Table.AutoSizeY then
                local FullHeight = Menu.AbsoluteSize.Y

                Menu.AutomaticSize = Enum.AutomaticSize.None
                OpenSize = UDim2.new(TargetSize.X.Scale, TargetSize.X.Offset, 0, FullHeight)
            end

            Menu.Size = UDim2.new(OpenSize.X.Scale, OpenSize.X.Offset, 0, 0)
            Menu.Visible = true

            local Tween = TweenService:Create(Menu, TweenInfo, { Size = OpenSize })
            Table.OpenCloseTween = Tween

            Tween.Completed:Once(function()
                if Table.OpenCloseTween == Tween then
                    StopTween(Table.OpenCloseTween, true)
                    Table.OpenCloseTween = nil

                    if Table.AutoSizeY then
                        Menu.AutomaticSize = Enum.AutomaticSize.Y
                    end
                end
            end)

            Tween:Play()
        else
            Menu.Size = TargetSize
            Menu.Visible = true
        end

        Table.Signal = Holder:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
            if typeof(Offset) == "function" then
                Menu.Position = UDim2.fromOffset(
                    math.floor(Holder.AbsolutePosition.X + Offset()[1]),
                    math.floor(Holder.AbsolutePosition.Y + Offset()[2])
                )
            else
                Menu.Position = UDim2.fromOffset(
                    math.floor(Holder.AbsolutePosition.X + Offset[1]),
                    math.floor(Holder.AbsolutePosition.Y + Offset[2])
                )
            end

            local HolderAllowed = Table.ParentMenu ~= nil or Library:IsInsideFrame(Library.WindowContainer, Holder)
            if not HolderAllowed then
                for _, Surface in Library.DraggableElements do
                    if not (Surface and Library:IsInsideFrame(Surface, Holder)) then
                        continue
                    end

                    HolderAllowed = true
                    break
                end
            end

            if not HolderAllowed and Table.Active then
                Table:Close()
            end
        end)
    end

    function Table:Close()
        if CurrentMenu ~= Table then
            return
        end

        if Table.Signal then
            Table.Signal:Disconnect()
            Table.Signal = nil
        end

        Table.Active = false
        CurrentMenu = Table.ParentMenu
        Table.ParentMenu = nil

        if typeof(ActiveCallback) == "function" then
            Library:SafeCallback(ActiveCallback, false)
        end

        if Table.OpenCloseTween then
            StopTween(Table.OpenCloseTween, true)
            Table.OpenCloseTween = nil
        end

        local IsAnimated, TweenInfo = Table.Animated()
        if IsAnimated == true then
            if Table.AutoSizeY then
                Menu.AutomaticSize = Enum.AutomaticSize.None
            end

            local CurrentSize = Menu.Size
            local CollapsedSize = UDim2.new(CurrentSize.X.Scale, CurrentSize.X.Offset, 0, 0)

            local Tween = TweenService:Create(Menu, TweenInfo, { Size = CollapsedSize })
            Table.OpenCloseTween = Tween

            Tween.Completed:Once(function()
                if Table.OpenCloseTween == Tween then
                    StopTween(Table.OpenCloseTween, true)
                    Table.OpenCloseTween = nil

                    Menu.Visible = false
                    if Table.AutoSizeY then
                        Menu.AutomaticSize = Enum.AutomaticSize.Y
                    end
                end
            end)

            Tween:Play()
        else
            Menu.Visible = false
        end
    end

    function Table:Toggle()
        if Table.Active then
            Table:Close()
        else
            Table:Open()
        end
    end

    function Table:SetSize(Size)
        Table.Size = Size

        if typeof(Size) ~= "function" then
            Menu.Size = Size
        elseif Table.Active then
            Menu.Size = Size()
        end
    end

    function Table:Destroy()
        Table.Destroyed = true

        if Table.Connections then
            for _, Connection in Table.Connections do
                Connection:Disconnect()
            end
        end

        if Table.Active then
            CloseMenus(Table)
            Table:Close()
        end

        if Table.OpenCloseTween then
            StopTween(Table.OpenCloseTween, true)
            Table.OpenCloseTween = nil
        end

        local MenuIndex = table.find(Library.ContextMenus, Table)
        if MenuIndex then
            table.remove(Library.ContextMenus, MenuIndex)
        end

        if Menu then
            Menu:Destroy()
        end
    end

    table.insert(Library.ContextMenus, Table)
    return Table
end

Library:GiveSignal(UserInputService.InputBegan:Connect(function(Input: InputObject)
    if Library.Unloaded then
        return
    end

    if IsClickInput(Input, true) then
        local Location = Input.Position

        CloseMenus(nil, function(Menu)
            return not (Library:MouseIsOverFrame(Menu.Menu, Location) or Library:MouseIsOverFrame(Menu.Holder, Location))
        end)
    end
end))

--// Tooltip \\--
local TooltipLabel = New("TextLabel", {
    BackgroundColor3 = "BackgroundColor",
    TextSize = 14,
    TextWrapped = true,
    Visible = false,
    ZIndex = 30,
    Parent = ScreenGui,
})
New("UIPadding", {
    PaddingBottom = UDim.new(0, 2),
    PaddingLeft = UDim.new(0, 4),
    PaddingRight = UDim.new(0, 4),
    PaddingTop = UDim.new(0, 2),
    Parent = TooltipLabel,
})
table.insert(
    Library.Scales,
    New("UIScale", {
        Parent = TooltipLabel,
    })
)
New("UIStroke", {
    Color = "OutlineColor",
    Parent = TooltipLabel,
})
table.insert(
    Library.Corners,
    New("UICorner", {
        CornerRadius = UDim.new(0, Library.CornerRadius / 2),
        Parent = TooltipLabel,
    })
)

local TooltipMeasureId = 0
local LastTooltipText = ""
local LastTooltipMaxWidth = 0

local function UpdateTooltipSize(Force: boolean?)
    if Library.Unloaded or not TooltipLabel.Visible then
        return
    end

    local MaxWidth = math.max(
        40,
        (workspace.CurrentCamera.ViewportSize.X - TooltipLabel.AbsolutePosition.X - 8) / Library.DPIScale
    )

    if
        not Force
        and TooltipLabel.Text == LastTooltipText
        and math.abs(MaxWidth - LastTooltipMaxWidth) < 1
        and TooltipLabel.Size.X.Offset > 0
    then
        return
    end

    TooltipMeasureId += 1
    local MeasureId = TooltipMeasureId
    local Text = TooltipLabel.Text

    local X, Y = Library:GetTextBounds(Text, TooltipLabel.FontFace, TooltipLabel.TextSize, MaxWidth)
    if MeasureId ~= TooltipMeasureId or TooltipLabel.Text ~= Text then
        return
    end

    LastTooltipText = Text
    LastTooltipMaxWidth = MaxWidth
    TooltipLabel.Size = UDim2.fromOffset(X + 8, Y + 4)
end

TooltipLabel:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
    UpdateTooltipSize(false)
end)

local CurrentHoverInstance
function Library:AddTooltip(InfoStr: string, DisabledInfoStr: string, HoverInstance: GuiObject)
    local TooltipTable = {
        Disabled = false,
        Hovering = false,
        Signals = {},
    }

    local function DoHover()
        if
            CurrentHoverInstance == HoverInstance
            or Library.ActiveDialog
            or (CurrentMenu and not HoverInstance:IsDescendantOf(CurrentMenu.Menu) and Library:MouseIsOverFrame(CurrentMenu.Menu, Mouse))
            or (TooltipTable.Disabled and typeof(DisabledInfoStr) ~= "string")
            or (not TooltipTable.Disabled and typeof(InfoStr) ~= "string")
        then
            return
        end
        CurrentHoverInstance = HoverInstance

        local HolderGui = HoverInstance:FindFirstAncestorOfClass("ScreenGui")
        if HolderGui and HolderGui ~= ScreenGui and Library.ActiveLoading and HolderGui == Library.ActiveLoading.ScreenGui then
            TooltipLabel.Parent = HolderGui
        else
            TooltipLabel.Parent = ScreenGui
        end

        TooltipLabel.Text = TooltipTable.Disabled and DisabledInfoStr or InfoStr
        TooltipLabel.Position = UDim2.fromOffset(
            Mouse.X + (Library.ShowCustomCursor and 8 or 14),
            Mouse.Y + (Library.ShowCustomCursor and 8 or 12)
        )
        TooltipLabel.Visible = true
        UpdateTooltipSize(true)

        while
            (Library.Toggled or Library.ActiveLoading)
            and not Library.ActiveDialog
            and Library:MouseIsOverFrame(HoverInstance, Mouse)
            and not (CurrentMenu and not HoverInstance:IsDescendantOf(CurrentMenu.Menu) and Library:MouseIsOverFrame(CurrentMenu.Menu, Mouse))
        do
            TooltipLabel.Position = UDim2.fromOffset(
                Mouse.X + (Library.ShowCustomCursor and 8 or 14),
                Mouse.Y + (Library.ShowCustomCursor and 8 or 12)
            )

            RunService.RenderStepped:Wait()
        end

        TooltipLabel.Visible = false
        CurrentHoverInstance = nil
    end

    local function GiveSignal(Connection: RBXScriptConnection | RBXScriptSignal)
        local ConnectionType = typeof(Connection)
        if Connection and (ConnectionType == "RBXScriptConnection" or ConnectionType == "RBXScriptSignal") then
            table.insert(TooltipTable.Signals, Connection)
        end

        return Connection
    end

    GiveSignal(HoverInstance.MouseEnter:Connect(DoHover))
    GiveSignal(HoverInstance.MouseMoved:Connect(DoHover))
    GiveSignal(HoverInstance.MouseLeave:Connect(function()
        if CurrentHoverInstance ~= HoverInstance then
            return
        end

        TooltipLabel.Visible = false
        CurrentHoverInstance = nil
    end))

    function TooltipTable:Destroy()
        for Index = #TooltipTable.Signals, 1, -1 do
            local Connection = table.remove(TooltipTable.Signals, Index)
            if Connection and Connection.Connected then
                Connection:Disconnect()
            end
        end

        if CurrentHoverInstance == HoverInstance then
            if TooltipLabel then
                TooltipLabel.Visible = false
            end

            CurrentHoverInstance = nil
        end
    end

    table.insert(Tooltips, TooltipLabel)
    return TooltipTable
end

function Library:OnUnload(Callback)
    table.insert(Library.UnloadSignals, Callback)
end

local BaseAddons, BaseGroupbox = {}, {}
do
    local Funcs = {}

    function Funcs:AddKeyPicker(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.KeyPicker)

        local ParentObj = self
        local ToggleLabel = ParentObj.TextLabel

        if ParentObj.Type == "Button" or ParentObj.Type == "SubButton" then
            assert(Info.Mode == "Press", "KeyPicker on Buttons can only be applied with the 'Press' mode.")

            ToggleLabel = ParentObj.Base
        end

        local KeyPicker = {
            Connections = {},

            Text = Info.Text,
            Value = Info.Default, -- Key
            Modifiers = Info.DefaultModifiers, -- Modifiers
            DisplayValue = Info.Default, -- Picker Text

            Blacklisted = Info.Blacklisted,
            BlacklistedModifiers = Info.BlacklistedModifiers,
            Whitelisted = Info.Whitelisted,
            WhitelistedModifiers = Info.WhitelistedModifiers,

            Toggled = false,
            Mode = Info.Mode,
            SyncToggleState = Info.SyncToggleState,

            NoUI = Info.NoUI == true,
            MenuVisible = Info.NoUI ~= true,

            Callback = Info.Callback,
            ChangedCallback = Info.ChangedCallback,
            Changed = Info.Changed,
            Clicked = Info.Clicked,

            Type = "KeyPicker",
            Idx = Idx,
        }

        if KeyPicker.Mode == "Press" then
            assert(ParentObj.Type == "Label" or ParentObj.Type == "Button" or ParentObj.Type == "SubButton", "KeyPicker with the mode 'Press' can be only applied on Labels and Buttons.")

            KeyPicker.SyncToggleState = false
            Info.Modes = { "Press" }
            Info.Mode = "Press"
        end

        if KeyPicker.SyncToggleState then
            Info.Modes = { "Toggle", "Hold" }

            if not table.find(Info.Modes, Info.Mode) then
                Info.Mode = "Toggle"
            end
        end

        local Picking = false
        local IsForButton = ParentObj.Type == "Button" or ParentObj.Type == "SubButton"

        -- Special Keys
        local SpecialKeys = {
            ["MB1"] = Enum.UserInputType.MouseButton1,
            ["MB2"] = Enum.UserInputType.MouseButton2,
            ["MB3"] = Enum.UserInputType.MouseButton3,
        }

        local SpecialKeysInput = {
            [Enum.UserInputType.MouseButton1] = "MB1",
            [Enum.UserInputType.MouseButton2] = "MB2",
            [Enum.UserInputType.MouseButton3] = "MB3",
        }

        -- Modifiers
        local Modifiers = {
            ["LAlt"] = Enum.KeyCode.LeftAlt,
            ["RAlt"] = Enum.KeyCode.RightAlt,

            ["LCtrl"] = Enum.KeyCode.LeftControl,
            ["RCtrl"] = Enum.KeyCode.RightControl,

            ["LShift"] = Enum.KeyCode.LeftShift,
            ["RShift"] = Enum.KeyCode.RightShift,

            ["Tab"] = Enum.KeyCode.Tab,
            ["CapsLock"] = Enum.KeyCode.CapsLock,
        }

        local ModifiersInput = {
            [Enum.KeyCode.LeftAlt] = "LAlt",
            [Enum.KeyCode.RightAlt] = "RAlt",

            [Enum.KeyCode.LeftControl] = "LCtrl",
            [Enum.KeyCode.RightControl] = "RCtrl",

            [Enum.KeyCode.LeftShift] = "LShift",
            [Enum.KeyCode.RightShift] = "RShift",

            [Enum.KeyCode.Tab] = "Tab",
            [Enum.KeyCode.CapsLock] = "CapsLock",
        }

        local IsModifierInput = function(Input)
            return Input.UserInputType == Enum.UserInputType.Keyboard and ModifiersInput[Input.KeyCode] ~= nil
        end

        local GetActiveModifiers = function()
            local ActiveModifiers = {}

            for Name, Input in Modifiers do
                if table.find(ActiveModifiers, Name) then
                    continue
                end
                if not UserInputService:IsKeyDown(Input) then
                    continue
                end

                table.insert(ActiveModifiers, Name)
            end

            return ActiveModifiers
        end

        local AreModifiersHeld = function(Required)
            if not (typeof(Required) == "table" and GetTableSize(Required) > 0) then
                return true
            end

            local ActiveModifiers = GetActiveModifiers()
            local Holding = true

            for _, Name in Required do
                if table.find(ActiveModifiers, Name) then
                    continue
                end

                Holding = false
                break
            end

            return Holding
        end

        local IsInputDown = function(Input)
            if not Input then
                return false
            end

            if SpecialKeysInput[Input.UserInputType] ~= nil then
                return UserInputService:IsMouseButtonPressed(Input.UserInputType)
                    and not UserInputService:GetFocusedTextBox()
            elseif Input.UserInputType == Enum.UserInputType.Keyboard then
                return UserInputService:IsKeyDown(Input.KeyCode) and not UserInputService:GetFocusedTextBox()
            else
                return false
            end
        end

        local ConvertToInputModifiers = function(CurrentModifiers)
            local InputModifiers = {}

            for _, name in CurrentModifiers do
                table.insert(InputModifiers, Modifiers[name])
            end

            return InputModifiers
        end

        local VerifyModifiers = function(CurrentModifiers)
            if typeof(CurrentModifiers) ~= "table" then
                return {}
            end

            local ValidModifiers = {}

            for _, name in CurrentModifiers do
                if not Modifiers[name] then
                    continue
                end

                table.insert(ValidModifiers, name)
            end

            return ValidModifiers
        end

        KeyPicker.Modifiers = VerifyModifiers(KeyPicker.Modifiers)

        local SlideOverflow = true
        local LastDisplayText = nil
        local MaxPickerWidth = 85
        local SlidingLabel

        local SlideForwardTween
        local SlideBackTween
        local HandleForwardTween = function(State)
            if State ~= Enum.PlaybackState.Completed then
                return
            end

            task.wait(1.5)
            if SlideBackTween then
                SlideBackTween:Play()
            end
        end

        local HandleBackTween = function(State)
            if State ~= Enum.PlaybackState.Completed then
                return
            end

            task.wait(1.5)
            if SlideForwardTween then
                SlideForwardTween:Play()
            end
        end

        local SlideForwardConn, SlideBackConn
        local CancelSlidingTweens = function()
            if SlideForwardConn then
                SlideForwardConn:Disconnect()
                SlideForwardConn = nil
            end

            if SlideBackConn then
                SlideBackConn:Disconnect()
                SlideBackConn = nil
            end

            if SlideForwardTween then
                StopTween(SlideForwardTween, true)
                SlideForwardTween = nil
            end

            if SlideBackTween then
                StopTween(SlideBackTween, true)
                SlideBackTween = nil
            end

            RunService.RenderStepped:Wait()
        end

        local Picker = New("TextButton", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromOffset(21, 21),
            Text = (IsForButton and SlideOverflow) and "" or KeyPicker.Value,
            TextSize = 14,
            TextTransparency = 0.4,
            Parent = ToggleLabel,
        })

        if IsForButton and SlideOverflow then
            Picker.ClipsDescendants = true

            SlidingLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0),
                Position = UDim2.new(0, 0, 0, 0),
                Text = KeyPicker.Value,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Center,
                Parent = Picker,
            })
        end

        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Picker,
        })

        local PickerCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = Picker,
        }); table.insert(Library.SpecificCorners, PickerCorner)

        local PickerHoverTween = nil

        local function ApplyPickerTextTransparency(Transparency: number)
            StopTween(PickerHoverTween)
            PickerHoverTween = nil

            Picker.TextTransparency = Transparency
            if SlidingLabel then
                SlidingLabel.TextTransparency = Transparency
            end
        end

        local function TweenPickerTextTransparency(Transparency: number)
            StopTween(PickerHoverTween)

            PickerHoverTween = TweenService:Create(Picker, Library.TweenInfo, {
                TextTransparency = Transparency,
            })
            PickerHoverTween:Play()

            if SlidingLabel then
                TweenService:Create(SlidingLabel, Library.TweenInfo, {
                    TextTransparency = Transparency,
                }):Play()
            end
        end

        table.insert(KeyPicker.Connections, Picker.MouseEnter:Connect(function()
            if ParentObj.Disabled then
                return
            end

            TweenPickerTextTransparency(0)
        end))

        table.insert(KeyPicker.Connections, Picker.MouseLeave:Connect(function()
            if ParentObj.Disabled then
                return
            end

            TweenPickerTextTransparency(0.4)
        end))

        if IsForButton then
            local Holder = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 21),
                Parent = ToggleLabel.Parent,
            })

            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                Padding = UDim.new(0, 6),
                Parent = Holder,
            })

            New("UIFlexItem", {
                FlexMode = Enum.UIFlexMode.Fill,
                Parent = ToggleLabel,
            })

            ToggleLabel.Parent = Holder
            Picker.Parent = Holder

            Picker.Size = UDim2.new(0, 18, 1, 0)
        end

        local KeybindsToggle = { Normal = KeyPicker.Mode ~= "Toggle" }
        do
            local Holder = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 16),
                Text = "",
                Visible = not Info.NoUI,
                Parent = Library.KeybindContainer,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Holder,
                })
            )
            local ButtonStroke = New("UIStroke", {
                Color = "OutlineColor",
                Enabled = false,
                Parent = Holder,
            })
            local ButtonPadding = New("UIPadding", {
                Parent = Holder,
            })

            local Label = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(0, 1),
                Text = "",
                TextSize = 14,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Holder,
            })

            local Checkbox = New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "MainColor",
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.fromOffset(14, 14),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Parent = Holder,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Checkbox,
                })
            )
            New("UIStroke", {
                Color = "OutlineColor",
                Parent = Checkbox,
            })

            local CheckImage = Library:CreateIcon(CheckIcon, {
                ImageColor3 = "FontColor",
                ImageTransparency = 1,
                Position = UDim2.fromOffset(2, 2),
                Size = UDim2.new(1, -4, 1, -4),
                Parent = Checkbox,
            })

            function KeybindsToggle:Display(State)
                if KeyPicker.Mode == "Press" then
                    Label.TextTransparency = 0.4
                    SetIconProperties(CheckImage, { ImageTransparency = 1 })
                    return
                end

                Label.TextTransparency = State and 0 or 0.5
                SetIconProperties(CheckImage, { ImageTransparency = State and 0 or 1 })
            end

            function KeybindsToggle:SetText(Text)
                Label.Text = Text
            end

            function KeybindsToggle:SetVisibility(Visibility)
                Holder.Visible = Visibility
            end

            function KeybindsToggle:SetNormal(Normal)
                KeybindsToggle.Normal = Normal

                local IsPress = KeyPicker.Mode == "Press"
                Holder.Active = not Normal or IsPress
                Checkbox.Visible = not Normal
                ButtonStroke.Enabled = IsPress
                Holder.BackgroundTransparency = IsPress and 0 or 1
                Holder.AutomaticSize = IsPress and Enum.AutomaticSize.X or Enum.AutomaticSize.None
                Holder.Size = IsPress and UDim2.fromOffset(0, 20) or UDim2.new(1, 0, 0, 16)
                ButtonPadding.PaddingLeft = UDim.new(0, IsPress and 8 or 0)
                ButtonPadding.PaddingRight = UDim.new(0, IsPress and 8 or 0)

                Label.AutomaticSize = Enum.AutomaticSize.X
                Label.Size = UDim2.fromScale(0, 1)
                Label.TextXAlignment = Enum.TextXAlignment.Left
                Label.Position = (not IsPress and not Normal) and UDim2.fromOffset(22, 0) or UDim2.fromOffset(0, 0)
            end

            KeyPicker.DoClick = function(...) end --// make luau lsp shut up
            table.insert(KeyPicker.Connections, Holder.MouseButton1Click:Connect(function()
                if KeyPicker.Mode == "Press" then
                    KeyPicker:DoClick()
                    return
                end

                if KeybindsToggle.Normal then
                    return
                end

                KeyPicker.Toggled = not KeyPicker.Toggled
                KeyPicker:DoClick()
                KeyPicker:Update()
            end))
            table.insert(KeyPicker.Connections, Holder.MouseEnter:Connect(function()
                if KeyPicker.Mode == "Press" and not ParentObj.Disabled then
                    Label.TextTransparency = 0
                end
            end))
            table.insert(KeyPicker.Connections, Holder.MouseLeave:Connect(function()
                if KeyPicker.Mode == "Press" then
                    Label.TextTransparency = 0.4
                end
            end))

            KeybindsToggle.Holder = Holder
            KeybindsToggle.Label = Label
            KeybindsToggle.Checkbox = Checkbox
            KeybindsToggle.Loaded = true
            table.insert(Library.KeybindToggles, KeybindsToggle)
        end

        local ModeButtons = {}
        local ModeCorners = {}
        local TotalModeButtons = GetTableSize(Info.Modes) + 1
        local MenuCornersOnly = if TotalModeButtons == 1 then "no_left" else "no_top_left"

        local MenuTable
        MenuTable = Library:AddContextMenu(Picker, UDim2.fromOffset(62, 0), function()
            return { Picker.AbsoluteSize.X + 1.5, 0.5 }
        end, 1, function(Active: boolean)
            local Half = UDim.new(0, Library.CornerRadius / 2)
            local Zero = UDim.new(0, 0)

            PickerCorner.TopLeftRadius = Half
            PickerCorner.BottomLeftRadius = Half
            PickerCorner.TopRightRadius = Active and Zero or Half
            PickerCorner.BottomRightRadius = Active and Zero or Half

            local MenuCorner = MenuTable and MenuTable.Corner
            if MenuCorner then
                if MenuCornersOnly == "no_left" then
                    MenuCorner.TopLeftRadius = Zero
                    MenuCorner.BottomLeftRadius = Zero
                    MenuCorner.TopRightRadius = Half
                    MenuCorner.BottomRightRadius = Half
                else
                    MenuCorner.TopLeftRadius = Zero
                    MenuCorner.TopRightRadius = Half
                    MenuCorner.BottomRightRadius = Half
                    MenuCorner.BottomLeftRadius = Half
                end
            end

            for _, Entry in ModeCorners do
                local Corner = Entry.Corner
                if Entry.Style == "single" then
                    Corner.TopLeftRadius = Zero
                    Corner.BottomLeftRadius = Zero
                    Corner.TopRightRadius = Half
                    Corner.BottomRightRadius = Half
                elseif Entry.Style == "first" then
                    Corner.TopLeftRadius = Zero
                    Corner.TopRightRadius = Half
                    Corner.BottomLeftRadius = Zero
                    Corner.BottomRightRadius = Zero
                elseif Entry.Style == "last" then
                    Corner.TopLeftRadius = Zero
                    Corner.TopRightRadius = Zero
                    Corner.BottomLeftRadius = Half
                    Corner.BottomRightRadius = Half
                end
            end
        end, false, MenuCornersOnly, "KeyPicker")
        KeyPicker.Menu = MenuTable

        for Index, Mode in Info.Modes do
            local ModeButton = {}

            local Button = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, IsForButton and 21 or (TotalModeButtons == 1 and 18 or 19)),
                Text = Mode,
                TextSize = 14,
                TextTransparency = 0.5,
                Parent = MenuTable.Menu,
            })

            if Index == 1 and TotalModeButtons == 1 then
                local Corner = New("UICorner", {
                    TopLeftRadius = UDim.new(0, 0),
                    TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                    BottomLeftRadius = UDim.new(0, 0),
                    BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Button,
                })
                table.insert(Library.SpecificCorners, Corner)
                table.insert(ModeCorners, { Corner = Corner, Style = "single" })
            elseif Index == 1 then
                local Corner = New("UICorner", {
                    TopLeftRadius = UDim.new(0, 0),
                    TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                    BottomLeftRadius = UDim.new(0, 0),
                    BottomRightRadius = UDim.new(0, 0),
                    Parent = Button,
                })
                table.insert(Library.SpecificCorners, Corner)
                table.insert(ModeCorners, { Corner = Corner, Style = "first" })
            elseif Index == TotalModeButtons then
                local Corner = New("UICorner", {
                    TopLeftRadius = UDim.new(0, 0),
                    TopRightRadius = UDim.new(0, 0),
                    BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                    BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Button,
                })
                table.insert(Library.SpecificCorners, Corner)
                table.insert(ModeCorners, { Corner = Corner, Style = "last" })
            end

            function ModeButton:Select()
                for _, Button in ModeButtons do
                    Button:Deselect()
                end

                KeyPicker.Mode = Mode

                Button.BackgroundTransparency = 0
                Button.TextTransparency = 0

                MenuTable:Close()
                if KeyPicker.Update then
                    KeyPicker:Update()
                end
            end

            function ModeButton:Deselect()
                KeyPicker.Mode = nil

                Button.BackgroundTransparency = 1
                Button.TextTransparency = 0.5
            end

            table.insert(KeyPicker.Connections, Button.MouseButton1Click:Connect(function()
                ModeButton:Select()
            end))

            table.insert(KeyPicker.Connections, Button.MouseEnter:Connect(function()
                if KeyPicker.Mode == Mode then
                    return
                end

                TweenService:Create(Button, Library.TweenInfo, {
                    BackgroundTransparency = 0.7,
                    TextTransparency = 0.1,
                }):Play()
            end))

            table.insert(KeyPicker.Connections, Button.MouseLeave:Connect(function()
                if KeyPicker.Mode == Mode then
                    return
                end

                TweenService:Create(Button, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                    TextTransparency = 0.5,
                }):Play()
            end))

            if KeyPicker.Mode == Mode then
                ModeButton:Select()
            end

            ModeButtons[Mode] = ModeButton
        end

        do
            local RemoveButton = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                LayoutOrder = TotalModeButtons,
                Size = UDim2.new(1, 0, 0, IsForButton and 21 or 19),
                Text = "Remove",
                TextSize = 14,
                TextTransparency = 0.5,
                Parent = MenuTable.Menu,
            })

            local Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, 0),
                BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = RemoveButton,
            })
            table.insert(Library.SpecificCorners, Corner)
            table.insert(ModeCorners, { Corner = Corner, Style = "last" })

            table.insert(KeyPicker.Connections, RemoveButton.MouseButton1Click:Connect(function()
                MenuTable:Close()
                KeyPicker:SetValue({ "None", KeyPicker.Mode, {} })
            end))

            table.insert(KeyPicker.Connections, RemoveButton.MouseEnter:Connect(function()
                TweenService:Create(RemoveButton, Library.TweenInfo, {
                    BackgroundTransparency = 0.7,
                    TextTransparency = 0.1,
                }):Play()
            end))

            table.insert(KeyPicker.Connections, RemoveButton.MouseLeave:Connect(function()
                TweenService:Create(RemoveButton, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                    TextTransparency = 0.5,
                }):Play()
            end))
        end

        local SetPickingState = function(State, SkipUpdate: boolean?)
            Picking = State
            Library.IsPicking = State

            if ParentObj then
                ParentObj.AnyKeyPickerPicking = Picking
            end

            if IsForButton then
                ToggleLabel.Visible = not Picking
                LastDisplayText = nil
                RunService.RenderStepped:Wait()
            end

            if SkipUpdate ~= true then
                (KeyPicker :: any):Update()
            end
        end

        function KeyPicker:Display(PickerText)
            if Library.Unloaded then
                return
            end

            local DisplayText = PickerText or KeyPicker.DisplayValue
            if IsForButton and SlideOverflow then
                local X, _Y = Library:GetTextBounds(
                    DisplayText,
                    Picker.FontFace,
                    Picker.TextSize,
                    10000
                )

                local OffsetScale = X + 9
                local TextChanged = LastDisplayText ~= DisplayText
                local LabelWidth

                SlidingLabel.Text = DisplayText
                LastDisplayText = DisplayText

                if Picking then
                    Picker.Size = UDim2.new(1, 0, 1, 0)
                    RunService.RenderStepped:Wait()
                    LabelWidth = Picker.AbsoluteSize.X

                    if LabelWidth <= 0 then
                        LabelWidth = MaxPickerWidth
                    end
                else
                    LabelWidth = math.min(OffsetScale, MaxPickerWidth)
                    Picker.Size = UDim2.new(0, LabelWidth, 1, 0)
                end

                if OffsetScale > LabelWidth then
                    SlidingLabel.TextXAlignment = Enum.TextXAlignment.Left
                    SlidingLabel.Size = UDim2.new(0, OffsetScale, 1, 0)

                    local OverflowDistance = OffsetScale - LabelWidth - 4.5
                    if OverflowDistance > 0 then
                        if TextChanged or not SlideForwardTween then
                            SlidingLabel.Position = UDim2.fromOffset(4.5, 0)
                            CancelSlidingTweens()

                            local Duration = math.max(OverflowDistance / 25, 0.35)
                            local TweenInfo = TweenInfo.new(
                                Duration,
                                Enum.EasingStyle.Linear,
                                Enum.EasingDirection.InOut
                            )

                            SlideForwardTween = TweenService:Create(SlidingLabel, TweenInfo, {
                                Position = UDim2.fromOffset(-OverflowDistance, 0),
                            })

                            SlideBackTween = TweenService:Create(SlidingLabel, TweenInfo, {
                                Position = UDim2.fromOffset(4.5, 0),
                            })

                            SlideForwardTween:Play()

                            if SlideForwardConn then
                                SlideForwardConn:Disconnect()
                            end

                            if SlideBackConn then
                                SlideBackConn:Disconnect()
                            end

                            SlideForwardConn = SlideForwardTween.Completed:Connect(HandleForwardTween)
                            SlideBackConn = SlideBackTween.Completed:Connect(HandleBackTween)
                        end
                    else
                        CancelSlidingTweens()

                        SlidingLabel.TextXAlignment = Enum.TextXAlignment.Center
                        SlidingLabel.Size = UDim2.new(1, 0, 1, 0)
                        SlidingLabel.Position = UDim2.new(0, 0, 0, 0)
                    end
                else
                    CancelSlidingTweens()

                    SlidingLabel.TextXAlignment = Enum.TextXAlignment.Center
                    SlidingLabel.Size = UDim2.new(1, 0, 1, 0)
                    SlidingLabel.Position = UDim2.new(0, 0, 0, 0)
                end
            else
                local X, Y = Library:GetTextBounds(
                    DisplayText,
                    Picker.FontFace,
                    Picker.TextSize,
                    ToggleLabel.AbsoluteSize.X / Library.DPIScale
                )
                Picker.Text = DisplayText
                Picker.Size = IsForButton and UDim2.new(0, X + 9, 1, 0) or UDim2.fromOffset(X + 9, 21)
            end
        end

        function KeyPicker:Update()
            local Disabled = ParentObj.Disabled == true

            if Disabled and Picking then
                SetPickingState(false, true)
            end

            KeyPicker:Display()

            Picker.Active = not Disabled
            ApplyPickerTextTransparency(Disabled and 0.8 or 0.4)

            if Disabled then
                if MenuTable.Active then
                    MenuTable:Close()
                end
            end

            if KeyPicker.Mode == "Toggle" and ParentObj.Type == "Toggle" and ParentObj.Disabled then
                KeybindsToggle:SetVisibility(false)
                return
            end

            local State = KeyPicker:GetState()
            local ShowToggle = Library.ShowToggleFrameInKeybinds and KeyPicker.Mode == "Toggle"

            if KeyPicker.SyncToggleState and ParentObj.Value ~= State then
                ParentObj:SetValue(State)
                State = KeyPicker:GetState()
            end

            if Info.NoUI then
                return
            end

            if KeybindsToggle.Loaded then
                if ShowToggle then
                    KeybindsToggle:SetNormal(false)
                else
                    KeybindsToggle:SetNormal(true)
                end

                KeybindsToggle:SetText(("[%s] %s (%s)"):format(KeyPicker.DisplayValue, KeyPicker.Text, KeyPicker.Mode))
                KeybindsToggle:SetVisibility(KeyPicker.MenuVisible ~= false)
                KeybindsToggle:Display(State)
            end
        end

        function KeyPicker:GetState()
            if KeyPicker.Mode == "Always" then
                return true
            elseif KeyPicker.Mode == "Hold" then
                local Key = KeyPicker.Value
                if Key == "None" then
                    return false
                end

                if not AreModifiersHeld(KeyPicker.Modifiers) then
                    return false
                end

                if Picking then
                    return false
                end

                if SpecialKeys[Key] ~= nil then
                    if Library.Toggled then
                        return false
                    end

                    return UserInputService:IsMouseButtonPressed(SpecialKeys[Key])
                        and not UserInputService:GetFocusedTextBox()
                else
                    return UserInputService:IsKeyDown(Enum.KeyCode[Key] :: any) and not UserInputService:GetFocusedTextBox()
                end
            else
                return KeyPicker.Toggled
            end
        end

        function KeyPicker:OnChanged(Func)
            KeyPicker.Changed = Func
        end

        function KeyPicker:OnClick(Func)
            KeyPicker.Clicked = Func
        end

        function KeyPicker:DoClick()
            if Picking or ParentObj.Disabled then
                return
            end

            if KeyPicker.Mode == "Press" then
                if KeyPicker.Toggled and Info.WaitForCallback == true then
                    return
                end

                KeyPicker.Toggled = true
            end

            Library:SafeCallback(KeyPicker.Callback, KeyPicker.Toggled)
            Library:SafeCallback(KeyPicker.Clicked, KeyPicker.Toggled)

            if IsForButton then
                Library:SafeCallback(ParentObj.Func, KeyPicker.Toggled)
            end

            if Library.ToggleKeybind == KeyPicker and Library.Toggle then
                Library:Toggle()
            end

            if KeyPicker.Mode == "Press" then
                KeyPicker.Toggled = false
            end
        end

        function KeyPicker:RunChanged(IsKeyValid, KeyCode)
            if ParentObj.Disabled then
                return
            end

            if IsKeyValid == nil or KeyCode == nil then
                IsKeyValid, KeyCode = pcall(function()
                    if KeyPicker.Value == "None" then
                        return nil
                    end

                    if SpecialKeys[KeyPicker.Value] == nil then
                        return Enum.KeyCode[KeyPicker.Value]
                    end

                    return SpecialKeys[KeyPicker.Value]
                end)
            end

            local NewModifiers = ConvertToInputModifiers(KeyPicker.Modifiers)
            Library:SafeCallback(KeyPicker.ChangedCallback, KeyCode, NewModifiers)
            Library:SafeCallback(KeyPicker.Changed, KeyCode, NewModifiers)
        end

        function KeyPicker:SetValue(Data)
            local Key, Mode, Modifiers = Data[1], Data[2], Data[3]

            local IsKeyValid, KeyCode = pcall(function()
                if Key == "None" then
                    Key = nil
                    return nil
                end

                if SpecialKeys[Key] == nil then
                    return Enum.KeyCode[Key]
                end

                return SpecialKeys[Key]
            end)

            if Key == nil then
                KeyPicker.Value = "None"
            elseif IsKeyValid then
                KeyPicker.Value = Key
            else
                KeyPicker.Value = "Unknown"
            end

            KeyPicker.Modifiers =
                VerifyModifiers(if typeof(Modifiers) == "table" then Modifiers else KeyPicker.Modifiers)
            KeyPicker.DisplayValue = if GetTableSize(KeyPicker.Modifiers) > 0
                then (table.concat(KeyPicker.Modifiers, " + ") .. " + " .. KeyPicker.Value)
                else KeyPicker.Value

            if ModeButtons[Mode] then
                ModeButtons[Mode]:Select()
            end

            KeyPicker:Update()
            KeyPicker:RunChanged(IsKeyValid, KeyCode)
        end

        function KeyPicker:SetText(Text)
            KeyPicker.Text = Text
            KeybindsToggle:SetText(Text)
            KeyPicker:Update()

            local KeybindMenu = Library.KeybindMenu
            if KeybindMenu and KeybindMenu.SettingsOpen then
                KeybindMenu:RefreshSettings()
            end
        end

        function KeyPicker:SetMenuVisibility(Visible: boolean)
            assert(typeof(Visible) == "boolean", "Visible must be a boolean")

            KeyPicker.MenuVisible = Visible
            KeyPicker:Update()

            local KeybindMenu = Library.KeybindMenu
            if KeybindMenu and KeybindMenu.SettingsOpen then
                KeybindMenu:RefreshSettings()
            end
        end

        table.insert(KeyPicker.Connections, Picker.MouseButton1Click:Connect(function()
            if Picking or Library.IsPicking or ParentObj.Disabled then
                return
            end

            SetPickingState(true)

            if IsForButton and SlideOverflow then
                KeyPicker:Display("...")
            else
                Picker.Text = "..."
                Picker.Size = IsForButton and UDim2.new(0, 29, 1, 0) or UDim2.fromOffset(29, 21)
            end

            -- Wait for any input --
            local ActiveModifiers = {}
            local CurrentInput = nil

            local IsValidInput = function(InputObj)
                if InputObj.KeyCode == Enum.KeyCode.Escape then
                    return true
                end

                local IsMod = IsModifierInput(InputObj)
                local KeyName
                if SpecialKeysInput[InputObj.UserInputType] ~= nil then
                    KeyName = SpecialKeysInput[InputObj.UserInputType]
                elseif InputObj.UserInputType == Enum.UserInputType.Keyboard then
                    if IsMod then
                        KeyName = ModifiersInput[InputObj.KeyCode]
                    else
                        KeyName = InputObj.KeyCode.Name
                    end
                end

                if KeyName then
                    if IsMod then
                        if KeyPicker.WhitelistedModifiers and #KeyPicker.WhitelistedModifiers > 0 and not table.find(KeyPicker.WhitelistedModifiers, KeyName) then
                            return false
                        end

                        if KeyPicker.BlacklistedModifiers and table.find(KeyPicker.BlacklistedModifiers, KeyName) then
                            return false
                        end
                    else
                        if KeyPicker.Whitelisted and #KeyPicker.Whitelisted > 0 and not table.find(KeyPicker.Whitelisted, KeyName) then
                            return false
                        end

                        if KeyPicker.Blacklisted and table.find(KeyPicker.Blacklisted, KeyName) then
                            return false
                        end
                    end
                end

                return true
            end

            -- Wait for the first valid InputBegan --
            while true do
                local InputObj = UserInputService.InputBegan:Wait()
                if UserInputService:GetFocusedTextBox() ~= nil then
                    SetPickingState(false)
                    return
                end

                if IsValidInput(InputObj) then
                    CurrentInput = InputObj
                    break
                end
            end

            -- If it's a modifier key, we wait for either its release or another input --
            while IsModifierInput(CurrentInput) do
                if CurrentInput.KeyCode == Enum.KeyCode.Escape then
                    break
                end

                -- Display the current state including the current modifier key --
                local ModName = ModifiersInput[CurrentInput.KeyCode]
                if ModName then
                    local text = if #ActiveModifiers > 0 then table.concat(ActiveModifiers, " + ") .. " + " .. ModName .. " + ..." else ModName .. " + ..."
                    KeyPicker:Display(text)
                end

                local NextInput = nil
                local Released = false

                local BeganConn
                local EndedConn

                BeganConn = UserInputService.InputBegan:Connect(function(InputObj)
                    if UserInputService:GetFocusedTextBox() ~= nil then
                        return
                    end
                    if IsValidInput(InputObj) then
                        NextInput = InputObj
                    end
                end)

                EndedConn = UserInputService.InputEnded:Connect(function(InputObj)
                    if InputObj.KeyCode == CurrentInput.KeyCode then
                        Released = true
                    end
                end)

                repeat
                    task.wait()
                until Released or NextInput or UserInputService:GetFocusedTextBox() ~= nil or Library.Unloaded

                if BeganConn then BeganConn:Disconnect() end
                if EndedConn then EndedConn:Disconnect() end

                if UserInputService:GetFocusedTextBox() ~= nil or Library.Unloaded then
                    SetPickingState(false)
                    return
                end

                if Released then
                    break -- Use modifier key as bind
                elseif NextInput then
                    -- Add another modifier or continue to normal key
                    local OldModName = ModifiersInput[CurrentInput.KeyCode]
                    if OldModName and not table.find(ActiveModifiers, OldModName) then
                        ActiveModifiers[#ActiveModifiers + 1] = OldModName
                    end

                    CurrentInput = NextInput
                    if CurrentInput.KeyCode == Enum.KeyCode.Escape then
                        break
                    end
                end
            end

            local Key = "Unknown"
            if SpecialKeysInput[CurrentInput.UserInputType] ~= nil then
                Key = SpecialKeysInput[CurrentInput.UserInputType]
            elseif CurrentInput.UserInputType == Enum.UserInputType.Keyboard then
                Key = CurrentInput.KeyCode == Enum.KeyCode.Escape and "None" or CurrentInput.KeyCode.Name
            end

            ActiveModifiers = if CurrentInput.KeyCode == Enum.KeyCode.Escape or Key == "Unknown" then {} else ActiveModifiers

            KeyPicker.Toggled = if ParentObj.Type == "Toggle" then ParentObj.Value else false
            KeyPicker:SetValue({ Key, KeyPicker.Mode, ActiveModifiers })

            repeat
                task.wait()
            until not IsInputDown(CurrentInput) or UserInputService:GetFocusedTextBox()

            SetPickingState(false)
        end))

        table.insert(KeyPicker.Connections, Picker.MouseButton2Click:Connect(function()
            if ParentObj.Disabled then
                return
            end

            MenuTable:Toggle()
        end))

        table.insert(KeyPicker.Connections, UserInputService.InputBegan:Connect(function(Input: InputObject)
            if Library.Unloaded then
                return
            end

            local IsMouse = IsMouseClickInput(Input)
            if
                ParentObj.Disabled
                or KeyPicker.Mode == "Always"
                or KeyPicker.Value == "Unknown"
                or KeyPicker.Value == "None"
                or Picking
                or Library.IsPicking
                or UserInputService:GetFocusedTextBox()
                or (IsMouse and Library.Toggled)
            then
                return
            end

            local Key = KeyPicker.Value
            local HoldingModifiers = AreModifiersHeld(KeyPicker.Modifiers)
            local HoldingKey = false

            if
                Key
                and HoldingModifiers == true
                and (
                    SpecialKeysInput[Input.UserInputType] == Key
                    or (Input.UserInputType == Enum.UserInputType.Keyboard and Input.KeyCode.Name == Key)
                )
            then
                HoldingKey = true
            end

            if HoldingKey then
                if KeyPicker.Mode == "Toggle" then
                    KeyPicker.Toggled = not KeyPicker.Toggled
                    KeyPicker:DoClick()
                elseif KeyPicker.Mode == "Press" then
                    KeyPicker:DoClick()
                elseif KeyPicker.Mode == "Hold" then
                    InputChanged = Input.Changed:Connect(function()
                        if KeyPicker:GetState() then
                            return
                        end

                        KeyPicker:Update()
                        if InputChanged and InputChanged.Connected then
                            InputChanged:Disconnect()
                            InputChanged = nil
                        end
                    end)
                end

                KeyPicker:Update()
            end
        end))

        KeyPicker:Update()

        if not ParentObj.Addons then
            ParentObj.Addons = {}
        end

        table.insert(ParentObj.Addons, KeyPicker)

        KeyPicker.Default = KeyPicker.Value
        KeyPicker.DefaultModifiers = table.clone(KeyPicker.Modifiers or {})

        function KeyPicker:Destroy()
            KeyPicker.Destroyed = true

            if SlideForwardConn then
                SlideForwardConn:Disconnect()
                SlideForwardConn = nil
            end

            if SlideBackConn then
                SlideBackConn:Disconnect()
                SlideBackConn = nil
            end

            if KeyPicker.Connections then
                for _, Connection in KeyPicker.Connections do
                    Connection:Disconnect()
                end
            end

            if KeybindsToggle and KeybindsToggle.Loaded then
                if KeybindsToggle.Holder then
                    KeybindsToggle.Holder:Destroy()
                end
                local KTIdx = table.find(Library.KeybindToggles, KeybindsToggle)
                if KTIdx then
                    table.remove(Library.KeybindToggles, KTIdx)
                end
            end

            if MenuTable then
                MenuTable:Destroy()
            end

            if IsForButton and SlideOverflow then
                if SlideForwardTween then
                    SlideForwardTween:Destroy()
                end

                if SlideBackTween then
                    SlideBackTween:Destroy()
                end
            end

            if Picker then
                Picker:Destroy()
            end

            if ParentObj and ParentObj.Addons then
                local AddonIdx = table.find(ParentObj.Addons, KeyPicker)

                if AddonIdx then
                    table.remove(ParentObj.Addons, AddonIdx)
                end
            end

            Options[Idx] = nil

            local KeybindMenu = Library.KeybindMenu
            if KeybindMenu and KeybindMenu.SettingsOpen then
                KeybindMenu:RefreshSettings()
            end
        end

        Options[Idx] = KeyPicker

        local KeybindMenu = Library.KeybindMenu
        if KeybindMenu and KeybindMenu.SettingsOpen then
            KeybindMenu:RefreshSettings()
        end

        return self
    end

    local HueSequenceTable = {}
    for Hue = 0, 1, 0.1 do
        table.insert(HueSequenceTable, ColorSequenceKeypoint.new(Hue, Color3.fromHSV(Hue, 1, 1)))
    end
    function Funcs:AddColorPicker(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.ColorPicker)

        local ParentObj = self
        local ToggleLabel = ParentObj.TextLabel

        local ColorPicker = {
            Connections = {},
            Destroyed = false,

            Value = Info.Default,

            Transparency = Info.Transparency or 0,
            Title = Info.Title,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Type = "ColorPicker",
        }
        ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = ColorPicker.Value:ToHSV()

        local Holder = New("TextButton", {
            BackgroundColor3 = ColorPicker.Value,
            Size = UDim2.fromOffset(21, 21),
            Text = "",
            Parent = ToggleLabel,
        })

        local HolderStroke = New("UIStroke", {
            Color = Library:GetDarkerColor(ColorPicker.Value),
            Parent = Holder,
        })

        local ColorPickerCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = Holder,
        }); table.insert(Library.SpecificCorners, ColorPickerCorner)

        local HolderTransparency = New("ImageLabel", {
            Image = CustomImageManager.GetAsset("TransparencyTexture"),
            ImageTransparency = (1 - ColorPicker.Transparency),
            ScaleType = Enum.ScaleType.Tile,
            Position = UDim2.new(0, -1, 0, -1),
            Size = UDim2.new(1, 2, 1, 2),
            TileSize = UDim2.fromOffset(9, 9),
            Parent = Holder,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = HolderTransparency,
            })
        )

        --// Color Menu \\--
        local MapSize = Library.IsMobile and 140 or 200
        local BarWidth = 16
        local MenuWidth = MapSize + BarWidth + 6 + 12
        if Info.Transparency then
            MenuWidth += BarWidth + 6
        end

        local ColorMenu
        local FooterCorner
        ColorMenu = Library:AddContextMenu(
            Holder,
            UDim2.fromOffset(MenuWidth, 0),
            function()
                return { 0.5, Holder.AbsoluteSize.Y + 1.5 }
            end,
            1, function(Active: boolean)
                local Half = UDim.new(0, Library.CornerRadius / 2)
                local Zero = UDim.new(0, 0)

                ColorPickerCorner.TopLeftRadius = Half
                ColorPickerCorner.TopRightRadius = Half
                ColorPickerCorner.BottomRightRadius = Active and Zero or Half
                ColorPickerCorner.BottomLeftRadius = Active and Zero or Half

                local MenuCorner = ColorMenu and ColorMenu.Corner
                if MenuCorner then
                    MenuCorner.TopLeftRadius = Zero
                    MenuCorner.TopRightRadius = Half
                    MenuCorner.BottomRightRadius = Half
                    MenuCorner.BottomLeftRadius = Half
                end

                if FooterCorner then
                    FooterCorner.TopLeftRadius = Zero
                    FooterCorner.TopRightRadius = Zero
                    FooterCorner.BottomLeftRadius = Half
                    FooterCorner.BottomRightRadius = Half
                end
            end, false, "no_top_left")
        ColorMenu.List.Padding = UDim.new(0, 0)
        ColorPicker.ColorMenu = ColorMenu

        --// Content Holder \\--
        local ContentHolder = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            Parent = ColorMenu.Menu,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            Parent = ContentHolder,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 6),
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, 6),
            PaddingTop = UDim.new(0, 6),
            Parent = ContentHolder,
        })

        --// Footer \\--
        local FooterHeight = Library.IsMobile and 30 or 22

        local FooterBackground = New("Frame", {
            BackgroundColor3 = function()
                return Library:GetBetterColor(Library.Scheme.BackgroundColor, 4)
            end,
            Size = UDim2.new(1, 0, 0, FooterHeight),
            Parent = ColorMenu.Menu,
        })
        FooterCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, 0),
            TopRightRadius = UDim.new(0, 0),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = FooterBackground,
        })
        table.insert(Library.SpecificCorners, FooterCorner)
        Library:MakeLine(FooterBackground, {
            Position = UDim2.fromScale(0, 0),
            Size = UDim2.new(1, 0, 0, 1),
        })

        local FooterBar = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Parent = FooterBackground,
        })
        New("UIPadding", {
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, Info.Resizable and (FooterHeight + 4) or 6),
            Parent = FooterBar,
        })

        local FooterInfoLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            TextSize = 14,
            TextTransparency = 0.5,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Center,
            Parent = FooterBar,
        })

        local function RefreshFooterInfo()
            FooterInfoLabel.Text = string.format(
                "#%s • %d, %d, %d",
                ColorPicker.Value:ToHex(),
                math.floor(ColorPicker.Value.R * 255),
                math.floor(ColorPicker.Value.G * 255),
                math.floor(ColorPicker.Value.B * 255)
            )
        end
        RefreshFooterInfo()

        if typeof(ColorPicker.Title) == "string" then
            New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 8),
                Text = ColorPicker.Title,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = ContentHolder,
            })
        end

        local ColorHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, MapSize),
            Parent = ContentHolder,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = UDim.new(0, 6),
            Parent = ColorHolder,
        })

        --// Sat Map
        local SatVipMap = New("ImageButton", {
            BackgroundColor3 = ColorPicker.Value,
            Image = CustomImageManager.GetAsset("SaturationMap"),
            Size = UDim2.fromOffset(MapSize, MapSize),
            Parent = ColorHolder,
        })

        local SatVibCursor = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "WhiteColor",
            Size = UDim2.fromOffset(6, 6),
            Parent = SatVipMap,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = SatVibCursor,
        })
        New("UIStroke", {
            Color = "DarkColor",
            Parent = SatVibCursor,
        })

        --// Hue
        local HueSelector = New("TextButton", {
            Size = UDim2.fromOffset(BarWidth, MapSize),
            Text = "",
            Parent = ColorHolder,
        })
        New("UIGradient", {
            Color = ColorSequence.new(HueSequenceTable),
            Rotation = 90,
            Parent = HueSelector,
        })

        local HueCursor = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "WhiteColor",
            BorderColor3 = "DarkColor",
            BorderSizePixel = 1,
            Position = UDim2.fromScale(0.5, ColorPicker.Hue),
            Size = UDim2.new(1, 2, 0, 1),
            Parent = HueSelector,
        })

        --// Alpha
        local TransparencySelector, TransparencyColor, TransparencyCursor
        if Info.Transparency then
            TransparencySelector = New("ImageButton", {
                Image = CustomImageManager.GetAsset("TransparencyTexture"),
                ScaleType = Enum.ScaleType.Tile,
                Size = UDim2.fromOffset(BarWidth, MapSize),
                TileSize = UDim2.fromOffset(8, 8),
                Parent = ColorHolder,
            })

            TransparencyColor = New("Frame", {
                BackgroundColor3 = ColorPicker.Value,
                Size = UDim2.fromScale(1, 1),
                Parent = TransparencySelector,
            })
            New("UIGradient", {
                Rotation = 90,
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0),
                    NumberSequenceKeypoint.new(1, 1),
                }),
                Parent = TransparencyColor,
            })

            TransparencyCursor = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = "WhiteColor",
                BorderColor3 = "DarkColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(0.5, ColorPicker.Transparency),
                Size = UDim2.new(1, 2, 0, 1),
                Parent = TransparencySelector,
            })
        end

        --// Resizing \\--
        local ResizeGrabber
        if Info.Resizable then
            local BaseMapSize = 200
            local BaseBarWidth = BarWidth
            local BasePadding = 6
            local MinMapSize = 140

            ColorPicker.MapWidth = MapSize
            ColorPicker.MapHeight = MapSize

            local function GetBarWidth(MapWidth)
                return math.clamp(math.floor((MapWidth / BaseMapSize) * BaseBarWidth + 0.5), 12, 24)
            end

            local function GetContentWidth(MapWidth)
                local CurrentBarWidth = GetBarWidth(MapWidth)
                local Width = MapWidth + CurrentBarWidth + BasePadding
                if Info.Transparency then
                    Width += (CurrentBarWidth + BasePadding)
                end

                return Width + 12
            end

            local FixedVerticalOverhead = 6 + 6 + 8 + 20 + 8 + 20 + FooterHeight
            if typeof(ColorPicker.Title) == "string" then
                FixedVerticalOverhead += 8 + 8
            end

            local function ClampToViewport(NewWidth, NewHeight)
                local Camera = workspace.CurrentCamera
                if not Camera then
                    return NewWidth, NewHeight
                end

                local ViewportSize = Camera.ViewportSize
                local ScreenMargin = 12

                local MaxWidth = ViewportSize.X - ColorMenu.Menu.AbsolutePosition.X - ScreenMargin
                local MaxHeight = ViewportSize.Y - ColorMenu.Menu.AbsolutePosition.Y - ScreenMargin - FixedVerticalOverhead

                while NewWidth > MinMapSize and GetContentWidth(NewWidth) > MaxWidth do
                    NewWidth -= 4
                end

                if NewHeight > MaxHeight then
                    NewHeight = math.max(MinMapSize, math.floor(MaxHeight))
                end

                return NewWidth, NewHeight
            end

            local function UpdateColorMenuSize(NewWidth, NewHeight)
                NewWidth = math.max(MinMapSize, math.floor(NewWidth + 0.5))
                NewHeight = math.max(MinMapSize, math.floor(NewHeight + 0.5))
                NewWidth, NewHeight = ClampToViewport(NewWidth, NewHeight)

                if NewWidth == ColorPicker.MapWidth and NewHeight == ColorPicker.MapHeight then
                    return
                end

                local CurrentBarWidth = GetBarWidth(NewWidth)
                local CursorSize = math.clamp(math.floor((math.min(NewWidth, NewHeight) / BaseMapSize) * 6 + 0.5), 4, 10)

                ColorHolder.Size = UDim2.new(1, 0, 0, NewHeight)
                SatVipMap.Size = UDim2.fromOffset(NewWidth, NewHeight)
                SatVibCursor.Size = UDim2.fromOffset(CursorSize, CursorSize)
                HueSelector.Size = UDim2.new(0, CurrentBarWidth, 0, NewHeight)

                if TransparencySelector then
                    TransparencySelector.Size = UDim2.new(0, CurrentBarWidth, 0, NewHeight)
                end

                ColorPicker.MapWidth = NewWidth
                ColorPicker.MapHeight = NewHeight
                ColorMenu:SetSize(UDim2.new(0, GetContentWidth(NewWidth), 0, 0))
            end

            ResizeGrabber = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -Library.CornerRadius / 4, 0, 0),
                Size = UDim2.fromScale(1, 1),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Text = "",
                Parent = FooterBackground,
            })
            Library:CreateIcon(ResizeIcon, {
                ImageColor3 = "FontColor",
                ImageTransparency = 0.5,
                Position = UDim2.fromOffset(2, 2),
                Size = UDim2.new(1, -4, 1, -4),
                Parent = ResizeGrabber,
            })

            table.insert(ColorPicker.Connections, ResizeGrabber.InputBegan:Connect(function(Input: InputObject)
                Library.CantDragForced = true
                local StartMouse = Vector2.new(Mouse.X, Mouse.Y)
                local StartWidth = ColorPicker.MapWidth
                local StartHeight = ColorPicker.MapHeight

                while IsDragInput(Input) and not ColorPicker.Destroyed do
                    local Delta = Vector2.new(Mouse.X, Mouse.Y) - StartMouse
                    UpdateColorMenuSize(StartWidth + Delta.X, StartHeight + Delta.Y)

                    RunService.RenderStepped:Wait()
                end

                Library.CantDragForced = false
            end))
        end

        local InfoHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            Parent = ContentHolder,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, 8),
            Parent = InfoHolder,
        })

        local HueBox = New("TextBox", {
            BackgroundColor3 = "MainColor",
            ClearTextOnFocus = false,
            Size = UDim2.fromScale(1, 1),
            Text = "#??????",
            TextSize = 14,
            Parent = InfoHolder,
        })

        local HueBoxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = HueBox,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = HueBox,
            })
        )

        local RgbBox = New("TextBox", {
            BackgroundColor3 = "MainColor",
            ClearTextOnFocus = false,
            Size = UDim2.fromScale(1, 1),
            Text = "?, ?, ?",
            TextSize = 14,
            Parent = InfoHolder,
        })

        local RgbBoxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = RgbBox,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = RgbBox,
            })
        )

        --// Context Menu \\--
        local ContextMenu
        ContextMenu = Library:AddContextMenu(Holder, UDim2.fromOffset(93, 0), function()
            return { Holder.AbsoluteSize.X + 1.5, 0.5 }
        end, 1, function(Active: boolean)
            local Half = UDim.new(0, Library.CornerRadius / 2)
            local Zero = UDim.new(0, 0)

            ColorPickerCorner.TopLeftRadius = Half
            ColorPickerCorner.BottomLeftRadius = Half
            ColorPickerCorner.TopRightRadius = Active and Zero or Half
            ColorPickerCorner.BottomRightRadius = Active and Zero or Half

            local MenuCorner = ContextMenu and ContextMenu.Corner
            if MenuCorner then
                MenuCorner.TopLeftRadius = Zero
                MenuCorner.TopRightRadius = Half
                MenuCorner.BottomRightRadius = Half
                MenuCorner.BottomLeftRadius = Half
            end
        end, false, "no_top_left")
        ColorPicker.ContextMenu = ContextMenu
        ContextMenu.List.Padding = UDim.new(0, 6)
        do
            local function CreateButton(Text, Func)
                local Button = New("TextButton", {
                    BackgroundColor3 = "MainColor",
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 21),
                    Text = Text,
                    TextSize = 14,
                    Parent = ContextMenu.Menu,
                })

                table.insert(ColorPicker.Connections, Button.MouseButton1Click:Connect(function()
                    Library:SafeCallback(Func)
                    ContextMenu:Close()
                end))

                table.insert(ColorPicker.Connections, Button.MouseEnter:Connect(function()
                    TweenService:Create(Button, Library.TweenInfo, {
                        BackgroundTransparency = 0.7,
                    }):Play()
                end))

                table.insert(ColorPicker.Connections, Button.MouseLeave:Connect(function()
                    TweenService:Create(Button, Library.TweenInfo, {
                        BackgroundTransparency = 1,
                    }):Play()
                end))
            end

            CreateButton("Copy color", function()
                Library.CopiedColor = { ColorPicker.Value, ColorPicker.Transparency }
            end)

            ColorPicker.SetValueRGB = function(...) end --// make luau lsp shut up
            CreateButton("Paste color", function()
                if not Library.CopiedColor then
                    return
                end

                ColorPicker:SetValueRGB(Library.CopiedColor[1], Library.CopiedColor[2])
            end)

            if setclipboard then
                CreateButton("Copy Hex", function()
                    setclipboard(tostring(ColorPicker.Value:ToHex()))
                end)

                CreateButton("Copy RGB", function()
                    setclipboard(table.concat({
                        math.floor(ColorPicker.Value.R * 255),
                        math.floor(ColorPicker.Value.G * 255),
                        math.floor(ColorPicker.Value.B * 255),
                    }, ", "))
                end)
            end
        end

        --// Copy/Paste Buttons \\--
        local ActionHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            Parent = ContentHolder,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, 8),
            Parent = ActionHolder,
        })

        local CopyColorButton = New("TextButton", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromScale(1, 1),
            Text = "Copy color",
            TextSize = 14,
            Parent = ActionHolder,
        })
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = CopyColorButton,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = CopyColorButton,
            })
        )

        local PasteColorButton = New("TextButton", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromScale(1, 1),
            Text = "Paste color",
            TextSize = 14,
            Parent = ActionHolder,
        })
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = PasteColorButton,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = PasteColorButton,
            })
        )

        local CopyColorOriginalText = CopyColorButton.Text
        local PasteColorOriginalText = PasteColorButton.Text
        local CopyColorResetId = 0
        local PasteColorResetId = 0

        table.insert(ColorPicker.Connections, CopyColorButton.MouseEnter:Connect(function()
            TweenService:Create(CopyColorButton, Library.TweenInfo, {
                BackgroundColor3 = Library:GetBetterColor(Library.Scheme.MainColor, 10),
            }):Play()
        end))

        table.insert(ColorPicker.Connections, CopyColorButton.MouseLeave:Connect(function()
            TweenService:Create(CopyColorButton, Library.TweenInfo, {
                BackgroundColor3 = Library.Scheme.MainColor,
            }):Play()
        end))

        table.insert(ColorPicker.Connections, PasteColorButton.MouseEnter:Connect(function()
            TweenService:Create(PasteColorButton, Library.TweenInfo, {
                BackgroundColor3 = Library:GetBetterColor(Library.Scheme.MainColor, 10),
            }):Play()
        end))

        table.insert(ColorPicker.Connections, PasteColorButton.MouseLeave:Connect(function()
            TweenService:Create(PasteColorButton, Library.TweenInfo, {
                BackgroundColor3 = Library.Scheme.MainColor,
            }):Play()
        end))

        table.insert(ColorPicker.Connections, CopyColorButton.MouseButton1Click:Connect(function()
            Library.CopiedColor = { ColorPicker.Value, ColorPicker.Transparency }

            CopyColorResetId += 1
            local ThisResetId = CopyColorResetId
            CopyColorButton.Text = "Copied color"

            task.delay(1, function()
                if ColorPicker.Destroyed or ThisResetId ~= CopyColorResetId then
                    return
                end

                CopyColorButton.Text = CopyColorOriginalText
            end)
        end))

        table.insert(ColorPicker.Connections, PasteColorButton.MouseButton1Click:Connect(function()
            PasteColorResetId += 1
            local ThisResetId = PasteColorResetId

            if not Library.CopiedColor then
                PasteColorButton.Text = "Nothing to paste"
            else
                ColorPicker:SetValueRGB(Library.CopiedColor[1], Library.CopiedColor[2])
                PasteColorButton.Text = "Pasted color"
            end

            task.delay(1, function()
                if ColorPicker.Destroyed or ThisResetId ~= PasteColorResetId then
                    return
                end

                PasteColorButton.Text = PasteColorOriginalText
            end)
        end))

        --// End \\--
        function ColorPicker:SetHSVFromRGB(Color)
            ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = Color:ToHSV()
        end

        function ColorPicker:Display()
            if Library.Unloaded then
                return
            end

            ColorPicker.Value = Color3.fromHSV(ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib)

            SatVipMap.BackgroundColor3 = Color3.fromHSV(ColorPicker.Hue, 1, 1)
            if TransparencyColor then
                TransparencyColor.BackgroundColor3 = ColorPicker.Value
            end

            SatVibCursor.Position = UDim2.fromScale(ColorPicker.Sat, 1 - ColorPicker.Vib)
            HueCursor.Position = UDim2.fromScale(0.5, ColorPicker.Hue)
            if TransparencyCursor then
                TransparencyCursor.Position = UDim2.fromScale(0.5, ColorPicker.Transparency)
            end

            HueBox.Text = "#" .. ColorPicker.Value:ToHex()
            RgbBox.Text = table.concat({
                math.floor(ColorPicker.Value.R * 255),
                math.floor(ColorPicker.Value.G * 255),
                math.floor(ColorPicker.Value.B * 255),
            }, ", ")

            RefreshFooterInfo()
        end

        local function ApplyHolderVisual(Disabled: boolean)
            Holder.Active = not Disabled
            HolderStroke.Transparency = Disabled and 0.5 or 0
            Holder.BackgroundTransparency = Disabled and 0.5 or 0

            if Disabled then
                Holder.BackgroundColor3 = ColorPicker.Value:Lerp(Library.Scheme.BackgroundColor, 0.5)
                HolderTransparency.ImageTransparency = math.clamp((1 - ColorPicker.Transparency) + 0.5, 0, 1)
            else
                Holder.BackgroundColor3 = ColorPicker.Value
                HolderStroke.Color = Library:GetDarkerColor(ColorPicker.Value)
                HolderTransparency.ImageTransparency = (1 - ColorPicker.Transparency)
            end
        end

        function ColorPicker:RunChanged()
            if ParentObj.Disabled then
                return
            end

            Library:SafeCallback(ColorPicker.Callback, ColorPicker.Value)
            Library:SafeCallback(ColorPicker.Changed, ColorPicker.Value)
        end

        function ColorPicker:Update()
            ColorPicker:Display()

            local Disabled = ParentObj.Disabled == true
            ApplyHolderVisual(Disabled)

            if Disabled then
                if ColorMenu.Active then
                    ColorMenu:Close()
                end

                if ContextMenu.Active then
                    ContextMenu:Close()
                end
            end

            ColorPicker:RunChanged()
        end

        function ColorPicker:OnChanged(Func)
            ColorPicker.Changed = Func
        end

        function ColorPicker:SetValue(HSV, Transparency)
            if typeof(HSV) == "Color3" then
                ColorPicker:SetValueRGB(HSV, Transparency)
                return
            end

            local Color = Color3.fromHSV(HSV[1], HSV[2], HSV[3])
            ColorPicker.Transparency = Info.Transparency and Transparency or 0
            ColorPicker:SetHSVFromRGB(Color)
            ColorPicker:Update()
        end

        function ColorPicker:SetValueRGB(Color, Transparency)
            ColorPicker.Transparency = Info.Transparency and Transparency or 0
            ColorPicker:SetHSVFromRGB(Color)
            ColorPicker:Update()
        end

        table.insert(ColorPicker.Connections, Holder.MouseButton1Click:Connect(function()
            if ParentObj.Disabled then
                return
            end

            ColorMenu:Toggle()
        end))

        table.insert(ColorPicker.Connections, Holder.MouseButton2Click:Connect(function()
            if ParentObj.Disabled then
                return
            end

            ContextMenu:Toggle()
        end))

        table.insert(ColorPicker.Connections, SatVipMap.InputBegan:Connect(function(Input: InputObject)
            while IsDragInput(Input) and not ColorPicker.Destroyed do
                local MinX = SatVipMap.AbsolutePosition.X
                local MaxX = MinX + SatVipMap.AbsoluteSize.X
                local LocationX = math.clamp(Mouse.X, MinX, MaxX)

                local MinY = SatVipMap.AbsolutePosition.Y
                local MaxY = MinY + SatVipMap.AbsoluteSize.Y
                local LocationY = math.clamp(Mouse.Y, MinY, MaxY)

                local OldSat = ColorPicker.Sat
                local OldVib = ColorPicker.Vib
                ColorPicker.Sat = (LocationX - MinX) / (MaxX - MinX)
                ColorPicker.Vib = 1 - ((LocationY - MinY) / (MaxY - MinY))

                if ColorPicker.Sat ~= OldSat or ColorPicker.Vib ~= OldVib then
                    ColorPicker:Update()
                end

                RunService.RenderStepped:Wait()
            end
        end))

        table.insert(ColorPicker.Connections, HueSelector.InputBegan:Connect(function(Input: InputObject)
            while IsDragInput(Input) and not ColorPicker.Destroyed do
                local Min = HueSelector.AbsolutePosition.Y
                local Max = Min + HueSelector.AbsoluteSize.Y
                local Location = math.clamp(Mouse.Y, Min, Max)

                local OldHue = ColorPicker.Hue
                ColorPicker.Hue = (Location - Min) / (Max - Min)

                if ColorPicker.Hue ~= OldHue then
                    ColorPicker:Update()
                end

                RunService.RenderStepped:Wait()
            end
        end))

        if TransparencySelector then
            table.insert(ColorPicker.Connections, TransparencySelector.InputBegan:Connect(function(Input: InputObject)
                while IsDragInput(Input) and not ColorPicker.Destroyed do
                    local Min = TransparencySelector.AbsolutePosition.Y
                    local Max = TransparencySelector.AbsolutePosition.Y + TransparencySelector.AbsoluteSize.Y
                    local Location = math.clamp(Mouse.Y, Min, Max)

                    local OldTransparency = ColorPicker.Transparency
                    ColorPicker.Transparency = (Location - Min) / (Max - Min)

                    if ColorPicker.Transparency ~= OldTransparency then
                        ColorPicker:Update()
                    end

                    RunService.RenderStepped:Wait()
                end
            end))
        end

        table.insert(ColorPicker.Connections, HueBox.FocusLost:Connect(function(Enter)
            if not Enter then
                return
            end

            local Success, Color = pcall(Color3.fromHex, HueBox.Text)
            if Success and typeof(Color) == "Color3" then
                ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = Color:ToHSV()
            end

            ColorPicker:Update()
        end))

        table.insert(ColorPicker.Connections, RgbBox.FocusLost:Connect(function(Enter)
            if not Enter then
                return
            end

            local R, G, B = RgbBox.Text:match("(%d+),%s*(%d+),%s*(%d+)")
            if R and G and B then
                ColorPicker:SetHSVFromRGB(Color3.fromRGB(R, G, B))
            end

            ColorPicker:Update()
        end))

        for _, BoxPair in {
            { HueBox, HueBoxStroke },
            { RgbBox, RgbBoxStroke }
        } do
            local TextBoxInstance, Stroke = BoxPair[1], BoxPair[2]

            table.insert(ColorPicker.Connections, TextBoxInstance.Focused:Connect(function()
                Library.Registry[Stroke].Color = "AccentColor"
                TweenService:Create(Stroke, Library.TweenInfo, {
                    Color = Library.Scheme.AccentColor,
                }):Play()
            end))

            table.insert(ColorPicker.Connections, TextBoxInstance.FocusLost:Connect(function()
                Library.Registry[Stroke].Color = "OutlineColor"
                TweenService:Create(Stroke, Library.TweenInfo, {
                    Color = Library.Scheme.OutlineColor,
                }):Play()
            end))
        end

        ColorPicker:Update()

        if not ParentObj.Addons then
            ParentObj.Addons = {}
        end

        table.insert(ParentObj.Addons, ColorPicker)

        ColorPicker.Default = ColorPicker.Value

        function ColorPicker:Destroy()
            ColorPicker.Destroyed = true

            if ColorPicker.Connections then
                for _, Connection in ColorPicker.Connections do
                    Connection:Disconnect()
                end
            end

            if ColorMenu then
                ColorMenu:Destroy()
            end

            if ResizeGrabber then
                ResizeGrabber:Destroy()
            end

            if ContextMenu then
                ContextMenu:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            if ParentObj and ParentObj.Addons then
                local AddonIdx = table.find(ParentObj.Addons, ColorPicker)

                if AddonIdx then
                    table.remove(ParentObj.Addons, AddonIdx)
                end
            end

            Options[Idx] = nil
        end

        Options[Idx] = ColorPicker

        return self
    end

    function Funcs:AddSettings(Info)
        if self.Destroyed then return nil end

        local ParentObj = self
        if ParentObj.Settings and not ParentObj.Settings.Destroyed then
            return ParentObj.Settings
        end

        Info = Library:Validate(Info, Templates.Settings)

        local Settings = {
            Connections = {},
            Destroyed = false,

            Elements = {},
            DependencyBoxes = {},

            Width = Info.Width,

            Type = "Settings",
            Parent = ParentObj,
        }

        local IsForButton = ParentObj.Type == "Button" or ParentObj.Type == "SubButton"
        local IsForContainer = ParentObj.Type == "Input" or ParentObj.Type == "Dropdown"
        local ParentContainer = IsForContainer and ParentObj.Container or nil

        local Gear = New("TextButton", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromOffset(18, 18),
            Text = "",
        })

        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Gear,
        })

        local GearCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = Gear,
        }); table.insert(Library.SpecificCorners, GearCorner)

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 3),
            PaddingRight = UDim.new(0, 3),
            PaddingTop = UDim.new(0, 3),
            Parent = Gear,
        })

        local Icon = Library:CreateIcon(SettingsIcon, {
            ImageColor3 = "FontColor",
            ImageTransparency = 0.5,
            Size = UDim2.fromScale(1, 1),
            Parent = Gear,
        })

        if IsForButton then
            New("UIFlexItem", {
                FlexMode = Enum.UIFlexMode.None,
                Parent = Gear,
            })

            Gear.LayoutOrder = ParentObj.Base.LayoutOrder + 1
            Gear.Size = UDim2.new(0, 21, 1, 0)
            Gear.Parent = ParentObj.Base.Parent
        elseif IsForContainer then
            local Height = ParentContainer.Size.Y.Offset
            ParentContainer.Size = UDim2.new(1, -(Height + 6), 0, Height)

            Gear.AnchorPoint = Vector2.new(1, 1)
            Gear.Position = UDim2.fromScale(1, 1)
            Gear.Size = UDim2.fromOffset(Height, Height)
            Gear.Parent = ParentObj.Holder
        else
            Gear.Size = UDim2.fromOffset(21, 21)
            Gear.Parent = ParentObj.TextLabel
        end

        local function GetMenuSize()
            if typeof(Settings.Width) == "number" then
                return UDim2.fromOffset(Settings.Width, 0)
            end

            if not Library.WindowContainer then
                return UDim2.fromOffset(200, 0)
            end

            local Width = (Library.WindowContainer.AbsoluteSize.X / Library.DPIScale - 12) / 2 - 7
            return UDim2.fromOffset(math.floor(Width), 0)
        end

        local SettingsMenu; SettingsMenu = Library:AddContextMenu(Gear, GetMenuSize, function()
            return { 0.5, Gear.AbsoluteSize.Y + 1.5 }
        end, 1, function(Active: boolean)
            local Half = UDim.new(0, Library.CornerRadius / 2)
            local Zero = UDim.new(0, 0)

            GearCorner.TopLeftRadius = Half
            GearCorner.TopRightRadius = Half
            GearCorner.BottomRightRadius = Active and Zero or Half
            GearCorner.BottomLeftRadius = Active and Zero or Half

            local MenuCorner = SettingsMenu and SettingsMenu.Corner
            if MenuCorner then
                MenuCorner.TopLeftRadius = Zero
                MenuCorner.TopRightRadius = Half
                MenuCorner.BottomRightRadius = Half
                MenuCorner.BottomLeftRadius = Half
            end

            if ParentObj.Disabled then
                return
            end

            SetIconProperties(Icon, { ImageTransparency = Active and 0 or 0.5 })
        end, false, "no_top_left")
        Settings.Menu = SettingsMenu

        local Container = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            Parent = SettingsMenu.Menu,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            Parent = Container,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 7),
            PaddingLeft = UDim.new(0, 7),
            PaddingRight = UDim.new(0, 7),
            PaddingTop = UDim.new(0, 7),
            Parent = Container,
        })

        Settings.Holder = Container
        Settings.Container = Container
        Settings.Gear = Gear

        function Settings:Resize() end

        function Settings:SetWidth(Width: number?)
            if Width ~= nil then
                assert(typeof(Width) == "number", "Width must be a number or nil")
                assert(Width >= 0, "Width must be higher than 0")
            end

            Settings.Width = Width
            SettingsMenu:SetSize(GetMenuSize)
        end

        function Settings:Open()
            if ParentObj.Disabled then
                return
            end

            SettingsMenu:Open()
        end

        function Settings:Close()
            if not SettingsMenu.Active then
                return
            end

            CloseMenus(SettingsMenu)

            SettingsMenu:Close()
        end

        function Settings:Toggle()
            if SettingsMenu.Active then
                Settings:Close()
            else
                Settings:Open()
            end
        end

        function Settings:Update()
            local Disabled = ParentObj.Disabled == true

            Gear.Active = not Disabled
            Gear.BackgroundColor3 = Disabled and Library.Scheme.BackgroundColor or Library.Scheme.MainColor
            Library.Registry[Gear].BackgroundColor3 = Disabled and "BackgroundColor" or "MainColor"
            SetIconProperties(Icon, { ImageTransparency = Disabled and 0.8 or (SettingsMenu.Active and 0 or 0.5) })

            if Disabled then
                Settings:Close()
            end
        end

        table.insert(Settings.Connections, Gear.MouseButton1Click:Connect(function()
            Settings:Toggle()
        end))

        table.insert(Settings.Connections, Gear.MouseEnter:Connect(function()
            if ParentObj.Disabled then
                return
            end

            TweenIcon(Icon, { ImageTransparency = 0 })
        end))

        table.insert(Settings.Connections, Gear.MouseLeave:Connect(function()
            if ParentObj.Disabled then
                return
            end

            TweenIcon(Icon, { ImageTransparency = SettingsMenu.Active and 0 or 0.5 })
        end))

        setmetatable(Settings, BaseGroupbox)

        function Settings:Destroy()
            Settings.Destroyed = true

            for _, Connection in Settings.Connections do
                Connection:Disconnect()
            end

            for Index = #Settings.Elements, 1, -1 do
                local Element = Settings.Elements[Index]
                if Element and Element.Destroy then
                    Element:Destroy()
                end
            end

            for Index = #Settings.DependencyBoxes, 1, -1 do
                local SubDepbox = Settings.DependencyBoxes[Index]
                if SubDepbox and SubDepbox.Destroy then
                    SubDepbox:Destroy()
                end
            end

            SettingsMenu:Destroy()

            if ParentContainer and ParentContainer.Parent then
                ParentContainer.Size = UDim2.new(1, 0, 0, ParentContainer.Size.Y.Offset)
            end

            if Gear then
                Gear:Destroy()
            end

            if ParentObj.Addons then
                local AddonIdx = table.find(ParentObj.Addons, Settings)
                if AddonIdx then
                    table.remove(ParentObj.Addons, AddonIdx)
                end
            end

            if ParentObj.Settings == Settings then
                ParentObj.Settings = nil
            end
        end

        if not ParentObj.Addons then
            ParentObj.Addons = {}
        end

        table.insert(ParentObj.Addons, Settings)
        ParentObj.Settings = Settings

        Settings:Update()

        return Settings
    end

    BaseAddons.__index = Funcs
    BaseAddons.__namecall = function(_, Key, ...)
        return Funcs[Key](...)
    end
end

do
    local Funcs = {}

    function Funcs:AddDivider(...)
        if self.Destroyed then return nil end

        local Params = select(1, ...)
        local Text
        local MarginTop = 0
        local MarginBottom = 0

        if typeof(Params) == "table" then
            Text = Params.Text
            MarginTop = Params.MarginTop or Params.Margin or 0
            MarginBottom = Params.MarginBottom or Params.Margin or 0
        elseif typeof(Params) == "string" then
            Text = Params
        end

        local Groupbox = self
        local Container = Groupbox.Container

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 6 + MarginTop + MarginBottom),
            Parent = Container,
        })

        local InnerHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingTop = UDim.new(0, MarginTop),
            PaddingBottom = UDim.new(0, MarginBottom),
            Parent = Holder,
        })

        if Text then
            local TextLabel = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = Text,
                TextSize = 14,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Center,
                Parent = InnerHolder,
            })

            local X, _ = Library:GetTextBounds(Text, TextLabel.FontFace, TextLabel.TextSize, TextLabel.AbsoluteSize.X / Library.DPIScale)
            local SizeX = X // 2 + 10

            New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.new(0.5, -SizeX, 0, 2),
                Parent = InnerHolder,
            })
            New("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(1, 0.5),
                Size = UDim2.new(0.5, -SizeX, 0, 2),
                Parent = InnerHolder,
            })
        else
            New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.new(1, 0, 0, 2),
                Parent = InnerHolder,
            })
        end

        QueueResize(Groupbox)

        local Divider = {
            Connections = {},
            Destroyed = false,

            Holder = Holder,
            Text = Text,
            MarginTop = MarginTop,
            MarginBottom = MarginBottom,
            Type = "Divider",

            Parent = Groupbox,
        }

        function Divider:SetVisible(Value)
            Holder.Visible = Value == true
            QueueResize(Groupbox)
        end

        function Divider:Destroy()
            Divider.Destroyed = true

            if Divider.Connections then
                for _, Connection in Divider.Connections do
                    Connection:Disconnect()
                end
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Divider)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
        end

        table.insert(Groupbox.Elements, Divider)
        return Divider
    end

    function Funcs:AddLabel(...)
        if self.Destroyed then return nil end

        local Data = {}
        local Addons = {}

        local First = select(1, ...)
        local Second = select(2, ...)

        if typeof(First) == "table" or typeof(Second) == "table" then
            local Params = typeof(First) == "table" and First or Second

            Data.Text = Params.Text or ""
            Data.DoesWrap = Params.DoesWrap or false
            Data.Size = Params.Size or 14
            Data.Visible = if typeof(Params.Visible) == "boolean" then Params.Visible else true
            Data.Idx = typeof(Second) == "table" and First or nil
        else
            Data.Text = First or ""
            Data.DoesWrap = Second or false
            Data.Size = 14
            Data.Visible = true
            Data.Idx = select(3, ...) or nil
        end

        local Groupbox = self
        local Container = Groupbox.Container

        local Label = {
            Connections = {},
            Destroyed = false,

            Text = Data.Text,
            DoesWrap = Data.DoesWrap,

            Addons = Addons,

            Visible = Data.Visible,
            Type = "Label",

            Parent = Groupbox,
        }

        local TextLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            Text = Label.Text,
            TextSize = Data.Size,
            TextWrapped = Label.DoesWrap,
            TextXAlignment = Groupbox.IsKeyTab and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
            Visible = Label.Visible,
            Parent = Container,
        })

        function Label:Display()
            if not Label.DoesWrap then
                return
            end

            local Width = TextLabel.AbsoluteSize.X / Library.DPIScale
            if Width <= 0 then return end

            local _, Y = Library:GetTextBounds(Label.Text, TextLabel.FontFace, TextLabel.TextSize, Width)
            TextLabel.Size = UDim2.new(1, 0, 0, Y + 4)
        end

        function Label:SetVisible(Visible: boolean)
            Label.Visible = Visible

            TextLabel.Visible = Label.Visible
            QueueResize(Groupbox)
        end

        function Label:SetText(Text: string)
            Label.Text = Text
            TextLabel.Text = Text

            Label:Display()
            QueueResize(Groupbox)
        end

        if Label.DoesWrap then
            Label:Display()

            local Last = TextLabel.AbsoluteSize
            table.insert(Label.Connections, TextLabel:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                if TextLabel.AbsoluteSize == Last then
                    return
                end

                Label:Display()
                Last = TextLabel.AbsoluteSize

                QueueResize(Groupbox)
            end))
        else
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Right,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, 6),
                Parent = TextLabel,
            })
        end

        QueueResize(Groupbox)

        Label.TextLabel = TextLabel
        Label.Container = Container
        if not Data.DoesWrap then
            setmetatable(Label, BaseAddons)
        end

        Label.Holder = TextLabel
        table.insert(Groupbox.Elements, Label)

        if Data.Idx then
            Labels[Data.Idx] = Label
        else
            table.insert(Labels, Label)
        end

        function Label:Destroy()
            Label.Destroyed = true

            if Label.Connections then
                for _, Connection in Label.Connections do
                    Connection:Disconnect()
                end
            end

            if Label.Addons then
                for Index = #Label.Addons, 1, -1 do
                    local Addon = table.remove(Label.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            if TextLabel then
                TextLabel:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Label)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)

            if Data.Idx then
                Labels[Data.Idx] = nil
            else
                local LblIdx = table.find(Labels, Label)

                if LblIdx then
                    table.remove(Labels, LblIdx)
                end
            end
        end

        return Label
    end

    function Funcs:AddButton(...)
        if self.Destroyed then return nil end

        local function GetInfo(...)
            local Info = {}

            local First = select(1, ...)
            local Second = select(2, ...)

            if typeof(First) == "table" or typeof(Second) == "table" then
                local Params = typeof(First) == "table" and First or Second

                Info.Text = Params.Text or ""
                Info.Func = Params.Func or Params.Callback or function() end
                Info.DoubleClick = Params.DoubleClick
                Info.Icon = Params.Icon or Params.IconName

                Info.Tooltip = Params.Tooltip
                Info.DisabledTooltip = Params.DisabledTooltip

                Info.Risky = Params.Risky or false
                Info.Disabled = Params.Disabled or false
                Info.Visible = if typeof(Params.Visible) == "boolean" then Params.Visible else true
                Info.Idx = typeof(Second) == "table" and First or nil
            else
                Info.Text = First or ""
                Info.Func = Second or function() end
                Info.DoubleClick = false
                Info.Icon = nil

                Info.Tooltip = nil
                Info.DisabledTooltip = nil

                Info.Risky = false
                Info.Disabled = false
                Info.Visible = true
                Info.Idx = select(3, ...) or nil
            end

            return Info
        end
        local Info = GetInfo(...)

        local Groupbox = self
        local Container = Groupbox.Container

        local Button = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Func = Info.Func,
            DoubleClick = Info.DoubleClick,
            Icon = Info.Icon,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Risky = Info.Risky,
            Disabled = Info.Disabled,
            Visible = Info.Visible,
            Locked = false,

            Base = nil,
            Stroke = nil,
            Content = nil,
            Label = nil,
            IconImage = nil,

            Addons = {},

            Tween = nil,
            Type = "Button",

            Parent = Groupbox,
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 30),
            Parent = Container,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, 6),
            Parent = Holder,
        })

        local function ApplyButtonIcon(Button, IconName)
            local Content = Button.Content
            if not Content then
                return
            end

            local ParsedIcon = Library:GetCustomIcon(IconName)
            if ParsedIcon then
                Button.IconImage = if Button.IconImage then Library:ApplyIcon(Button.IconImage, ParsedIcon) else Library:CreateIcon(ParsedIcon, {
                    LayoutOrder = 0,
                    Size = UDim2.fromOffset(14, 14),
                    Parent = Content,
                })

                Button.IconImage.Visible = true
                SetIconProperties(Button.IconImage, {
                    ImageColor3 = if Button.Risky then "RedColor" elseif ParsedIcon.Custom then "WhiteColor" elseif Button.Disabled then "FontColor" else "BackgroundColor",
                    ImageTransparency = Button.Disabled and 0.8 or 0,
                })
            elseif Button.IconImage then
                Button.IconImage.Visible = false
            end
        end

        local function CreateButton(Button)
            local Base = New("TextButton", {
                Active = not Button.Disabled,
                BackgroundColor3 = Button.Disabled and "MainColor" or "AccentColor",
                LayoutOrder = Button.Type == "SubButton" and 2 or 0,
                Size = UDim2.fromScale(1, 1),
                Text = "",
                Visible = Button.Visible,
                Parent = Holder,
            })

            local Stroke = New("UIStroke", {
                Color = "OutlineColor",
                Transparency = Button.Disabled and 0.5 or 0.6,
                Parent = Base,
            })

            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Base,
                })
            )

            New("UIGradient", {
                Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(214, 214, 220)),
                Rotation = 90,
                Parent = Base,
            })

            local Content = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(0, 16),
                Parent = Base,
            })
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, 6),
                Parent = Content,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                PaddingRight = UDim.new(0, 8),
                Parent = Content,
            })

            Button.Content = Content
            Button.Label = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                LayoutOrder = 1,
                Size = UDim2.fromOffset(0, 16),
                Text = Button.Text,
                TextSize = 14,
                TextTransparency = Button.Disabled and 0.8 or 0,
                Visible = Button.Text ~= "",
                Parent = Content,
            })

            local TextKey = if Button.Risky then "RedColor" elseif Button.Disabled then "FontColor" else "BackgroundColor"
            Button.Label.TextColor3 = Library.Scheme[TextKey]
            Library.Registry[Button.Label].TextColor3 = TextKey

            ApplyButtonIcon(Button, Button.Icon)

            return Base, Stroke
        end

        local function InitEvents(Button)
            table.insert(Button.Connections, Button.Base.MouseEnter:Connect(function()
                if Button.Disabled then
                    return
                end

                Button.Tween = TweenService:Create(Button.Label, Library.TweenInfo, {
                    TextTransparency = 0.25,
                })
                Button.Tween:Play()

                if Button.IconImage and Button.IconImage.Visible then
                    TweenIcon(Button.IconImage, { ImageTransparency = 0.25 })
                end
            end))
            table.insert(Button.Connections, Button.Base.MouseLeave:Connect(function()
                if Button.Disabled then
                    return
                end

                Button.Tween = TweenService:Create(Button.Label, Library.TweenInfo, {
                    TextTransparency = 0,
                })
                Button.Tween:Play()

                if Button.IconImage and Button.IconImage.Visible then
                    TweenIcon(Button.IconImage, { ImageTransparency = 0 })
                end
            end))

            table.insert(Button.Connections, Button.Base.MouseButton1Click:Connect(function()
                if Button.Disabled or Button.Locked then
                    return
                end

                if Button.DoubleClick then
                    Button.Locked = true

                    local IconWasVisible = false
                    if Button.IconImage then
                        IconWasVisible = Button.IconImage.Visible
                        Button.IconImage.Visible = false
                    end

                    Button.Label.Text = "Are you sure?"
                    Button.Label.Visible = true
                    Button.Label.TextColor3 = Library.Scheme.BackgroundColor
                    Library.Registry[Button.Label].TextColor3 = "BackgroundColor"

                    local Clicked = WaitForEvent(Button.Base.MouseButton1Click, 0.5)

                    Button.Label.Text = Button.Text
                    Button.Label.Visible = Button.Text ~= ""
                    Button.Label.TextColor3 = Button.Risky and Library.Scheme.RedColor or Library.Scheme.BackgroundColor
                    Library.Registry[Button.Label].TextColor3 = Button.Risky and "RedColor" or "BackgroundColor"

                    if Button.IconImage then
                        Button.IconImage.Visible = IconWasVisible
                    end

                    if Clicked then
                        Library:SafeCallback(Button.Func)
                    end

                    RunService.RenderStepped:Wait()
                    Button.Locked = false
                    return
                end

                Library:SafeCallback(Button.Func)
            end))
        end

        Button.Base, Button.Stroke = CreateButton(Button)
        InitEvents(Button)

        function Button:AddButton(...)
            local Info = GetInfo(...)

            local SubButton = {
                Connections = {},
                Destroyed = false,

                Text = Info.Text,
                Func = Info.Func,
                DoubleClick = Info.DoubleClick,
                Icon = Info.Icon,

                Tooltip = Info.Tooltip,
                DisabledTooltip = Info.DisabledTooltip,
                TooltipTable = nil,

                Risky = Info.Risky,
                Disabled = Info.Disabled,
                Visible = Info.Visible,
                Locked = false,

                Base = nil,
                Stroke = nil,
                Content = nil,
                Label = nil,
                IconImage = nil,

                Addons = {},

                Tween = nil,
                Type = "SubButton",
            }

            Button.SubButton = SubButton
            SubButton.Base, SubButton.Stroke = CreateButton(SubButton)
            InitEvents(SubButton)

            function SubButton:UpdateColors()
                if Library.Unloaded then
                    return
                end

                StopTween(SubButton.Tween)

                local Base = SubButton.Disabled and "MainColor" or "AccentColor"
                local Text = if SubButton.Risky then "RedColor" elseif SubButton.Disabled then "FontColor" else "BackgroundColor"

                SubButton.Base.BackgroundColor3 = Library.Scheme[Base]
                Library.Registry[SubButton.Base].BackgroundColor3 = Base
                SubButton.Label.TextColor3 = Library.Scheme[Text]
                Library.Registry[SubButton.Label].TextColor3 = Text
                SubButton.Label.TextTransparency = SubButton.Disabled and 0.6 or 0
                SubButton.Stroke.Transparency = SubButton.Disabled and 0.5 or 0.6

                if SubButton.IconImage and SubButton.IconImage.Visible then
                    SetIconProperties(SubButton.IconImage, { ImageTransparency = SubButton.Disabled and 0.6 or 0 })
                end
            end

            function SubButton:SetDisabled(Disabled: boolean)
                SubButton.Disabled = Disabled

                if SubButton.TooltipTable then
                    SubButton.TooltipTable.Disabled = SubButton.Disabled
                end

                SubButton.Base.Active = not SubButton.Disabled
                SubButton:UpdateColors()
                Library:UpdateAddons(SubButton)
            end

            function SubButton:SetVisible(Visible: boolean)
                SubButton.Visible = Visible

                SubButton.Base.Visible = SubButton.Visible
                QueueResize(Groupbox)
            end

            function SubButton:SetText(Text: string)
                SubButton.Text = Text
                SubButton.Label.Text = Text
                SubButton.Label.Visible = Text ~= ""
            end

            function SubButton:SetIcon(Icon: string?)
                SubButton.Icon = Icon
                ApplyButtonIcon(SubButton, Icon)
            end

            if typeof(SubButton.Tooltip) == "string" or typeof(SubButton.DisabledTooltip) == "string" then
                SubButton.TooltipTable =
                    Library:AddTooltip(SubButton.Tooltip, SubButton.DisabledTooltip, SubButton.Base)
                SubButton.TooltipTable.Disabled = SubButton.Disabled
            end

            SubButton:UpdateColors()

            if Info.Idx then
                Buttons[Info.Idx] = SubButton
            else
                table.insert(Buttons, SubButton)
            end

            SubButton.AddKeyPicker = BaseAddons.__index.AddKeyPicker
            SubButton.AddSettings = BaseAddons.__index.AddSettings

            function SubButton:Destroy()
                SubButton.Destroyed = true

                if SubButton.Connections then
                    for _, Connection in SubButton.Connections do
                        Connection:Disconnect()
                    end
                end

                if SubButton.Addons then
                    for Index = #SubButton.Addons, 1, -1 do
                        local Addon = table.remove(SubButton.Addons, Index)
                        if Addon and Addon.Destroy then
                            Addon:Destroy()
                        end
                    end
                end

                if SubButton.TooltipTable then
                    SubButton.TooltipTable:Destroy()
                end

                if SubButton.Tween then
                    SubButton.Tween:Destroy()
                end

                if SubButton.Base then
                    SubButton.Base:Destroy()
                end

                if Info.Idx then
                    Buttons[Info.Idx] = nil
                else
                    local BIdx = table.find(Buttons, SubButton)

                    if BIdx then
                        table.remove(Buttons, BIdx)
                    end
                end
            end

            return SubButton
        end

        function Button:UpdateColors()
            if Library.Unloaded then
                return
            end

            StopTween(Button.Tween)

            local Base = Button.Disabled and "MainColor" or "AccentColor"
            local Text = if Button.Risky then "RedColor" elseif Button.Disabled then "FontColor" else "BackgroundColor"

            Button.Base.BackgroundColor3 = Library.Scheme[Base]
            Library.Registry[Button.Base].BackgroundColor3 = Base
            Button.Label.TextColor3 = Library.Scheme[Text]
            Library.Registry[Button.Label].TextColor3 = Text
            Button.Label.TextTransparency = Button.Disabled and 0.6 or 0
            Button.Stroke.Transparency = Button.Disabled and 0.5 or 0.6

            if Button.IconImage and Button.IconImage.Visible then
                SetIconProperties(Button.IconImage, { ImageTransparency = Button.Disabled and 0.6 or 0 })
            end
        end

        function Button:SetDisabled(Disabled: boolean)
            Button.Disabled = Disabled

            if Button.TooltipTable then
                Button.TooltipTable.Disabled = Button.Disabled
            end

            Button.Base.Active = not Button.Disabled
            Button:UpdateColors()
            Library:UpdateAddons(Button)
        end

        function Button:SetVisible(Visible: boolean)
            Button.Visible = Visible

            Holder.Visible = Button.Visible
            QueueResize(Groupbox)
        end

        function Button:SetText(Text: string)
            Button.Text = Text
            Button.Label.Text = Text
            Button.Label.Visible = Text ~= ""
        end

        function Button:SetIcon(Icon: string?)
            Button.Icon = Icon
            ApplyButtonIcon(Button, Icon)
        end

        if typeof(Button.Tooltip) == "string" or typeof(Button.DisabledTooltip) == "string" then
            Button.TooltipTable = Library:AddTooltip(Button.Tooltip, Button.DisabledTooltip, Button.Base)
            Button.TooltipTable.Disabled = Button.Disabled
        end

        Button:UpdateColors()
        QueueResize(Groupbox)

        Button.Holder = Holder
        table.insert(Groupbox.Elements, Button)

        if Info.Idx then
            Buttons[Info.Idx] = Button
        else
            table.insert(Buttons, Button)
        end

        Button.AddKeyPicker = BaseAddons.__index.AddKeyPicker
        Button.AddSettings = BaseAddons.__index.AddSettings

        function Button:Destroy()
            Button.Destroyed = true

            if Button.Connections then
                for _, Connection in Button.Connections do
                    Connection:Disconnect()
                end
            end

            if Button.Addons then
                for Index = #Button.Addons, 1, -1 do
                    local Addon = table.remove(Button.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            if Button.TooltipTable then
                Button.TooltipTable:Destroy()
            end

            if Button.Tween then
                Button.Tween:Destroy()
            end

            if Button.SubButton then
                Button.SubButton:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Button)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)

            if Info.Idx then
                Buttons[Info.Idx] = nil
            else
                local BIdx = table.find(Buttons, Button)

                if BIdx then
                    table.remove(Buttons, BIdx)
                end
            end
        end

        return Button
    end

    function Funcs:AddCheckbox(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Toggle)

        local Groupbox = self
        local Container = Groupbox.Container

        local Toggle = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Value = Info.Default,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Risky = Info.Risky,
            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Addons = {},
            AnyKeyPickerPicking = false,

            Variant = "Checkbox",
            Type = "Toggle",

            Parent = Groupbox,
        }

        local Button = New("TextButton", {
            Active = not Toggle.Disabled,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            Text = "",
            Visible = Toggle.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(26, 0),
            Size = UDim2.new(1, -26, 1, 0),
            Text = Toggle.Text,
            TextSize = 14,
            TextTransparency = 0.4,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Button,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 6),
            Parent = Label,
        })

        local Checkbox = New("Frame", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromScale(1, 1),
            SizeConstraint = Enum.SizeConstraint.RelativeYY,
            Parent = Button,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Checkbox,
            })
        )

        local CheckboxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = Checkbox,
        })

        local CheckImage = Library:CreateIcon(CheckIcon, {
            ImageColor3 = "FontColor",
            ImageTransparency = 1,
            Position = UDim2.fromOffset(2, 2),
            Size = UDim2.new(1, -4, 1, -4),
            Parent = Checkbox,
        })

        function Toggle:UpdateColors()
            Toggle:Display()
        end

        function Toggle:Display()
            if Library.Unloaded then
                return
            end

            CheckboxStroke.Transparency = Toggle.Disabled and 0.5 or 0

            if Toggle.Disabled then
                Label.TextTransparency = 0.8
                SetIconProperties(CheckImage, { ImageTransparency = Toggle.Value and 0.8 or 1 })

                Checkbox.BackgroundColor3 = Library.Scheme.BackgroundColor
                Library.Registry[Checkbox].BackgroundColor3 = "BackgroundColor"

                return
            end

            TweenService:Create(Label, Library.TweenInfo, {
                TextTransparency = Toggle.Value and 0 or 0.4,
            }):Play()
            TweenIcon(CheckImage, { ImageTransparency = Toggle.Value and 0 or 1 })

            Checkbox.BackgroundColor3 = Library.Scheme.MainColor
            Library.Registry[Checkbox].BackgroundColor3 = "MainColor"
        end

        function Toggle:OnChanged(Func)
            Toggle.Changed = Func
        end

        function Toggle:RunChanged()
            if Toggle.Disabled then
                return
            end

            Library:SafeCallback(Toggle.Callback, Toggle.Value)
            Library:SafeCallback(Toggle.Changed, Toggle.Value)
        end

        function Toggle:SetValue(Value)
            Toggle.Value = Value
            Toggle:Display()

            for _, Addon in Toggle.Addons do
                if Addon.Type == "KeyPicker" and Addon.SyncToggleState then
                    Addon.Toggled = Toggle.Value
                    Addon:Update()
                end
            end

            if not Toggle.Disabled then
                Library:UpdateDependencyBoxes()
            end

            if not Toggle.AnyKeyPickerPicking then
                Toggle:RunChanged()
            end
        end

        function Toggle:SetDisabled(Disabled: boolean)
            Toggle.Disabled = Disabled

            if Toggle.TooltipTable then
                Toggle.TooltipTable.Disabled = Toggle.Disabled
            end

            Library:UpdateAddons(Toggle)

            Button.Active = not Toggle.Disabled
            Toggle:Display()

            Library:UpdateDependencyBoxes()
        end

        function Toggle:SetVisible(Visible: boolean)
            Toggle.Visible = Visible

            Button.Visible = Toggle.Visible
            QueueResize(Groupbox)
        end

        function Toggle:SetText(Text: string)
            Toggle.Text = Text
            Label.Text = Text
        end

        table.insert(Toggle.Connections, Button.MouseButton1Click:Connect(function()
            if Toggle.Disabled then
                return
            end

            Toggle:SetValue(not Toggle.Value)
        end))

        if typeof(Toggle.Tooltip) == "string" or typeof(Toggle.DisabledTooltip) == "string" then
            Toggle.TooltipTable = Library:AddTooltip(Toggle.Tooltip, Toggle.DisabledTooltip, Button)
            Toggle.TooltipTable.Disabled = Toggle.Disabled
        end

        if Toggle.Risky then
            Label.TextColor3 = Library.Scheme.RedColor
            Library.Registry[Label].TextColor3 = "RedColor"
        end

        Toggle:Display()
        QueueResize(Groupbox)

        Toggle.TextLabel = Label
        Toggle.Container = Container
        setmetatable(Toggle, BaseAddons)

        Toggle.Holder = Button
        table.insert(Groupbox.Elements, Toggle)

        Toggle.Default = Toggle.Value

        Toggles[Idx] = Toggle

        function Toggle:Destroy()
            Toggle.Destroyed = true

            if Toggle.Connections then
                for _, Connection in Toggle.Connections do
                    Connection:Disconnect()
                end
            end

            if Toggle.TooltipTable then
                Toggle.TooltipTable:Destroy()
            end

            if Button then
                Button:Destroy()
            end

            if Toggle.Addons then
                for Index = #Toggle.Addons, 1, -1 do
                    local Addon = table.remove(Toggle.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            local ElemIdx = table.find(Groupbox.Elements, Toggle)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Toggles[Idx] = nil
        end

        return Toggle
    end

    function Funcs:AddToggle(Idx, Info)
        if self.Destroyed then return nil end

        if Library.ForceCheckbox then
            return Funcs.AddCheckbox(self, Idx, Info)
        end

        Info = Library:Validate(Info, Templates.Toggle)

        local Groupbox = self
        local Container = Groupbox.Container

        local Toggle = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Value = Info.Default,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Risky = Info.Risky,
            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Addons = {},
            AnyKeyPickerPicking = false,

            Variant = "Switch",
            Type = "Toggle",

            Parent = Groupbox,
        }

        local Button = New("TextButton", {
            Active = not Toggle.Disabled,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 22),
            Text = "",
            Visible = Toggle.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, -46, 1, 0),
            Text = Toggle.Text,
            TextSize = 14,
            TextTransparency = 0.2,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Button,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 6),
            Parent = Label,
        })

        local Switch = New("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            BackgroundColor3 = "MainColor",
            Position = UDim2.fromScale(1, 0),
            Size = UDim2.fromOffset(40, 22),
            Parent = Button,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = Switch,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 3),
            PaddingRight = UDim.new(0, 3),
            PaddingTop = UDim.new(0, 3),
            Parent = Switch,
        })
        local SwitchStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = Switch,
        })

        local Ball = New("Frame", {
            BackgroundColor3 = "FontColor",
            Size = UDim2.fromScale(1, 1),
            SizeConstraint = Enum.SizeConstraint.RelativeYY,
            Parent = Switch,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = Ball,
        })

        function Toggle:UpdateColors()
            Toggle:Display()
        end

        function Toggle:Display()
            if Library.Unloaded then
                return
            end

            local Offset = Toggle.Value and 1 or 0

            Switch.BackgroundTransparency = Toggle.Disabled and 0.75 or 0
            SwitchStroke.Transparency = Toggle.Disabled and 0.75 or 0

            Switch.BackgroundColor3 = Toggle.Value and Library.Scheme.AccentColor or Library.Scheme.BackgroundColor
            SwitchStroke.Color = Toggle.Value and Library.Scheme.AccentColor or Library.Scheme.OutlineColor

            Library.Registry[Switch].BackgroundColor3 = Toggle.Value and "AccentColor" or "BackgroundColor"
            Library.Registry[SwitchStroke].Color = Toggle.Value and "AccentColor" or "OutlineColor"

            if Toggle.Disabled then
                Label.TextTransparency = 0.8
                Ball.AnchorPoint = Vector2.new(Offset, 0)
                Ball.Position = UDim2.fromScale(Offset, 0)

                Ball.BackgroundColor3 = Library:GetDarkerColor(Library.Scheme.FontColor)
                Library.Registry[Ball].BackgroundColor3 = function()
                    return Library:GetDarkerColor(Library.Scheme.FontColor)
                end

                return
            end

            TweenService:Create(Label, Library.TweenInfo, {
                TextTransparency = Toggle.Value and 0 or 0.2,
            }):Play()
            TweenService:Create(Ball, Library.TweenInfo, {
                AnchorPoint = Vector2.new(Offset, 0),
                Position = UDim2.fromScale(Offset, 0),
            }):Play()

            local function Knob()
                if Toggle.Value then
                    return Library.Scheme.BackgroundColor
                end
                return Library.Scheme.FontColor:Lerp(Library.Scheme.BackgroundColor, 0.45)
            end
            Ball.BackgroundColor3 = Knob()
            Library.Registry[Ball].BackgroundColor3 = Knob
        end

        function Toggle:OnChanged(Func)
            Toggle.Changed = Func
        end

        function Toggle:RunChanged()
            if Toggle.Disabled then
                return
            end

            Library:SafeCallback(Toggle.Callback, Toggle.Value)
            Library:SafeCallback(Toggle.Changed, Toggle.Value)
        end

        function Toggle:SetValue(Value)
            Toggle.Value = Value
            Toggle:Display()

            for _, Addon in Toggle.Addons do
                if Addon.Type == "KeyPicker" and Addon.SyncToggleState then
                    Addon.Toggled = Toggle.Value
                    Addon:Update()
                end
            end

            if not Toggle.Disabled then
                Library:UpdateDependencyBoxes()
            end

            if not Toggle.AnyKeyPickerPicking then
                Toggle:RunChanged()
            end
        end

        function Toggle:SetDisabled(Disabled: boolean)
            Toggle.Disabled = Disabled

            if Toggle.TooltipTable then
                Toggle.TooltipTable.Disabled = Toggle.Disabled
            end

            Library:UpdateAddons(Toggle)

            Button.Active = not Toggle.Disabled
            Toggle:Display()

            Library:UpdateDependencyBoxes()
        end

        function Toggle:SetVisible(Visible: boolean)
            Toggle.Visible = Visible

            Button.Visible = Toggle.Visible
            QueueResize(Groupbox)
        end

        function Toggle:SetText(Text: string)
            Toggle.Text = Text
            Label.Text = Text
        end

        table.insert(Toggle.Connections, Button.MouseButton1Click:Connect(function()
            if Toggle.Disabled then
                return
            end

            Toggle:SetValue(not Toggle.Value)
        end))

        if typeof(Toggle.Tooltip) == "string" or typeof(Toggle.DisabledTooltip) == "string" then
            Toggle.TooltipTable = Library:AddTooltip(Toggle.Tooltip, Toggle.DisabledTooltip, Button)
            Toggle.TooltipTable.Disabled = Toggle.Disabled
        end

        if Toggle.Risky then
            Label.TextColor3 = Library.Scheme.RedColor
            Library.Registry[Label].TextColor3 = "RedColor"
        end

        Toggle:Display()
        QueueResize(Groupbox)

        Toggle.TextLabel = Label
        Toggle.Container = Container
        setmetatable(Toggle, BaseAddons)

        Toggle.Holder = Button
        table.insert(Groupbox.Elements, Toggle)

        Toggle.Default = Toggle.Value

        Toggles[Idx] = Toggle

        function Toggle:Destroy()
            Toggle.Destroyed = true

            if Toggle.Connections then
                for _, Connection in Toggle.Connections do
                    Connection:Disconnect()
                end
            end

            if Toggle.TooltipTable then
                Toggle.TooltipTable:Destroy()
            end

            if Button then
                Button:Destroy()
            end

            if Toggle.Addons then
                for Index = #Toggle.Addons, 1, -1 do
                    local Addon = table.remove(Toggle.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            local ElemIdx = table.find(Groupbox.Elements, Toggle)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Toggles[Idx] = nil
        end

        return Toggle
    end

    function Funcs:AddInput(Idx, Info)
        if self.Destroyed then return nil end

        if typeof(Info) == "table" and (typeof(Info.VerifyValue) == "function" and Info.Finished ~= true) then
            Info.Finished = true
        end

        Info = Library:Validate(Info, Templates.Input)

        local Groupbox = self
        local Container = Groupbox.Container

        local Input = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Value = Info.Default,

            Finished = Info.Finished,
            Numeric = Info.Numeric,
            ClearTextOnFocus = Info.ClearTextOnFocus,
            ClearTextOnBlur = Info.ClearTextOnBlur,
            Placeholder = Info.Placeholder,
            AllowEmpty = Info.AllowEmpty,
            EmptyReset = Info.EmptyReset,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,
            VerifyValue = Info.VerifyValue,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Addons = {},

            Holder = nil,
            Label = nil,
            Container = nil,

            Type = "Input",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 39),
            Visible = Input.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            Text = Input.Text,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Holder,
        })

        local Box = New("TextBox", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            ClearTextOnFocus = not Input.Disabled and Input.ClearTextOnFocus,
            PlaceholderText = Input.Placeholder,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 21),
            Text = Input.Value,
            TextEditable = not Input.Disabled,
            TextScaled = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        local BoxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = Box,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Box,
            })
        )

        function Input:UpdateColors()
            if Library.Unloaded then
                return
            end

            Label.TextTransparency = Input.Disabled and 0.8 or 0
            Box.TextTransparency = Input.Disabled and 0.8 or 0
            BoxStroke.Transparency = Input.Disabled and 0.5 or 0

            Box.BackgroundColor3 = Input.Disabled and Library.Scheme.BackgroundColor or Library.Scheme.MainColor
            Library.Registry[Box].BackgroundColor3 = Input.Disabled and "BackgroundColor" or "MainColor"
        end

        function Input:OnChanged(Func)
            Input.Changed = Func
        end

        function Input:RunChanged()
            if Input.Disabled then
                return
            end

            Library:SafeCallback(Input.Callback, Input.Value)
            Library:SafeCallback(Input.Changed, Input.Value)
        end

        function Input:SetValue(Text)
            if not Input.AllowEmpty and Trim(Text) == "" then
                Text = Input.EmptyReset
            end

            if Info.MaxLength and #Text > Info.MaxLength then
                Text = Text:sub(1, Info.MaxLength)
            end

            if Input.Numeric then
                if #tostring(Text) > 0 and not tonumber(Text) then
                    Text = Input.Value
                end
            end

            if typeof(Info.VerifyValue) == "function" and (Text ~= Input.EmptyReset and Info.VerifyValue(Text) ~= true) then
                Text = Input.EmptyReset
            end

            Input.Value = Text
            Box.Text = Text

            Input:RunChanged()
        end

        function Input:SetDisabled(Disabled: boolean)
            Input.Disabled = Disabled

            if Input.TooltipTable then
                Input.TooltipTable.Disabled = Input.Disabled
            end

            Box.ClearTextOnFocus = not Input.Disabled and Input.ClearTextOnFocus
            Box.TextEditable = not Input.Disabled
            Input:UpdateColors()

            Library:UpdateAddons(Input)
        end

        function Input:SetVisible(Visible: boolean)
            Input.Visible = Visible

            Holder.Visible = Input.Visible
            QueueResize(Groupbox)
        end

        function Input:SetText(Text: string)
            Input.Text = Text
            Label.Text = Text
        end

        if Input.Finished then
            table.insert(Input.Connections, Box.FocusLost:Connect(function(Enter)
                if not Enter then
                    if Input.ClearTextOnBlur then
                        Box.Text = Input.Value
                    end

                    return
                end

                Input:SetValue(Box.Text)
            end))
        else
            table.insert(Input.Connections, Box:GetPropertyChangedSignal("Text"):Connect(function()
                if Box.Text == Input.Value then return end

                Input:SetValue(Box.Text)
            end))
        end

        table.insert(Input.Connections, Box.Focused:Connect(function()
            if Input.Disabled then
                return
            end

            Library.Registry[BoxStroke].Color = "AccentColor"
            TweenService:Create(BoxStroke, Library.TweenInfo, {
                Color = Library.Scheme.AccentColor,
            }):Play()
        end))

        table.insert(Input.Connections, Box.FocusLost:Connect(function()
            if Input.Disabled then
                return
            end

            Library.Registry[BoxStroke].Color = "OutlineColor"
            TweenService:Create(BoxStroke, Library.TweenInfo, {
                Color = Library.Scheme.OutlineColor,
            }):Play()
        end))

        if typeof(Input.Tooltip) == "string" or typeof(Input.DisabledTooltip) == "string" then
            Input.TooltipTable = Library:AddTooltip(Input.Tooltip, Input.DisabledTooltip, Box)
            Input.TooltipTable.Disabled = Input.Disabled
        end

        QueueResize(Groupbox)

        Input.Holder = Holder
        Input.Label = Label
        Input.Container = Box

        Input.AddSettings = BaseAddons.__index.AddSettings
        table.insert(Groupbox.Elements, Input)

        Input.Default = Input.Value
        if typeof(Info.VerifyValue) == "function" and (Input.Default ~= Input.EmptyReset and Info.VerifyValue(Input.Default) ~= true) then
            Input:SetValue(Input.EmptyReset)
            Input.Default = Input.EmptyReset
        end

        Input:UpdateColors()
        Options[Idx] = Input

        function Input:Destroy()
            Input.Destroyed = true

            if Input.Connections then
                for _, Connection in Input.Connections do
                    Connection:Disconnect()
                end
            end

            if Input.Addons then
                for Index = #Input.Addons, 1, -1 do
                    local Addon = table.remove(Input.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            if Input.TooltipTable then
                Input.TooltipTable:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Input)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Input
    end

    function Funcs:AddSlider(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Slider)

        local Groupbox = self
        local Container = Groupbox.Container

        local Slider = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Value = Info.Default,

            Min = Info.Min,
            Max = Info.Max,

            Prefix = Info.Prefix,
            Suffix = Info.Suffix,
            Compact = Info.Compact,
            Rounding = Info.Rounding,
            HideMax = Info.HideMax,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            AllowRightClickInput = Info.AllowRightClickInput,

            Type = "Slider",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 40),
            Visible = Slider.Visible,
            Parent = Container,
        })

        local SliderLabel
        do
            SliderLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(0.6, 0, 0, 18),
                Text = Slider.Text,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Holder,
            })
        end

        -- Bar is a tall see-through hit area, so it is easy to drag with a finger
        local Bar = New("TextButton", {
            Active = not Slider.Disabled,
            AnchorPoint = Vector2.new(0, 1),
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 20),
            Text = "",
            Parent = Holder,
        })

        local Track = New("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            BackgroundColor3 = "BackgroundColor",
            Position = UDim2.fromScale(0, 0.5),
            Size = UDim2.new(1, 0, 0, 8),
            Parent = Bar,
        })
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Track,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = Track,
        })

        local Chip = New("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = "BackgroundColor",
            Position = UDim2.fromScale(1, 0),
            Size = UDim2.fromOffset(0, 18),
            Parent = Holder,
        })
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Chip,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, 6),
            Parent = Chip,
        })
        New("UIPadding", {
            PaddingLeft = UDim.new(0, 7),
            PaddingRight = UDim.new(0, 7),
            Parent = Chip,
        })

        local DisplayLabel = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(0, 1),
            Text = "",
            TextSize = 12,
            Parent = Chip,
        })

        local InputTextBox
        if Info.AllowRightClickInput then
            InputTextBox = New("TextBox", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundColor3 = "BackgroundColor",
                Position = UDim2.fromScale(1, 0),
                Size = UDim2.fromOffset(74, 18),
                Text = "",
                TextSize = 12,
                ZIndex = 4,
                Visible = false,
                ClearTextOnFocus = false,
                Parent = Holder,
            })
        end

        local Fill = New("Frame", {
            BackgroundColor3 = "AccentColor",
            Size = UDim2.fromScale(0.5, 1),
            Parent = Track,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = Fill,
        })
        New("UIGradient", {
            Color = ColorSequence.new(Color3.fromRGB(110, 110, 118), Color3.new(1, 1, 1)),
            Parent = Fill,
        })

        local Knob = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "AccentColor",
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(16, 16),
            ZIndex = 3,
            Parent = Track,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = Knob,
        })
        New("UIGradient", {
            Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(165, 165, 174)),
            Rotation = 90,
            Parent = Knob,
        })

        function Slider:UpdateColors()
            if Library.Unloaded then
                return
            end

            if SliderLabel then
                SliderLabel.TextTransparency = Slider.Disabled and 0.8 or 0
            end
            DisplayLabel.TextTransparency = Slider.Disabled and 0.8 or 0

            if Info.AllowRightClickInput then
                InputTextBox.TextTransparency = Slider.Disabled and 0.8 or 0
            end

            Fill.BackgroundColor3 = Slider.Disabled and Library.Scheme.OutlineColor or Library.Scheme.AccentColor
            Library.Registry[Fill].BackgroundColor3 = Slider.Disabled and "OutlineColor" or "AccentColor"
        end

        function Slider:Display()
            if Library.Unloaded then
                return
            end

            local CustomDisplayText = nil
            if Info.FormatDisplayValue then
                CustomDisplayText = Info.FormatDisplayValue(Slider, Slider.Value)
            end

            if CustomDisplayText then
                DisplayLabel.Text = tostring(CustomDisplayText)
            else
                if Info.Compact then
                    DisplayLabel.Text = string.format("%s%s%s", Slider.Prefix, Slider.Value, Slider.Suffix)
                else
                    DisplayLabel.Text = string.format("%s%s%s", Slider.Prefix, Slider.Value, Slider.Suffix)
                end
            end

            local X = (Slider.Value - Slider.Min) / (Slider.Max - Slider.Min)
            Fill.Size = UDim2.fromScale(X, 1)
            Knob.Position = UDim2.fromScale(X, 0.5)
        end

        function Slider:OnChanged(Func)
            Slider.Changed = Func
        end

        function Slider:SetMax(Value)
            assert(Value > Slider.Min, "Max value cannot be less than the current min value.")

            Slider:SetValue(math.clamp(Slider.Value, Slider.Min, Value))
            Slider.Max = Value
            Slider:Display()
        end

        function Slider:SetMin(Value)
            assert(Value < Slider.Max, "Min value cannot be greater than the current max value.")

            Slider:SetValue(math.clamp(Slider.Value, Value, Slider.Max))
            Slider.Min = Value
            Slider:Display()
        end

        function Slider:RunChanged()
            if Slider.Disabled then
                return
            end

            Library:SafeCallback(Slider.Callback, Slider.Value)
            Library:SafeCallback(Slider.Changed, Slider.Value)
        end

        function Slider:SetValue(Str)
            local Num = tonumber(Str)
            if not Num or Num == Slider.Value then
                return
            end

            Num = math.clamp(Num, Slider.Min, Slider.Max)

            Slider.Value = Num
            Slider:Display()

            Slider:RunChanged()
        end

        function Slider:SetDisabled(Disabled: boolean)
            Slider.Disabled = Disabled

            if Slider.TooltipTable then
                Slider.TooltipTable.Disabled = Slider.Disabled
            end

            Bar.Active = not Slider.Disabled
            Slider:UpdateColors()
        end

        function Slider:SetVisible(Visible: boolean)
            Slider.Visible = Visible

            Holder.Visible = Slider.Visible
            QueueResize(Groupbox)
        end

        function Slider:SetText(Text: string)
            Slider.Text = Text
            if SliderLabel then
                SliderLabel.Text = Text
                return
            end
            Slider:Display()
        end

        function Slider:SetPrefix(Prefix: string)
            Slider.Prefix = Prefix
            Slider:Display()
        end

        function Slider:SetSuffix(Suffix: string)
            Slider.Suffix = Suffix
            Slider:Display()
        end

        if Info.AllowRightClickInput then
            local LastValidText = ""
            table.insert(Slider.Connections, InputTextBox:GetPropertyChangedSignal("Text"):Connect(function()
                local Text = InputTextBox.Text
                local AsNum = tonumber(Text)

                if #tostring(Text) > 0 and not AsNum and Text ~= "-" then
                    InputTextBox.Text = LastValidText
                else
                    if Slider.Rounding == 0 and Text:find("%.") then
                        InputTextBox.Text = LastValidText
                        return
                    end

                    local DecimalPos = Text:find("%.")
                    if DecimalPos and Slider.Rounding > 0 then
                        local Decimals = #Text - DecimalPos
                        if Decimals > Slider.Rounding then
                            InputTextBox.Text = LastValidText
                            return
                        end
                    end

                    LastValidText = Text
                end
            end))

            table.insert(Slider.Connections, InputTextBox.FocusLost:Connect(function()
                InputTextBox.Visible = false
                DisplayLabel.Visible = true
                Chip.Visible = true

                local Num = tonumber(InputTextBox.Text)
                if not Num then
                    return
                end

                Num = Round(Num, Slider.Rounding)
                Slider:SetValue(Num)
            end))
        end

        local LastTap = 0
        table.insert(Slider.Connections, Bar.InputBegan:Connect(function(Input: InputObject)
            local ValidInput = IsClickInput(Input) or Input.UserInputType == Enum.UserInputType.MouseButton2
            if not ValidInput or Slider.Disabled then
                return
            end

            if Info.AllowRightClickInput then
                local IsRightClick = Input.UserInputType == Enum.UserInputType.MouseButton2
                local IsDoubleTap = false

                if Library.IsMobile and Input.UserInputType == Enum.UserInputType.Touch then
                    if tick() - LastTap < 0.3 then
                        IsDoubleTap = true
                    end

                    LastTap = tick()
                end

                if IsRightClick or IsDoubleTap then
                    InputTextBox.Text = tostring(Slider.Value)
                    InputTextBox.Visible = true
                    Chip.Visible = false

                    task.spawn(InputTextBox.CaptureFocus, InputTextBox)
                    return
                end
            end

            if not IsClickInput(Input) then
                return
            end

            if Library.ActiveTab then
                for _, Side in Library.ActiveTab.Sides do
                    Side.ScrollingEnabled = false
                end
            end

            if Library.ActiveLoading and Library.ActiveLoading.Sidebar then
                Library.ActiveLoading.Sidebar.Container.ScrollingEnabled = false
            end

            while IsDragInput(Input) and not Slider.Destroyed do
                local Location = Mouse.X
                local Scale = math.clamp((Location - Bar.AbsolutePosition.X) / Bar.AbsoluteSize.X, 0, 1)

                local OldValue = Slider.Value
                Slider.Value = Round(Slider.Min + ((Slider.Max - Slider.Min) * Scale), Slider.Rounding)

                if Slider.Value ~= OldValue then
                    Slider:Display()
                    Slider:RunChanged()
                end

                RunService.RenderStepped:Wait()
            end

            if Library.ActiveTab then
                for _, Side in Library.ActiveTab.Sides do
                    Side.ScrollingEnabled = true
                end
            end

            if Library.ActiveLoading and Library.ActiveLoading.Sidebar then
                Library.ActiveLoading.Sidebar.Container.ScrollingEnabled = true
            end
        end))

        if typeof(Slider.Tooltip) == "string" or typeof(Slider.DisabledTooltip) == "string" then
            Slider.TooltipTable = Library:AddTooltip(Slider.Tooltip, Slider.DisabledTooltip, Bar)
            Slider.TooltipTable.Disabled = Slider.Disabled
        end

        Slider:UpdateColors()
        Slider:Display()
        QueueResize(Groupbox)

        Slider.Holder = Holder
        table.insert(Groupbox.Elements, Slider)

        Slider.Default = Slider.Value

        Options[Idx] = Slider

        function Slider:Destroy()
            Slider.Destroyed = true

            if Slider.Connections then
                for _, Connection in Slider.Connections do
                    Connection:Disconnect()
                end
            end

            if Slider.TooltipTable then
                Slider.TooltipTable:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Slider)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Slider
    end

    function Funcs:AddDropdown(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Dropdown)

        local Groupbox = self
        local Container = Groupbox.Container

        if Info.SpecialType == "Player" then
            Info.Values = GetPlayers(Info.ExcludeLocalPlayer)
            Info.AllowNull = true
        elseif Info.SpecialType == "Team" then
            Info.Values = GetTeams()
            Info.AllowNull = true
        end

        local Dropdown = {
            Connections = {},
            Destroyed = false,

            Text = typeof(Info.Text) == "string" and Info.Text or nil,

            Value = Info.Multi and {} or nil,
            Values = Info.Values,
            DisabledValues = Info.DisabledValues,
            ValueImages = Info.ValueImages,
            FormatValue = Info.FormatValue,
            FormatDisplayValue = Info.FormatDisplayValue,
            FormatListValue = Info.FormatListValue,

            Multi = Info.Multi,
            DragSelect = Info.Multi and not Library.IsMobile and Info.DragSelect == true,
            KeepDisabledValuePosition = Info.KeepDisabledValuePosition == true,

            SpecialType = Info.SpecialType,
            ExcludeLocalPlayer = Info.ExcludeLocalPlayer,
            EnablePlayerImages = Info.EnablePlayerImages,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Addons = {},

            Holder = nil,
            Label = nil,
            Container = nil,

            Type = "Dropdown",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Dropdown.Text and 39 or 21),
            Visible = Dropdown.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            Text = Dropdown.Text,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = not not Info.Text,
            ZIndex = 3,
            Parent = Holder,
        })

        local DisplayContainer = New("TextButton", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 21),
            Text = "",
            TextTransparency = 1,
            ZIndex = 2,
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 4),
            Parent = DisplayContainer,
        })

        local DisplayStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = DisplayContainer,
        })

        local DropdownCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = DisplayContainer,
        }); table.insert(Library.SpecificCorners, DropdownCorner)

        local DisplayImage = Library:CreateIcon(nil, {
            Position = UDim2.fromOffset(-4, 3),
            Size = UDim2.fromOffset(16, 16),
            ImageTransparency = 1,
            ZIndex = 2,
            Parent = DisplayContainer,
        })

        local DisplayButton = New("TextButton", {
            Active = not Dropdown.Disabled,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 21),
            Text = "---",
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 2,
            Parent = DisplayContainer,
        })

        local ArrowImage = Library:CreateIcon(ArrowIcon, {
            AnchorPoint = Vector2.new(1, 0.5),
            ImageColor3 = "FontColor",
            ImageTransparency = 0.5,
            Position = UDim2.fromScale(1, 0.5),
            Size = UDim2.fromOffset(16, 16),
            Parent = DisplayContainer,
        })

        local SearchBox
        if Info.Searchable then
            SearchBox = New("TextBox", {
                BackgroundTransparency = 1,
                PlaceholderText = "Search...",
                Position = UDim2.fromOffset(-8, 0),
                Size = UDim2.new(1, -12, 1, 0),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = false,
                Parent = DisplayButton,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                Parent = SearchBox,
            })

            table.insert(Dropdown.Connections, SearchBox.Focused:Connect(function()
                Library.Registry[DisplayStroke].Color = "AccentColor"
                TweenService:Create(DisplayStroke, Library.TweenInfo, {
                    Color = Library.Scheme.AccentColor,
                }):Play()
            end))

            table.insert(Dropdown.Connections, SearchBox.FocusLost:Connect(function()
                Library.Registry[DisplayStroke].Color = "OutlineColor"
                TweenService:Create(DisplayStroke, Library.TweenInfo, {
                    Color = Library.Scheme.OutlineColor,
                }):Play()
            end))
        end

        local GetValueImage = function(Value, RawValue)
            if not Value then
                return nil
            end

            local ValueImage = nil
            if Dropdown.SpecialType == "Player" and Dropdown.EnablePlayerImages == true then
                local PlayerValue = Value
                if typeof(PlayerValue) ~= "Instance" and RawValue ~= nil then
                    PlayerValue = RawValue
                end

                if typeof(PlayerValue) == "Instance" and PlayerValue:IsA("Player") then
                    ValueImage = { Url = string.format("rbxthumb://type=AvatarHeadShot&id=%s&w=48&h=48", tostring(PlayerValue.UserId)) }
                end
            end

            if Dropdown.ValueImages then
                local IconRef = Dropdown.ValueImages[Value]
                if IconRef == nil and RawValue ~= nil then
                    IconRef = Dropdown.ValueImages[RawValue]
                end

                if IconRef then
                    ValueImage = Library:GetCustomIcon(IconRef)
                end
            end

            return ValueImage
        end

        local MenuTable
        MenuTable = Library:AddContextMenu(
            DisplayContainer,
            function()
                return UDim2.fromOffset((DisplayContainer.AbsoluteSize.X / Library.DPIScale), 0)
            end,
            function()
                return { 0.5, DisplayContainer.AbsoluteSize.Y + 1.5 }
            end,
            2,
            function(Active: boolean)
                DisplayButton.TextTransparency = (Active and SearchBox) and 1 or 0

                SetIconProperties(ArrowImage, { ImageTransparency = Active and 0 or 0.5, Rotation = Active and 180 or 0 })

                if SearchBox then
                    SearchBox.Text = ""
                    SearchBox.Visible = Active
                end

                local Half = UDim.new(0, Library.CornerRadius / 2)
                local Zero = UDim.new(0, 0)

                DropdownCorner.TopLeftRadius = Half
                DropdownCorner.TopRightRadius = Half
                DropdownCorner.BottomRightRadius = Active and Zero or Half
                DropdownCorner.BottomLeftRadius = Active and Zero or Half

                local MenuCorner = MenuTable and MenuTable.Corner
                if MenuCorner then
                    MenuCorner.TopLeftRadius = Zero
                    MenuCorner.TopRightRadius = Zero
                    MenuCorner.BottomRightRadius = Half
                    MenuCorner.BottomLeftRadius = Half
                end
            end,
            false,
            "bottom",
            "Dropdown"
        )
        Dropdown.Menu = MenuTable

        local ItemHeight = 21
        local PoolSize = math.max(1, Info.MaxVisibleDropdownItems + 2)
        local Pool = {}
        local FilteredEntries = {}
        local TextWidths = {}

        local function GetListWidth()
            local Width = DisplayContainer.AbsoluteSize.X / Library.DPIScale
            if not Info.AutoWidth then
                return Width
            end

            for _, Entry in FilteredEntries do
                local TextWidth = TextWidths[Entry.FormattedValue]
                if not TextWidth then
                    TextWidth = Library:GetTextBounds(Entry.FormattedValue, Library.Scheme.Font, 14)
                    TextWidths[Entry.FormattedValue] = TextWidth
                end

                local Extra = 16
                if Entry.ValueImage then
                    Extra += 18
                end

                if Entry.IsDivider and Entry.Title then
                    Extra += 40
                end

                Width = math.max(Width, TextWidth + Extra)
            end

            return math.ceil(Width)
        end

        function Dropdown:RecalculateListSize(Count)
            local ItemCount = Count or #FilteredEntries
            local Y = math.clamp(ItemCount * ItemHeight, 0, Info.MaxVisibleDropdownItems * ItemHeight)

            MenuTable.Menu.CanvasSize = UDim2.fromOffset(0, ItemCount * ItemHeight)

            MenuTable:SetSize(function()
                return UDim2.fromOffset(GetListWidth(), Y)
            end)
        end

        function Dropdown:UpdateColors()
            if Library.Unloaded then
                return
            end

            Label.TextTransparency = Dropdown.Disabled and 0.8 or 0
            DisplayButton.TextTransparency = Dropdown.Disabled and 0.8 or 0
            SetIconProperties(DisplayImage, { ImageTransparency = Dropdown.Disabled and 0.8 or 0 })
            SetIconProperties(ArrowImage, { ImageTransparency = Dropdown.Disabled and 0.8 or MenuTable.Active and 0 or 0.5 })
        end

        function Dropdown:Display()
            if Library.Unloaded then
                return
            end

            local Str = ""
            local ValueImage = nil
            local IsDictionary = not IsSequentialArray(Dropdown.Values)
            local FormatDisplayValue = Dropdown.FormatDisplayValue or Dropdown.FormatValue

            if Info.Multi then
                for Key, RawValue in Dropdown.Values do
                    local Value = IsDictionary and Key or RawValue

                    if not IsDropdownDivider(RawValue) and Dropdown.Value[Value] then
                        if not ValueImage then
                            ValueImage = GetValueImage(Value, RawValue)
                        end

                        Str = Str
                            .. (FormatDisplayValue and tostring(FormatDisplayValue(RawValue)) or tostring(RawValue))
                            .. ", "
                    end
                end

                Str = Str:sub(1, #Str - 2)
            else
                local DisplayValue = Dropdown.Value
                if IsDictionary and Dropdown.Value ~= nil then
                    DisplayValue = Dropdown.Values[Dropdown.Value]
                end

                ValueImage = GetValueImage(Dropdown.Value, DisplayValue)
                Str = DisplayValue and tostring(DisplayValue) or ""

                if Str ~= "" and FormatDisplayValue then
                    Str = tostring(FormatDisplayValue(Str))
                end
            end

            local PlainStr = Str:gsub("<[^>]*>", "")
            if utf8.len(PlainStr) and utf8.len(PlainStr) > 25 then
                Str = PlainStr:sub(1, utf8.offset(PlainStr, 23) - 1) .. "..."
            end

            DisplayButton.Text = (Str == "" and "---" or Str)

            DisplayImage = Library:ApplyIcon(DisplayImage, ValueImage)
            SetIconProperties(DisplayImage, { ImageTransparency = if ValueImage then 0 else 1 })

            DisplayButton.Size = ValueImage and UDim2.new(1, -8, 0, 21) or UDim2.new(1, 0, 0, 21)
            DisplayButton.Position = ValueImage and UDim2.fromOffset(14, 0) or UDim2.fromOffset(0, 0)
        end

        function Dropdown:OnChanged(Func)
            Dropdown.Changed = Func
        end

        function Dropdown:GetActiveValues(ReturnCount)
            local Table = {}

            if Info.Multi then
                for Value, _ in Dropdown.Value do
                    table.insert(Table, Value)
                end
            else
                if Dropdown.Value then
                    table.insert(Table, Dropdown.Value)
                end
            end

            return ReturnCount == true and GetTableSize(Table) or Table
        end

        local DragSelecting = false
        local DragStartIndex = nil
        local DragPrevMin = nil
        local DragPrevMax = nil
        local DragLastIndex = nil
        local DragInitialValues = {}
        local DragInputEndedConn = nil
        local DragInputChangedConn = nil

        local function RecomputeFilteredEntries()
            local Values = Dropdown.Values
            local DisabledValues = Dropdown.DisabledValues
            local IsDictionary = not IsSequentialArray(Values)
            local FormatListValue = Dropdown.FormatListValue or Dropdown.FormatValue

            --// Fuzzy-match dropdown values the same way the sidebar search
            --// does, so e.g. "clr" can find "Clear Inventory" in a list \\--
            local SearchQuery = SearchBox and NormalizeSearch(LowerText(SearchBox.Text)) or ""
            local IsSearching = SearchQuery ~= ""

            local Keys = {}
            for Key in Values do
                table.insert(Keys, Key)
            end

            if not IsDictionary then
                table.sort(Keys)
            end

            local Groups = { { Items = {} } }
            local Count = 0

            for _, Key in Keys do
                local RawValue = Values[Key]

                if IsDropdownDivider(RawValue) then
                    if not IsDictionary then
                        local Title = RawValue.Title and tostring(RawValue.Title) or nil

                        table.insert(Groups, {
                            Divider = {
                                IsDivider = true,
                                Title = Title,
                                FormattedValue = Title or "",
                            },
                            Items = {},
                        })
                    end

                    continue
                end

                local Value = IsDictionary and Key or RawValue
                local FormattedValue = tostring(FormatListValue and FormatListValue(RawValue) or RawValue)

                local MatchScore = 0
                if IsSearching then
                    local Matched, Score = FuzzyScore(LowerText((FormattedValue:gsub("<[^>]*>", ""))), SearchQuery)
                    if not Matched then
                        continue
                    end
                    MatchScore = Score
                end

                local IsDisabled = table.find(DisabledValues, Value) ~= nil
                    or (RawValue ~= nil and RawValue ~= Value and table.find(DisabledValues, RawValue) ~= nil)

                local Entry = {
                    Value = Value,
                    RawValue = RawValue,
                    FormattedValue = FormattedValue,
                    IsDisabled = IsDisabled,
                    ValueImage = GetValueImage(Value, RawValue),
                    MatchScore = MatchScore,
                    Order = Count + 1,
                }

                Count += 1
                table.insert(Groups[#Groups].Items, Entry)
            end

            table.clear(FilteredEntries)

            for _, Group in Groups do
                local Items = Group.Items
                if IsSearching then
                    if #Items == 0 then
                        continue
                    end

                    --// Best matches first; ties fall back to original order \\--
                    table.sort(Items, function(A, B)
                        if A.MatchScore ~= B.MatchScore then
                            return A.MatchScore > B.MatchScore
                        end
                        return A.Order < B.Order
                    end)
                end

                if Group.Divider then
                    table.insert(FilteredEntries, Group.Divider)
                end

                if Dropdown.KeepDisabledValuePosition then
                    for _, Entry in Items do
                        table.insert(FilteredEntries, Entry)
                    end

                    continue
                end

                for _, Entry in Items do
                    if not Entry.IsDisabled then
                        table.insert(FilteredEntries, Entry)
                    end
                end

                for _, Entry in Items do
                    if Entry.IsDisabled then
                        table.insert(FilteredEntries, Entry)
                    end
                end
            end
        end

        local function GetFirstVisibleIndex()
            local Total = #FilteredEntries
            if Total <= PoolSize then
                return 1
            end

            local MaxFirst = Total - PoolSize + 1
            local ScrollY = MenuTable.Menu.CanvasPosition.Y / Library.DPIScale
            local Index = math.floor(ScrollY / ItemHeight) + 1
            return math.clamp(Index, 1, MaxFirst)
        end

        function Dropdown:RefreshPool()
            local Total = #FilteredEntries
            local First = GetFirstVisibleIndex()

            for SlotIndex, Row in Pool do
                local DataIndex = First + SlotIndex - 1
                local Entry = FilteredEntries[DataIndex]

                Row.Entry = Entry
                Row.Index = Entry and DataIndex or nil

                if not Entry then
                    Row.Container.Visible = false
                    continue
                end

                Row.Container.Visible = true
                Row.Container.Position = UDim2.fromOffset(0, (DataIndex - 1) * ItemHeight)

                local IsLast = DataIndex == Total
                Row.Corner.BottomRightRadius = IsLast and UDim.new(0, Library.CornerRadius / 2) or UDim.new(0, 0)
                Row.Corner.BottomLeftRadius = IsLast and UDim.new(0, Library.CornerRadius / 2) or UDim.new(0, 0)

                Row.Button.Text = Entry.FormattedValue
                Row.Button.TextXAlignment = Entry.IsDivider and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
                Row.LeftLine.Visible = Entry.IsDivider == true
                Row.RightLine.Visible = Entry.IsDivider == true and Entry.Title ~= nil

                if Entry.IsDivider then
                    Row.Image.Visible = false
                    Row.Button.Size = UDim2.new(1, 0, 0, ItemHeight - 1)
                    Row.Button.Position = UDim2.fromOffset(0, 0)

                    if Entry.Title then
                        local TitleWidth = Library:GetTextBounds(Entry.Title, Library.Scheme.Font, 14)
                        local HalfWidth = TitleWidth // 2 + 10

                        Row.LeftLine.Size = UDim2.new(0.5, -7 - HalfWidth, 0, 2)
                        Row.RightLine.Size = UDim2.new(0.5, -7 - HalfWidth, 0, 2)
                    else
                        Row.LeftLine.Size = UDim2.new(1, -14, 0, 2)
                    end

                    Row:UpdateButton()
                    continue
                end

                if Entry.ValueImage then
                    Row.Image = Library:ApplyIcon(Row.Image, Entry.ValueImage)
                    Row.Image.Visible = true
                    Row.Button.Size = UDim2.new(1, -18, 0, ItemHeight)
                    Row.Button.Position = UDim2.fromOffset(18, 0)
                else
                    Row.Image.Visible = false
                    Row.Button.Size = UDim2.new(1, 0, 0, ItemHeight)
                    Row.Button.Position = UDim2.fromOffset(0, 0)
                end

                Row:UpdateButton()
            end
        end

        function Dropdown:RunChanged()
            if Dropdown.Disabled then
                return
            end

            Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
            Library:SafeCallback(Dropdown.Changed, Dropdown.Value)
        end

        local function StopDragSelect()
            DragSelecting = false
            DragStartIndex = nil
            DragPrevMin = nil
            DragPrevMax = nil
            DragLastIndex = nil
            table.clear(DragInitialValues)

            if DragInputEndedConn then
                DragInputEndedConn:Disconnect()
                DragInputEndedConn = nil
            end

            if DragInputChangedConn then
                DragInputChangedConn:Disconnect()
                DragInputChangedConn = nil
            end
        end

        local DragActiveCount = 0

        local function ApplyDragIndex(Index, InRange)
            local Entry = FilteredEntries[Index]
            if not Entry or Entry.IsDisabled or Entry.IsDivider then
                return
            end

            local Try = DragInitialValues[Entry.Value]
            if InRange then
                Try = not Try
            end

            local WantActive = Try and true or false
            local IsActive = Dropdown.Value[Entry.Value] and true or false
            if WantActive == IsActive then
                return
            end

            if not WantActive and DragActiveCount == 1 and not Info.AllowNull then
                return
            end

            Dropdown.Value[Entry.Value] = WantActive and true or nil
            DragActiveCount += WantActive and 1 or -1
        end

        local function ApplyDragRange(From, To, InRange)
            for Index = From, To do
                ApplyDragIndex(Index, InRange)
            end
        end

        local function UpdateDrag(CurrentIndex)
            if CurrentIndex == nil or CurrentIndex == DragLastIndex then
                return
            end

            DragLastIndex = CurrentIndex

            local Min = math.min(DragStartIndex, CurrentIndex)
            local Max = math.max(DragStartIndex, CurrentIndex)
            DragActiveCount = Dropdown:GetActiveValues(true)

            if DragPrevMin == nil then
                ApplyDragRange(Min, Max, true)
            else
                if DragPrevMin < Min then
                    ApplyDragRange(DragPrevMin, Min - 1, false)
                end
                if DragPrevMax > Max then
                    ApplyDragRange(Max + 1, DragPrevMax, false)
                end
                if Min < DragPrevMin then
                    ApplyDragRange(Min, DragPrevMin - 1, true)
                end
                if Max > DragPrevMax then
                    ApplyDragRange(DragPrevMax + 1, Max, true)
                end
            end

            DragPrevMin = Min
            DragPrevMax = Max

            for _, OtherRow in Pool do
                OtherRow:UpdateButton()
            end
        end

        local function CreatePoolRow()
            local Row = {
                Entry = nil,
                Index = nil
            }

            local Container = New("Frame", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, ItemHeight),
                Visible = false,
                Parent = MenuTable.Menu,
            })

            local Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, 0),
                BottomRightRadius = UDim.new(0, 0),
                BottomLeftRadius = UDim.new(0, 0),
                Parent = Container,
            }); table.insert(Library.SpecificCorners, Corner)

            local Image = Library:CreateIcon(nil, {
                ImageTransparency = 0.5,
                Size = UDim2.fromOffset(16, 16),
                Position = UDim2.fromOffset(4, 3),
                Visible = false,
                Parent = Container,
            })

            local Button = New("TextButton", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, ItemHeight),
                RichText = true,
                Text = "",
                TextSize = 14,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Container,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 7),
                PaddingRight = UDim.new(0, 7),
                Parent = Button,
            })

            local LeftLine = New("Frame", {
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.fromOffset(7, (ItemHeight - 1) / 2 - 1),
                Visible = false,
                Parent = Container,
            })

            local RightLine = New("Frame", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.new(1, -7, 0, (ItemHeight - 1) / 2 - 1),
                Visible = false,
                Parent = Container,
            })

            Row.Container = Container
            Row.Corner = Corner
            Row.Image = Image
            Row.Button = Button
            Row.LeftLine = LeftLine
            Row.RightLine = RightLine

            function Row:UpdateButton()
                local Entry = Row.Entry
                if not Entry then
                    return
                end

                if Entry.IsDivider then
                    Row.Selected = false
                    Container.BackgroundTransparency = 1
                    Button.TextTransparency = 0.5
                    return
                end

                local Selected
                if Info.Multi then
                    Selected = Dropdown.Value[Entry.Value]
                else
                    Selected = Dropdown.Value == Entry.Value
                end

                Row.Selected = Selected and true or false

                Container.BackgroundTransparency = Selected and 0 or 1
                Button.TextTransparency = Entry.IsDisabled and 0.8 or Selected and 0 or 0.5

                if Entry.ValueImage then
                    SetIconProperties(Row.Image, { ImageTransparency = Entry.IsDisabled and 0.8 or Selected and 0 or 0.5 })
                end
            end

            table.insert(Dropdown.Connections, Button.MouseButton1Click:Connect(function()
                local Entry = Row.Entry
                if not Entry or Entry.IsDisabled or Entry.IsDivider or DragSelecting then
                    return
                end

                local Selected
                if Info.Multi then
                    Selected = Dropdown.Value[Entry.Value]
                else
                    Selected = Dropdown.Value == Entry.Value
                end

                local Try = not Selected
                if not (Dropdown:GetActiveValues(true) == 1 and not Try and not Info.AllowNull) then
                    Selected = Try
                    if Info.Multi then
                        Dropdown.Value[Entry.Value] = Selected and true or nil
                    else
                        Dropdown.Value = Selected and Entry.Value or nil
                    end

                    for _, OtherRow in Pool do
                        OtherRow:UpdateButton()
                    end
                end

                Row:UpdateButton()
                Dropdown:Display()

                Library:UpdateDependencyBoxes()
                Dropdown:RunChanged()
            end))

            table.insert(Dropdown.Connections, Button.MouseEnter:Connect(function()
                local Entry = Row.Entry
                if not Entry or Entry.IsDisabled or Entry.IsDivider then
                    return
                end

                if Row.Selected then
                    return
                end

                TweenService:Create(Container, Library.TweenInfo, {
                    BackgroundTransparency = 0.85,
                }):Play()
                TweenService:Create(Button, Library.TweenInfo, {
                    TextTransparency = 0.25,
                }):Play()

                TweenIcon(Row.Image, { ImageTransparency = 0.25 })
            end))

            table.insert(Dropdown.Connections, Button.MouseLeave:Connect(function()
                local Entry = Row.Entry
                if not Entry or Entry.IsDisabled or Entry.IsDivider then
                    return
                end

                if Row.Selected then
                    return
                end

                TweenService:Create(Container, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                }):Play()
                TweenService:Create(Button, Library.TweenInfo, {
                    TextTransparency = 0.5,
                }):Play()

                TweenIcon(Row.Image, { ImageTransparency = 0.5 })
            end))

            table.insert(Dropdown.Connections, Button.InputBegan:Connect(function(StartInput)
                if not (Info.Multi and Dropdown.DragSelect and not Library.IsMobile) then
                    return
                end

                local Entry = Row.Entry
                if not Entry or Entry.IsDisabled or Entry.IsDivider then
                    return
                end

                if not IsMouseInput(StartInput) then
                    return
                end

                DragSelecting = true
                DragStartIndex = Row.Index
                table.clear(DragInitialValues)

                for _, FilteredEntry in FilteredEntries do
                    if FilteredEntry.IsDivider then continue end
                    DragInitialValues[FilteredEntry.Value] = Dropdown.Value[FilteredEntry.Value]
                end

                UpdateDrag(Row.Index)

                if DragInputEndedConn then DragInputEndedConn:Disconnect() end
                if DragInputChangedConn then DragInputChangedConn:Disconnect() end

                DragInputChangedConn = Library:GiveSignal(UserInputService.InputChanged:Connect(function(ChangeInput)
                    if not IsMovementInput(ChangeInput) and ChangeInput ~= StartInput then
                        return
                    end

                    local Pos = ChangeInput.Position
                    for _, OtherRow in Pool do
                        if OtherRow.Entry and Library:MouseIsOverFrame(OtherRow.Button, Pos) then
                            UpdateDrag(OtherRow.Index)
                            break
                        end
                    end
                end))

                DragInputEndedConn = Library:GiveSignal(UserInputService.InputEnded:Connect(function(EndInput)
                    if EndInput ~= StartInput and not (IsMouseInput(EndInput) and EndInput.UserInputType == StartInput.UserInputType) then
                        return
                    end

                    Dropdown:Display()
                    Library:UpdateDependencyBoxes()
                    Dropdown:RunChanged()

                    StopDragSelect()
                end))

                table.insert(Dropdown.Connections, DragInputEndedConn)
                table.insert(Dropdown.Connections, DragInputChangedConn)
            end))

            return Row
        end

        function Dropdown:BuildDropdownList()
            StopDragSelect()

            RecomputeFilteredEntries()

            if MenuTable.Menu.CanvasPosition ~= Vector2.zero then
                MenuTable.Menu.CanvasPosition = Vector2.zero
            end

            Dropdown:RefreshPool()
            Dropdown:RecalculateListSize(#FilteredEntries)
        end

        local EnsurePool = function()
            if #Pool > 0 then
                return
            end

            for _ = 1, PoolSize do
                table.insert(Pool, CreatePoolRow())
            end

            Dropdown:RefreshPool()
        end

        table.insert(Dropdown.Connections, MenuTable.Menu:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
            Dropdown:RefreshPool()
        end))

        local function ValueExists(Val)
            if IsDropdownDivider(Val) then
                return false
            end

            if IsSequentialArray(Dropdown.Values) then
                for _, Existing in Dropdown.Values do
                    if Existing == Val then
                        return true
                    end
                end

                return false
            end

            return Dropdown.Values[Val] ~= nil
        end

        function Dropdown:SetValue(Value)
            if Info.Multi then
                if typeof(Value) == "string" then
                    Value = if Value == "" then {} else { [Value] = true }
                end

                local Table = {}

                for Val, Active in Value or {} do
                    if typeof(Active) ~= "boolean" then
                        Table[Active] = true
                    elseif Active and ValueExists(Val) then
                        Table[Val] = true
                    end
                end

                Dropdown.Value = Table
            else
                if ValueExists(Value) then
                    Dropdown.Value = Value
                elseif not Value then
                    Dropdown.Value = nil
                end
            end

            Dropdown:Display()
            for _, Row in Pool do
                Row:UpdateButton()
            end

            if not Dropdown.Disabled then
                Library:UpdateDependencyBoxes()
            end

            Dropdown:RunChanged()
        end

        function Dropdown:SetValues(Values)
            Dropdown.Values = Values

            local Changed = false
            if Info.Multi then
                for Val in Dropdown.Value do
                    if not ValueExists(Val) then
                        Dropdown.Value[Val] = nil
                        Changed = true
                    end
                end

            elseif Dropdown.Value ~= nil and not ValueExists(Dropdown.Value) then
                Dropdown.Value = nil
                Changed = true
            end

            Dropdown:BuildDropdownList()
            Dropdown:Display()

            if Changed and not Dropdown.Disabled then
                Library:UpdateDependencyBoxes()
            end

            if Changed then
                Dropdown:RunChanged()
            end
        end

        function Dropdown:AddValues(Values)
            if typeof(Values) ~= "table" and typeof(Values) ~= "string" then
                return
            end

            local IsDictionary = not IsSequentialArray(Dropdown.Values)
            if IsDictionary then
                if typeof(Values) == "string" then
                    Dropdown.Values[Values] = Values

                elseif IsSequentialArray(Values) then
                    for _, Val in Values do
                        Dropdown.Values[Val] = Val
                    end

                else
                    for Key, Val in Values do
                        Dropdown.Values[Key] = Val
                    end
                end
            else
                if typeof(Values) == "table" then
                    for _, Val in Values do
                        table.insert(Dropdown.Values, Val)
                    end
                else
                    table.insert(Dropdown.Values, Values)
                end
            end

            Dropdown:BuildDropdownList()
        end

        function Dropdown:SetDisabledValues(DisabledValues)
            Dropdown.DisabledValues = DisabledValues
            Dropdown:BuildDropdownList()
        end

        function Dropdown:AddDisabledValues(DisabledValues)
            if typeof(DisabledValues) == "table" then
                for _, val in DisabledValues do
                    table.insert(Dropdown.DisabledValues, val)
                end
            elseif typeof(DisabledValues) == "string" then
                table.insert(Dropdown.DisabledValues, DisabledValues)
            else
                return
            end

            Dropdown:BuildDropdownList()
        end

        function Dropdown:SetValueImages(ValueImages)
            if typeof(ValueImages) ~= "table" then
                return
            end

            Dropdown.ValueImages = ValueImages
            Dropdown:BuildDropdownList()
        end

        function Dropdown:AddValueImages(ValueImages)
            if typeof(ValueImages) ~= "table" then
                return
            end

            for key, val in ValueImages do
                Dropdown.ValueImages[key] = val
            end

            Dropdown:BuildDropdownList()
        end

        function Dropdown:SetDisabled(Disabled: boolean)
            Dropdown.Disabled = Disabled

            if Dropdown.TooltipTable then
                Dropdown.TooltipTable.Disabled = Dropdown.Disabled
            end

            MenuTable:Close()
            DisplayButton.Active = not Dropdown.Disabled
            Dropdown:UpdateColors()
            Library:UpdateAddons(Dropdown)

            Library:UpdateDependencyBoxes()
        end

        function Dropdown:SetVisible(Visible: boolean)
            Dropdown.Visible = Visible

            Holder.Visible = Dropdown.Visible
            QueueResize(Groupbox)
        end

        function Dropdown:SetText(Text: string)
            Dropdown.Text = Text
            Holder.Size = UDim2.new(1, 0, 0, Text and 39 or 21)

            Label.Text = Text and Text or ""
            Label.Visible = not not Text
        end

        function Dropdown:SetDragSelect(Value: boolean)
            if not Info.Multi or Library.IsMobile then
                Value = false
            end

            Dropdown.DragSelect = Value == true
            Dropdown:BuildDropdownList()
        end

        local ToggleDropdown = function()
            if Dropdown.Disabled then
                return
            end

            EnsurePool()
            MenuTable:Toggle()
        end

        table.insert(Dropdown.Connections, DisplayContainer.MouseButton1Click:Connect(ToggleDropdown))
        table.insert(Dropdown.Connections, DisplayButton.MouseButton1Click:Connect(ToggleDropdown))

        if SearchBox then
            table.insert(Dropdown.Connections, SearchBox:GetPropertyChangedSignal("Text"):Connect(Dropdown.BuildDropdownList))
        end

        local Defaults = (function()
            local Resolved = {}
            local Default = Info.Default
            if Default == nil then
                return Resolved
            end

            local IsDictionary = not IsSequentialArray(Dropdown.Values)
            local function ResolveOne(Candidate)
                if IsDictionary then
                    return Dropdown.Values[Candidate] ~= nil and Candidate or nil
                end

                for _, Existing in Dropdown.Values do
                    if Existing == Candidate then
                        return Existing
                    end
                end

                return nil
            end

            local DefaultType = typeof(Default)
            if DefaultType == "string" then
                local Value = ResolveOne(Default)
                if Value ~= nil then
                    table.insert(Resolved, Value)
                end

            elseif DefaultType == "table" then
                for _, Candidate in Default do
                    local Value = ResolveOne(Candidate)
                    if Value ~= nil then
                        table.insert(Resolved, Value)
                    end
                end

            elseif Dropdown.Values[Default] ~= nil and not IsDropdownDivider(Dropdown.Values[Default]) then
                table.insert(Resolved, IsDictionary and Default or Dropdown.Values[Default])
            end

            return Resolved
        end)()

        for _, SelectValue in Defaults do
            if Info.Multi then
                Dropdown.Value[SelectValue] = true
            else
                Dropdown.Value = SelectValue
                break
            end
        end

        if typeof(Dropdown.Tooltip) == "string" or typeof(Dropdown.DisabledTooltip) == "string" then
            Dropdown.TooltipTable = Library:AddTooltip(Dropdown.Tooltip, Dropdown.DisabledTooltip, DisplayContainer)
            Dropdown.TooltipTable.Disabled = Dropdown.Disabled
        end

        Dropdown:UpdateColors()
        Dropdown:Display()
        Dropdown:BuildDropdownList()
        QueueResize(Groupbox)

        Dropdown.Holder = Holder
        Dropdown.Label = Label
        Dropdown.Container = DisplayContainer

        Dropdown.AddSettings = BaseAddons.__index.AddSettings
        table.insert(Groupbox.Elements, Dropdown)

        Dropdown.Default = Defaults
        Dropdown.DefaultValues = Dropdown.Values

        Options[Idx] = Dropdown

        function Dropdown:Destroy()
            Dropdown.Destroyed = true

            StopDragSelect()

            if Dropdown.Connections then
                for _, Connection in Dropdown.Connections do
                    Connection:Disconnect()
                end
            end

            if Dropdown.Addons then
                for Index = #Dropdown.Addons, 1, -1 do
                    local Addon = table.remove(Dropdown.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            if Dropdown.TooltipTable then
                Dropdown.TooltipTable:Destroy()
            end

            if MenuTable then
                MenuTable:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Dropdown)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Dropdown
    end

    function Funcs:AddViewport(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Viewport)

        local Groupbox = self
        local Container = Groupbox.Container

        local Dragging, Pinching = false, false
        local LastMousePos, LastPinchDist = nil, 0

        local ViewportObject = Info.Object
        if Info.Clone and typeof(Info.Object) == "Instance" then
            if Info.Object.Archivable then
                ViewportObject = ViewportObject:Clone()
            else
                Info.Object.Archivable = true
                ViewportObject = ViewportObject:Clone()
                Info.Object.Archivable = false
            end
        end

        local Viewport = {
            Connections = {},
            Destroyed = false,

            Object = ViewportObject :: PVInstance,
            Camera = if not Info.Camera then Instance.new("Camera") else Info.Camera,
            Interactive = Info.Interactive,
            AutoFocus = Info.AutoFocus,
            Visible = Info.Visible,
            Type = "Viewport",
        }

        assert(
            typeof(Viewport.Object) == "Instance" and (Viewport.Object:IsA("BasePart") or Viewport.Object:IsA("Model")),
            "Instance must be a BasePart or Model."
        )

        assert(
            typeof(Viewport.Camera) == "Instance" and Viewport.Camera:IsA("Camera"),
            "Camera must be a valid Camera instance."
        )

        local function GetModelSize(model)
            if model:IsA("BasePart") then
                return model.Size
            end

            return select(2, model:GetBoundingBox())
        end

        local function FocusCamera()
            local ModelSize = GetModelSize(Viewport.Object)
            local MaxExtent = math.max(ModelSize.X, ModelSize.Y, ModelSize.Z)
            local CameraDistance = MaxExtent * 2
            local ModelPosition = (Viewport.Object :: PVInstance):GetPivot().Position

            Viewport.Camera.CFrame = CFrame.new(ModelPosition + Vector3.new(0, MaxExtent / 2, CameraDistance), ModelPosition)
        end

        local function GetPivotPosition()
            return (Viewport.Object :: PVInstance):GetPivot().Position
        end

        local function OrbitCamera(Yaw: number, Pitch: number)
            local Position = GetPivotPosition()
            local Camera = Viewport.Camera

            local RotationY = CFrame.fromAxisAngle(Vector3.new(0, 1, 0), Yaw)
            Camera.CFrame = CFrame.new(Position) * RotationY * CFrame.new(-Position) * Camera.CFrame

            local RotationX = CFrame.fromAxisAngle(Camera.CFrame.RightVector, Pitch)
            local PitchedCFrame = CFrame.new(Position) * RotationX * CFrame.new(-Position) * Camera.CFrame

            if PitchedCFrame.UpVector.Y > 0.1 then
                Camera.CFrame = PitchedCFrame
            end
        end

        local function ZoomCamera(Amount: number)
            Viewport.Camera.CFrame += Viewport.Camera.CFrame.LookVector * Amount
        end

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Viewport.Visible,
            Parent = Container,
        })

        local Box = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        local ViewportFrame = New("ViewportFrame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Parent = Box,
            CurrentCamera = Viewport.Camera,
            Active = Viewport.Interactive,
        })

        table.insert(Viewport.Connections, ViewportFrame.MouseEnter:Connect(function()
            if not Viewport.Interactive then
                return
            end

            for _, Side in Groupbox.Tab.Sides do
                Side.ScrollingEnabled = false
            end
        end))

        table.insert(Viewport.Connections, ViewportFrame.MouseLeave:Connect(function()
            if not Viewport.Interactive then
                return
            end

            for _, Side in Groupbox.Tab.Sides do
                Side.ScrollingEnabled = true
            end
        end))

        table.insert(Viewport.Connections, ViewportFrame.InputBegan:Connect(function(input)
            if not Viewport.Interactive then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseButton2 or (input.UserInputType == Enum.UserInputType.Touch and not Pinching) then
                Dragging = true
                LastMousePos = input.Position
            end
        end))

        table.insert(Viewport.Connections, UserInputService.InputEnded:Connect(function(input)
            if Library.Unloaded then
                return
            end

            if not Viewport.Interactive then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseButton2 or input.UserInputType == Enum.UserInputType.Touch then
                Dragging = false
            end
        end))

        table.insert(Viewport.Connections, UserInputService.InputChanged:Connect(function(input)
            if Library.Unloaded then
                return
            end

            if not Viewport.Interactive or not Dragging or Pinching then
                return
            end

            if
                input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch
            then
                local MouseDelta = input.Position - LastMousePos
                LastMousePos = input.Position

                OrbitCamera(-MouseDelta.X * 0.01, -MouseDelta.Y * 0.01)
            end
        end))

        table.insert(Viewport.Connections, ViewportFrame.InputChanged:Connect(function(input)
            if not Viewport.Interactive then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseWheel then
                ZoomCamera(input.Position.Z * 2)
            end
        end))

        table.insert(Viewport.Connections, UserInputService.TouchPinch:Connect(function(touchPositions, _, _, state)
            if Library.Unloaded then
                return
            end

            if not Viewport.Interactive or not Library:MouseIsOverFrame(ViewportFrame, touchPositions[1]) then
                return
            end

            if state == Enum.UserInputState.Begin then
                Pinching = true
                Dragging = false
                LastPinchDist = (touchPositions[1] - touchPositions[2]).Magnitude
            elseif state == Enum.UserInputState.Change then
                local currentDist = (touchPositions[1] - touchPositions[2]).Magnitude
                local delta = (currentDist - LastPinchDist) * 0.1
                LastPinchDist = currentDist
                ZoomCamera(delta)
            elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
                Pinching = false
            end
        end))

        ;(Viewport.Object :: PVInstance).Parent = ViewportFrame
        if Viewport.AutoFocus then
            FocusCamera()
        end

        function Viewport:SetObject(Object: Instance, Clone: boolean?)
            assert(Object, "Object cannot be nil.")

            if Clone then
                Object = Object:Clone()
            end

            if Viewport.Object then
                Viewport.Object:Destroy()
            end

            Viewport.Object = Object
            ;(Viewport.Object :: PVInstance).Parent = ViewportFrame

            QueueResize(Groupbox)
        end

        function Viewport:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Holder.Size = UDim2.new(1, 0, 0, Height)
            QueueResize(Groupbox)
        end

        function Viewport:Focus()
            if not Viewport.Object then
                return
            end

            FocusCamera()
        end

        function Viewport:SetCamera(Camera: Instance)
            assert(
                Camera and typeof(Camera) == "Instance" and Camera:IsA("Camera"),
                "Camera must be a valid Camera instance."
            )

            Viewport.Camera = Camera
            ViewportFrame.CurrentCamera = Camera
        end

        function Viewport:SetCameraCFrame(NewCFrame: CFrame)
            assert(typeof(NewCFrame) == "CFrame", "CFrame must be a valid CFrame.")

            Viewport.Camera.CFrame = NewCFrame
        end

        function Viewport:GetCameraCFrame(): CFrame
            return Viewport.Camera.CFrame
        end

        function Viewport:Rotate(Yaw: number, Pitch: number?)
            if not Viewport.Object then
                return
            end

            OrbitCamera(math.rad(Yaw or 0), math.rad(Pitch or 0))
        end

        function Viewport:Zoom(Amount: number)
            assert(typeof(Amount) == "number", "Amount must be a number.")

            ZoomCamera(Amount)
        end

        function Viewport:LookAt(Target: Vector3?)
            if not Target and not Viewport.Object then
                return
            end

            Viewport.Camera.CFrame = CFrame.lookAt(Viewport.Camera.CFrame.Position, Target or GetPivotPosition())
        end

        function Viewport:SetDistance(Distance: number)
            assert(typeof(Distance) == "number" and Distance > 0, "Distance must be greater than 0.")
            if not Viewport.Object then
                return
            end

            local Position = GetPivotPosition()
            local Offset = Viewport.Camera.CFrame.Position - Position
            local Direction = Offset.Magnitude > 0 and Offset.Unit or -Viewport.Camera.CFrame.LookVector

            Viewport.Camera.CFrame = CFrame.lookAt(Position + Direction * Distance, Position)
        end

        function Viewport:GetDistance(): number
            if not Viewport.Object then
                return 0
            end

            return (Viewport.Camera.CFrame.Position - GetPivotPosition()).Magnitude
        end

        function Viewport:SetFieldOfView(FieldOfView: number)
            assert(typeof(FieldOfView) == "number", "FieldOfView must be a number.")

            Viewport.Camera.FieldOfView = math.clamp(FieldOfView, 1, 120)
        end

        function Viewport:SetInteractive(Interactive: boolean)
            Viewport.Interactive = Interactive
            ViewportFrame.Active = Interactive
        end

        function Viewport:SetVisible(Visible: boolean)
            Viewport.Visible = Visible

            Holder.Visible = Viewport.Visible
            QueueResize(Groupbox)
        end

        QueueResize(Groupbox)

        Viewport.Holder = Holder
        table.insert(Groupbox.Elements, Viewport)

        Options[Idx] = Viewport

        function Viewport:Destroy()
            Viewport.Destroyed = true

            if Viewport.Connections then
                for _, Connection in Viewport.Connections do
                    Connection:Disconnect()
                end
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Viewport)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Viewport
    end

    function Funcs:AddImage(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Image)

        local Groupbox = self
        local Container = Groupbox.Container

        local Image = {
            Connections = {},
            Destroyed = false,

            Image = Info.Image,
            Color = Info.Color,
            RectOffset = Info.RectOffset,
            RectSize = Info.RectSize,
            Height = Info.Height,
            ScaleType = Info.ScaleType,
            Transparency = Info.Transparency,
            BackgroundTransparency = Info.BackgroundTransparency,

            Visible = Info.Visible,
            Type = "Image",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Image.Visible,
            Parent = Container,
        })

        local Box = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            BackgroundTransparency = Image.BackgroundTransparency,
            ClipsDescendants = true,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Box,
            })
        )
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Box,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        local Icon = Library:GetCustomIcon(Image.Image)
        assert(Icon, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

        local ImageLabel = New("ImageLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            ImageTransparency = Image.Transparency,
            ImageColor3 = Image.Color,
            ScaleType = Image.ScaleType,
            Parent = Box,
        })
        FillInstance(ImageContent(Icon), ImageLabel)

        function Image:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Image.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            QueueResize(Groupbox)
        end

        function Image:SetImage(NewImage: string)
            assert(typeof(NewImage) == "string", "Image must be a string.")

            local Icon = Library:GetCustomIcon(NewImage)
            assert(Icon, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

            Image.RectOffset = Icon.ImageRectOffset
            Image.RectSize = Icon.ImageRectSize

            FillInstance(ImageContent(Icon), ImageLabel)
            Image.Image = Icon.Url
        end

        function Image:SetColor(Color: Color3)
            assert(typeof(Color) == "Color3", "Color must be a Color3 value.")

            ImageLabel.ImageColor3 = Color
            Image.Color = Color
        end

        function Image:SetRectOffset(RectOffset: Vector2)
            assert(typeof(RectOffset) == "Vector2", "RectOffset must be a Vector2 value.")

            ImageLabel.ImageRectOffset = RectOffset
            Image.RectOffset = RectOffset
        end

        function Image:SetRectSize(RectSize: Vector2)
            assert(typeof(RectSize) == "Vector2", "RectSize must be a Vector2 value.")

            ImageLabel.ImageRectSize = RectSize
            Image.RectSize = RectSize
        end

        function Image:SetScaleType(ScaleType: Enum.ScaleType)
            assert(
                typeof(ScaleType) == "EnumItem" and ScaleType:IsA("ScaleType"),
                "ScaleType must be a valid Enum.ScaleType."
            )

            ImageLabel.ScaleType = ScaleType
            Image.ScaleType = ScaleType
        end

        function Image:SetTransparency(Transparency: number)
            assert(typeof(Transparency) == "number", "Transparency must be a number between 0 and 1.")
            assert(Transparency >= 0 and Transparency <= 1, "Transparency must be between 0 and 1.")

            ImageLabel.ImageTransparency = Transparency
            Image.Transparency = Transparency
        end

        function Image:SetVisible(Visible: boolean)
            Image.Visible = Visible

            Holder.Visible = Image.Visible
            QueueResize(Groupbox)
        end

        QueueResize(Groupbox)

        Image.Holder = Holder
        table.insert(Groupbox.Elements, Image)

        Options[Idx] = Image

        function Image:Destroy()
            Image.Destroyed = true

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Image)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Image
    end

    function Funcs:AddVideo(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Video)

        local Groupbox = self
        local Container = Groupbox.Container

        local Video = {
            Connections = {},
            Destroyed = false,

            Video = Info.Video,
            Looped = Info.Looped,
            Playing = Info.Playing,
            Volume = Info.Volume,
            Height = Info.Height,
            Visible = Info.Visible,

            Type = "Video",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Video.Visible,
            Parent = Container,
        })

        local Box = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        local VideoFrameInstance = New("VideoFrame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Video = Video.Video,
            Looped = Video.Looped,
            Volume = Video.Volume,
            Parent = Box,
        })

        VideoFrameInstance.Playing = Video.Playing

        function Video:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Video.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            QueueResize(Groupbox)
        end

        function Video:SetVideo(NewVideo: string)
            assert(typeof(NewVideo) == "string", "Video must be a string.")

            VideoFrameInstance.Video = NewVideo
            Video.Video = NewVideo
        end

        function Video:SetLooped(Looped: boolean)
            assert(typeof(Looped) == "boolean", "Looped must be a boolean.")

            VideoFrameInstance.Looped = Looped
            Video.Looped = Looped
        end

        function Video:SetVolume(Volume: number)
            assert(typeof(Volume) == "number", "Volume must be a number between 0 and 10.")

            VideoFrameInstance.Volume = Volume
            Video.Volume = Volume
        end

        function Video:SetPlaying(Playing: boolean)
            assert(typeof(Playing) == "boolean", "Playing must be a boolean.")

            VideoFrameInstance.Playing = Playing
            Video.Playing = Playing
        end

        function Video:Play()
            VideoFrameInstance.Playing = true
            Video.Playing = true
        end

        function Video:Pause()
            VideoFrameInstance.Playing = false
            Video.Playing = false
        end

        function Video:SetVisible(Visible: boolean)
            Video.Visible = Visible

            Holder.Visible = Video.Visible
            QueueResize(Groupbox)
        end

        QueueResize(Groupbox)

        Video.Holder = Holder
        Video.VideoFrame = VideoFrameInstance
        table.insert(Groupbox.Elements, Video)

        Options[Idx] = Video

        function Video:Destroy()
            Video.Destroyed = true

            if Video.Connections then
                for _, Connection in Video.Connections do
                    Connection:Disconnect()
                end
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Video)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Video
    end

    function Funcs:AddUIPassthrough(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.UIPassthrough)

        local Groupbox = self
        local Container = Groupbox.Container

        assert(Info.Instance, "Instance must be provided.")
        assert(
            typeof(Info.Instance) == "Instance" and Info.Instance:IsA("GuiBase2d"),
            "Instance must inherit from GuiBase2d."
        )
        assert(typeof(Info.Height) == "number" and Info.Height > 0, "Height must be a number greater than 0.")

        local Passthrough = {
            Connections = {},
            Destroyed = false,

            Instance = Info.Instance,
            Height = Info.Height,
            Visible = Info.Visible,

            Type = "UIPassthrough",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Passthrough.Visible,
            Parent = Container,
        })

        Passthrough.Instance.Parent = Holder

        QueueResize(Groupbox)

        function Passthrough:SetHeight(Height: number)
            assert(typeof(Height) == "number" and Height > 0, "Height must be a number greater than 0.")

            Passthrough.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            QueueResize(Groupbox)
        end

        function Passthrough:SetInstance(Instance: Instance)
            assert(Instance, "Instance must be provided.")
            assert(
                typeof(Instance) == "Instance" and Instance:IsA("GuiBase2d"),
                "Instance must inherit from GuiBase2d."
            )

            if Passthrough.Instance then
                Passthrough.Instance.Parent = nil
            end

            Passthrough.Instance = Instance
            Passthrough.Instance.Parent = Holder
        end

        function Passthrough:SetVisible(Visible: boolean)
            Passthrough.Visible = Visible

            Holder.Visible = Passthrough.Visible
            QueueResize(Groupbox)
        end

        Passthrough.Holder = Holder
        table.insert(Groupbox.Elements, Passthrough)

        Options[Idx] = Passthrough

        function Passthrough:Destroy()
            Passthrough.Destroyed = true

            if Passthrough.Connections then
                for _, Connection in Passthrough.Connections do
                    Connection:Disconnect()
                end
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Passthrough)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Passthrough
    end

    local LiliumPanels = 0

    --// Groupbox:AddFPSGraph()
    function Funcs:AddFPSGraph()
        if self.Destroyed then return nil end
        LiliumPanels += 1

        local Panel = New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) })
        local FPS = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(0.5, 0, 0, 16),
            Text = "FPS --",
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Panel,
        })
        local Ping = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0.5, 0),
            Size = UDim2.new(0.5, 0, 0, 16),
            Text = "-- ms",
            TextSize = 13,
            TextTransparency = 0.45,
            TextXAlignment = Enum.TextXAlignment.Right,
            Parent = Panel,
        })
        local Graph = New("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(2, 24),
            Size = UDim2.new(1, -4, 0, 36),
            Parent = Panel,
        })

        local Count = 24
        local History, Lines = {}, {}
        for Index = 1, Count do
            History[Index] = 0
        end
        for Index = 1, Count - 1 do
            Lines[Index] = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = "AccentColor",
                BorderSizePixel = 0,
                Visible = false,
                Parent = Graph,
            })
        end

        local Frames, Elapsed = 0, 0
        local Connection = RunService.Heartbeat:Connect(function(Delta)
            Frames += 1
            Elapsed += Delta
            if Elapsed < 0.5 then
                return
            end

            local Value = math.floor(Frames / Elapsed + 0.5)
            Frames, Elapsed = 0, 0

            table.remove(History, 1)
            table.insert(History, Value)

            -- nothing to draw while the menu is hidden
            if not Library.Toggled then
                return
            end

            FPS.Text = "FPS " .. Value
            pcall(function()
                local Item = game:GetService("Stats").Network.ServerStatsItem["Data Ping"]
                Ping.Text = math.floor(Item:GetValue()) .. " ms"
            end)

            local Width = Graph.AbsoluteSize.X / Library.DPIScale
            local Height = Graph.AbsoluteSize.Y / Library.DPIScale
            local Top = math.max(60, table.unpack(History))
            local Step = Width / (Count - 1)

            for Index, Line in Lines do
                local X1, X2 = (Index - 1) * Step, Index * Step
                local Y1 = Height - History[Index] / Top * Height
                local Y2 = Height - History[Index + 1] / Top * Height
                local DX, DY = X2 - X1, Y2 - Y1

                Line.Visible = History[Index] > 0
                Line.Position = UDim2.fromOffset((X1 + X2) / 2, (Y1 + Y2) / 2)
                Line.Size = UDim2.fromOffset(math.sqrt(DX * DX + DY * DY) + 1, 2)
                Line.Rotation = math.deg(math.atan2(DY, DX))
            end
        end)
        Library:GiveSignal(Connection)

        return Funcs.AddUIPassthrough(self, "LiliumFPS" .. LiliumPanels, { Instance = Panel, Height = 62 })
    end

    --// local Console = Groupbox:AddConsole({ Height = 110, MaxLines = 40 }); Console:Log("Sold 24 items")
    function Funcs:AddConsole(Info)
        if self.Destroyed then return nil end
        LiliumPanels += 1
        Info = Info or {}

        local Height = Info.Height or 110
        local MaxLines = Info.MaxLines or 40

        local Scroll = New("ScrollingFrame", {
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = "BackgroundColor",
            BorderSizePixel = 0,
            CanvasSize = UDim2.fromScale(0, 0),
            ScrollBarThickness = 3,
            Size = UDim2.fromScale(1, 1),
        })
        New("UICorner", { CornerRadius = UDim.new(0, 8), Parent = Scroll })
        New("UIPadding", {
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 6),
            PaddingBottom = UDim.new(0, 6),
            Parent = Scroll,
        })
        -- one label for all lines keeps it light
        local Output = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            Text = "",
            TextSize = 12,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            Parent = Scroll,
        })
        Output.FontFace = Font.fromEnum(Enum.Font.Code)
        Library:RemoveFromRegistry(Output)
        Output.TextColor3 = Color3.fromRGB(208, 208, 213)

        local Console = {}
        local History = {}

        function Console:Log(Text)
            table.insert(History, "[" .. os.date("%H:%M:%S") .. "] " .. tostring(Text))
            while #History > MaxLines do
                table.remove(History, 1)
            end
            Output.Text = table.concat(History, "\n")
            Scroll.CanvasPosition = Vector2.new(0, 100000)
        end

        function Console:Clear()
            table.clear(History)
            Output.Text = ""
        end

        Console.Element = Funcs.AddUIPassthrough(self, "LiliumConsole" .. LiliumPanels, { Instance = Scroll, Height = Height })
        return Console
    end

    function Funcs:AddDependencyBox()
        if self.Destroyed then return nil end

        local Groupbox = self
        local Container = Groupbox.Container

        local DepboxContainer
        local DepboxList

        do
            DepboxContainer = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = Container,
            })

            DepboxList = New("UIListLayout", {
                Padding = UDim.new(0, 8),
                Parent = DepboxContainer,
            })
        end

        local Depbox = {
            Connections = {},
            Destroyed = false,

            Visible = false,
            Dependencies = {},

            Holder = DepboxContainer,
            Container = DepboxContainer,

            Elements = {},
            DependencyBoxes = {}
        }

        function Depbox:Resize()
            DepboxContainer.Size = UDim2.new(1, 0, 0, DepboxList.AbsoluteContentSize.Y / Library.DPIScale)
            QueueResize(Groupbox)
        end

        function Depbox:Update(CancelSearch)
            for _, Dependency in Depbox.Dependencies do
                local Element = Dependency[1]
                local Value = Dependency[2]

                if Element.Disabled then
                    DepboxContainer.Visible = false
                    Depbox.Visible = false
                    return
                end

                if Element.Type == "Toggle" and Element.Value ~= Value then
                    DepboxContainer.Visible = false
                    Depbox.Visible = false
                    return
                elseif Element.Type == "Dropdown" then
                    if typeof(Element.Value) == "table" then
                        if not Element.Value[Value] then
                            DepboxContainer.Visible = false
                            Depbox.Visible = false
                            return
                        end
                    else
                        if Element.Value ~= Value then
                            DepboxContainer.Visible = false
                            Depbox.Visible = false
                            return
                        end
                    end
                end
            end

            Depbox.Visible = true
            DepboxContainer.Visible = true
            if not Library.Searching then
                QueueResize(Depbox)
            elseif not CancelSearch then
                QueueSearchUpdate()
            end
        end

        table.insert(Depbox.Connections, DepboxList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            if not Depbox.Visible then
                return
            end

            QueueResize(Depbox)
        end))

        function Depbox:SetupDependencies(Dependencies)
            for _, Dependency in Dependencies do
                assert(typeof(Dependency) == "table", "Dependency should be a table.")
                assert(Dependency[1] ~= nil, "Dependency is missing element.")
                assert(Dependency[2] ~= nil, "Dependency is missing expected value.")
            end

            Depbox.Dependencies = Dependencies
            Depbox:Update()
        end

        table.insert(Depbox.Connections, DepboxContainer:GetPropertyChangedSignal("Visible"):Connect(function()
            QueueResize(Depbox)
        end))

        setmetatable(Depbox, BaseGroupbox)

        table.insert(Groupbox.DependencyBoxes, Depbox)
        table.insert(Library.DependencyBoxes, Depbox)

        function Depbox:Destroy()
            Depbox.Destroyed = true

            if Depbox.Connections then
                for _, Connection in Depbox.Connections do
                    Connection:Disconnect()
                end
            end

            for _, Element in Depbox.Elements do
                if Element.Destroy then
                    Element:Destroy()
                end
            end

            for _, SubDepbox in Depbox.DependencyBoxes do
                if SubDepbox.Destroy then
                    SubDepbox:Destroy()
                end
            end

            if DepboxContainer then
                DepboxContainer:Destroy()
            end

            local ElemIdx = table.find(Groupbox.DependencyBoxes, Depbox)
            if ElemIdx then
                table.remove(Groupbox.DependencyBoxes, ElemIdx)
            end

            local LibIdx = table.find(Library.DependencyBoxes, Depbox)
            if LibIdx then
                table.remove(Library.DependencyBoxes, LibIdx)
            end
        end

        return Depbox
    end

    function Funcs:AddDependencyGroupbox()
        if self.Destroyed then return nil end

        local Groupbox = self
        local Tab = Groupbox.Tab
        local BoxHolder = Groupbox.BoxHolder

        local DepGroupboxContainer
        local DepGroupboxList

        do
            DepGroupboxContainer = New("Frame", {
                BackgroundColor3 = "BackgroundColor",
                Size = UDim2.fromScale(1, 0),
                Visible = false,
                Parent = BoxHolder,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = DepGroupboxContainer,
                })
            )
            Library:AddOutline(DepGroupboxContainer)

            DepGroupboxList = New("UIListLayout", {
                Padding = UDim.new(0, 8),
                Parent = DepGroupboxContainer,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 7),
                PaddingLeft = UDim.new(0, 7),
                PaddingRight = UDim.new(0, 7),
                PaddingTop = UDim.new(0, 7),
                Parent = DepGroupboxContainer,
            })
        end

        local DepGroupbox = {
            Connections = {},
            Destroyed = false,

            Visible = false,
            Dependencies = {},

            BoxHolder = BoxHolder,
            Holder = DepGroupboxContainer,
            Container = DepGroupboxContainer,

            Tab = Tab,
            Elements = {},
            DependencyBoxes = {},
        }

        function DepGroupbox:Resize()
            DepGroupboxContainer.Size = UDim2.new(1, 0, 0, (DepGroupboxList.AbsoluteContentSize.Y / Library.DPIScale) + 18)
            if Groupbox.RefreshBoxHolderLayout then
                Groupbox.RefreshBoxHolderLayout()
            end
        end

        function DepGroupbox:Update(CancelSearch)
            for _, Dependency in DepGroupbox.Dependencies do
                local Element = Dependency[1]
                local Value = Dependency[2]

                if Element.Disabled then
                    DepGroupboxContainer.Visible = false
                    DepGroupbox.Visible = false
                    return
                end

                if Element.Type == "Toggle" and Element.Value ~= Value then
                    DepGroupboxContainer.Visible = false
                    DepGroupbox.Visible = false
                    return
                elseif Element.Type == "Dropdown" then
                    if typeof(Element.Value) == "table" then
                        if not Element.Value[Value] then
                            DepGroupboxContainer.Visible = false
                            DepGroupbox.Visible = false
                            return
                        end
                    else
                        if Element.Value ~= Value then
                            DepGroupboxContainer.Visible = false
                            DepGroupbox.Visible = false
                            return
                        end
                    end
                end
            end

            DepGroupbox.Visible = true
            if not Library.Searching then
                DepGroupboxContainer.Visible = true
                DepGroupbox:Resize()
            elseif not CancelSearch then
                QueueSearchUpdate()
            end
        end

        function DepGroupbox:SetupDependencies(Dependencies)
            for _, Dependency in Dependencies do
                assert(typeof(Dependency) == "table", "Dependency should be a table.")
                assert(Dependency[1] ~= nil, "Dependency is missing element.")
                assert(Dependency[2] ~= nil, "Dependency is missing expected value.")
            end

            DepGroupbox.Dependencies = Dependencies
            DepGroupbox:Update()
        end

        setmetatable(DepGroupbox, BaseGroupbox)

        table.insert(Tab.DependencyGroupboxes, DepGroupbox)
        table.insert(Library.DependencyBoxes, DepGroupbox :: any)

        function DepGroupbox:Destroy()
            DepGroupbox.Destroyed = true

            if DepGroupbox.Connections then
                for _, Connection in DepGroupbox.Connections do
                    Connection:Disconnect()
                end
            end

            for _, Element in DepGroupbox.Elements do
                if Element.Destroy then
                    Element:Destroy()
                end
            end

            for _, SubDepbox in DepGroupbox.DependencyBoxes do
                if SubDepbox.Destroy then
                    SubDepbox:Destroy()
                end
            end

            if DepGroupboxContainer then
                DepGroupboxContainer:Destroy()
            end

            local ElemIdx = table.find(Tab.DependencyGroupboxes, DepGroupbox)
            if ElemIdx then
                table.remove(Tab.DependencyGroupboxes, ElemIdx)
            end

            local LibIdx = table.find(Library.DependencyBoxes, DepGroupbox)
            if LibIdx then
                table.remove(Library.DependencyBoxes, LibIdx)
            end
        end

        return DepGroupbox
    end

    BaseGroupbox.__index = Funcs
    BaseGroupbox.__namecall = function(_, Key, ...)
        return Funcs[Key](...)
    end
end

function Library:SetFont(FontFace)
    if typeof(FontFace) == "EnumItem" then
        FontFace = Font.fromEnum(FontFace :: any)
    end

    Library.Scheme.Font = FontFace
    Library:UpdateColorsUsingRegistry()

    for _, Label in Labels do
        if Label.DoesWrap then
            Label:Display()
            Label.Parent:Resize()
        end
    end

    if Library.Window and Library.Window.RefreshTitleSize then
        Library.Window:RefreshTitleSize()
    end
end

function Library:SetBackgroundImage(Image: string | number)
    assert(typeof(Image) == "string" or typeof(Image) == "number", "Expected string/number got " .. typeof(Image))

    Library.Scheme.BackgroundImage = Image
    if Library.Window then
        Library.Window:SetBackgroundImage(Image)
    end

    Library:UpdateColorsUsingRegistry()
end

local function GetNotifySide(): (boolean, boolean)
    local Side = tostring(Library.NotifySide):lower()
    return Side:find("left") ~= nil, Side:find("bottom") ~= nil
end

function Library:UpdateNotificationPositions(Snap: boolean?)
    local IsLeft, IsBottom = GetNotifySide()
    local XScale, YScale, YSign = IsLeft and 0 or 1, IsBottom and 1 or 0, IsBottom and -1 or 1
    local RunningY = 0

    for _, FakeBackground in NotifyOrder do
        local Data = Library.Notifications[FakeBackground]
        if not (Data and FakeBackground.Parent) then continue end

        local Target = UDim2.new(XScale, 0, YScale, RunningY * YSign)
        if Snap or not Data.PositionInitialized then
            FakeBackground.Position = Target
            Data.PositionInitialized = true

        elseif FakeBackground.Position ~= Target then
            TweenService:Create(FakeBackground, Library.NotifyTweenInfo, {
                Position = Target,
            }):Play()
        end

        RunningY = RunningY + FakeBackground.AbsoluteSize.Y / Library.DPIScale + 8
    end
end

function Library:SetNotifySide(Side: "Left" | "Right" | "TopLeft" | "TopRight" | "BottomLeft" | "BottomRight" | string)
    Library.NotifySide = Side

    local IsLeft, IsBottom = GetNotifySide()
    local Anchor = Vector2.new(IsLeft and 0 or 1, IsBottom and 1 or 0)
    NotificationArea.AnchorPoint = Anchor
    NotificationArea.Position = UDim2.new(Anchor.X, IsLeft and 6 or -6, Anchor.Y, IsBottom and -6 or 6)

    for FakeBackground in Library.Notifications do
        if not (FakeBackground and FakeBackground.Parent) then continue end
        FakeBackground.AnchorPoint = Anchor
    end

    if Library.UpdateNotificationPositions then
        Library:UpdateNotificationPositions(true)
    end
end

function Library:Notify(...)
    local Data = {}
    local Info = select(1, ...)

    if typeof(Info) == "table" then
        Data.Title = tostring(Info.Title)
        Data.TitleColor = Info.TitleColor

        Data.Description = tostring(Info.Description)
        Data.DescriptionColor = Info.DescriptionColor

        Data.Time = Info.Time or 5
        Data.SoundId = Info.SoundId
        Data.Steps = Info.Steps
        Data.Persist = Info.Persist

        Data.Callback = typeof(Info.Callback) == "function" and Info.Callback or nil
        Data.Closable = Info.Closable == true

        Data.Icon = Info.Icon
        Data.BigIcon = Info.BigIcon
        Data.IconColor = Info.IconColor

        Data.Volume = tonumber(Info.Volume) or 3
    else
        Data.Description = tostring(Info)
        Data.Time = select(2, ...) or 5
        Data.SoundId = select(3, ...)
        Data.Volume = select(4, ...) or 3
    end
    Data.Destroyed = false

    local DeletedInstance = false
    local DeleteConnection = nil
    if typeof(Data.Time) == "Instance" then
        DeleteConnection = Data.Time.Destroying:Connect(function()
            DeletedInstance = true

            DeleteConnection:Disconnect()
            DeleteConnection = nil
        end)
    end

    local IsLeft, IsBottom = GetNotifySide()
    local FakeBackground = New("Frame", {
        AnchorPoint = Vector2.new(IsLeft and 0 or 1, IsBottom and 1 or 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(0, 0),
        Visible = false,
        Parent = NotificationArea,
    })

    local Holder = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = "MainColor",
        Position = IsLeft and UDim2.new(-1, -8, 0, 0) or UDim2.new(1, 8, 0, 0),
        Size = UDim2.new(1, 0, 0, 0),
        ZIndex = 5,
        Parent = FakeBackground,
    })
    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Holder,
        })
    )
    Library:AddOutline(Holder)

    local ContentHolder = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        Parent = Holder,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 4),
        Parent = ContentHolder,
    })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 8),
        PaddingRight = UDim.new(0, 8),
        PaddingTop = UDim.new(0, 8),
        Parent = ContentHolder,
    })

    local CloseButton
    if Data.Closable then
        CloseButton = Library:CreateIcon(CloseIcon, {
            AnchorPoint = Vector2.new(1, 0),
            ImageColor3 = "FontColor",
            ImageTransparency = 0.5,
            Position = UDim2.new(1, -8, 0, 8),
            Size = UDim2.fromOffset(14, 14),
            ZIndex = 6,
            Parent = Holder,
        }, true)

        CloseButton.MouseEnter:Connect(function()
            TweenIcon(CloseButton, { ImageTransparency = 0 })
        end)
        CloseButton.MouseLeave:Connect(function()
            TweenIcon(CloseButton, { ImageTransparency = 0.5 })
        end)
        CloseButton.MouseButton1Click:Connect(function()
            Data:Destroy("user")
        end)
    end

    local ContentContainer = New("Frame", {
        BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.XY,
        Size = UDim2.fromOffset(0, 0),
        Parent = ContentHolder,
    })

    if Data.BigIcon then
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Parent = ContentContainer,
        })
    end

    local BigIconLabel
    if Data.BigIcon then
        local ParsedIcon = Library:GetCustomIcon(Data.BigIcon)
        if ParsedIcon then
            BigIconLabel = Library:CreateIcon(ParsedIcon, {
                Size = UDim2.fromOffset(24, 24),
                ImageColor3 = Data.IconColor or "AccentColor",
                Parent = ContentContainer,
            })
        end
    end

    local TextContainer = New("Frame", {
        BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.XY,
        Size = UDim2.fromOffset(0, 0),
        Parent = ContentContainer,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 4),
        Parent = TextContainer,
    })

    local TitleContainer
    if Data.Title then
        TitleContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(0, 0),
            Parent = TextContainer,
        })
    end

    local IconLabel
    if Data.Icon and TitleContainer then
        local ParsedIcon = Library:GetCustomIcon(Data.Icon)
        if ParsedIcon then
            IconLabel = Library:CreateIcon(ParsedIcon, {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 0, 0.5, 1),
                Size = UDim2.fromOffset(15, 15),
                ImageColor3 = Data.IconColor or "FontColor",
                Parent = TitleContainer,
            })
        end
    end

    local Title
    local Desc
    local TitleX = 0
    local DescX = 0

    local TimerFill

    if Data.Title then
        Title = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.None,
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, (IconLabel and 21 or 0), 0.5, 0),
            Size = UDim2.fromScale(0, 0),
            Text = Data.Title,
            TextColor3 = Data.TitleColor or "FontColor",
            TextSize = 15,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextWrapped = true,
            Parent = TitleContainer,
        })
    end

    if Data.Description then
        Desc = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.None,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(0, 0),
            Text = Data.Description,
            TextColor3 = Data.DescriptionColor or "FontColor",
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            Parent = TextContainer,
        })
    end

    function Data:Resize()
        local ExtraWidth = BigIconLabel and 32 or 0
        local IconWidth = IconLabel and 21 or 0
        local CloseWidth = Data.Closable and 20 or 0
        local MaxTextWidth = math.max(
            40,
            (NotificationArea.AbsoluteSize.X / Library.DPIScale) - 24 - ExtraWidth - CloseWidth
        )

        if Title then
            local X, Y = Library:GetTextBounds(Title.Text, Title.FontFace, Title.TextSize, MaxTextWidth - IconWidth)
            Title.Size = UDim2.fromOffset(X, Y)
            TitleX = X + IconWidth
            TitleContainer.Size = UDim2.fromOffset(TitleX, math.max(Y, IconLabel and 16 or 0))
        end

        if Desc then
            local X, Y = Library:GetTextBounds(Desc.Text, Desc.FontFace, Desc.TextSize, MaxTextWidth)
            Desc.Size = UDim2.fromOffset(X, Y)
            DescX = X
        end

        FakeBackground.Size = UDim2.fromOffset(math.max(TitleX, DescX) + 24 + ExtraWidth + CloseWidth, 0)

        if Library.Notifications[FakeBackground] then
            task.defer(function()
                if Data.Destroyed or not FakeBackground.Parent then
                    return
                end

                if FakeBackground.AbsoluteSize.Y <= 0 then
                    task.defer(function()
                        if Data.Destroyed or not FakeBackground.Parent then
                            return
                        end

                        Library:UpdateNotificationPositions(true)
                    end)
                    return
                end

                Library:UpdateNotificationPositions(true)
            end)
        end
    end

    function Data:ChangeTitle(Text)
        if Title then
            Data.Title = tostring(Text)
            Title.Text = Data.Title
            Data:Resize()
        end
    end

    function Data:ChangeDescription(Text)
        if Desc then
            Data.Description = tostring(Text)
            Desc.Text = Data.Description
            Data:Resize()
        end
    end

    function Data:ChangeStep(NewStep)
        if TimerFill and Data.Steps then
            NewStep = math.clamp(NewStep or 0, 0, Data.Steps)
            TimerFill.Size = UDim2.fromScale(NewStep / Data.Steps, 1)
        end
    end

    function Data:Destroy(Reason)
        if Data.Destroyed then
            return
        end

        Reason = Reason or "script"
        Data.Destroyed = true

        if Data.Callback then
            pcall(Data.Callback, Reason)
        end

        if typeof(Data.Time) == "Instance" then
            pcall(Data.Time.Destroy, Data.Time)
        end

        if DeleteConnection then
            DeleteConnection:Disconnect()
        end

        if FakeBackground then
            local Idx = table.find(NotifyOrder, FakeBackground)
            if Idx then
                table.remove(NotifyOrder, Idx)
            end
        end

        Library:UpdateNotificationPositions()

        TweenService
            :Create(Holder, Library.NotifyTweenInfo, {
                Position = GetNotifySide() and UDim2.new(-1, -8, 0, -2) or UDim2.new(1, 8, 0, -2),
            })
            :Play()

        task.delay(Library.NotifyTweenInfo.Time, function()
            Library.Notifications[FakeBackground] = nil
            FakeBackground:Destroy()
        end)
    end

    local TimerHolder = New("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 7),
        Visible = (Data.Persist ~= true and typeof(Data.Time) ~= "Instance") or typeof(Data.Steps) == "number",
        Parent = ContentHolder,
    })
    local TimerBar = New("Frame", {
        BackgroundColor3 = "BackgroundColor",
        BorderColor3 = "OutlineColor",
        BorderSizePixel = 1,
        Position = UDim2.fromOffset(0, 3),
        Size = UDim2.new(1, 0, 0, 2),
        Parent = TimerHolder,
    })
    TimerFill = New("Frame", {
        BackgroundColor3 = "AccentColor",
        Size = UDim2.fromScale(1, 1),
        Parent = TimerBar,
    })

    if typeof(Data.Time) == "Instance" then
        TimerFill.Size = UDim2.fromScale(0, 1)
    end
    if Data.SoundId then
        local SoundId = Data.SoundId
        if typeof(SoundId) == "number" then
            SoundId = string.format("rbxassetid://%d", SoundId)
        end

        New("Sound", {
            SoundId = SoundId,
            Volume = tonumber(Data.Volume) or 3,
            PlayOnRemove = true,
            Parent = SoundService,
        }):Destroy()
    end

    Data.Holder = Holder

    table.insert(NotifyOrder, FakeBackground)
    Library.Notifications[FakeBackground] = Data

    Data:Resize()

    FakeBackground.Visible = true
    TweenService:Create(Holder, Library.NotifyTweenInfo, {
        Position = UDim2.fromOffset(0, 0),
    }):Play()

    task.defer(function()
        if not Data.Destroyed then
            Library:UpdateNotificationPositions(true)
        end
    end)

    task.delay(Library.NotifyTweenInfo.Time, function()
        if Data.Persist then
            return
        elseif typeof(Data.Time) == "Instance" then
            repeat
                task.wait()
            until DeletedInstance or Data.Destroyed
        else
            TweenService
                :Create(TimerFill, TweenInfo.new(Data.Time, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {
                    Size = UDim2.fromScale(0, 1),
                })
                :Play()
            task.wait(Data.Time)
        end

        Data:Destroy("timer")
    end)

    return Data
end

-- What the Home tab shows in every menu. Fill in your own details here.
Library.HomeInfo = {
    Discord = "", -- your invite, for example "https://discord.gg/yourcode"
    Version = "v1.0",
    Updates = { "New menu design", "Phone support" },
}

function Library:CreateWindow(WindowInfo)
    WindowInfo = Library:Validate(WindowInfo, Templates.Window)
    if string.lower(tostring(WindowInfo.Title)) == "lilium hub" then
        WindowInfo.Title = "Lilium"
    end
    local ViewportSize: Vector2 = workspace.CurrentCamera.ViewportSize
    if RunService:IsStudio() and ViewportSize.X <= 5 and ViewportSize.Y <= 5 then
        repeat
            ViewportSize = workspace.CurrentCamera.ViewportSize
            task.wait()
        until ViewportSize.X > 5 and ViewportSize.Y > 5
    end

    -- Phones: shrink the whole UI a little so the same layout fits the screen
    local PhoneScale = 1
    if Library.IsMobile then
        PhoneScale = math.clamp(math.min((ViewportSize.X - 16) / 660, (ViewportSize.Y - 16) / 430), 0.72, 1)
    end

    local Margin = Library.IsMobile and 16 or 64
    local MaxX = math.floor((ViewportSize.X - Margin) / PhoneScale)
    local MaxY = math.floor((ViewportSize.Y - Margin) / PhoneScale)

    Library.OriginalMinSize =
        Vector2.new(math.min(Library.OriginalMinSize.X, MaxX), math.min(Library.OriginalMinSize.Y, MaxY))
    Library.MinSize = Vector2.new(math.min(WindowInfo.MinContainerWidth, MaxX), Library.OriginalMinSize.Y)

    WindowInfo.Size = UDim2.fromOffset(
        math.clamp(WindowInfo.Size.X.Offset, Library.MinSize.X, MaxX),
        math.clamp(WindowInfo.Size.Y.Offset, Library.MinSize.Y, MaxY)
    )
    if typeof(WindowInfo.Font) == "EnumItem" then
        WindowInfo.Font = Font.fromEnum(WindowInfo.Font :: any)
    end
    WindowInfo.CornerRadius = math.min(WindowInfo.CornerRadius, 20)

    local TabButtonsStyle = WindowInfo.TabButtonsStyle

    --// Old Naming \\--
    if WindowInfo.Compact ~= nil then
        WindowInfo.SidebarCompacted = WindowInfo.Compact
    end
    if WindowInfo.SidebarMinWidth ~= nil then
        WindowInfo.MinSidebarWidth = WindowInfo.SidebarMinWidth
    end
    WindowInfo.MinSidebarWidth = math.max(64 + TabButtonsStyle.Padding * 2, WindowInfo.MinSidebarWidth)
    WindowInfo.SidebarCompactWidth = math.max(40 + TabButtonsStyle.Padding * 2, WindowInfo.SidebarCompactWidth)
    WindowInfo.SidebarCollapseThreshold = math.clamp(WindowInfo.SidebarCollapseThreshold, 0.1, 0.9)
    WindowInfo.CompactWidthActivation = math.max(40 + TabButtonsStyle.Padding * 2, WindowInfo.CompactWidthActivation)
    WindowInfo.SnapDistance = math.max(0, WindowInfo.SnapDistance)
    WindowInfo.SnapMargin = math.max(0, WindowInfo.SnapMargin)

    Library.CornerRadius = WindowInfo.CornerRadius
    Library:SetNotifySide(WindowInfo.NotifySide)
    Library.ShowCustomCursor = WindowInfo.ShowCustomCursor
    Library.Scheme.Font = WindowInfo.Font
    Library.ToggleKeybind = WindowInfo.ToggleKeybind
    Library.GlobalSearch = WindowInfo.GlobalSearch

    Library.Animations = WindowInfo.Animations
    Library.TabTransitionInfo = TweenInfo.new(
        math.max(0, WindowInfo.TabTransitionTime or 0.22),
        Enum.EasingStyle.Quad,
        Enum.EasingDirection.Out
    )
    Library.TabSwipeOffset = math.max(1, WindowInfo.TabSwipeOffset or 26)
    Library.TabSwipeFrom = WindowInfo.TabSwipeFrom or "right"

    local IsDefaultSearchbarSize = WindowInfo.SearchbarSize == UDim2.fromScale(1, 1)
    local MainFrame
    local DividerLine
    local TitleHolder
    local WindowTitle
    local WindowIcon
    local RightWrapper
    local SearchBox
    local CurrentTabInfo
    local CurrentTabLabel
    local CurrentTabDescription
    local ResizeButton
    local Tabs
    local Container
    local BackgroundImage
    local HasBackgroundImage = false
    local BottomBackground
    local BottomBackgroundCorner
    local FooterLabel
    local TopBar
    local WindowSnapConfig = {
        Enabled = WindowInfo.Snapping,
        Distance = WindowInfo.SnapDistance,
        Margin = WindowInfo.SnapMargin,
        AvoidCoreGui = WindowInfo.SnapAvoidCoreGui,
    }

    local InitialLeftWidth = math.ceil(WindowInfo.Size.X.Offset * 0.3)
    local IsCompact = WindowInfo.SidebarCompacted
    local LastExpandedWidth = InitialLeftWidth
    local RefreshWindowTitleSize

    do
        local KeybindFrame, KeybindContainer, _, KeybindDivider, KeybindLabelPadding = Library:AddDraggableMenu("Keybinds")
        KeybindFrame.AnchorPoint = Vector2.new(0, 0.5)
        KeybindFrame.Position = UDim2.new(0, 6, 0.5, 0)
        KeybindFrame.Visible = false
        KeybindLabelPadding.PaddingRight = UDim.new(0, 34)

        local HeaderButtons = New("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -8, 0, 17),
            Size = UDim2.fromOffset(0, 22),
            ZIndex = 2,
            Parent = KeybindFrame,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 4),
            Parent = HeaderButtons,
        })

        local SettingsButton = Library:CreateIcon(SettingsIcon, {
            ImageColor3 = "FontColor",
            LayoutOrder = 1,
            Size = UDim2.fromOffset(18, 18),
            Visible = false,
            ZIndex = 2,
            Parent = HeaderButtons,
        }, true)

        local CollapseButton = Library:CreateIcon(ArrowIcon, {
            ImageColor3 = "FontColor",
            LayoutOrder = 2,
            Rotation = 180,
            Size = UDim2.fromOffset(18, 18),
            ZIndex = 2,
            Parent = HeaderButtons,
        }, true)

        local SettingsFrame, SettingsContainer, _, _, SettingsLabelPadding = Library:AddDraggableMenu("Visible Keybinds")
        SettingsFrame.Visible = false
        SettingsLabelPadding.PaddingRight = UDim.new(0, 34)

        local CloseSettingsButton = Library:CreateIcon(CloseIcon, {
            AnchorPoint = Vector2.new(1, 0.5),
            ImageColor3 = "FontColor",
            Position = UDim2.new(1, -8, 0, 17),
            Size = UDim2.fromOffset(18, 18),
            ZIndex = 2,
            Parent = SettingsFrame,
        }, true)

        local KeybindMenu = {
            VisibilityControl = false,
            Collapsed = false,
            SettingsOpen = false,
            Frame = KeybindFrame,
            Container = KeybindContainer,
            SettingsFrame = SettingsFrame,
            SettingsContainer = SettingsContainer,
        }

        function KeybindMenu:RefreshSettings()
            for _, Child in SettingsContainer:GetChildren() do
                if Child:IsA("GuiObject") and not Child:IsA("UIListLayout") and not Child:IsA("UIPadding") then
                    Child:Destroy()
                end
            end

            for Idx, Option in Options do
                if Option.Type ~= "KeyPicker" or Option.NoUI == true then
                    continue
                end

                local Holder = New("TextButton", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 16),
                    Text = "",
                    Parent = SettingsContainer,
                })

                local Visible = Option.MenuVisible ~= false
                New("TextLabel", {
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(22, 0),
                    Size = UDim2.fromScale(0, 1),
                    Text = ("[%s] %s (%s)"):format(
                        Option.DisplayValue or Option.Value or "None",
                        Option.Text or tostring(Idx),
                        Option.Mode or "Toggle"
                    ),
                    TextSize = 14,
                    TextTransparency = Visible and 0 or 0.5,
                    Parent = Holder,
                })

                local Checkbox = New("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    BackgroundColor3 = "MainColor",
                    Position = UDim2.fromScale(0, 0.5),
                    Size = UDim2.fromOffset(14, 14),
                    Parent = Holder,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                        Parent = Checkbox,
                    })
                )
                New("UIStroke", {
                    Color = "OutlineColor",
                    Parent = Checkbox,
                })

                Library:CreateIcon(CheckIcon, {
                    ImageColor3 = "FontColor",
                    ImageTransparency = Visible and 0 or 1,
                    Position = UDim2.fromOffset(2, 2),
                    Size = UDim2.new(1, -4, 1, -4),
                    Parent = Checkbox,
                })

                Holder.MouseButton1Click:Connect(function()
                    local Picker = Options[Idx]
                    if not (Picker and Picker.Type == "KeyPicker" and Picker.SetMenuVisibility) then
                        return
                    end

                    Picker:SetMenuVisibility(Picker.MenuVisible == false)
                end)
            end
        end

        function KeybindMenu:SetCollapsed(Collapsed: boolean)
            Collapsed = Collapsed == true
            KeybindMenu.Collapsed = Collapsed

            KeybindContainer.Visible = not Collapsed
            KeybindDivider.Visible = not Collapsed

            if Collapsed then
                local Width = math.max(160, KeybindFrame.AbsoluteSize.X / Library.DPIScale)
                KeybindFrame.AutomaticSize = Enum.AutomaticSize.None
                KeybindFrame.Size = UDim2.fromOffset(Width, 34)
                CollapseButton.Rotation = 0
            else
                KeybindFrame.AutomaticSize = Enum.AutomaticSize.XY
                KeybindFrame.Size = UDim2.fromOffset(0, 0)
                CollapseButton.Rotation = 180
            end
        end

        function KeybindMenu:ToggleCollapsed()
            KeybindMenu:SetCollapsed(not KeybindMenu.Collapsed)
        end

        function KeybindMenu:SetSettingsOpen(Open: boolean)
            Open = Open == true
            if Open and not KeybindMenu.VisibilityControl then
                return
            end

            KeybindMenu.SettingsOpen = Open
            SettingsFrame.Visible = Open

            if Open then
                KeybindMenu:RefreshSettings()

                local Bounds = Floats.AbsoluteSize
                local Pos = KeybindFrame.AbsolutePosition - Floats.AbsolutePosition
                local Size = KeybindFrame.AbsoluteSize
                local SettingsSize = SettingsFrame.AbsoluteSize

                local X = Pos.X + Size.X + 8
                if X + SettingsSize.X > Bounds.X then
                    X = Pos.X - SettingsSize.X - 8
                end

                SettingsFrame.Position = UDim2.fromOffset(
                    math.clamp(X, 0, math.max(0, Bounds.X - SettingsSize.X)),
                    math.clamp(Pos.Y, 0, math.max(0, Bounds.Y - SettingsSize.Y))
                )
            end
        end

        function KeybindMenu:ToggleSettings()
            KeybindMenu:SetSettingsOpen(not KeybindMenu.SettingsOpen)
        end

        function KeybindMenu:SetVisibilityControl(Enabled: boolean)
            Enabled = Enabled == true
            KeybindMenu.VisibilityControl = Enabled
            SettingsButton.Visible = Enabled
            KeybindLabelPadding.PaddingRight = UDim.new(0, Enabled and 56 or 34)

            if not Enabled then
                KeybindMenu:SetSettingsOpen(false)
            end
        end

        function KeybindMenu:Destroy()
            local DraggableIndex = table.find(Library.DraggableElements, SettingsFrame)
            if DraggableIndex then
                table.remove(Library.DraggableElements, DraggableIndex)
            end

            SettingsFrame:Destroy()
            KeybindMenu.SettingsFrame = nil
            KeybindMenu.SettingsContainer = nil
            KeybindMenu.SettingsOpen = false
            Library.KeybindMenu = nil
        end

        SettingsButton.MouseButton1Click:Connect(function()
            KeybindMenu:ToggleSettings()
        end)
        CollapseButton.MouseButton1Click:Connect(function()
            KeybindMenu:ToggleCollapsed()
        end)
        CloseSettingsButton.MouseButton1Click:Connect(function()
            KeybindMenu:SetSettingsOpen(false)
        end)

        Library.KeybindFrame = KeybindFrame
        Library.KeybindContainer = KeybindContainer
        Library.KeybindMenu = KeybindMenu

        MainFrame = New("TextButton", {
            BackgroundColor3 = function()
                return Library:GetBetterColor(Library.Scheme.BackgroundColor, -1)
            end,
            Name = "Main",
            Text = "",
            Position = WindowInfo.Position,
            Size = WindowInfo.Size,
            Visible = false,
            Parent = ScreenGui,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = MainFrame,
            })
        )
        table.insert(
            Library.Scales,
            New("UIScale", {
                Parent = MainFrame,
            })
        )
        MainFrame.BackgroundTransparency = 1

        -- solid backdrop behind the top bar and the cards
        do
            local Backdrop = New("ImageLabel", {
                Name = "LiliumBackdrop",
                BackgroundColor3 = "BackgroundColor",
                BackgroundTransparency = 0.04,
                Image = Library.LiliumBackground or "",
                ImageTransparency = 0.9,
                ScaleType = Enum.ScaleType.Crop,
                Position = UDim2.fromOffset(-10, -10),
                Size = UDim2.new(1, 20, 1, 20),
                ZIndex = 0,
                Parent = MainFrame,
            })
            table.insert(
                Library.Corners,
                New("UICorner", { CornerRadius = UDim.new(0, WindowInfo.CornerRadius), Parent = Backdrop })
            )
            New("UIStroke", { Color = "OutlineColor", Parent = Backdrop })
        end

        DividerLine = New("Frame", {
            BackgroundColor3 = "OutlineColor",
            Position = UDim2.fromOffset(InitialLeftWidth, 0),
            Size = UDim2.new(0, 1, 1, -21),
            Parent = MainFrame,
            Visible = false,
            ZIndex = 2
        })

        local BackgroundIcon = Library:GetCustomIcon(WindowInfo.BackgroundImage)
        HasBackgroundImage = BackgroundIcon ~= nil
        BackgroundImage = New("ImageLabel", {
            Active = false,
            Position = UDim2.fromScale(0, 0),
            Size = UDim2.fromScale(1, 1),
            ScaleType = Enum.ScaleType.Stretch,
            ZIndex = Overlay.ZIndex + 1,
            BackgroundTransparency = 1,
            ImageTransparency = 0.75,
            Visible = false,
            Parent = ScreenGui,
        })
        FillInstance(ImageContent(BackgroundIcon), BackgroundImage)

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = BackgroundImage,
            })
        )

        Library:GiveSignal(RunService.RenderStepped:Connect(function()
            if not (BackgroundImage and MainFrame) then
                return
            end

            local ShouldShow = HasBackgroundImage and MainFrame.Visible
            if BackgroundImage.Visible ~= ShouldShow then
                BackgroundImage.Visible = ShouldShow
            end

            if not ShouldShow then
                return
            end

            BackgroundImage.Position = UDim2.fromOffset(
                MainFrame.AbsolutePosition.X,
                MainFrame.AbsolutePosition.Y
            )
            BackgroundImage.Size = UDim2.fromOffset(
                MainFrame.AbsoluteSize.X,
                MainFrame.AbsoluteSize.Y
            )
        end))

        if WindowInfo.Center then
            MainFrame.Position = UDim2.new(
                0.5,
                -MainFrame.Size.X.Offset * PhoneScale / 2,
                0.5,
                -MainFrame.Size.Y.Offset * PhoneScale / 2
            )
        end

        --// Top Bar \\-
        TopBar = New("ImageLabel", Library:CardProperties({
            Active = true,
            Size = UDim2.new(1, 0, 0, 52),
            Parent = MainFrame,
        }))
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = TopBar,
            })
        )
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = TopBar,
        })
        Library:MakeDraggable(MainFrame, TopBar, false, true, WindowSnapConfig)

        --// Title \\--
        TitleHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(0, 112, 1, 0),
            Parent = TopBar,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 6),
            Parent = TitleHolder,
        })

        if WindowInfo.Icon then
            WindowIcon = Library:CreateIcon(Library:GetCustomIcon(WindowInfo.Icon), {
                Size = WindowInfo.IconSize,
                Parent = TitleHolder,
            })
        else
            WindowIcon = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = WindowInfo.IconSize,
                Text = WindowInfo.Title:sub(1, 1),
                TextScaled = true,
                Visible = false,
                Parent = TitleHolder,
            })
        end

        WindowTitle = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(0, 0),
            Text = WindowInfo.Title,
            TextSize = 20,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            Parent = TitleHolder,
        })

        New("UIGradient", {
            Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(168, 168, 184)),
            Rotation = 90,
            Parent = WindowTitle,
        })

        RefreshWindowTitleSize = function()
            local IconWidth = 0
            if WindowIcon and WindowIcon.Visible then
                IconWidth = WindowIcon.Size.X.Offset + 6
            end

            local MaxWidth = math.max(0, (TitleHolder.AbsoluteSize.X / Library.DPIScale) - IconWidth - 12)
            local NaturalWidth = Library:GetTextBounds(WindowTitle.Text, Library.Scheme.Font, WindowTitle.TextSize)
            WindowTitle.Size = UDim2.new(0, math.min(NaturalWidth, MaxWidth), 1, 0)
        end
        RefreshWindowTitleSize()

        --// Top Right Bar \\--
        RightWrapper = New("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -10, 0.5, 0),
            Size = UDim2.new(0, 120, 1, -20),
            Parent = TopBar,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 8),
            Parent = RightWrapper,
        })

        CurrentTabInfo = New("Frame", {
            Size = UDim2.fromScale(WindowInfo.DisableSearch and 1 or 0.5, 1),
            Visible = false,
            BackgroundTransparency = 1,
            Parent = RightWrapper,
        })

        New("UIFlexItem", {
            FlexMode = Enum.UIFlexMode.Grow,
            Parent = CurrentTabInfo,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Parent = CurrentTabInfo,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 8),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 8),
            Parent = CurrentTabInfo,
        })

        CurrentTabLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = "",
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = CurrentTabInfo,
        })

        CurrentTabDescription = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = "",
            TextWrapped = true,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTransparency = 0.5,
            Parent = CurrentTabInfo,
        })

        SearchBox = New("TextBox", {
            BackgroundColor3 = "MainColor",
            PlaceholderText = "Search",
            Size = WindowInfo.SearchbarSize,
            TextScaled = true,
            Visible = not (WindowInfo.DisableSearch or false),
            Parent = RightWrapper,
        })
        New("UIFlexItem", {
            FlexMode = Enum.UIFlexMode.Shrink,
            Parent = SearchBox,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = SearchBox,
            })
        )
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 8),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 8),
            Parent = SearchBox,
        })
        local SearchBoxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = SearchBox,
        })

        Library:GiveSignal(SearchBox.Focused:Connect(function()
            Library.Registry[SearchBoxStroke].Color = "AccentColor"
            TweenService:Create(SearchBoxStroke, Library.TweenInfo, {
                Color = Library.Scheme.AccentColor,
            }):Play()
        end))

        Library:GiveSignal(SearchBox.FocusLost:Connect(function()
            Library.Registry[SearchBoxStroke].Color = "OutlineColor"
            TweenService:Create(SearchBoxStroke, Library.TweenInfo, {
                Color = Library.Scheme.OutlineColor,
            }):Play()
        end))

        local SearchIcon = Library:GetIcon("search")
        if SearchIcon then
            Library:CreateIcon(SearchIcon, {
                ImageColor3 = "FontColor",
                ImageTransparency = 0.5,
                Size = UDim2.fromScale(1, 1),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Parent = SearchBox,
            })
        end

        if MoveIcon then
            Library:CreateIcon(MoveIcon, {
                AnchorPoint = Vector2.new(1, 0.5),
                ImageColor3 = "OutlineColor",
                Position = UDim2.new(1, -10, 0.5, 0),
                Size = UDim2.fromOffset(28, 28),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Visible = false,
                Parent = TopBar,
            })
        end

        --// Bottom Bar \\--
        local BottomClip = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 20),
            ZIndex = 3,
            Parent = MainFrame,
        })

        BottomBackground = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = function()
                return Library:GetBetterColor(Library.Scheme.BackgroundColor, 4)
            end,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, math.max(20, WindowInfo.CornerRadius * 2)),
            Visible = false,
            ZIndex = 3,
            Parent = BottomClip,
        })

        local BottomBar = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 20),
            ZIndex = 4,
            Parent = MainFrame,
        })
        BottomBackgroundCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, 0),
            TopRightRadius = UDim.new(0, 0),
            BottomLeftRadius = UDim.new(0, WindowInfo.CornerRadius),
            BottomRightRadius = UDim.new(0, WindowInfo.CornerRadius),
            Parent = BottomBackground,
        })

        --// Footer \\-
        FooterLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = WindowInfo.Footer,
            TextSize = 13,
            TextTransparency = 0.35,
            TextStrokeTransparency = 0.6,
            Parent = BottomBar,
        })

        --// Resize Button \\--
        if WindowInfo.Resizable then
            ResizeButton = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -WindowInfo.CornerRadius / 4, 0, 0),
                Size = UDim2.fromScale(1, 1),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Text = "",
                Parent = BottomBar,
            })

            Library:MakeResizable(MainFrame, ResizeButton, function()
                for _, Tab in Library.Tabs do
                    Tab:Resize(true)
                end
            end)
        end

        Library:CreateIcon(ResizeIcon, {
            ImageColor3 = "FontColor",
            ImageTransparency = 0.5,
            Position = UDim2.fromOffset(2, 2),
            Size = UDim2.new(1, -4, 1, -4),
            Parent = ResizeButton,
        })

        --// Tabs \\--
        Tabs = New("ScrollingFrame", {
            AutomaticCanvasSize = Enum.AutomaticSize.X,
            ScrollingDirection = Enum.ScrollingDirection.X,
            BackgroundColor3 = "BackgroundColor",
            BackgroundTransparency = 1,
            CanvasSize = UDim2.fromScale(0, 0),
            Position = UDim2.fromOffset(116, 9),
            ScrollBarImageTransparency = 1,
            ScrollBarThickness = 0,
            Size = UDim2.new(1, -116 - 138, 0, 34),
            ZIndex = 2,
            Parent = TopBar,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 4),
            Parent = Tabs,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, TabButtonsStyle.Padding),
            PaddingLeft = UDim.new(0, TabButtonsStyle.Padding),
            PaddingRight = UDim.new(0, TabButtonsStyle.Padding),
            PaddingTop = UDim.new(0, TabButtonsStyle.Padding),
            Parent = Tabs,
        })

        --// Container \\--
        Container = New("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            BackgroundColor3 = function()
                return Library:GetBetterColor(Library.Scheme.BackgroundColor, 1)
            end,
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            Name = "Container",
            Position = UDim2.new(1, 0, 0, 60),
            Size = UDim2.new(1, 0, 1, -80),
            Parent = MainFrame,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 0),
            PaddingLeft = UDim.new(0, 0),
            PaddingRight = UDim.new(0, 0),
            PaddingTop = UDim.new(0, 0),
            Parent = Container,
        })

        Library.WindowContainer = Container
    end

    --// Window Table \\--
    local Window = {}
    local Fading = false

    local function SetUICorner(UICorner, Corner, HalfValue)
        local Current = UICorner[Corner]
        if Current.Offset == 0 and Current.Scale == 0 then
            return
        end

        UICorner[Corner] = HalfValue
    end

    function Window:ChangeTitle(title)
        assert(typeof(title) == "string", "Expected string for title got: " .. typeof(title))

        WindowTitle.Text = title
        WindowInfo.Title = title
        RefreshWindowTitleSize()
    end

    function Window:RefreshTitleSize()
        RefreshWindowTitleSize()
    end

    function Window:SetBackgroundImage(Image: string)
        local ValidIcon = false

        if typeof(Image) == "string" then
            local BackgroundIcon = Library:GetCustomIcon(Image)

            if BackgroundIcon then
                ValidIcon = true

                FillInstance(ImageContent(BackgroundIcon), BackgroundImage)
            elseif Image:match("http://") or Image:match("https://") then
                local RawFileName = Image:match("(.+)%..+$")
                local _, Domain = Image:match("^(https?://)([^/]+)");

                if RawFileName and Domain then
                    local Extention = string.sub(Image, #RawFileName + 1, #Image)
                    local FileNamePos = RawFileName:gsub("\\", "/"):find("/[^/]*$")
                    local FileName = FileNamePos and Image:sub(FileNamePos + 1) or nil

                    if FileName then
                        ValidIcon = true

                        local AssetName = Domain .. FileName
                        if #AssetName > 255 then
                            local NewLength = 255 - #Domain - #Extention
                            if NewLength < 0 then
                                AssetName = Domain .. Extention
                            else
                                AssetName = Domain .. string.sub(FileName:sub(1, #FileName - #Extention), 1, NewLength) .. Extention
                            end
                        end

                        if CustomImageManagerAssets[FileName] == nil then
                            CustomImageManager.AddAsset(FileName, 0, Image)
                        else
                            CustomImageManager.DownloadAsset(FileName, true)
                        end

                        FillInstance(ImageContent({ Url = CustomImageManager.GetAsset(FileName) }), BackgroundImage)
                    end
                end
            end
        end

        if not ValidIcon then
            FillInstance(ImageContent(nil), BackgroundImage)
        end

        HasBackgroundImage = ValidIcon
        WindowInfo.BackgroundImage = Image
    end

    function Window:SetFooter(Footer: string)
        assert(typeof(Footer) == "string", "Expected string for footer got: " .. typeof(Footer))

        FooterLabel.Text = Footer
        WindowInfo.Footer = Footer
    end

    function Window:SetAlwaysOnTop(Enabled: boolean)
        WindowInfo.AlwaysOnTop = Enabled == true
        SetAlwaysOnTop(Library.ScreenGui, WindowInfo.AlwaysOnTop)
    end

    function Window:SetSnapping(Enabled: boolean, Distance: number?, Margin: number?, AvoidCoreGui: boolean?)
        WindowInfo.Snapping = Enabled == true
        WindowSnapConfig.Enabled = WindowInfo.Snapping

        if Distance then
            WindowInfo.SnapDistance = math.max(0, Distance)
            WindowSnapConfig.Distance = WindowInfo.SnapDistance
        end

        if Margin then
            WindowInfo.SnapMargin = math.max(0, Margin)
            WindowSnapConfig.Margin = WindowInfo.SnapMargin
        end

        if AvoidCoreGui ~= nil then
            WindowInfo.SnapAvoidCoreGui = AvoidCoreGui == true
            WindowSnapConfig.AvoidCoreGui = WindowInfo.SnapAvoidCoreGui
        end
    end

    function Window:SetCornerRadius(Radius: number)
        assert(typeof(Radius) == "number", "Expected number for Radius got: " .. typeof(Radius))
        Radius = math.min(Radius, 20)

        local RadiusHalf = UDim.new(0, Radius / 2)
        local RadiusUDim = UDim.new(0, Radius)
        local HalfCurrent = Library.CornerRadius / 2

        for _, UICorner in Library.Corners do
            if math.abs(UICorner.CornerRadius.Offset - HalfCurrent) < 0.001 then
                UICorner.CornerRadius = RadiusHalf
            else
                UICorner.CornerRadius = RadiusUDim
            end
        end

        for _, UICorner in Library.SpecificCorners do
            SetUICorner(UICorner, "TopRightRadius", RadiusHalf)
            SetUICorner(UICorner, "TopLeftRadius", RadiusHalf)
            SetUICorner(UICorner, "BottomRightRadius", RadiusHalf)
            SetUICorner(UICorner, "BottomLeftRadius", RadiusHalf)
        end

        Library.CornerRadius = Radius
        WindowInfo.CornerRadius = Radius

        if ResizeButton then
            ResizeButton.Position = UDim2.new(1, -Radius / 4, 0, 0)
        end
        if BottomBackgroundCorner then
            BottomBackground.Size = UDim2.new(1, 0, 0, math.max(20, Radius * 2))
            BottomBackgroundCorner.BottomLeftRadius = RadiusUDim
            BottomBackgroundCorner.BottomRightRadius = RadiusUDim
        end

        for _, Menu in Library.ContextMenus do
            if Menu.Destroyed then
                continue
            end

            if typeof(Menu.ActiveCallback) ~= "function" then
                continue
            end

            if not Menu.Active then
                local HolderActive = false
                for _, Other in Library.ContextMenus do
                    if Other == Menu then 
                        continue
                    end
   
                    if Other.Active and Other.Holder == Menu.Holder then
                        HolderActive = true
                        break
                    end
                end

                if HolderActive then
                    continue
                end

                Menu.ActiveCallback(false)
                continue
            end

            Menu.ActiveCallback(true)
        end

        for _, Option in Options do
            if Option.Type == "Dropdown" and Option.RefreshPool then
                Option:RefreshPool()
            end
        end

        for _, Tab in Library.Tabs do
            if Tab.IsKeyTab then
                continue
            end

            for _, Tabbox in Tab.Tabboxes do
                Tabbox:UpdateCorners()
            end
        end
    end

    function Window:SetAnimations(Animations: { [string]: boolean }?, TabTransitionTime: number?, TabSwipeOffset: number?, TabSwipeFrom: ("left" | "right" | "top" | "bottom" | string)?)
        if typeof(Animations) == "table" then
            WindowInfo.Animations = Animations
            Library.Animations = Animations
        end

        if typeof(TabTransitionTime) == "number" then
            local TweenInfo = TweenInfo.new(
                math.max(0, TabTransitionTime or 0.22),
                Enum.EasingStyle.Quad,
                Enum.EasingDirection.Out
            )

            WindowInfo.TabTransitionInfo = TweenInfo
            Library.TabTransitionInfo = TweenInfo
        end

        if typeof(TabSwipeOffset) == "number" then
            TabSwipeOffset = math.max(1, TabSwipeOffset)

            WindowInfo.TabSwipeOffset = TabSwipeOffset
            Library.TabSwipeOffset = TabSwipeOffset
        end

        if typeof(TabSwipeFrom) == "string" then
            TabSwipeFrom = string.lower(TabSwipeFrom)

            WindowInfo.TabSwipeFrom = TabSwipeFrom
            Library.TabSwipeFrom = TabSwipeFrom
        end
    end

    local function ApplyCompact()
        IsCompact = Window:GetSidebarWidth() == WindowInfo.SidebarCompactWidth
        if WindowInfo.DisableCompactingSnap then
            IsCompact = Window:GetSidebarWidth() <= WindowInfo.CompactWidthActivation
        end

        WindowTitle.Visible = not IsCompact
        if not WindowInfo.Icon then
            WindowIcon.Visible = IsCompact
        end

        for _, Button in Library.TabButtons do
            if not Button.Icon then
                continue
            end

            Button.Label.Visible = not IsCompact
            Button.Padding.PaddingBottom = UDim.new(0, IsCompact and 6 or 11)
            Button.Padding.PaddingLeft = UDim.new(0, IsCompact and 6 or 12)
            Button.Padding.PaddingRight = UDim.new(0, IsCompact and 6 or 12)
            Button.Padding.PaddingTop = UDim.new(0, IsCompact and 6 or 11)
            Button.Icon.SizeConstraint = IsCompact and Enum.SizeConstraint.RelativeXY or Enum.SizeConstraint.RelativeYY
        end
    end

    function Window:IsSidebarCompacted()
        return IsCompact
    end

    function Window:SetCompact(State)
        Window:SetSidebarWidth(State and WindowInfo.SidebarCompactWidth or LastExpandedWidth)
    end

    function Window:GetSidebarWidth()
        return LastExpandedWidth
    end

    function Window:SetSidebarWidth(Width)
        Width = math.clamp(Width, 48, MainFrame.Size.X.Offset - WindowInfo.MinContainerWidth - 1)

        -- tabs sit in the top bar, so there is no sidebar to resize
        LastExpandedWidth = Width
    end

    function Window:ShowTabInfo(Name, Description)
        CurrentTabLabel.Text = Name
        CurrentTabDescription.Text = Description or ""
        FooterLabel.Text = if typeof(Description) == "string" and Description ~= "" then Description else WindowInfo.Footer
    end

    function Window:HideTabInfo()
        FooterLabel.Text = WindowInfo.Footer
    end

    -- top bar button for key tabs and custom tabs
    local function BuildTopTab(Name, Icon, Order)
        local TabButton = New("TextButton", {
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = "AccentColor",
            BackgroundTransparency = 1,
            LayoutOrder = Order,
            Size = UDim2.fromOffset(0, 34),
            Text = "",
            Parent = Tabs,
        })
        New("UICorner", { CornerRadius = UDim.new(0, 9), Parent = TabButton })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 6),
            Parent = TabButton,
        })
        New("UIPadding", { PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 11), Parent = TabButton })

        local TabLabel = New("TextLabel", { Name = "LiliumLabel",
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            LayoutOrder = 2,
            Size = UDim2.fromOffset(0, 16),
            Text = Name,
            TextSize = 14,
            TextTransparency = 0.35,
            Parent = TabButton,
        })

        local TabIcon
        if Icon then
            TabIcon = Library:CreateIcon(Icon, { Name = "LiliumIcon",
                ImageColor3 = Icon.Custom and "WhiteColor" or "FontColor",
                ImageTransparency = 0.35,
                LayoutOrder = 1,
                Size = UDim2.fromOffset(16, 16),
                Parent = TabButton,
            })
        end

        -- dark text while the white background shows
        TabButton:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function()
            local Key = TabButton.BackgroundTransparency < 0.5 and "BackgroundColor" or "FontColor"
            TabLabel.TextColor3 = Library.Scheme[Key]
            Library.Registry[TabLabel].TextColor3 = Key
            if TabIcon and not Icon.Custom then
                SetIconProperties(TabIcon, { ImageColor3 = Key })
            end
        end)

        return TabButton, TabLabel, TabIcon
    end

    local function CreateTab(ParentTab, ...)
        local Name = nil
        local Icon = nil
        local Description = nil
        local Tooltip = nil
        local Order = nil
        local HasSubTabs = false

        if select("#", ...) == 1 and typeof(...) == "table" then
            local Info = select(1, ...)
            Name = Info.Name or "Tab"
            Icon = Info.Icon
            Description = Info.Description
            Tooltip = Info.Tooltip
            Order = Info.Order
            HasSubTabs = Info.SubTabs == true and ParentTab == nil
        else
            Name = select(1, ...)
            Icon = select(2, ...)
            Description = select(3, ...)
            Order = select(4, ...)
        end

        if not tonumber(Order) then
            Order = if ParentTab then ParentTab.SubTabCount + 1 else #Tabs:GetChildren()
        end

        local TabKey = if ParentTab then ParentTab.Name .. "/" .. Name else Name

        local TabButton: TextButton
        local TabIndicator
        local TabStroke
        local TabLabel
        local TabIcon

        local TabContainer
        local TabLeft
        local TabRight

        local SubTabBar
        local SubTabHolder

        Icon = Library:GetCustomIcon(Icon)
        if ParentTab then
            TabButton = New("TextButton", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundColor3 = "MainColor",
                LayoutOrder = Order,
                Size = UDim2.fromScale(0, 1),
                Text = "",
                Parent = ParentTab.SubTabBar,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = TabButton,
                })
            )

            TabStroke = New("UIStroke", {
                Color = "OutlineColor",
                Parent = TabButton,
            })
            Library:AddToRegistry(TabStroke, {
                Color = function()
                    return if ParentTab.ActiveSubTab and ParentTab.ActiveSubTab.Button == TabButton then Library.Scheme.AccentColor else Library.Scheme.OutlineColor
                end,
            })

            New("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                PaddingRight = UDim.new(0, 8),
                Parent = TabButton,
            })
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                Padding = UDim.new(0, 6),
                SortOrder = Enum.SortOrder.LayoutOrder,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Parent = TabButton,
            })

            if Icon then
                TabIcon = Library:CreateIcon(Icon, {
                    ImageColor3 = Icon.Custom and "WhiteColor" or "AccentColor",
                    ImageTransparency = 0.5,
                    LayoutOrder = 1,
                    Size = UDim2.fromOffset(16, 16),
                    Parent = TabButton,
                })
            end

            TabLabel = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                LayoutOrder = 2,
                Size = UDim2.fromOffset(0, 16),
                Text = Name,
                TextSize = 14,
                TextTransparency = 0.5,
                Parent = TabButton,
            })
        else
            TabButton = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                AutomaticSize = Enum.AutomaticSize.X,
                Size = UDim2.fromOffset(0, 34),
                Text = "",
                LayoutOrder = Order,
                Parent = Tabs,
            })
            New("UICorner", {
                CornerRadius = UDim.new(0, 9),
                Parent = TabButton,
            })
            TabButton.BackgroundColor3 = Library.Scheme.AccentColor
            Library.Registry[TabButton].BackgroundColor3 = "AccentColor"
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 6),
                Parent = TabButton,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 11),
                PaddingRight = UDim.new(0, 11),
                Parent = TabButton,
            })

            TabLabel = New("TextLabel", { Name = "LiliumLabel",
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                LayoutOrder = 2,
                Size = UDim2.fromOffset(0, 16),
                Text = Name,
                TextSize = 14,
                TextTransparency = 0.35,
                Parent = TabButton,
            })

            if Icon then
                TabIcon = Library:CreateIcon(Icon, { Name = "LiliumIcon",
                    ImageColor3 = Icon.Custom and "WhiteColor" or "FontColor",
                    ImageTransparency = 0.35,
                    LayoutOrder = 1,
                    Size = UDim2.fromOffset(16, 16),
                    Parent = TabButton,
                })
            end
        end

        --// Tab Container \\--
        TabContainer = New("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0, 0),
            Size = UDim2.fromScale(1, 1),
            Visible = false,
            Parent = if ParentTab then ParentTab.SubTabHolder else Container,
        })

        if HasSubTabs then
            SubTabBar = New("ScrollingFrame", {
                AutomaticCanvasSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                Position = UDim2.fromOffset(2, 5),
                ScrollBarThickness = 0,
                ScrollingDirection = Enum.ScrollingDirection.X,
                Size = UDim2.new(1, -4, 0, 30),
                Parent = TabContainer,
            })
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                Padding = UDim.new(0, 8),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = SubTabBar,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 3),
                PaddingLeft = UDim.new(0, 1),
                PaddingRight = UDim.new(0, 1),
                PaddingTop = UDim.new(0, 3),
                Parent = SubTabBar,
            })

            Library:MakeLine(TabContainer, {
                Position = UDim2.fromOffset(-6, 40),
                Size = UDim2.new(1, 12, 0, 1),
            })

            SubTabHolder = New("Frame", {
                BackgroundTransparency = 1,
                ClipsDescendants = true,
                Position = UDim2.fromOffset(0, 41),
                Size = UDim2.new(1, 0, 1, -41),
                Parent = TabContainer,
            })
        else
            TabLeft = New("ScrollingFrame", {
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                ScrollBarImageTransparency = 1,
                ScrollBarThickness = 0,
                Size = UDim2.new(0.5, -3, 1, 0),
                Parent = TabContainer,
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 2),
                Parent = TabLeft,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 2),
                PaddingLeft = UDim.new(0, 2),
                PaddingRight = UDim.new(0, 2),
                PaddingTop = UDim.new(0, 2),
                Parent = TabLeft,
            })
            do
                New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = -1,
                    Parent = TabLeft,
                })
                New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = 1,
                    Parent = TabLeft,
                })
            end

            TabRight = New("ScrollingFrame", {
                AnchorPoint = Vector2.new(1, 0),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                Position = UDim2.fromScale(1, 0),
                ScrollBarImageTransparency = 1,
                ScrollBarThickness = 0,
                Size = UDim2.new(0.5, -3, 1, 0),
                Parent = TabContainer,
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 2),
                Parent = TabRight,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 2),
                PaddingLeft = UDim.new(0, 2),
                PaddingRight = UDim.new(0, 2),
                PaddingTop = UDim.new(0, 2),
                Parent = TabRight,
            })
            do
                New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = -1,
                    Parent = TabRight,
                })
                New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = 1,
                    Parent = TabRight,
                })
            end
        end

        --// Tab Table \\--
        local Tab = {
            Name = Name,
            Description = Description,

            Tooltip = Tooltip,
            TooltipTable = nil,

            Connections = {},
            Destroyed = false,

            Window = Window,
            ParentTab = ParentTab,
            IsSubTab = ParentTab ~= nil,

            Button = TabButton,
            Container = TabContainer,
            Sides = {
                TabLeft,
                TabRight,
            },
            WarningBox = {
                IsNormal = false,
                LockSize = false,
                Visible = false,
                Title = "WARNING",
                Text = "",
            },

            Groupboxes = {},
            Tabboxes = {},
            DependencyGroupboxes = {},

            --// Sub Tabs \\--
            HasSubTabs = HasSubTabs,
            SubTabBar = SubTabBar,
            SubTabHolder = SubTabHolder,

            SubTabs = {},
            SubTabCount = 0,
            ActiveSubTab = nil,
            PreviousSubTab = nil,
        }

        --// Warning Box \\--
        local WarningBoxHolder = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(0, 7),
            Size = UDim2.fromScale(1, 0),
            Visible = false,
            Parent = TabContainer,
        })

        local WarningBox
        local WarningBoxOutline
        local WarningBoxShadowOutline
        local WarningBoxScrollingFrame
        local WarningTitle
        local WarningStroke
        local WarningText
        do
            WarningBox = New("Frame", {
                BackgroundColor3 = Color3.fromRGB(127, 0, 0),
                Position = UDim2.fromOffset(2, 0),
                Size = UDim2.new(1, -5, 0, 0),
                Parent = WarningBoxHolder,
            })
            Library:AddToRegistry(WarningBox, {
                BackgroundColor3 = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.BackgroundColor or Color3.fromRGB(127, 0, 0)
                end
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                    Parent = WarningBox,
                })
            )
            WarningBoxOutline, WarningBoxShadowOutline = Library:AddOutline(WarningBox)
            Library:AddToRegistry(WarningBoxOutline, {
                Color = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.OutlineColor or Color3.fromRGB(255, 50, 50)
                end
            })
            Library:AddToRegistry(WarningBoxShadowOutline, {
                Color = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.DarkColor or Color3.fromRGB(85, 0, 0)
                end
            })

            WarningBoxScrollingFrame = New("ScrollingFrame", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Size = UDim2.fromScale(1, 1),
                CanvasSize = UDim2.new(0, 0, 0, 0),
                ScrollBarThickness = 3,
                ScrollingDirection = Enum.ScrollingDirection.Y,
                Parent = WarningBox,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 4),
                PaddingLeft = UDim.new(0, 6),
                PaddingRight = UDim.new(0, 6),
                PaddingTop = UDim.new(0, 4),
                Parent = WarningBoxScrollingFrame,
            })

            WarningTitle = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -4, 0, 14),
                Text = "",
                TextColor3 = Color3.fromRGB(255, 50, 50),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = WarningBoxScrollingFrame,
            })
            Library:AddToRegistry(WarningTitle, {
                TextColor3 = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.FontColor or Color3.fromRGB(255, 50, 50)
                end
            })

            WarningStroke = New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = Color3.fromRGB(169, 0, 0),
                LineJoinMode = Enum.LineJoinMode.Miter,
                Parent = WarningTitle,
            })
            Library:AddToRegistry(WarningStroke, {
                Color = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.OutlineColor or Color3.fromRGB(169, 0, 0)
                end
            })

            WarningText = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(0, 16),
                Size = UDim2.new(1, -4, 0, 0),
                Text = "",
                TextSize = 14,
                TextWrapped = true,
                Parent = WarningBoxScrollingFrame,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
            })

            New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = GetTextStrokeColor,
                LineJoinMode = Enum.LineJoinMode.Miter,
                Parent = WarningText,
            })
        end

        --// Tab Handlers \\--
        function Tab:UpdateWarningBox(Info)
            if HasSubTabs then
                error(string.format("Tab '%s' uses SubTabs, update the warning box of a subtab instead", Name))
            end

            if typeof(Info.IsNormal) == "boolean" then
                Tab.WarningBox.IsNormal = Info.IsNormal
            end
            if typeof(Info.LockSize) == "boolean" then
                Tab.WarningBox.LockSize = Info.LockSize
            end
            if typeof(Info.Visible) == "boolean" then
                Tab.WarningBox.Visible = Info.Visible
            end
            if typeof(Info.Title) == "string" then
                Tab.WarningBox.Title = Info.Title
            end
            if typeof(Info.Text) == "string" then
                Tab.WarningBox.Text = Info.Text
            end

            WarningBoxHolder.Visible = Tab.WarningBox.Visible
            WarningTitle.Text = Tab.WarningBox.Title
            WarningText.Text = Tab.WarningBox.Text
            Tab:Resize(true)

            WarningBox.BackgroundColor3 = Library.Registry[WarningBox].BackgroundColor3()
            WarningBoxShadowOutline.Color = Library.Registry[WarningBoxShadowOutline].Color()
            WarningBoxOutline.Color = Library.Registry[WarningBoxOutline].Color()
            WarningTitle.TextColor3 = Library.Registry[WarningTitle].TextColor3()
            WarningStroke.Color = Library.Registry[WarningStroke].Color()
        end

        function Tab:RefreshSides()
            if HasSubTabs then
                if Tab.ActiveSubTab then
                    Tab.ActiveSubTab:RefreshSides()
                end

                return
            end

            local Offset = WarningBoxHolder.Visible and WarningBox.Size.Y.Offset + 8 or 0
            local Width = TabContainer.AbsoluteSize.X / Library.DPIScale

            if Width > 0 and Width < 440 then
                -- move the right cards under the left ones
                for _, Child in TabRight:GetChildren() do
                    if Child:IsA("GuiObject") and Child.LayoutOrder == 0 then
                        Child:SetAttribute("LiliumRight", true)
                        Child.Parent = TabLeft
                    end
                end
                TabLeft.Position = UDim2.fromOffset(0, Offset)
                TabLeft.Size = UDim2.new(1, 0, 1, -Offset)
                TabRight.Visible = false
                return
            end

            if not TabRight.Visible then
                for _, Child in TabLeft:GetChildren() do
                    if Child:GetAttribute("LiliumRight") then
                        Child.Parent = TabRight
                    end
                end
                TabRight.Visible = true
            end
            local LeftWidth = math.floor(Width / 2 - 3)

            TabLeft.Position = UDim2.fromOffset(0, Offset)
            TabLeft.Size = UDim2.new(0, LeftWidth, 1, -Offset)

            TabRight.Position = UDim2.new(1, 0, 0, Offset)
            TabRight.Size = UDim2.new(0, Width - LeftWidth - 6, 1, -Offset)
        end
        table.insert(Tab.Connections, TabContainer:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() Tab:RefreshSides() end))
        if TabRight then
            -- cards added while in one-column mode get moved too
            table.insert(Tab.Connections, TabRight.ChildAdded:Connect(function() task.defer(function() if not Tab.Destroyed then Tab:RefreshSides() end end) end))
        end

        function Tab:Resize(ResizeWarningBox: boolean?)
            if ResizeWarningBox then
                local MaximumSize = math.floor((TabContainer.AbsoluteSize.Y / Library.DPIScale) / 3.25)
                local _, YText = Library:GetTextBounds(
                    WarningText.Text,
                    Library.Scheme.Font,
                    WarningText.TextSize,
                    WarningText.AbsoluteSize.X / Library.DPIScale
                )

                local YBox = 24 + YText
                if Tab.WarningBox.LockSize == true and YBox >= MaximumSize then
                    WarningBoxScrollingFrame.CanvasSize = UDim2.fromOffset(0, YBox)
                    YBox = MaximumSize
                else
                    WarningBoxScrollingFrame.CanvasSize = UDim2.fromOffset(0, 0)
                end

                WarningText.Size = UDim2.new(1, -4, 0, YText)
                WarningBox.Size = UDim2.new(1, -5, 0, YBox + 4)
            end

            Tab:RefreshSides()
        end

        local function AddTabbox(self, Info)
            Info = Library:Validate(Info, Templates.Tabbox)
            local ParentObj = self
            local IsNested = ParentObj.Type == "Groupbox" or ParentObj.Type == "SubTab"

            if typeof(Info.Side) == "string" then
                local lowerSide = string.lower(Info.Side)
                if not SideIndex[lowerSide] then
                    error(string.format("Invalid side: %s", Info.Side))
                end

                Info.Side = SideIndex[lowerSide]
            end

            local BoxHolder = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 0),
                Parent = if IsNested then ParentObj.Container else (Info.Side == 1 and TabLeft or TabRight),
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 6),
                Parent = BoxHolder,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 4),
                PaddingTop = UDim.new(0, 4),
                Parent = BoxHolder,
            })

            local TabboxHolder
            local TabboxButtons

            do
                TabboxHolder = New("ImageLabel", Library:CardProperties({
                    Size = UDim2.fromScale(1, 0),
                    Parent = BoxHolder,
                }))
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                        Parent = TabboxHolder,
                    })
                )
                Library:AddOutline(TabboxHolder)

                TabboxButtons = New("Frame", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 34),
                    Parent = TabboxHolder,
                })
                New("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalFlex = Enum.UIFlexAlignment.Fill,
                    Parent = TabboxButtons,
                })
            end

            local TotalTabs = 0
            local FirstTab
            local LastTab

            local Tabbox: any = {
                Type = "Tabbox",

                Connections = {},
                Destroyed = false,

                Visible = true,
                ActiveTab = nil,
                MaxHeight = Info.MaxHeight,

                BoxHolder = BoxHolder,
                Holder = TabboxHolder,
                Tabs = {},

                ParentBox = if IsNested then ParentObj else nil,
            }

            function Tabbox:UpdateCorners()
                for _, Tab in Tabbox.Tabs do
                    Tab:UpdateCorners()
                end
            end

            function Tabbox:Resize()
                if Tabbox.ActiveTab then
                    Tabbox.ActiveTab:Resize()
                end
            end

            function Tabbox:SetMaxHeight(MaxHeight: number?)
                if MaxHeight ~= nil then
                    assert(typeof(MaxHeight) == "number", "MaxHeight must be a number or nil")
                    assert(MaxHeight > 0, "MaxHeight must be higher than 0")
                end

                Tabbox.MaxHeight = MaxHeight
                Tabbox:Resize()
            end

            function Tabbox:AddTab(Name, IconName, MaxHeight)
                TotalTabs = TotalTabs + 1
                local TabIndex = TotalTabs

                LastTab = TabIndex
                if not FirstTab then
                    FirstTab = TabIndex
                end

                local IsNameEmpty = Name == nil or Trim(tostring(Name)) == ""
                local TabStoringIndex = IsNameEmpty and tostring(TabIndex) or Name

                local Button = New("TextButton", {
                    BackgroundColor3 = "MainColor",
                    BackgroundTransparency = 0,
                    Size = UDim2.fromOffset(0, 34),
                    Text = "",
                    Parent = TabboxButtons,
                })

                local ButtonCorner = New("UICorner", {
                    TopLeftRadius = UDim.new(0, WindowInfo.CornerRadius),
                    TopRightRadius = UDim.new(0, WindowInfo.CornerRadius),
                    BottomRightRadius = UDim.new(0, 0),
                    BottomLeftRadius = UDim.new(0, 0),
                    Parent = Button,
                }); table.insert(Library.SpecificCorners, ButtonCorner)

                local ButtonContent = New("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(0, 16),
                    Parent = Button,
                })
                New("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    Padding = UDim.new(0, 8),
                    Parent = ButtonContent,
                })

                local ButtonIcon
                local BoxIcon = Library:GetCustomIcon(IconName)
                if BoxIcon then
                    ButtonIcon = Library:CreateIcon(BoxIcon, {
                        ImageColor3 = BoxIcon.Custom and "WhiteColor" or "AccentColor",
                        ImageTransparency = 0.5,
                        Size = IsNameEmpty and UDim2.fromOffset(16, 16) or UDim2.fromOffset(18, 18),
                        Parent = ButtonContent,
                    })
                end

                local ButtonLabel
                if not IsNameEmpty then
                    ButtonLabel = New("TextLabel", {
                        AutomaticSize = Enum.AutomaticSize.X,
                        BackgroundTransparency = 1,
                        Size = UDim2.fromOffset(0, 16),
                        Text = Name,
                        TextSize = 15,
                        TextTransparency = 0.5,
                        Parent = ButtonContent,
                    })
                end

                local Line = Library:MakeLine(Button, {
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 0, 1, 1),
                    Size = UDim2.new(1, 0, 0, 1),
                })

                local Container = New("ScrollingFrame", {
                    AutomaticCanvasSize = Enum.AutomaticSize.None,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.fromOffset(0, 0),
                    Position = UDim2.fromOffset(0, 35),
                    ScrollBarImageTransparency = 1,
                    ScrollBarThickness = 0,
                    ScrollingEnabled = false,
                    Size = UDim2.new(1, 0, 1, -35),
                    Visible = false,
                    Parent = TabboxHolder,
                })
                local List = New("UIListLayout", {
                    Padding = UDim.new(0, 8),
                    Parent = Container,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 7),
                    PaddingLeft = UDim.new(0, 7),
                    PaddingRight = UDim.new(0, 7),
                    PaddingTop = UDim.new(0, 7),
                    Parent = Container,
                })

                local Tab = {
                    Type = "SubTab",
                    Name = Name,
                    MaxHeight = MaxHeight,

                    Connections = {},
                    Destroyed = false,

                    ButtonHolder = Button,
                    Container = Container,
                    ButtonCorner = ButtonCorner,

                    Tab = Tab,
                    Tabbox = Tabbox,

                    Elements = {},
                    DependencyBoxes = {},
                }

                function Tab:Show()
                    if Tabbox.ActiveTab then
                        Tabbox.ActiveTab:Hide()
                    end

                    Button.BackgroundTransparency = 1

                    if ButtonLabel then
                        ButtonLabel.TextTransparency = 0
                    end
                    if ButtonIcon then
                        SetIconProperties(ButtonIcon, { ImageTransparency = 0 })
                    end

                    Line.Visible = false

                    Container.Visible = true

                    Tabbox.ActiveTab = Tab
                    Tab:Resize()
                    Tabbox:RefreshPopOutPlaceholder()
                end

                function Tab:Hide()
                    Button.BackgroundTransparency = 0

                    if ButtonLabel then
                        ButtonLabel.TextTransparency = 0.5
                    end
                    if ButtonIcon then
                        SetIconProperties(ButtonIcon, { ImageTransparency = 0.5 })
                    end
                    Line.Visible = true
                    Container.Visible = false

                    Tabbox.ActiveTab = nil
                end

                function Tab:Resize()
                    if Tabbox.ActiveTab ~= Tab then
                        return
                    end

                    local ContentSize = (List.AbsoluteContentSize.Y / Library.DPIScale) + 14
                    local FrameSize = ContentSize
                    local TabMaxHeight = Tab.MaxHeight or Tabbox.MaxHeight
                    if Tabbox.PoppedOut then
                        FrameSize = math.min(ContentSize, GetPopOutBodyMaxHeight(Tabbox, 35))
                    elseif typeof(TabMaxHeight) == "number" then
                        FrameSize = math.min(ContentSize, math.max(TabMaxHeight - 35, 0))
                    end

                    local NeedsScroll = ContentSize > FrameSize + 1
                    Container.CanvasSize = UDim2.fromOffset(0, if NeedsScroll then ContentSize else 0)
                    Container.ScrollingEnabled = NeedsScroll
                    TabboxHolder.Size = UDim2.new(1, 0, 0, FrameSize + 35)

                    if IsNested then
                        ParentObj:Resize()
                    end
                end

                function Tab:SetMaxHeight(NewMaxHeight: number?)
                    if NewMaxHeight ~= nil then
                        assert(typeof(NewMaxHeight) == "number", "MaxHeight must be a number or nil")
                        assert(NewMaxHeight > 0, "MaxHeight must be higher than 0")
                    end

                    Tab.MaxHeight = NewMaxHeight
                    Tab:Resize()
                end

                function Tab:UpdateCorners()
                    local Radius = WindowInfo.CornerRadius

                    ButtonCorner.TopLeftRadius = UDim.new(0, TabIndex == FirstTab and Radius or 0)
                    ButtonCorner.TopRightRadius = UDim.new(0, TabIndex == LastTab and Radius or 0)
                end

                function Tab:Destroy()
                    Tab.Destroyed = true

                    if Tab.Connections then
                        for _, Connection in Tab.Connections do
                            Connection:Disconnect()
                        end
                    end

                    for _, Element in Tab.Elements do
                        if Element.Destroy then
                            Element:Destroy()
                        end
                    end

                    for _, SubDepbox in Tab.DependencyBoxes do
                        if SubDepbox.Destroy then
                            SubDepbox:Destroy()
                        end
                    end

                    if Container then
                        Container:Destroy()
                    end

                    if Button then
                        Button:Destroy()
                    end
                end

                --// Execution \\--
                if not Tabbox.ActiveTab then
                    Tab:Show()
                end

                Button.MouseButton1Click:Connect(Tab.Show)

                Tab.AddTabbox = AddTabbox
                setmetatable(Tab, BaseGroupbox)

                Tabbox.Tabs[TabStoringIndex] = Tab
                Tabbox:UpdateCorners()

                return Tab, TabStoringIndex
            end

            Library:MakeBoxPopOut(Tabbox, {
                Enabled = Info.PopOut ~= false,
                MaxPopOutHeight = Info.MaxPopOutHeight,
                PopOutWidth = Info.PopOutWidth,

                Header = TabboxButtons,
                Children = function()
                    return { TabboxHolder }
                end,

                After = function()
                    if Tabbox.ActiveTab then
                        Tabbox.ActiveTab:Resize()
                    end
                    if IsNested then
                        ParentObj:Resize()
                    end
                end,
            })

            function Tabbox:Destroy()
                if Tabbox.PoppedOut then
                    Tabbox:SetPoppedOut(false)
                end

                Tabbox.Destroyed = true

                if Tabbox.Connections then
                    for _, Connection in Tabbox.Connections do
                        Connection:Disconnect()
                    end
                end

                for _, Tab in Tabbox.Tabs do
                    if Tab.Destroy then
                        Tab:Destroy()
                    end
                end

                if TabboxHolder then
                    TabboxHolder:Destroy()
                end

                if BoxHolder then
                    BoxHolder:Destroy()
                end
            end

            if Info.Name then
                Tab.Tabboxes[Info.Name] = Tabbox
            else
                table.insert(Tab.Tabboxes, Tabbox)
            end

            return Tabbox
        end

        Tab.AddTabbox = function(self, Info)
            if HasSubTabs then
                error(string.format("Tab '%s' uses SubTabs, add tabboxes to a subtab instead", Name))
            end

            return AddTabbox(self, Info)
        end

        --// Deprecated - Use Tab:AddTabbox instead.
        --// Lilium banner card: Tab:AddBanner({ Side, Title, Text, Button, Light, Callback })
        function Tab:AddBanner(Info)
            assert(not HasSubTabs, "Add banners to a sub tab instead")
            Info = Info or {}

            local Light = Info.Light == true
            local Right = string.lower(tostring(Info.Side or "right")) == "right" or Info.Side == 2
            local Dark = Color3.fromRGB(17, 17, 18)
            local White = Color3.fromRGB(244, 244, 246)

            local BoxHolder = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 116),
                Parent = Right and TabRight or TabLeft,
            })
            local Card = New("Frame", {
                BackgroundColor3 = Color3.new(1, 1, 1),
                ClipsDescendants = true,
                Position = UDim2.fromOffset(0, 4),
                Size = UDim2.new(1, 0, 1, -8),
                Parent = BoxHolder,
            })
            New("UICorner", { CornerRadius = UDim.new(0, 12), Parent = Card })
            New("UIStroke", { Color = "OutlineColor", Parent = Card })
            New("UIGradient", {
                Color = if Light
                    then ColorSequence.new(White, Color3.fromRGB(186, 186, 195))
                    else ColorSequence.new(Color3.fromRGB(52, 52, 58), Color3.fromRGB(23, 23, 26)),
                Rotation = 20,
                Parent = Card,
            })
            if Library.LiliumLogo then
                New("ImageLabel", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    BackgroundTransparency = 1,
                    Image = Library.LiliumLogo,
                    ImageColor3 = Light and Color3.fromRGB(40, 40, 44) or Color3.new(1, 1, 1),
                    ImageTransparency = 0.15,
                    Position = UDim2.new(1, 10, 0.5, 0),
                    Size = UDim2.fromOffset(116, 116),
                    Parent = Card,
                })
            end

            local Title = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(14, 10),
                Size = UDim2.new(1, -120, 0, 18),
                Text = Info.Title or "Lilium",
                TextColor3 = Light and Dark or White,
                TextSize = 16,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Card,
            })
            local Body = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(14, 31),
                Size = UDim2.new(1, -120, 0, 32),
                Text = Info.Text or "",
                TextColor3 = Light and Dark or White,
                TextSize = 12,
                TextTransparency = 0.15,
                TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                Parent = Card,
            })
            local Action = New("TextButton", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundColor3 = Light and Dark or White,
                Position = UDim2.fromOffset(14, 70),
                Size = UDim2.fromOffset(0, 26),
                Text = Info.Button or "Open",
                TextColor3 = Light and White or Dark,
                TextSize = 13,
                Parent = Card,
            })
            New("UICorner", { CornerRadius = UDim.new(0, 7), Parent = Action })
            New("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), Parent = Action })
            Action.MouseButton1Click:Connect(function()
                Library:SafeCallback(Info.Callback or function() end)
            end)

            -- these colours are fixed, a theme change must not repaint them
            for _, Object in { Title, Body, Action } do
                Library:RemoveFromRegistry(Object)
            end

            return { Holder = BoxHolder, Title = Title, Body = Body, Button = Action }
        end

        function Tab:AddLeftTabbox(Name)
            return Tab:AddTabbox({ Side = 1, Name = Name })
        end

        --// Deprecated - Use Tab:AddTabbox instead.
        function Tab:AddRightTabbox(Name)
            return Tab:AddTabbox({ Side = 2, Name = Name })
        end

        function Tab:AddGroupbox(Info)
            if HasSubTabs then
                error(string.format("Tab '%s' uses SubTabs, add groupboxes to a subtab instead", Name))
            end

            Info = Library:Validate(Info, Templates.Groupbox)

            if typeof(Info.Side) == "string" then
                local lowerSide = string.lower(Info.Side)
                if not SideIndex[lowerSide] then
                    error(string.format("Invalid side: %s", Info.Side))
                end

                Info.Side = SideIndex[lowerSide]
            end

            local BoxHolder = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 0),
                Parent = (Info.Side == 1) and TabLeft or TabRight,
            })
            local BoxHolderList = New("UIListLayout", {
                Padding = UDim.new(0, 6),
                Parent = BoxHolder,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 4),
                PaddingTop = UDim.new(0, 4),
                Parent = BoxHolder,
            })

            local GroupboxHolder

            local GroupboxTop
            local GroupboxLabel
            local GroupboxDescription

            local GroupboxContainer
            local GroupboxList

            local GroupboxCollapseArrow
            local GroupboxLine

            do
                GroupboxHolder = New("ImageLabel", Library:CardProperties({
                    Size = UDim2.fromScale(1, 0),
                    Parent = BoxHolder,
                }))
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                        Parent = GroupboxHolder,
                    })
                )
                New("UIListLayout", {
                    Parent = GroupboxHolder,
                })
                Library:AddOutline(GroupboxHolder)

                GroupboxTop = New("Frame", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(1, 0),
                    Parent = GroupboxHolder,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 6),
                    PaddingLeft = UDim.new(0, 6),
                    PaddingRight = UDim.new(0, 6),
                    PaddingTop = UDim.new(0, 6),
                    Parent = GroupboxTop,
                })

                local BoxIcon = Library:GetCustomIcon(Info.IconName)
                if BoxIcon then
                    Library:CreateIcon(BoxIcon, {
                        AnchorPoint = Vector2.new(0, 0.5),
                        ImageColor3 = BoxIcon.Custom and "WhiteColor" or "AccentColor",
                        Position = UDim2.fromScale(0, 0.5),
                        Size = UDim2.fromOffset(22, 22),
                        Parent = GroupboxTop,
                    })
                end

                local RightInset = if Info.DisableCollapsing ~= true then 22 else 0
                local TextsFrame = New("Frame", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(BoxIcon and 24 or 0, 0),
                    Size = UDim2.new(1, -RightInset - (BoxIcon and 24 or 0), 0, 0),
                    Parent = GroupboxTop,
                })
                New("UIListLayout", {
                    Parent = TextsFrame,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 3),
                    PaddingLeft = UDim.new(0, 6),
                    PaddingRight = UDim.new(0, 6),
                    PaddingTop = UDim.new(0, 3),
                    Parent = TextsFrame,
                })

                GroupboxLabel = New("TextLabel", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(1, 0),
                    Text = Info.Name,
                    TextSize = 16,
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = TextsFrame,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 1),
                    Parent = GroupboxLabel,
                })

                GroupboxDescription = New("TextLabel", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(1, 0),
                    Text = Info.Description or "",
                    TextSize = 14,
                    TextTransparency = 0.5,
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Visible = (Info.Description ~= nil),
                    Parent = TextsFrame,
                })

                if Info.DisableCollapsing ~= true then
                    local Circle = New("Frame", {
                        AnchorPoint = Vector2.new(1, 0.5),
                        BackgroundColor3 = "MainColor",
                        Position = UDim2.fromScale(1, 0.5),
                        Size = UDim2.fromOffset(24, 24),
                        Parent = GroupboxTop,
                    })
                    New("UICorner", {
                        CornerRadius = UDim.new(1, 0),
                        Parent = Circle,
                    })
                end

                GroupboxCollapseArrow = Library:CreateIcon(ArrowIcon, {
                    Visible = Info.DisableCollapsing ~= true,
                    AnchorPoint = Vector2.new(1, 0.5),
                    ImageColor3 = "WhiteColor",
                    Position = UDim2.new(1, -4, 0.5, 0),
                    Rotation = 180,
                    Size = UDim2.fromOffset(16, 16),
                    ZIndex = 2,
                    Parent = GroupboxTop,
                }, true)

                GroupboxLine = Library:MakeLine(GroupboxHolder, {
                    LayoutOrder = 1,
                    Size = UDim2.new(1, 0, 0, 1),
                })
                GroupboxLine.BackgroundTransparency = 1

                GroupboxContainer = New("ScrollingFrame", {
                    AutomaticCanvasSize = Enum.AutomaticSize.None,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.fromOffset(0, 0),
                    LayoutOrder = 2,
                    ScrollBarImageTransparency = 1,
                    ScrollBarThickness = 0,
                    ScrollingEnabled = false,
                    Size = UDim2.fromScale(1, 0),
                    Parent = GroupboxHolder,
                })

                GroupboxList = New("UIListLayout", {
                    Padding = UDim.new(0, 8),
                    Parent = GroupboxContainer,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 7),
                    PaddingLeft = UDim.new(0, 7),
                    PaddingRight = UDim.new(0, 7),
                    PaddingTop = UDim.new(0, 7),
                    Parent = GroupboxContainer,
                })
            end

            local Groupbox: any = {
                Type = "Groupbox",

                Name = Info.Name,
                Description = Info.Description,

                Connections = {},
                Destroyed = false,

                Visible = true,
                Collapsed = false,
                MaxHeight = Info.MaxHeight,

                BoxHolder = BoxHolder,
                Holder = GroupboxHolder,
                Container = GroupboxContainer,

                Tab = Tab,
                DependencyBoxes = {},
                Elements = {}
            }

            local ResizeTween
            local CollapseArrowTween

            local function RefreshBoxHolderLayout()
                BoxHolder.AutomaticSize = Enum.AutomaticSize.None
                BoxHolder.Size = UDim2.new(1, 0, 0, BoxHolderList.AbsoluteContentSize.Y / Library.DPIScale + 8)
                BoxHolder.AutomaticSize = Enum.AutomaticSize.Y
            end
            Groupbox.RefreshBoxHolderLayout = RefreshBoxHolderLayout

            function Groupbox:Resize(Instant: boolean?)
                if ResizeTween then
                    StopTween(ResizeTween, true)
                    ResizeTween = nil
                end

                local CanAnimate = not Instant and Groupbox.LaidOut and (Groupbox.PoppedOut or IsTabShown(Tab))
                Groupbox.LaidOut = true

                local TopSize = (GroupboxTop.AbsoluteSize.Y / Library.DPIScale)
                local ContentSize = (GroupboxList.AbsoluteContentSize.Y / Library.DPIScale) + 14
                local ContainerSize = ContentSize
                if Groupbox.PoppedOut then
                    ContainerSize = math.min(ContainerSize, GetPopOutBodyMaxHeight(Groupbox, TopSize + 1))
                elseif typeof(Groupbox.MaxHeight) == "number" then
                    ContainerSize = math.min(ContainerSize, math.max(Groupbox.MaxHeight - TopSize - 1, 0))
                end

                local NeedsScroll = ContentSize > ContainerSize + 1
                GroupboxContainer.CanvasSize = UDim2.fromOffset(0, if NeedsScroll then ContentSize else 0)
                GroupboxContainer.ScrollingEnabled = NeedsScroll

                local TargetSize = UDim2.new(1, 0, 0, if Groupbox.Collapsed then TopSize else (TopSize + 1 + ContainerSize))
                GroupboxContainer.Size = UDim2.new(1, 0, 0, ContainerSize)
                GroupboxLine.Visible = not Groupbox.Collapsed

                if CanAnimate and Library.Animations and Library.Animations.Groupbox and GroupboxHolder.Size ~= TargetSize then
                    local TweenInfo = Library.GroupboxTweenInfo or TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                    local Tween = TweenService:Create(GroupboxHolder, TweenInfo, { Size = TargetSize })
                    ResizeTween = Tween

                    Tween.Completed:Once(function()
                        if ResizeTween == Tween then
                            StopTween(ResizeTween, true)
                            ResizeTween = nil
                        end

                        RefreshBoxHolderLayout()
                    end)

                    Tween:Play()
                else
                    GroupboxHolder.Size = TargetSize
                    RefreshBoxHolderLayout()
                end
            end

            table.insert(Groupbox.Connections, GroupboxList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                if Groupbox.Visible == false or Groupbox.Destroyed then
                    return
                end

                QueueResize(Groupbox)
            end))

            function Groupbox:SetDescription(Description: string | nil)
                Groupbox.Description = Description
                GroupboxDescription.Text = Description or ""
                GroupboxDescription.Visible = (Description ~= nil)

                QueueResize(Groupbox)
            end

            function Groupbox:SetCollapsed(Collapsed: boolean)
                if Info.DisableCollapsing == true then return end
                Groupbox.Collapsed = Collapsed

                if CollapseArrowTween then
                    StopTween(CollapseArrowTween, true)
                    CollapseArrowTween = nil
                end

                local TargetRotation = if Collapsed then 0 else 180

                GroupboxContainer.Visible = not Collapsed
                if Library.Animations and Library.Animations.Groupbox then
                    local TweenInfo = Library.GroupboxTweenInfo or TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
                    local Tween = TweenService:Create(GroupboxCollapseArrow, TweenInfo, { Rotation = TargetRotation })
                    CollapseArrowTween = Tween

                    Tween.Completed:Once(function()
                        if CollapseArrowTween == Tween then
                            StopTween(CollapseArrowTween, true)
                            CollapseArrowTween = nil
                        end
                    end)

                    Tween:Play()
                else
                    GroupboxCollapseArrow.Rotation = TargetRotation
                end

                QueueResize(Groupbox)
            end

            function Groupbox:ToggleCollapsed()
                if Info.DisableCollapsing == true then return end
                Groupbox:SetCollapsed(not Groupbox.Collapsed)
            end

            function Groupbox:SetMaxHeight(MaxHeight: number?)
                if MaxHeight ~= nil then
                    assert(typeof(MaxHeight) == "number", "MaxHeight must be a number or nil")
                    assert(MaxHeight > 0, "MaxHeight must be higher than 0")
                end

                Groupbox.MaxHeight = MaxHeight
                QueueResize(Groupbox)
            end

            Library:MakeBoxPopOut(Groupbox, {
                Enabled = Info.PopOut ~= false,
                MaxPopOutHeight = Info.MaxPopOutHeight,
                PopOutWidth = Info.PopOutWidth,

                Header = GroupboxTop,
                Children = function()
                    local Children = {}
                    for _, Child in BoxHolder:GetChildren() do
                        if Child:IsA("GuiObject") and Child ~= Groupbox.PopOutPlaceholder then
                            table.insert(Children, Child)
                        end
                    end
                    return Children
                end,

                Before = function()
                    GroupboxCollapseArrow.Visible = false
                end,
                After = function()
                    GroupboxCollapseArrow.Visible = Info.DisableCollapsing ~= true
                    QueueResize(Groupbox)
                end
            })

            function Groupbox:Destroy()
                if Groupbox.PoppedOut then
                    Groupbox:SetPoppedOut(false)
                end

                Groupbox.Destroyed = true

                if ResizeTween then
                    StopTween(ResizeTween, true)
                    ResizeTween = nil
                end

                if CollapseArrowTween then
                    StopTween(CollapseArrowTween, true)
                    CollapseArrowTween = nil
                end

                if Groupbox.Connections then
                    for _, Connection in Groupbox.Connections do
                        Connection:Disconnect()
                    end
                end

                for _, Element in Groupbox.Elements do
                    if Element.Destroy then
                        Element:Destroy()
                    end
                end
                table.clear(Groupbox.Elements)

                for _, SubDepbox in Groupbox.DependencyBoxes do
                    if SubDepbox.Destroy then
                        SubDepbox:Destroy()
                    end
                end
                table.clear(Groupbox.DependencyBoxes)

                if GroupboxHolder then
                    GroupboxHolder:Destroy()
                end

                if BoxHolder then
                    BoxHolder:Destroy()
                end
            end

            function Groupbox:SetVisible(Visible: boolean)
                Groupbox.Visible = Visible
                BoxHolder.Visible = Visible
                SyncPopOutVisibility(Groupbox)

                if Visible == true and Library.Searching then
                    QueueSearchUpdate()
                end
            end

            function Groupbox:Show()
                Groupbox:SetVisible(true)
            end

            function Groupbox:Hide()
                Groupbox:SetVisible(false)
            end

            if Info.DisableCollapsing ~= true then
                GroupboxCollapseArrow.MouseButton1Click:Connect(function()
                    Groupbox:ToggleCollapsed()
                end)
            end

            Groupbox.AddTabbox = AddTabbox
            setmetatable(Groupbox, BaseGroupbox)

            QueueResize(Groupbox)
            Tab.Groupboxes[Info.Name] = Groupbox

            if Info.Visible == false then
                Groupbox:Hide()
            end

            if Info.DisableCollapsing ~= true and Info.Collapsed == true then
                Groupbox:SetCollapsed(true)
            end

            return Groupbox
        end

        --// Deprecated - Use Tab:AddGroupbox instead.
        function Tab:AddLeftGroupbox(Name, IconName, Visible, Collapsed, DisableCollapsing)
            return Tab:AddGroupbox({ Side = 1, Name = Name, IconName = IconName, Visible = Visible, Collapsed = Collapsed, DisableCollapsing = DisableCollapsing })
        end

        --// Deprecated - Use Tab:AddGroupbox instead.
        function Tab:AddRightGroupbox(Name, IconName, Visible, Collapsed, DisableCollapsing)
            return Tab:AddGroupbox({ Side = 2, Name = Name, IconName = IconName, Visible = Visible, Collapsed = Collapsed, DisableCollapsing = DisableCollapsing })
        end

        local function IsActive()
            if ParentTab then
                return ParentTab.ActiveSubTab == Tab
            end

            return Library.ActiveTab == Tab
        end

        function Tab:Hover(Hovering)
            if IsActive() then
                return
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = Hovering and 0.15 or 0.35,
            }):Play()
            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = Hovering and 0.15 or 0.35 })
            end
        end

        function Tab:UpdateTabInfo()
            local SubTab = Tab.ActiveSubTab
            if SubTab then
                local Title = string.format('<font transparency="0.5">%s /</font> <b>%s</b>', Name, SubTab.Name)
                Window:ShowTabInfo(Title, SubTab.Description or Description)
            elseif Description then
                Window:ShowTabInfo(Name, Description)
            else
                Window:HideTabInfo()
            end
        end

        local function SetButtonActive(Active: boolean)
            if TabStroke then
                local StrokeTween = TweenService:Create(TabStroke, Library.TweenInfo, {
                    Color = Active and Library.Scheme.AccentColor or Library.Scheme.OutlineColor,
                })

                local Connection; Connection = StrokeTween.Completed:Connect(function(PlaybackState)
                    Connection:Disconnect()
                    if PlaybackState ~= Enum.PlaybackState.Completed or not Library.Registry[TabStroke] then
                        return
                    end

                    TabStroke.Color = Library.Registry[TabStroke].Color()
                end)

                StrokeTween:Play()
            else
                TweenService:Create(TabButton, Library.TweenInfo, {
                    BackgroundTransparency = Active and 0 or 1,
                }):Play()

                -- dark text on the white tab
                local Key = Active and "BackgroundColor" or "FontColor"
                TabLabel.TextColor3 = Library.Scheme[Key]
                Library.Registry[TabLabel].TextColor3 = Key
                if TabIcon and not (Icon and Icon.Custom) then
                    SetIconProperties(TabIcon, { ImageColor3 = Key })
                end
            end
            if TabIndicator then
                TweenService:Create(TabIndicator, Library.TweenInfo, {
                    BackgroundTransparency = Active and 0 or 1,
                }):Play()
            end
            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = Active and 0 or 0.35,
            }):Play()
            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = Active and 0 or 0.35 })
            end
        end

        function Tab:Show(KeepParent: boolean?)
            if ParentTab then
                if ParentTab.ActiveSubTab == Tab then
                    if not KeepParent and Library.ActiveTab ~= ParentTab then
                        ParentTab:Show()
                    end

                    return
                end

                local ParentActive = Library.ActiveTab == ParentTab
                if ParentTab.ActiveSubTab then
                    ParentTab.ActiveSubTab:Hide()
                end

                ParentTab.ActiveSubTab = Tab
                ParentTab.Sides = Tab.Sides
                SetButtonActive(true)

                if ParentActive then
                    FlushTabLayout(Tab)
                    Library:PlayTabAnimation(Tab, true, nil, ParentTab.PreviousSubTab)
                    Tab:RefreshSides()
                    ParentTab:UpdateTabInfo()

                    if Library.Searching then
                        Library:UpdateSearch(Library.SearchText)
                    end
                else
                    TabContainer.Position = UDim2.fromScale(0, 0)
                    TabContainer.Visible = true
                    Tab:RefreshSides()

                    if not KeepParent then
                        ParentTab:Show()
                    end
                end

                return
            end

            if Library.ActiveTab == Tab then
                return
            end

            if Library.ActiveTab then
                Library.ActiveTab:Hide()
            end

            SetButtonActive(true)
            Tab:UpdateTabInfo()

            Library.ActiveTab = Tab
            FlushTabLayout(Tab)

            Library:PlayTabAnimation(Tab, true)
            Tab:RefreshSides()

            if Library.Searching then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        function Tab:Hide()
            SetButtonActive(false)

            if ParentTab then
                Library:PlayTabAnimation(Tab, false)

                ParentTab.PreviousSubTab = Tab
                if ParentTab.ActiveSubTab == Tab then
                    ParentTab.ActiveSubTab = nil
                    ParentTab.Sides = {}
                end

                return
            end

            Library:PlayTabAnimation(Tab, false)
            Window:HideTabInfo()

            Library.PreviousTab = Tab
            Library.ActiveTab = nil
        end

        function Tab:SetVisible(Visible: boolean)
            TabButton.Visible = Visible

            if Visible or not IsActive() then
                return
            end

            Tab:Hide()

            if ParentTab then
                for _, SubTab in ParentTab.SubTabs do
                    if SubTab ~= Tab and SubTab.Button.Visible then
                        SubTab:Show()
                        break
                    end
                end
            end
        end

        function Tab:AddSubTab(...)
            if not HasSubTabs then
                error(string.format("Tab '%s' was not created with SubTabs = true", Name))
            end

            local SubTab = CreateTab(Tab, ...)
            Tab.SubTabCount += 1
            table.insert(Tab.SubTabs, SubTab)

            if not Tab.ActiveSubTab then
                SubTab:Show(true)
            end

            return SubTab
        end

        function Tab:SetOrder(NewOrder: number)
            Order = NewOrder
            TabButton.LayoutOrder = Order
        end

        function Tab:SetTooltip(Text: string?)
            Tab.Tooltip = Text

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            if typeof(Text) == "string" then
                Tab.TooltipTable = Library:AddTooltip(Text, nil, TabButton)
            end
        end

        function Tab:Destroy()
            Tab.Destroyed = true

            if Tab.Connections then
                for _, Connection in Tab.Connections do
                    Connection:Disconnect()
                end
            end

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            for _, Groupbox in Tab.Groupboxes do
                if Groupbox.Destroy then
                    Groupbox:Destroy()
                end
            end
            table.clear(Tab.Groupboxes)

            for _, Tabbox in Tab.Tabboxes do
                if Tabbox.Destroy then
                    Tabbox:Destroy()
                end
            end
            table.clear(Tab.Tabboxes)

            for _, DepGroupbox in Tab.DependencyGroupboxes do
                if DepGroupbox.Destroy then
                    DepGroupbox:Destroy()
                end
            end

            for Index = #Tab.SubTabs, 1, -1 do
                local SubTab = Tab.SubTabs[Index]
                if SubTab and not SubTab.Destroyed then
                    SubTab:Destroy()
                end
            end
            table.clear(Tab.SubTabs)

            if ParentTab then
                local SubIndex = table.find(ParentTab.SubTabs, Tab)
                if SubIndex then
                    table.remove(ParentTab.SubTabs, SubIndex)
                end

                if ParentTab.ActiveSubTab == Tab then
                    ParentTab.ActiveSubTab = nil
                    ParentTab.Sides = {}

                    local NextSubTab = ParentTab.SubTabs[1]
                    if NextSubTab then
                        NextSubTab:Show(true)
                    end

                    if Library.ActiveTab == ParentTab then
                        ParentTab:UpdateTabInfo()
                    end
                end
            end

            if TabContainer then
                TabContainer:Destroy()
            end

            if TabButton then
                for Index, Entry in Library.TabButtons do
                    if typeof(Entry) == "table" and Entry.Button == TabButton then
                        table.remove(Library.TabButtons, Index)
                        break
                    end
                end

                TabButton:Destroy()
            end

            Library.Tabs[TabKey] = nil
        end

        --// Execution \\--
        if typeof(Tooltip) == "string" then
            Tab.TooltipTable = Library:AddTooltip(Tooltip, nil, TabButton)
        end

        if not ParentTab and not Library.ActiveTab then
            Tab:Show()
        end

        TabButton.MouseEnter:Connect(function()
            Tab:Hover(true)
        end)
        TabButton.MouseLeave:Connect(function()
            Tab:Hover(false)
        end)
        TabButton.MouseButton1Click:Connect(function()
            Tab:Show()
        end)

        Library.Tabs[TabKey] = Tab

        return Tab
    end

    function Window:AddTab(...)
        return CreateTab(nil, ...)
    end

    function Window:AddKeyTab(...)
        local Name = nil
        local Icon = nil
        local Description = nil
        local Tooltip = nil
        local Order = nil

        if select("#", ...) == 1 and typeof(...) == "table" then
            local Info = select(1, ...)
            Name = Info.Name or "Tab"
            Icon = Info.Icon
            Description = Info.Description
            Tooltip = Info.Tooltip
            Order = Info.Order
        else
            Name = select(1, ...) or "Tab"
            Icon = select(2, ...)
            Description = select(3, ...)
            Order = select(4, ...)
        end

        if not tonumber(Order) then
            Order = #Tabs:GetChildren()
        end

        Icon = Icon or "key"

        local TabButton: TextButton
        local TabIndicator
        local TabLabel
        local TabIcon

        local TabContainer

        Icon = if Icon == "key" then KeyIcon else Library:GetCustomIcon(Icon)
        do
            TabButton, TabLabel, TabIcon = BuildTopTab(Name, Icon, Order)

            --// Tab Container \\--
            TabContainer = New("ScrollingFrame", {
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                ScrollBarThickness = 0,
                Position = UDim2.fromScale(0, 0),
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = Container,
            })
            New("UIListLayout", {
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                Padding = UDim.new(0, 8),
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Parent = TabContainer,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 1),
                PaddingRight = UDim.new(0, 1),
                Parent = TabContainer,
            })
        end

        --// Tab Table \\--
        local Tab = {
            Description = Description,
            IsKeyTab = true,

            Tooltip = Tooltip,
            TooltipTable = nil,

            Elements = {},

            Window = Window,
            Button = TabButton,
            Container = TabContainer
        }

        function Tab:AddKeyBox(Callback)
            assert(typeof(Callback) == "function", "Callback must be a function")

            local Holder = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(0.75, 0, 0, 21),
                Parent = TabContainer,
            })

            local Box = New("TextBox", {
                BackgroundColor3 = "MainColor",
                PlaceholderText = "Key",
                Size = UDim2.new(1, -71, 1, 0),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Holder,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                PaddingRight = UDim.new(0, 8),
                Parent = Box,
            })
            local BoxStroke = New("UIStroke", {
                Color = "OutlineColor",
                Parent = Box,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Box,
                })
            )

            Box.Focused:Connect(function()
                Library.Registry[BoxStroke].Color = "AccentColor"
                TweenService:Create(BoxStroke, Library.TweenInfo, {
                    Color = Library.Scheme.AccentColor,
                }):Play()
            end)

            Box.FocusLost:Connect(function()
                Library.Registry[BoxStroke].Color = "OutlineColor"
                TweenService:Create(BoxStroke, Library.TweenInfo, {
                    Color = Library.Scheme.OutlineColor,
                }):Play()
            end)

            local Button = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundColor3 = "MainColor",
                Position = UDim2.fromScale(1, 0),
                Size = UDim2.new(0, 63, 1, 0),
                Text = "Execute",
                TextSize = 14,
                TextTransparency = 0.4,
                Parent = Holder,
            })
            New("UIStroke", {
                Color = "OutlineColor",
                Parent = Button,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Button,
                })
            )

            Button.MouseEnter:Connect(function()
                TweenService:Create(Button, Library.TweenInfo, {
                    TextTransparency = 0,
                }):Play()
            end)

            Button.MouseLeave:Connect(function()
                TweenService:Create(Button, Library.TweenInfo, {
                    TextTransparency = 0.4,
                }):Play()
            end)

            Button.InputBegan:Connect(function(Input)
                if not IsClickInput(Input) then
                    return
                end

                if not Library:MouseIsOverFrame(Button, Input.Position) then
                    return
                end

                Callback(Box.Text)
            end)
        end

        function Tab:Destroy()
            if TabContainer then
                TabContainer:Destroy()
            end

            if TabButton then
                for Index, Entry in Library.TabButtons do
                    if typeof(Entry) == "table" and Entry.Button == TabButton then
                        table.remove(Library.TabButtons, Index)
                        break
                    end
                end

                TabButton:Destroy()
            end

            Library.Tabs[Name] = nil
        end

        function Tab:SetOrder(NewOrder: number)
            Order = NewOrder
            TabButton.LayoutOrder = Order
        end

        function Tab:RefreshSides() end
        function Tab:Resize() end
        function Tab:UpdateCorners() end

        function Tab:Hover(Hovering)
            if Library.ActiveTab == Tab then
                return
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = Hovering and 0.15 or 0.35,
            }):Play()
            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = Hovering and 0.15 or 0.35 })
            end
        end

        function Tab:Show()
            if Library.ActiveTab == Tab then
                return
            end

            if Library.ActiveTab then
                Library.ActiveTab:Hide()
            end

            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 0,
            }):Play()

            if TabIndicator then
                TweenService:Create(TabIndicator, Library.TweenInfo, {
                    BackgroundTransparency = 0,
                }):Play()
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0,
            }):Play()

            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = 0 })
            end

            Library:PlayTabAnimation(Tab, true)

            if Description then
                Window:ShowTabInfo(Name, Description)
            end

            Tab:RefreshSides()

            Library.ActiveTab = Tab

            if Library.Searching then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        function Tab:Hide()
            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 1,
            }):Play()

            if TabIndicator then
                TweenService:Create(TabIndicator, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                }):Play()
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0.35,
            }):Play()

            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = 0.35 })
            end

            Library:PlayTabAnimation(Tab, false)
            Window:HideTabInfo()

            Library.PreviousTab = Tab
            Library.ActiveTab = nil
        end

        function Tab:SetVisible(Visible: boolean)
            TabButton.Visible = Visible

            if not Visible and Library.ActiveTab == Tab then
                Tab:Hide()
            end
        end

        function Tab:SetTooltip(Text: string?)
            Tab.Tooltip = Text

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            if typeof(Text) == "string" then
                Tab.TooltipTable = Library:AddTooltip(Text, nil, TabButton)
            end
        end

        --// Execution \\--
        if typeof(Tooltip) == "string" then
            Tab.TooltipTable = Library:AddTooltip(Tooltip, nil, TabButton)
        end

        if not Library.ActiveTab then
            Tab:Show()
        end

        TabButton.MouseEnter:Connect(function()
            Tab:Hover(true)
        end)
        TabButton.MouseLeave:Connect(function()
            Tab:Hover(false)
        end)
        TabButton.MouseButton1Click:Connect(Tab.Show)

        Tab.Container = TabContainer
        setmetatable(Tab, BaseGroupbox)

        Library.Tabs[Name] = Tab

        return Tab
    end

    function Window:AddCustomTab(...)
        local Name = nil
        local Icon = nil
        local Description = nil
        local Tooltip = nil
        local Order = nil

        if select("#", ...) == 1 and typeof(...) == "table" then
            local Info = select(1, ...)
            Name = Info.Name or "Tab"
            Icon = Info.Icon
            Description = Info.Description
            Tooltip = Info.Tooltip
            Order = Info.Order
        else
            Name = select(1, ...) or "Tab"
            Icon = select(2, ...)
            Description = select(3, ...)
            Order = select(4, ...)
        end

        if not tonumber(Order) then
            Order = #Tabs:GetChildren()
        end

        local TabButton: TextButton
        local TabIndicator
        local TabLabel
        local TabIcon

        local TabContainer

        Icon = Library:GetCustomIcon(Icon)
        do
            TabButton, TabLabel, TabIcon = BuildTopTab(Name, Icon, Order)

            --// Tab Container \\--
            TabContainer = New("Frame", {
                BackgroundTransparency = 1,
                Position = UDim2.fromScale(0, 0),
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = Container,
            })
        end

        --// Tab Table \\--
        local Tab = {
            Name = Name,
            Description = Description,
            IsCustomTab = true,

            Tooltip = Tooltip,
            TooltipTable = nil,

            Connections = {},
            Destroyed = false,

            Window = Window,
            Button = TabButton,
            Container = TabContainer,
            Sides = {},

            Groupboxes = {},
            Tabboxes = {},
            DependencyGroupboxes = {},
        }

        function Tab:RefreshSides() end
        function Tab:Resize() end
        function Tab:UpdateCorners() end

        function Tab:Hover(Hovering)
            if Library.ActiveTab == Tab then
                return
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = Hovering and 0.15 or 0.35,
            }):Play()
            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = Hovering and 0.15 or 0.35 })
            end
        end

        function Tab:Show()
            if Library.ActiveTab == Tab then
                return
            end

            if Library.ActiveTab then
                Library.ActiveTab:Hide()
            end

            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 0,
            }):Play()

            if TabIndicator then
                TweenService:Create(TabIndicator, Library.TweenInfo, {
                    BackgroundTransparency = 0,
                }):Play()
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0,
            }):Play()

            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = 0 })
            end

            Library:PlayTabAnimation(Tab, true)

            if Description then
                Window:ShowTabInfo(Name, Description)
            end

            Library.ActiveTab = Tab

            if Library.Searching then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        function Tab:Hide()
            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 1,
            }):Play()

            if TabIndicator then
                TweenService:Create(TabIndicator, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                }):Play()
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0.35,
            }):Play()

            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = 0.35 })
            end

            Library:PlayTabAnimation(Tab, false)
            Window:HideTabInfo()

            Library.PreviousTab = Tab
            Library.ActiveTab = nil
        end

        function Tab:SetVisible(Visible: boolean)
            TabButton.Visible = Visible

            if not Visible and Library.ActiveTab == Tab then
                Tab:Hide()
            end
        end

        function Tab:SetOrder(NewOrder: number)
            Order = NewOrder
            TabButton.LayoutOrder = Order
        end

        function Tab:SetTooltip(Text: string?)
            Tab.Tooltip = Text

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            if typeof(Text) == "string" then
                Tab.TooltipTable = Library:AddTooltip(Text, nil, TabButton)
            end
        end

        function Tab:Destroy()
            Tab.Destroyed = true

            if Tab.Connections then
                for _, Connection in Tab.Connections do
                    Connection:Disconnect()
                end
            end

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            if Library.ActiveTab == Tab then
                Tab:Hide()
            end

            if TabContainer then
                TabContainer:Destroy()
            end

            if TabButton then
                for Index, Entry in Library.TabButtons do
                    if typeof(Entry) == "table" and Entry.Button == TabButton then
                        table.remove(Library.TabButtons, Index)
                        break
                    end
                end

                TabButton:Destroy()
            end

            Library.Tabs[Name] = nil
        end

        --// Execution \\--
        if typeof(Tooltip) == "string" then
            Tab.TooltipTable = Library:AddTooltip(Tooltip, nil, TabButton)
        end

        if not Library.ActiveTab then
            Tab:Show()
        end

        table.insert(Tab.Connections, TabButton.MouseEnter:Connect(function()
            Tab:Hover(true)
        end))
        table.insert(Tab.Connections, TabButton.MouseLeave:Connect(function()
            Tab:Hover(false)
        end))
        table.insert(Tab.Connections, TabButton.MouseButton1Click:Connect(Tab.Show))

        Library.Tabs[Name] = Tab

        return TabContainer, Tab
    end

    --// Lilium home tab: who you are, which game you are in, and hub news \\--
    -- Window:AddHomeTab({ Discord, Version, Updates = {}, IsPremium, SecondsLeft, Executions, OnPremium })
    local function FillHomeTab(Tab, Info)

        local Players = game:GetService("Players")
        local Player = Players.LocalPlayer
        local Panels = 0

        local function Panel(Box, Height)
            Panels += 1
            local Frame = New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) })
            Box:AddUIPassthrough("LiliumHome" .. Panels, { Instance = Frame, Height = Height })
            return Frame
        end

        local function Line(Parent, X, Y, Text, Size, Faded)
            return New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(X, Y),
                Size = UDim2.new(1, -X, 0, Size + 4),
                Text = Text,
                TextSize = Size,
                TextTransparency = Faded and 0.45 or 0,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Parent,
            })
        end

        local function Picture(Parent, Image, Size, Corner)
            local Label = New("ImageLabel", {
                BackgroundColor3 = "BackgroundColor",
                BackgroundTransparency = 0,
                Image = Image,
                Size = UDim2.fromOffset(Size, Size),
                Parent = Parent,
            })
            New("UICorner", { CornerRadius = Corner, Parent = Label })
            New("UIStroke", { Color = "OutlineColor", Parent = Label })
            return Label
        end

        local function Row(Parent, Y, Name, Value)
            Line(Parent, 0, Y, Name, 13, true)
            local Label = Line(Parent, 0, Y, Value, 13)
            Label.TextXAlignment = Enum.TextXAlignment.Right
            return Label
        end

        local function Copy(Text, Done)
            local Set = setclipboard or toclipboard
            if Set and pcall(Set, Text) then
                Library:Notify({ Title = "Lilium", Description = Done, Time = 3 })
            else
                Library:Notify({ Title = "Lilium", Description = Text, Time = 8 })
            end
        end

        local function Duration(Seconds)
            Seconds = math.max(0, math.floor(Seconds))
            local Days = math.floor(Seconds / 86400)
            local Hours = math.floor(Seconds % 86400 / 3600)
            local Minutes = math.floor(Seconds % 3600 / 60)
            if Days > 0 then
                return Days .. "d " .. Hours .. "h"
            elseif Hours > 0 then
                return Hours .. "h " .. Minutes .. "m"
            end
            return Minutes .. "m " .. (Seconds % 60) .. "s"
        end

        -- profile
        local Profile = Tab:AddLeftGroupbox("Profile")
        local Card = Panel(Profile, 168)
        Picture(Card, "rbxthumb://type=AvatarHeadShot&id=" .. Player.UserId .. "&w=150&h=150", 64, UDim.new(1, 0))
        Line(Card, 76, 4, Player.DisplayName, 17)
        Line(Card, 76, 26, "@" .. Player.Name, 13, true)
        Line(Card, 76, 46, Info.IsPremium and "Premium member" or "Free member", 12)

        local Executor = "Unknown"
        pcall(function()
            Executor = identifyexecutor() or Executor
        end)

        local TimeLeft = Info.SecondsLeft
        local function TimeText(Passed)
            if typeof(TimeLeft) ~= "number" then
                return "--"
            elseif TimeLeft == math.huge then
                return "Lifetime"
            end
            return Duration(TimeLeft - Passed)
        end

        local KeyTime = Row(Card, 80, "Key time left", TimeText(0))
        Row(Card, 102, "Executor", tostring(Executor))
        Row(Card, 124, "Account age", tostring(Player.AccountAge or "--") .. " days")
        Row(Card, 146, "Times run", tostring(Info.Executions or "--"))

        -- game
        local Game = Tab:AddRightGroupbox("Game")
        local GameCard = Panel(Game, 144)
        Picture(GameCard, "rbxthumb://type=GameIcon&id=" .. tostring(game.GameId) .. "&w=150&h=150", 64, UDim.new(0, 10))
        local GameName = Line(GameCard, 76, 4, "Loading...", 16)
        local Creator = Line(GameCard, 76, 26, "", 13, true)
        Line(GameCard, 76, 46, "Place " .. tostring(game.PlaceId), 12, true)
        local Count = Row(GameCard, 80, "Players", "--")
        local Session = Row(GameCard, 102, "Session", "0m 0s")
        Row(GameCard, 124, "Server", string.sub(tostring(game.JobId), 1, 8))

        task.spawn(function()
            local Success, Product = pcall(function()
                return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
            end)
            if Library.Unloaded then
                return
            end
            GameName.Text = Success and Product.Name or "Unknown game"
            Creator.Text = Success and Product.Creator and ("by " .. tostring(Product.Creator.Name)) or ""
        end)

        local Rejoin = Game:AddButton("Rejoin", function()
            pcall(function()
                game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, Player)
            end)
        end)
        Rejoin:AddButton("Copy server ID", function()
            Copy(tostring(game.JobId), "Server ID copied")
        end)

        -- hub
        do
            Tab:AddBanner({
                Side = "left",
                Title = "Discord",
                Text = "Updates, help and feedback.",
                Button = "Join Discord",
                Callback = function()
                    if Info.Discord then
                        Copy(Info.Discord, "Discord invite copied")
                    else
                        Library:Notify({ Title = "Lilium", Description = "Discord link is coming soon.", Time = 4 })
                    end
                end,
            })
        end
        if not Info.IsPremium then
            Tab:AddBanner({
                Side = "left",
                Title = "Premium",
                Text = "Skip the key system and support Lilium.",
                Button = "Get Premium",
                Light = true,
                Callback = function()
                    if Info.OnPremium then
                        Info.OnPremium()
                    elseif Info.Discord then
                        Copy(Info.Discord, "Discord invite copied. Open a ticket for Premium.")
                    else
                        Library:Notify({ Title = "Lilium", Description = "Premium is coming soon.", Time = 4 })
                    end
                end,
            })
        end

        local News = Tab:AddRightGroupbox("Lilium " .. tostring(Info.Version or ""))
        for _, Text in Info.Updates or { "Welcome to Lilium." } do
            News:AddLabel({ Text = "- " .. tostring(Text), DoesWrap = true })
        end
        Tab:AddRightGroupbox("Performance"):AddFPSGraph()

        -- one small update per second, only while the menu is open
        local Started = os.clock()
        task.spawn(function()
            while not Library.Unloaded and not Tab.Destroyed do
                if Library.Toggled then
                    local Passed = os.clock() - Started
                    Session.Text = Duration(Passed)
                    KeyTime.Text = TimeText(Passed)
                    Count.Text = #Players:GetPlayers() .. " / " .. tostring(Players.MaxPlayers or "?")
                end
                task.wait(1)
            end
        end)

        return Tab
    end

    local function FlowAuthValue(Name, Value)
        if Value ~= nil then
            return Value
        end
        local Success, Result = pcall(function()
            return getgenv()[Name]
        end)
        return Success and Result or nil
    end

    local HomeTab, HomeFilled, HomeButton

    function Window:AddHomeTab(Info)
        HomeTab = HomeTab or Window:AddTab("Home", "house")
        if HomeFilled then
            return HomeTab
        end
        HomeFilled = true

        local Data = {
            IsPremium = FlowAuthValue("LRM_IsUserPremium", LRM_IsUserPremium) == true,
            SecondsLeft = FlowAuthValue("LRM_SecondsLeft", LRM_SecondsLeft),
            Executions = FlowAuthValue("LRM_TotalExecutions", LRM_TotalExecutions),
        }
        for _, Source in { Library.HomeInfo, type(WindowInfo.Home) == "table" and WindowInfo.Home or {}, Info or {} } do
            for Key, Value in Source do
                if Value ~= "" then
                    Data[Key] = Value
                end
            end
        end

        FillHomeTab(HomeTab, Data)
        return HomeTab
    end

    -- every menu starts on Home; CreateWindow({ Home = false }) turns it off
    if WindowInfo.Home ~= false then
        HomeTab = Window:AddTab("Home", "house")

        -- Home sits next to the title, outside the scrolling tabs, so it is always there
        for _, Child in Tabs:GetChildren() do
            if Child:IsA("TextButton") then
                HomeButton = Child
            end
        end
        if HomeButton then
            HomeButton.ZIndex = 2
            HomeButton.Parent = TopBar
            local Layout = HomeButton:FindFirstChildOfClass("UIListLayout")
            if Layout then
                Layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
            end
        end
        -- filled a moment later, so a script can still call AddHomeTab with its own details
        task.defer(function()
            if not Library.Unloaded then
                Window:AddHomeTab()
            end
        end)
    end

    function Window:AddDialog(Idx, Info)
        Info = Library:Validate(Info, Templates.Dialog)

        local DialogFrame
        local DialogOverlay
        local DialogContainer
        local ButtonsHolder
        local FooterButtonsList = {}

        DialogOverlay = New("TextButton", {
            AutoButtonColor = false,
            BackgroundColor3 = "DarkColor",
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            Active = false,
            ZIndex = 9000,
            Visible = true,
            Parent = MainFrame,
        })
        TweenService:Create(DialogOverlay, Library.TweenInfo, {
            BackgroundTransparency = 0.5,
        }):Play()

        DialogFrame = New("TextButton", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "BackgroundColor",
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(300, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 1,
            Parent = DialogOverlay,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = DialogFrame,
            })
        )
        Library:AddOutline(DialogFrame)

        local InnerContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            ZIndex = 2,
            Parent = DialogFrame,
        })
        local DialogScale = New("UIScale", {
            Scale = 0.95,
            Parent = DialogFrame,
        })
        TweenService:Create(DialogScale, Library.TweenInfo, {
            Scale = 1
        }):Play()
        local _InnerPadding = New("UIPadding", {
            PaddingBottom = UDim.new(0, 15),
            PaddingLeft = UDim.new(0, 15),
            PaddingRight = UDim.new(0, 15),
            PaddingTop = UDim.new(0, 15),
            Parent = InnerContainer,
        })
        local _InnerLayout = New("UIListLayout", {
            Padding = UDim.new(0, 10),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = InnerContainer,
        })

        local HeaderContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 1,
            ZIndex = 2,
            Parent = InnerContainer,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = HeaderContainer,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 5),
            Parent = HeaderContainer,
        })

        local TitleRow = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 1,
            ZIndex = 2,
            Parent = HeaderContainer,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 6),
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = TitleRow,
        })

        if Info.Icon then
            local ParsedIcon = Library:GetCustomIcon(Info.Icon)
            if ParsedIcon then
                Library:CreateIcon(ParsedIcon, {
                    Size = UDim2.fromOffset(16, 16),
                    ImageColor3 = Info.TitleColor or "FontColor",
                    LayoutOrder = 1,
                    ZIndex = 2,
                    Parent = TitleRow,
                })
            end
        end

        local TitleLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = Info.Title,
            TextSize = 18,
            TextColor3 = Info.TitleColor or "FontColor",
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = 2,
            ZIndex = 2,
            Parent = TitleRow,
        })

        local DescriptionLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = Info.Description,
            TextSize = 14,
            TextTransparency = Info.DescriptionColor and 0 or 0.2,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = Info.DescriptionColor or "FontColor",
            TextWrapped = true,
            LayoutOrder = 2,
            ZIndex = 2,
            Parent = HeaderContainer,
        })

        DialogContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 4,
            ZIndex = 2,
            Parent = InnerContainer,
        })
        local _DialogContainerLayout = New("UIListLayout", {
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = DialogContainer,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 5),
            Parent = DialogContainer,
        })

        local _Sep2 = New("Frame", {
            BackgroundColor3 = "OutlineColor",
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 1),
            LayoutOrder = 5,
            ZIndex = 2,
            Parent = InnerContainer,
        })

        ButtonsHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 6,
            ZIndex = 2,
            Parent = InnerContainer,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            Wraps = true,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = ButtonsHolder,
        })
        New("UIPadding", {
            PaddingTop = UDim.new(0, 5),
            Parent = ButtonsHolder,
        })

        local Dialog = {
            Destroyed = false,
            Elements = {},
            Container = DialogContainer,
            OutsideClickDismiss = Info.OutsideClickDismiss,
        }

        function Dialog:Resize()
            local MaxWidth = (MainFrame.AbsoluteSize.X / Library.DPIScale) * 0.75
            local MinWidth = 400

            local TotalButtonWidth = 0
            local ButtonCount = 0
            local HasButtons = false

            for _, BtnWrap in FooterButtonsList do
                HasButtons = true
                ButtonCount = ButtonCount + 1
                TotalButtonWidth = TotalButtonWidth + BtnWrap.Container.Size.X.Offset
            end

            local TargetWidth = MinWidth
            if HasButtons then
                local RequiredWidth = TotalButtonWidth + ((ButtonCount - 1) * 8) + 30
                TargetWidth = math.max(MinWidth, math.min(RequiredWidth, MaxWidth))
            end

            DialogFrame.Size = UDim2.fromOffset(TargetWidth, 0)

            local _DescX, DescY = Library:GetTextBounds(DescriptionLabel.Text, Library.Scheme.Font, 14, TargetWidth - 30)
            DescriptionLabel.Size = UDim2.new(1, 0, 0, DescY)

            local HasElements = false
            for _, v in DialogContainer:GetChildren() do
                if not v:IsA("UIListLayout") and not v:IsA("UIPadding") then
                    HasElements = true
                    break
                end
            end
            DialogContainer.Visible = HasElements

            ButtonsHolder.Visible = HasButtons
            _Sep2.Visible = HasButtons
        end

        function Dialog:SetTitle(Title)
            TitleLabel.Text = Title
            Dialog:Resize()
        end

        function Dialog:SetDescription(Description)
            DescriptionLabel.Text = Description
            Dialog:Resize()
        end

        function Dialog:Dismiss()
            if Dialog.Destroyed then
                return
            end

            Dialog.Destroyed = true

            if Library.ActiveDialog == Dialog then
                Library.ActiveDialog = nil
            end

            for Index = #Dialog.Elements, 1, -1 do
                local Element = Dialog.Elements[Index]
                if Element and Element.Destroy then
                    Element:Destroy()
                end
            end
            table.clear(Dialog.Elements)

            local CloseTween = TweenService:Create(DialogScale, Library.TweenInfo, { Scale = 0.95 })
            TweenService:Create(DialogOverlay, Library.TweenInfo, { BackgroundTransparency = 1 }):Play()
            CloseTween:Play()

            task.delay(Library.TweenInfo.Time, function()
                DialogOverlay:Destroy()
            end)
            Library.Dialogues[Idx] = nil
        end

        DialogOverlay.MouseButton1Click:Connect(function()
            if Info.OutsideClickDismiss then
                Dialog:Dismiss()
            end
        end)

        function Dialog:RemoveFooterButton(ButtonIdx)
            if FooterButtonsList[ButtonIdx] then
                FooterButtonsList[ButtonIdx].Container:Destroy()
                FooterButtonsList[ButtonIdx] = nil
            end
        end

        function Dialog:SetButtonDisabled(ButtonIdx, Disabled)
            if FooterButtonsList[ButtonIdx] and type(FooterButtonsList[ButtonIdx].SetDisabled) == "function" then
                FooterButtonsList[ButtonIdx]:SetDisabled(Disabled)
            end
        end

        function Dialog:SetButtonOrder(ButtonIdx, Order)
            if FooterButtonsList[ButtonIdx] and FooterButtonsList[ButtonIdx].Container then
                FooterButtonsList[ButtonIdx].Container.LayoutOrder = Order
            end
        end

        function Dialog:AddFooterButton(ButtonIdx, ButtonInfo)
            Dialog:RemoveFooterButton(ButtonIdx)

            local WaitTime = ButtonInfo.WaitTime or 0

            local ButtonContainer = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(0, 26),
                LayoutOrder = ButtonInfo.Order or 0,
                ZIndex = 2,
                Parent = ButtonsHolder,
            })

            local BtnColor = "MainColor"
            local BtnOutline = "OutlineColor"
            local Variant = ButtonInfo.Variant or "Primary"

            if Variant == "Primary" then
                BtnColor = "FontColor"
                BtnOutline = "FontColor"
            elseif Variant == "Secondary" then
                BtnColor = "MainColor"
                BtnOutline = "OutlineColor"
            elseif Variant == "Destructive" then
                BtnColor = "DestructiveColor"
                BtnOutline = "DestructiveColor"
            elseif Variant == "Ghost" then
                BtnColor = "BackgroundColor"
                BtnOutline = "BackgroundColor"
            end

            local TextBtn = New("TextButton", {
                BackgroundColor3 = BtnColor,
                BorderColor3 = BtnOutline,
                BackgroundTransparency = WaitTime > 0 and 0.5 or 0,
                Size = UDim2.fromOffset(0, 26),
                Text = "",
                AutoButtonColor = false,
                ZIndex = 2,
                Parent = ButtonContainer,
            })
            Library:AddOutline(TextBtn)
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = TextBtn
                })
            )

            local _BtnPadding = New("UIPadding", {
                PaddingLeft = UDim.new(0, 15),
                PaddingRight = UDim.new(0, 15),
                Parent = TextBtn,
            })

            local TextColor = Library.Scheme.FontColor
            if Variant == "Primary" then
                TextColor = Library.Scheme.BackgroundColor
            elseif Variant == "Destructive" then
                TextColor = Color3.new(1, 1, 1)
            end

            local BtnLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = ButtonInfo.Title or ButtonIdx,
                TextColor3 = TextColor,
                TextTransparency = WaitTime > 0 and 0.5 or 0,
                TextSize = 14,
                ZIndex = 2,
                Parent = TextBtn,
            })

            local LabelX, _ = Library:GetTextBounds(BtnLabel.Text, Library.Scheme.Font, 14, 250)
            ButtonContainer.Size = UDim2.fromOffset(LabelX + 30, 26)
            TextBtn.Size = UDim2.fromOffset(LabelX + 30, 26)

            local ProgressBar
            if WaitTime > 0 then
                ProgressBar = New("Frame", {
                    BackgroundColor3 = "AccentColor",
                    BorderSizePixel = 0,
                    Position = UDim2.new(0, 0, 1, -2),
                    Size = UDim2.new(0, 0, 0, 2),
                    ZIndex = 2,
                    Parent = TextBtn,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, Library.CornerRadius),
                        Parent = ProgressBar
                    })
                )
            end

            local IsActive = WaitTime <= 0

            local ButtonWrap = {
                Container = ButtonContainer,
                SetDisabled = function(self, Disabled)
                    IsActive = not Disabled
                    if Disabled then
                        TweenService:Create(TextBtn, Library.TweenInfo, { BackgroundTransparency = 0.5 }):Play()
                        TweenService:Create(BtnLabel, Library.TweenInfo, { TextTransparency = 0.5 }):Play()
                    else
                        TweenService:Create(TextBtn, Library.TweenInfo, { BackgroundTransparency = 0 }):Play()
                        TweenService:Create(BtnLabel, Library.TweenInfo, { TextTransparency = 0 }):Play()
                    end
                end
            }

            local ActiveColor = typeof(BtnColor) == "Color3" and BtnColor or Library.Scheme[BtnColor]
            local HoverColor = Variant == "Ghost" and Library.Scheme.MainColor or Library:GetBetterColor(ActiveColor, 10)

            TextBtn.MouseEnter:Connect(function()
                if not IsActive then return end
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = HoverColor
                }):Play()
            end)
            TextBtn.MouseLeave:Connect(function()
                if not IsActive then return end
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = ActiveColor
                }):Play()
            end)

            TextBtn.MouseButton1Click:Connect(function()
                if not IsActive then return end
                if ButtonInfo.Callback then
                    ButtonInfo.Callback(Dialog)
                end
                if Info.AutoDismiss then
                    Dialog:Dismiss()
                end
            end)

            if WaitTime > 0 then
                TweenService:Create(ProgressBar, TweenInfo.new(WaitTime, Enum.EasingStyle.Linear), {
                    Size = UDim2.new(1, 0, 0, 2)
                }):Play()

                task.delay(WaitTime, function()
                    ButtonWrap:SetDisabled(false)
                    if ProgressBar then
                        TweenService:Create(ProgressBar, Library.TweenInfo, {
                            BackgroundTransparency = 1
                        }):Play()
                    end
                end)
            end

            FooterButtonsList[ButtonIdx] = ButtonWrap
        end

        for BIdx, BInfo in Info.FooterButtons do
            if type(BIdx) == "number" and BInfo.Id then BIdx = BInfo.Id end
            Dialog:AddFooterButton(BIdx, BInfo)
        end

        setmetatable(Dialog, BaseGroupbox)
        Library.Dialogues[Idx] = Dialog

        Dialog:Resize()

        Library.ActiveDialog = Dialog
        return Dialog
    end

    function Window:Toggle(Value: boolean?)
        if Fading then
            return
        end

        if Library.ActiveLoading then
            if Value == true then
                return
            end

            if not Library.Toggled then
                return
            end
        end

        if typeof(Value) == "boolean" then
            Library.Toggled = Value
        else
            Library.Toggled = not Library.Toggled
        end

        if Library.Animations and Library.Animations.ToggleWindow == true then
            local Toggled = Library.Toggled
            Fading = true

            local FadeGroup = New("CanvasGroup", {
                BackgroundTransparency = 1,
                GroupTransparency = Toggled and 1 or 0,
                Name = "MainFade",
                Size = UDim2.fromScale(1, 1),
                ZIndex = MainFrame.ZIndex,
                Parent = ScreenGui,
            })

            MainFrame.Visible = true
            MainFrame.Parent = FadeGroup

            task.spawn(function()
                RunService.Heartbeat:Wait()
                RunService.Heartbeat:Wait()

                TweenService:Create(FadeGroup, Library.WindowAnimationInfo, { GroupTransparency = Toggled and 0 or 1 }):Play()
                task.wait(Library.WindowAnimationInfo.Time)

                Fading = false
                if Library.Unloaded then
                    return
                end

                MainFrame.Visible = Library.Toggled
                MainFrame.Parent = ScreenGui
                FadeGroup:Destroy()
            end)
        else
            MainFrame.Visible = Library.Toggled
        end

        if WindowInfo.UnlockMouseWhileOpen then
            ModalElement.Modal = Library.Toggled
        end

        if Library.Toggled and not Library.IsMobile then
            local ShowCursorBinding = Library.ShowCursorBinding
            Library.OriginalMouseIconEnabled = UserInputService.MouseIconEnabled

            pcall(function() RunService:UnbindFromRenderStep(ShowCursorBinding) end)
            RunService:BindToRenderStep(ShowCursorBinding, Enum.RenderPriority.Last.Value, function()
                UserInputService.MouseIconEnabled = not Library.ShowCustomCursor

                Cursor.Position = UDim2.fromOffset(Mouse.X, Mouse.Y)
                Cursor.Visible = Library.ShowCustomCursor

                if Library.Unloaded == true or not (Library.Toggled and ScreenGui and ScreenGui.Parent) then
                    RestoreMouseIcon()
                end
            end)
        elseif not Library.Toggled then
            RestoreMouseIcon()
            TooltipLabel.Visible = false

            CloseMenus()
        end
    end

    function Library:Toggle(Value: boolean?)
        return Window:Toggle(Value)
    end

    if false then -- no sidebar in this layout
        local Threshold = (WindowInfo.MinSidebarWidth + WindowInfo.SidebarCompactWidth) * WindowInfo.SidebarCollapseThreshold
        local StartPos, StartWidth
        local Dragging = false
        local Changed

        local SidebarGrabber = New("TextButton", {
            AnchorPoint = Vector2.new(0.5, 0),
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0.5, 0),
            Size = UDim2.new(0, 8, 1, 0),
            Text = "",
            Parent = DividerLine,
        })
        SidebarGrabber.MouseEnter:Connect(function()
            TweenService:Create(DividerLine, Library.TweenInfo, {
                BackgroundColor3 = Library:GetLighterColor(Library.Scheme.OutlineColor),
            }):Play()
        end)
        SidebarGrabber.MouseLeave:Connect(function()
            if Dragging then
                return
            end
            TweenService:Create(DividerLine, Library.TweenInfo, {
                BackgroundColor3 = Library.Scheme.OutlineColor,
            }):Play()
        end)

        SidebarGrabber.InputBegan:Connect(function(Input: InputObject)
            if not IsClickInput(Input) then
                return
            end

            Library.CantDragForced = true

            StartPos = Input.Position
            StartWidth = Window:GetSidebarWidth()
            Dragging = true

            Changed = Input.Changed:Connect(function()
                if Input.UserInputState ~= Enum.UserInputState.End then
                    return
                end

                Library.CantDragForced = false
                TweenService:Create(DividerLine, Library.TweenInfo, {
                    BackgroundColor3 = Library.Scheme.OutlineColor,
                }):Play()

                Dragging = false
                if Changed and Changed.Connected then
                    Changed:Disconnect()
                    Changed = nil
                end
            end)
        end)

        Library:GiveSignal(UserInputService.InputChanged:Connect(function(Input: InputObject)
            if not Library.Toggled or not (ScreenGui and ScreenGui.Parent) then
                Dragging = false
                if Changed and Changed.Connected then
                    Changed:Disconnect()
                    Changed = nil
                end

                return
            end

            if Dragging and IsHoverInput(Input) then
                local Delta = Input.Position - StartPos
                local Width = StartWidth + Delta.X

                if WindowInfo.DisableCompactingSnap then
                    Window:SetSidebarWidth(Width)
                    return
                end

                if Width > Threshold then
                    Window:SetSidebarWidth(math.max(Width, WindowInfo.MinSidebarWidth))
                else
                    Window:SetSidebarWidth(WindowInfo.SidebarCompactWidth)
                end
            end
        end))
    end

    if PhoneScale < 1 then
        Library:SetDPIScale(PhoneScale * 100)
    end

    -- Top bar: give the title the room it needs, and when the tabs do not fit,
    -- show only the icons of the tabs that are not open
    local Watched = {}

    -- keep the open tab inside the visible part of the bar
    local function ShowButton(Button)
        local Left = Button.AbsolutePosition.X - Tabs.AbsolutePosition.X
        local Over = Left + Button.AbsoluteSize.X - Tabs.AbsoluteSize.X
        local Move = Left < 0 and Left or (Over > 0 and Over or 0)
        if Move ~= 0 then
            Tabs.CanvasPosition = Vector2.new(math.max(0, Tabs.CanvasPosition.X + Move), 0)
        end
    end

    local function FitTabs()
        for _, Button in Tabs:GetChildren() do
            if Button:IsA("TextButton") and not Watched[Button] then
                Watched[Button] = true
                Library:GiveSignal(Button:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function()
                    if Button.BackgroundTransparency < 0.5 then
                        ShowButton(Button)
                    end
                end))
            end
        end
    end

    -- swipe on phones, mouse wheel on PC
    Tabs.ScrollingEnabled = true
    Tabs.ScrollBarThickness = 2
    Tabs.ScrollBarImageTransparency = 0.6
    Library:GiveSignal(Tabs.InputChanged:Connect(function(Input)
        if Input.UserInputType == Enum.UserInputType.MouseWheel then
            Tabs.CanvasPosition = Vector2.new(math.max(0, Tabs.CanvasPosition.X - Input.Position.Z * 60), 0)
        end
    end))

    local function FitTopBar()
        local Width = MainFrame.Size.X.Offset
        local Narrow = Width < 560

        local TitleWidth = 48
        if not Narrow then
            local TextWidth = Library:GetTextBounds(WindowTitle.Text, Library.Scheme.Font, WindowTitle.TextSize)
            TitleWidth = math.clamp(TextWidth + WindowInfo.IconSize.X.Offset + 28, 112, 200)
        end
        local SearchWidth = Narrow and 84 or 100

        WindowTitle.Visible = not Narrow
        TitleHolder.Size = UDim2.new(0, TitleWidth, 1, 0)
        RightWrapper.Size = UDim2.new(0, SearchWidth, 1, -20)
        local HomeWidth = 0
        if HomeButton then
            local Label = HomeButton:FindFirstChild("LiliumLabel")
            local ShowName = not Narrow or HomeButton:FindFirstChild("LiliumIcon") == nil
            local ButtonWidth = 38
            if Label then
                Label.Visible = ShowName
                if ShowName then
                    ButtonWidth = Library:GetTextBounds(Label.Text, Library.Scheme.Font, 14) + 46
                end
            end
            HomeWidth = ButtonWidth + 4
            HomeButton.AutomaticSize = Enum.AutomaticSize.None
            HomeButton.Position = UDim2.fromOffset(TitleWidth + 4, 9)
            HomeButton.Size = UDim2.fromOffset(ButtonWidth, 34)
        end
        Tabs.Position = UDim2.fromOffset(TitleWidth + 4 + HomeWidth, 9)
        Tabs.Size = UDim2.new(1, -(TitleWidth + HomeWidth + SearchWidth + 22), 0, 34)

        if not Narrow then
            RefreshWindowTitleSize()
        end
        FitTabs()
    end
    Library:GiveSignal(MainFrame:GetPropertyChangedSignal("Size"):Connect(FitTopBar))
    Library:GiveSignal(Tabs.ChildAdded:Connect(function()
        task.defer(function()
            if not Library.Unloaded then
                FitTabs()
            end
        end)
    end))
    FitTopBar()

    -- CanvasGroup fading is heavy on phones and old devices
    if Library.IsMobile then
        Library.Animations.ToggleWindow = false
        Library.Animations.TabSwitch = false
    end

    Window:SetAlwaysOnTop(WindowInfo.AlwaysOnTop)
    if WindowInfo.EnableCompacting and WindowInfo.SidebarCompacted then
        Window:SetSidebarWidth(WindowInfo.SidebarCompactWidth)
    end
    if WindowInfo.AutoShow and not Library.ActiveLoading then
        task.spawn(Library.Toggle)
    end

    if Library.IsMobile then
        local ToggleButton = Library:AddDraggableButton("Toggle", function()
            Library:Toggle()
        end, true)

        local LockButton = Library:AddDraggableButton("Lock", function(self)
            Library.CantDragForced = not Library.CantDragForced
            self:SetText(Library.CantDragForced and "Unlock" or "Lock")
        end, true)

        if WindowInfo.MobileButtonsSide == "Right" then
            ToggleButton.Button.AnchorPoint = Vector2.new(1, 0)
            ToggleButton.Button.Position = UDim2.new(1, -6, 0, 6)

            LockButton.Button.AnchorPoint = Vector2.new(1, 0)
            LockButton.Button.Position = UDim2.new(1, -(ToggleButton.Button.Size.X.Offset + 12), 0, 6)
        else
            ToggleButton.Button.AnchorPoint = Vector2.new(0, 0)
            ToggleButton.Button.Position = UDim2.fromOffset(6, 6)

            LockButton.Button.AnchorPoint = Vector2.new(0, 0)
            LockButton.Button.Position = UDim2.fromOffset(ToggleButton.Button.Size.X.Offset + 12, 6)
        end

        if WindowInfo.ShowMobileButtons == false then
            ToggleButton.Button.Visible = false
            LockButton.Button.Visible = false
        end
    end

    --// Execution \\--
    local SearchRequest = 0
    Library:GiveSignal(SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        SearchRequest += 1
        if not Library.IsMobile then
            Library:UpdateSearch(SearchBox.Text)
            return
        end

        local Request = SearchRequest
        task.delay(0.2, function()
            if Request == SearchRequest and not Library.Unloaded then
                Library:UpdateSearch(SearchBox.Text)
            end
        end)
    end))

    Library:GiveSignal(UserInputService.InputBegan:Connect(function(Input: InputObject)
        if Library.Unloaded then
            return
        end

        if Input.KeyCode == Enum.KeyCode.Escape then
            -- Releasing focus from a text input takes priority and never toggles the window --
            local FocusedBox = UserInputService:GetFocusedTextBox()
            if FocusedBox then
                FocusedBox:ReleaseFocus()
                return
            end

            -- Dismiss the topmost dialog before closing any open menu --
            if Library.ActiveDialog and Library.ActiveDialog.OutsideClickDismiss ~= false then
                Library.ActiveDialog:Dismiss()
                return
            end

            if CurrentMenu then
                CurrentMenu:Close()
                return
            end

            return
        end

        if UserInputService:GetFocusedTextBox() then
            return
        end

        if Input.KeyCode == Library.ToggleKeybind then
            Library:Toggle()
        end
    end))

    Library:GiveSignal(UserInputService.WindowFocused:Connect(function()
        Library.IsRobloxFocused = true
    end))
    Library:GiveSignal(UserInputService.WindowFocusReleased:Connect(function()
        Library.IsRobloxFocused = false
    end))

    Window.MainFrame = MainFrame
    Library.Window = Window

    return Window
end

function Library:CreateLoading(LoadingInfo)
    if Library.ActiveLoading then
        warn("Loading GUI already exists, you cannot create multiple Loading GUIs.")
        return Library.ActiveLoading
    end

    LoadingInfo = Library:Validate(LoadingInfo, Templates.Loading)

    local Loading = {
        CurrentStep = LoadingInfo.CurrentStep,
        TotalSteps = LoadingInfo.TotalSteps,

        ShowSidebar = LoadingInfo.ShowSidebar,
        AutoResizeHeight = LoadingInfo.AutoResizeHeight,
        AlwaysOnTop = LoadingInfo.AlwaysOnTop,

        IsError = false,
        Destroyed = false,

        WindowWidth = LoadingInfo.WindowWidth,
        WindowHeight = LoadingInfo.WindowHeight,
        BaseWindowHeight = LoadingInfo.WindowHeight,
        WindowErrorHeight = LoadingInfo.WindowHeight,

        ContentWidth = LoadingInfo.ContentWidth,
        SidebarWidth = LoadingInfo.SidebarWidth,
    }

    --// ScreenGui \\--
    local ScreenGui = New("ScreenGui", {
        Name = "ObsidianLoading",
        DisplayOrder = 999,
        ResetOnSpawn = false
    })
    ParentUI(ScreenGui)
    Loading.ScreenGui = ScreenGui
    SetAlwaysOnTop(ScreenGui, LoadingInfo.AlwaysOnTop)

    ScreenGui.DescendantRemoving:Connect(function(Instance)
        task.defer(function()
            if Instance.Parent and Instance:IsDescendantOf(ScreenGui) then
                return
            end

            Library:RemoveFromRegistry(Instance)
        end)
    end)

    --// Main Frame \\--
    local MainFrame = New("TextButton", {
        Name = "Main",
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = function()
            return Library:GetBetterColor(Library.Scheme.BackgroundColor, -1)
        end,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(Loading.ShowSidebar and (Loading.ContentWidth + Loading.SidebarWidth) or Loading.WindowWidth, Loading.WindowHeight),
        ClipsDescendants = true,
        Text = "",
        AutoButtonColor = false,
        Parent = ScreenGui,
    })
    Library:AddOutline(MainFrame)
    table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius), Parent = MainFrame }))

    local MainScale = New("UIScale", {
        Scale = Library.IsMobile and 0.8 or 1,
        Parent = MainFrame
    })
    table.insert(Library.Scales, MainScale)
    Library.ScalesOffset[MainScale] = Library.IsMobile and 0.2 or 0

    --// Layout Containers \\--
    local Container = New("Frame", {
        Name = "Content",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(0, Loading.ContentWidth, 1, 0),
        Parent = MainFrame,
    })

    local SideBar = New("Frame", {
        Name = "SideBar",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(Loading.ContentWidth, 0),
        Size = UDim2.new(0, Loading.ShowSidebar and Loading.SidebarWidth or 0, 1, 0),
        ClipsDescendants = true,
        Visible = Loading.ShowSidebar,
        Parent = MainFrame,
    })
    local SidebarCorner = New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius), Parent = SideBar })
    table.insert(Library.Corners, SidebarCorner)

    Library:AddOutline(SideBar)

    local SidebarDivider = New("Frame", {
        BackgroundColor3 = "OutlineColor",
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(0, 1, 1, 0),
        Visible = Loading.ShowSidebar,
        Parent = SideBar,
    })

    --// Top Bar \\--
    local TopBar = New("Frame", {
        Name = "TopBar",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 48),
        ZIndex = 2,
        Parent = Container,
    })
    Library:MakeDraggable(MainFrame, TopBar, true, true)

    local TitleHolder = New("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0),
        Parent = TopBar,
    })
    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 6),
        Parent = TitleHolder,
    })
    New("UIPadding", {
        PaddingLeft = UDim.new(0, 12),
        Parent = TitleHolder,
    })

    if LoadingInfo.Icon then
        Library:CreateIcon(Library:GetCustomIcon(LoadingInfo.Icon), {
            Size = LoadingInfo.IconSize,
            Parent = TitleHolder,
        })
    else
        New("TextLabel", {
            BackgroundTransparency = 1,
            Size = LoadingInfo.IconSize,
            Text = LoadingInfo.Title:sub(1, 1),
            TextScaled = true,
            Visible = false,
            Parent = TitleHolder,
        })
    end

    local LoadingIconWidth = LoadingInfo.Icon and (LoadingInfo.IconSize.X.Offset + 6) or 0
    local LoadingMaxWidth = math.max(0, (TitleHolder.AbsoluteSize.X / Library.DPIScale) - LoadingIconWidth - 12)
    local LoadingTitleWidth = math.min(
        Library:GetTextBounds(LoadingInfo.Title, Library.Scheme.Font, 20),
        LoadingMaxWidth
    )
    local _WindowTitle = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(0, LoadingTitleWidth, 1, 0),
        Text = LoadingInfo.Title,
        TextSize = 20,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Parent = TitleHolder,
    })

    Library:MakeLine(Container, {
        Position = UDim2.fromOffset(0, 48),
        Size = UDim2.new(1, 0, 0, 1),
    })

    --// Loading Content Elements \\--
    local InnerContent = New("Frame", {
        Name = "InnerContent",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 49),
        Size = UDim2.new(1, 0, 1, -49),
        Parent = Container,
    })

    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 12),
        Parent = InnerContent,
    })

    local IconHolder = New("Frame", {
        Name = "IconHolder",
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(64, 64),
        Parent = InnerContent,
    })

    local LoadingIcon = Library:CreateIcon(Library:GetCustomIcon(LoadingInfo.LoadingIcon), {
        Name = "LoaderIcon",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        ImageColor3 = LoadingInfo.LoadingIconColor or ((LoadingInfo.LoadingIcon == Templates.Loading.LoadingIcon) and "AccentColor" or "WhiteColor"),
        Parent = IconHolder,
    })

    local RotationTween
    if LoadingInfo.LoadingIconTweenTime > 0 then
        RotationTween = TweenService:Create(
            LoadingIcon,
            TweenInfo.new(LoadingInfo.LoadingIconTweenTime, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
            { Rotation = 360 }
        )
        RotationTween:Play()
    end

    local MessageLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        AutomaticSize = Loading.AutoResizeHeight and Enum.AutomaticSize.Y or Enum.AutomaticSize.XY,
        Size = Loading.AutoResizeHeight and UDim2.new(1, -60, 0, 0) or UDim2.fromOffset(0, 0),
        Text = "",
        TextSize = 18,
        TextWrapped = Loading.AutoResizeHeight,
        Parent = InnerContent,
    })

    local DescriptionLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        AutomaticSize = Loading.AutoResizeHeight and Enum.AutomaticSize.Y or Enum.AutomaticSize.XY,
        Size = Loading.AutoResizeHeight and UDim2.new(1, -60, 0, 0) or UDim2.fromOffset(0, 0),
        Text = "",
        TextSize = 14,
        TextTransparency = 0.5,
        TextWrapped = Loading.AutoResizeHeight,
        Parent = InnerContent,
    })

    --// Progress Bar \\--
    local SliderBar = New("Frame", {
        BackgroundColor3 = "MainColor",
        Size = UDim2.new(0.7, 0, 0, 15),
        Parent = InnerContent,
    })
    Library:AddOutline(SliderBar)
    table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius / 2), Parent = SliderBar }))

    local SliderFill = New("Frame", {
        BackgroundColor3 = "AccentColor",
        BorderSizePixel = 0,
        Size = UDim2.fromScale(0, 1),
        Parent = SliderBar,
    })
    table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius / 2), Parent = SliderFill }))

    local ProgressLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Text = "",
        TextSize = 14,
        ZIndex = 2,
        Parent = SliderBar,
    })
    New("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
        Color = GetTextStrokeColor,
        LineJoinMode = Enum.LineJoinMode.Miter,
        Parent = ProgressLabel,
    })

    --// Sidebar Object \\--
    local SidebarScrolling = New("ScrollingFrame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Size = UDim2.fromScale(1, 1),
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = "OutlineColor",
        Parent = SideBar,
    })
    local SidebarList = New("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = SidebarScrolling,
    })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 12),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        PaddingTop = UDim.new(0, 12),
        Parent = SidebarScrolling,
    })

    local SidebarObject = {
        Elements = {},
        DependencyBoxes = {},
        Tabboxes = {},

        BoxHolder = SidebarScrolling,
        Container = SidebarScrolling,

        Resize = function(self)
            SidebarScrolling.CanvasSize = UDim2.fromOffset(0, SidebarList.AbsoluteContentSize.Y + 24)
        end,
        Tab = {
            Elements = {},
            DependencyBoxes = {},
            DependencyGroupboxes = {},
            Tabboxes = {},
        },
    }

    SidebarList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        SidebarObject:Resize()
    end)

    setmetatable(SidebarObject, BaseGroupbox)
    Loading.Sidebar = SidebarObject

    --// Error Frame \\--
    local ErrorFrame = New("Frame", {
        Name = "Error",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 49),
        Size = UDim2.new(1, 0, 1, -49),
        ClipsDescendants = true,
        Visible = false,
        Parent = Container,
    })

    local _ErrorTitle = New("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(15, 15),
        Size = UDim2.new(1, -30, 0, 18),
        Text = "Error",
        TextColor3 = "RedColor",
        TextSize = 18,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = ErrorFrame,
    })

    local ErrorLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(15, 39),
        Size = UDim2.new(1, -30, 1, -90),
        Text = "Error Message",
        TextSize = 14,
        TextTransparency = 0.2,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        Parent = ErrorFrame,
    })

    local ErrorButtonsDivider = New("Frame", {
        BackgroundColor3 = "OutlineColor",
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 1, -48),
        Size = UDim2.new(1, -30, 0, 1),
        Visible = false,
        Parent = ErrorFrame,
    })

    local ErrorButtonsHolder = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 1),
        BackgroundTransparency = 1,
        Position = UDim2.new(0.5, 0, 1, 0),
        Size = UDim2.new(1, 0, 0, 42),
        Visible = false,
        Parent = ErrorFrame,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 8),
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = ErrorButtonsHolder,
    })
    New("UIPadding", {
        PaddingTop = UDim.new(0, 5),
        PaddingBottom = UDim.new(0, 15),
        PaddingRight = UDim.new(0, 15),
        Parent = ErrorButtonsHolder,
    })

    function Loading:UpdateLayout()
        if Loading.IsError then
            Loading:RecalculateErrorHeight()
        end

        local ShowSidebar = Loading.ShowSidebar
        local FinalWidth = ShowSidebar and (Loading.ContentWidth + Loading.SidebarWidth) or Loading.WindowWidth
        local FinalHeight = Loading.IsError and Loading.WindowErrorHeight or Loading.WindowHeight

        if ShowSidebar then
            SideBar.Visible = true
            SidebarDivider.Visible = true
        end

        TweenService:Create(MainFrame, Library.TweenInfo, { Size = UDim2.fromOffset(FinalWidth, FinalHeight) }):Play()
        TweenService:Create(SideBar, Library.TweenInfo, { Position = UDim2.fromOffset(Loading.ContentWidth, 0), Size = UDim2.new(0, ShowSidebar and Loading.SidebarWidth or 0, 1, 0) }):Play()
        TweenService:Create(Container, Library.TweenInfo, { Size = UDim2.new(0, ShowSidebar and Loading.ContentWidth or Loading.WindowWidth, 1, 0) }):Play()

        if not ShowSidebar then
            task.delay(Library.TweenInfo.Time, function()
                if not Loading.ShowSidebar then
                    SideBar.Visible = false
                    SidebarDivider.Visible = false
                end
            end)
        end
    end

    --// Content Page \\--
    function Loading:RecalculateLoadingHeight()
        if not Loading.AutoResizeHeight then
            return
        end

        local RequiredHeight =
              49 -- TopBar
            + 48 -- Padding
            + InnerContent.UIListLayout.AbsoluteContentSize.Y

        Loading.WindowHeight = math.max(Loading.BaseWindowHeight, RequiredHeight)
    end

    function Loading:SetMessage(Text)
        MessageLabel.Text = Text

        if Loading.AutoResizeHeight then
            Loading:RecalculateLoadingHeight()
            Loading:UpdateLayout()
        end
    end

    function Loading:SetDescription(Text)
        DescriptionLabel.Text = Text

        if Loading.AutoResizeHeight then
            Loading:RecalculateLoadingHeight()
            Loading:UpdateLayout()
        end
    end

    function Loading:SetLoadingIcon(Icon)
        local IconData = Library:GetCustomIcon(Icon)
        assert(IconData, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

        local Replacement = Library:ApplyIcon(LoadingIcon, IconData)
        if Replacement ~= LoadingIcon then
            LoadingIcon = Replacement
            Loading:SetLoadingIconTweenTime(LoadingInfo.LoadingIconTweenTime)
        end
    end

    function Loading:SetLoadingIconTweenTime(TweenTime)
        LoadingInfo.LoadingIconTweenTime = TweenTime

        if RotationTween then
            StopTween(RotationTween, true)
            RotationTween = nil
        end

        if TweenTime > 0 then
            RotationTween = TweenService:Create(
                LoadingIcon,
                TweenInfo.new(TweenTime, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
                { Rotation = 360 }
            )
            RotationTween:Play()
        else
            LoadingIcon.Rotation = 0
        end
    end

    function Loading:SetLoadingIconColor(Color)
        SetIconProperties(LoadingIcon, { ImageColor3 = Color })
    end

    function Loading:SetCurrentStep(Step)
        Loading.CurrentStep = math.clamp(Step, 0, Loading.TotalSteps)

        local Progress = Loading.CurrentStep / Loading.TotalSteps
        TweenService:Create(SliderFill, Library.TweenInfo, { Size = UDim2.fromScale(Progress, 1) }):Play()

        ProgressLabel.Text = string.format("%d/%d", Loading.CurrentStep, Loading.TotalSteps)
    end

    function Loading:SetTotalSteps(Steps)
        Loading.TotalSteps = Steps
        Loading:SetCurrentStep(Loading.CurrentStep)
    end

    --// Size \\--
    function Loading:SetWindowHeight(Height)
        Loading.WindowHeight = Height
        Loading:UpdateLayout()
    end

    function Loading:SetWindowWidth(Width)
        Loading.WindowWidth = Width
        Loading:UpdateLayout()
    end

    function Loading:SetContentWidth(Width)
        Loading.ContentWidth = Width
        Loading:UpdateLayout()
    end

    function Loading:SetSidebarWidth(Width)
        Loading.SidebarWidth = Width
        Loading:UpdateLayout()
    end

    --// Sidebar \\--
    function Loading:ShowSidebarPage(Bool)
        Loading.ShowSidebar = Bool
        Loading:UpdateLayout()
    end

    --// Error Page \\--
    function Loading:ShowErrorPage(Enabled)
        Loading.IsError = Enabled
        InnerContent.Visible = not Enabled
        ErrorFrame.Visible = Enabled

        if Loading.ShowSidebar then
            Loading:ShowSidebarPage(not Enabled)
        else
            Loading:UpdateLayout()
        end
    end

    function Loading:RecalculateErrorHeight()
        local TargetWidth = (Loading.ShowSidebar and Loading.ContentWidth or Loading.WindowWidth) - 30
        local _, ErrorY = Library:GetTextBounds(ErrorLabel.Text, Library.Scheme.Font, 14, TargetWidth)

        ErrorLabel.Size = UDim2.new(1, -30, 0, ErrorY)

        local HasButtons = ErrorButtonsHolder.Visible
        local RequiredHeight =
              49                        -- TopBar
            + 15                        -- Padding Top
            + 18                        -- Title Height
            + 6                         -- Padding between Title and Label
            + ErrorY                    -- Label Height
            + 15                        -- Padding between Label and Buttons
            + (HasButtons and 48 or 0)  -- Buttons Area

        Loading.WindowErrorHeight = RequiredHeight -- math.max(Loading.WindowHeight, RequiredHeight)
    end

    function Loading:SetErrorMessage(Text)
        ErrorLabel.Text = Text
        Loading:UpdateLayout()
    end

    function Loading:SetErrorButtons(Buttons)
        assert(typeof(Buttons) == "table", "Buttons must be a table")

        for _, button in ErrorButtonsHolder:GetChildren() do
            if button:IsA("Frame") then
                button:Destroy()
            end
        end

        local HasButtons = GetTableSize(Buttons) > 0
        ErrorButtonsHolder.Visible = HasButtons
        ErrorButtonsDivider.Visible = HasButtons

        for Idx, ButtonInfo in Buttons do
            local ButtonContainer = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(0, 26),
                Parent = ErrorButtonsHolder,
            })

            local BtnColor = "MainColor"
            local BtnOutline = "OutlineColor"
            local Variant = ButtonInfo.Variant or "Primary"

            if Variant == "Primary" then
                BtnColor = "FontColor"
                BtnOutline = "FontColor"
            elseif Variant == "Secondary" then
                BtnColor = "MainColor"
                BtnOutline = "OutlineColor"
            elseif Variant == "Destructive" then
                BtnColor = "DestructiveColor"
                BtnOutline = "DestructiveColor"
            elseif Variant == "Ghost" then
                BtnColor = "BackgroundColor"
                BtnOutline = "BackgroundColor"
            end

            local TextBtn = New("TextButton", {
                BackgroundColor3 = BtnColor,
                BorderColor3 = BtnOutline,
                Size = UDim2.fromOffset(0, 26),
                Text = "",
                AutoButtonColor = false,
                Parent = ButtonContainer,
            })
            Library:AddOutline(TextBtn)
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = TextBtn
                })
            )

            New("UIPadding", {
                PaddingLeft = UDim.new(0, 15),
                PaddingRight = UDim.new(0, 15),
                Parent = TextBtn,
            })

            local TextColor = Library.Scheme.FontColor
            if Variant == "Primary" then
                TextColor = Library.Scheme.BackgroundColor
            elseif Variant == "Destructive" then
                TextColor = Color3.new(1, 1, 1)
            end

            local BtnLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = ButtonInfo.Title or Idx,
                TextColor3 = TextColor,
                TextSize = 14,
                Parent = TextBtn,
            })

            local LabelX, _ = Library:GetTextBounds(BtnLabel.Text, Library.Scheme.Font, 14, 250)
            ButtonContainer.Size = UDim2.fromOffset(LabelX + 30, 26)
            TextBtn.Size = UDim2.fromOffset(LabelX + 30, 26)

            local ActiveColor = typeof(BtnColor) == "Color3" and BtnColor or Library.Scheme[BtnColor]
            local HoverColor = Variant == "Ghost" and Library.Scheme.MainColor or Library:GetBetterColor(ActiveColor, 10)

            TextBtn.MouseEnter:Connect(function()
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = HoverColor
                }):Play()
            end)
            TextBtn.MouseLeave:Connect(function()
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = ActiveColor
                }):Play()
            end)

            TextBtn.MouseButton1Click:Connect(function()
                if ButtonInfo.Callback then
                    ButtonInfo.Callback(Loading)
                end
            end)
        end

        Loading:UpdateLayout()
    end

    --// Destroy/Continue \\--
    function Loading:Destroy()
        if RotationTween then
            StopTween(RotationTween, true)
            RotationTween = nil
        end

        ScreenGui:Destroy()
        Loading.Destroyed = true
        Library.ActiveLoading = nil

        if Library.Toggle and Library.Toggled == false and Library.Unloaded ~= true then
            Library:Toggle(true)
        end
    end

    Loading.Continue = Loading.Destroy;

    if Library.Toggle and Library.Toggled and Library.Unloaded ~= true then
        Library:Toggle(false)
    end

    Loading:SetCurrentStep(Loading.CurrentStep)

    Library.ActiveLoading = Loading
    return Loading
end

local function OnPlayerChange()
    if Library.Unloaded then
        return
    end

    local PlayerList, ExcludedPlayerList = GetPlayers(), GetPlayers(true)
    for _, Dropdown in Options do
        if Dropdown.Type == "Dropdown" and Dropdown.SpecialType == "Player" then
            Dropdown:SetValues(Dropdown.ExcludeLocalPlayer and ExcludedPlayerList or PlayerList)
        end
    end
end

local function OnTeamChange()
    if Library.Unloaded then
        return
    end

    local TeamList = GetTeams()
    for _, Dropdown in Options do
        if Dropdown.Type == "Dropdown" and Dropdown.SpecialType == "Team" then
            Dropdown:SetValues(TeamList)
        end
    end
end

Library:GiveSignal(Players.PlayerAdded:Connect(OnPlayerChange))
Library:GiveSignal(Players.PlayerRemoving:Connect(OnPlayerChange))

Library:GiveSignal(Teams.ChildAdded:Connect(OnTeamChange))
Library:GiveSignal(Teams.ChildRemoved:Connect(OnTeamChange))

function Library:Unload()
    Library.Unloaded = true

    --// Disconnect connections
    for Index = #Library.Signals, 1, -1 do
        local Connection = table.remove(Library.Signals, Index)

        if Connection and Connection.Connected then
            Connection:Disconnect()
        end
    end

    --// Run Unload Callbacks
    for _ = 1, #Library.UnloadSignals do
        local Callback = table.remove(Library.UnloadSignals, 1)

        if Callback then
            Library:SafeCallback(Callback)
        end
    end

    --// Destroy elements
    for Index = #Library.Tabs, 1, -1 do
        local Tab = table.remove(Library.Tabs, Index)

        if Tab and Tab.Destroy then
            Library:SafeCallback(Tab.Destroy, Tab)
        end
    end

    for Index = #Tooltips, 1, -1 do
        local Tooltip = table.remove(Tooltips, Index)

        if Tooltip and Tooltip.Destroy then
            Library:SafeCallback(Tooltip.Destroy, Tooltip)
        end
    end

    if Library.ActiveLoading then
        Library.ActiveLoading:Destroy()
    end

    if Library.KeybindMenu then
        Library.KeybindMenu:Destroy()
    end

    if ScreenGui then
        ScreenGui:Destroy()
    end

    --// Clear tables
    table.clear(Library.Registry)

    table.clear(Options)
    table.clear(Toggles)
    table.clear(Buttons)
    table.clear(Labels)
    table.clear(Tooltips)

    table.clear(Library.Tabs)
    table.clear(Library.TabButtons)

    table.clear(Library.Scales)
    table.clear(Library.ScalesOffset)

    table.clear(Library.Corners)
    table.clear(Library.SpecificCorners)
    table.clear(Library.ContextMenus)

    table.clear(Library.Notifications)
    table.clear(Library.Dialogues)
    table.clear(Library.DraggableElements)
    table.clear(Library.KeybindToggles)
    table.clear(Library.DependencyBoxes)

    table.clear(ActiveTabTweens)

    Library.Toggle = function(...) end
    Library.ScreenGui = nil
    Library.Floats = nil
    Library.Overlay = nil
    Library.WindowContainer = nil
    Library.KeybindFrame = nil
    Library.KeybindContainer = nil
    Library.KeybindMenu = nil

    getgenv().Library = nil
end

getgenv().Library = Library
return Library
