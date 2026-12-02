-- Finnvolt's Chat Sound GUI
-- Client-side Roblox Lua. Run as a LocalScript or in a compatible client executor.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")

local player = Players.LocalPlayer
if not player then
    warn("Finnvolt's Chat Sound GUI must run on the client.")
    return
end

local playerGui = player:WaitForChild("PlayerGui")

-- Remove an older copy so rerunning the script does not stack GUIs/listeners.
local oldGui = playerGui:FindFirstChild("FinnvoltChatSoundGui")
if oldGui then
    oldGui:Destroy()
end

local selectedSoundId = 9116159128 -- Default: Typewriter
local guiOpen = false
local rainRunning = false
local lastKeySound = 0
local connections = {}

local function track(connection)
    table.insert(connections, connection)
    return connection
end

local function make(className, properties, parent)
    local object = Instance.new(className)
    for property, value in pairs(properties) do
        object[property] = value
    end
    object.Parent = parent
    return object
end

local function round(parent, radius)
    make("UICorner", {
        CornerRadius = UDim.new(0, radius or 10)
    }, parent)
end

local function outline(parent, color, thickness)
    make("UIStroke", {
        Color = color or Color3.fromRGB(130, 25, 45),
        Thickness = thickness or 1.5,
        Transparency = 0.12
    }, parent)
end

local gui = make("ScreenGui", {
    Name = "FinnvoltChatSoundGui",
    ResetOnSpawn = false,
    IgnoreGuiInset = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 10000
}, playerGui)

-- Spinning decal opener. The click connection is on the ImageButton itself,
-- so both mouse clicks and touchscreen taps toggle the window.
local opener = make("ImageButton", {
    Name = "DecalOpenButton",
    Image = "rbxassetid://7488932287",
    BackgroundColor3 = Color3.fromRGB(35, 8, 17),
    BackgroundTransparency = 0.08,
    BorderSizePixel = 0,
    Size = UDim2.fromOffset(68, 68),
    Position = UDim2.new(0, 18, 0.5, -34),
    AutoButtonColor = true,
    Active = true,
    Selectable = true,
    ZIndex = 50
}, gui)
round(opener, 100)
outline(opener, Color3.fromRGB(190, 35, 65), 2)

local openerSpin = TweenService:Create(
    opener,
    TweenInfo.new(3, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1),
    {Rotation = 360}
)
openerSpin:Play()

-- Main window
local main = make("Frame", {
    Name = "MainWindow",
    Size = UDim2.fromOffset(360, 330),
    Position = UDim2.new(0.5, -180, 0.5, -165),
    BackgroundColor3 = Color3.fromRGB(39, 8, 19),
    BorderSizePixel = 0,
    Visible = false,
    Active = true,
    ZIndex = 10
}, gui)
round(main, 14)
outline(main, Color3.fromRGB(165, 30, 58), 2)

local header = make("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 48),
    BackgroundColor3 = Color3.fromRGB(65, 12, 30),
    BorderSizePixel = 0,
    ZIndex = 11
}, main)
round(header, 14)

make("TextLabel", {
    Name = "Title",
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(14, 0),
    Size = UDim2.new(1, -62, 1, 0),
    Font = Enum.Font.GothamBold,
    Text = "Finnvolt's Chat Sound GUI",
    TextColor3 = Color3.fromRGB(255, 235, 240),
    TextSize = 16,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 12
}, header)

local closeButton = make("TextButton", {
    Name = "CloseButton",
    Size = UDim2.fromOffset(32, 32),
    Position = UDim2.new(1, -40, 0, 8),
    BackgroundColor3 = Color3.fromRGB(120, 20, 45),
    BorderSizePixel = 0,
    Font = Enum.Font.GothamBold,
    Text = "×",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 23,
    ZIndex = 13
}, header)
round(closeButton, 8)

make("TextLabel", {
    Name = "Description",
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(18, 60),
    Size = UDim2.new(1, -36, 0, 34),
    Font = Enum.Font.Gotham,
    Text = "Choose the sound that plays while you type.",
    TextColor3 = Color3.fromRGB(230, 190, 202),
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 11
}, main)

local selectedLabel = make("TextLabel", {
    Name = "SelectedSound",
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(18, 94),
    Size = UDim2.new(1, -36, 0, 22),
    Font = Enum.Font.GothamSemibold,
    Text = "Selected: Typewriter",
    TextColor3 = Color3.fromRGB(255, 170, 190),
    TextSize = 13,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 11
}, main)

local soundList = make("Frame", {
    Name = "SoundButtons",
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(18, 126),
    Size = UDim2.new(1, -36, 0, 174),
    ZIndex = 11
}, main)

make("UIGridLayout", {
    CellSize = UDim2.new(0.48, 0, 0, 38),
    CellPadding = UDim2.fromOffset(8, 8),
    SortOrder = Enum.SortOrder.LayoutOrder
}, soundList)

local function createSoundButton(label, soundId, order)
    local button = make("TextButton", {
        Name = label:gsub("%W", "") .. "Button",
        BackgroundColor3 = Color3.fromRGB(83, 18, 39),
        BorderSizePixel = 0,
        Font = Enum.Font.GothamSemibold,
        Text = label,
        TextColor3 = Color3.fromRGB(255, 235, 240),
        TextSize = 13,
        LayoutOrder = order,
        ZIndex = 12
    }, soundList)
    round(button, 8)
    outline(button, Color3.fromRGB(130, 35, 60), 1)

    track(button.Activated:Connect(function()
        if soundId then
            selectedSoundId = soundId
            selectedLabel.Text = "Selected: " .. label
            for _, child in ipairs(soundList:GetChildren()) do
                if child:IsA("TextButton") then
                    child.BackgroundColor3 = Color3.fromRGB(83, 18, 39)
                end
            end
            button.BackgroundColor3 = Color3.fromRGB(145, 30, 60)
        end
    end))
end

createSoundButton("Typewriter", 9116159128, 1)
createSoundButton("IPhone", 94859356677805, 2)
createSoundButton("Regular", 9116158128, 3)
createSoundButton("Coming next update!", nil, 4)
createSoundButton("Coming next update!", nil, 5)
createSoundButton("Coming next update!", nil, 6)

-- Make the window draggable on mouse/touch.
local dragging = false
local dragStart
local startPosition
track(header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position
        local ended
        ended = input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
                if ended then ended:Disconnect() end
            end
        end)
    end
end))

track(UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end))

-- Red circle rain while the main window is open.
local rainFolder = gui -- Keep falling Frames directly under the ScreenGui so they render.

local function startRain()
    if rainRunning then return end
    rainRunning = true
    task.spawn(function()
        while rainRunning and gui.Parent do
            if guiOpen then
                local diameter = math.random(5, 13)
                local circle = make("Frame", {
                    Name = "FallingRedCircle",
                    Size = UDim2.fromOffset(diameter, diameter),
                    Position = UDim2.new(math.random(), 0, 0, -18),
                    BackgroundColor3 = Color3.fromRGB(210, math.random(15, 45), math.random(35, 70)),
                    BackgroundTransparency = math.random(5, 25) / 100,
                    BorderSizePixel = 0,
                    ZIndex = 2
                }, rainFolder)
                round(circle, 100)

                local fallTime = math.random(25, 55) / 10
                local target = UDim2.new(
                    circle.Position.X.Scale,
                    0,
                    1,
                    25
                )
                local tween = TweenService:Create(
                    circle,
                    TweenInfo.new(fallTime, Enum.EasingStyle.Linear),
                    {Position = target, Rotation = math.random(0, 180)}
                )
                tween:Play()
                task.delay(fallTime + 0.2, function()
                    if circle and circle.Parent then
                        circle:Destroy()
                    end
                end)
            end
            task.wait(0.12)
        end
    end)
end

local function setOpen(state)
    guiOpen = state
    main.Visible = state
    if state then
        startRain()
    end
end

track(opener.Activated:Connect(function()
    setOpen(not guiOpen)
end))

track(closeButton.Activated:Connect(function()
    setOpen(false)
end))

-- Play the selected sound while a Roblox TextBox is focused.
local function playTypingSound()
    local sound = Instance.new("Sound")
    sound.SoundId = "rbxassetid://" .. tostring(selectedSoundId)
    sound.Volume = 0.38
    sound.PlaybackSpeed = 0.88 + (math.random() * 0.34)
    sound.Parent = SoundService
    sound.Ended:Connect(function()
        sound:Destroy()
    end)
    sound:Play()
    task.delay(8, function()
        if sound and sound.Parent then
            sound:Destroy()
        end
    end)
end

local function isTypingKey(input)
    if input.UserInputType ~= Enum.UserInputType.Keyboard then
        return false
    end

    local keyName = input.KeyCode.Name
    if #keyName == 1 and keyName:match("%a") then
        return true
    end

    local allowed = {
        Space = true,
        Backspace = true,
        Period = true,
        Comma = true,
        Slash = true,
        Apostrophe = true,
        Semicolon = true,
        Minus = true,
        Equals = true,
        LeftBracket = true,
        RightBracket = true,
        One = true, Two = true, Three = true, Four = true, Five = true,
        Six = true, Seven = true, Eight = true, Nine = true, Zero = true
    }
    return allowed[keyName] == true
end

track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if not UserInputService:GetFocusedTextBox() then
        return
    end
    if isTypingKey(input) then
        local now = os.clock()
        if now - lastKeySound >= 0.035 then
            lastKeySound = now
            playTypingSound()
        end
    end
end))

-- Reminder toast every five minutes.
local function showReminder()
    local toast = make("TextLabel", {
        Name = "ReminderToast",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -18, 0, 18),
        Size = UDim2.fromOffset(330, 48),
        BackgroundColor3 = Color3.fromRGB(65, 12, 30),
        BorderSizePixel = 0,
        Font = Enum.Font.GothamSemibold,
        Text = "Enjoying the script? Everytime you use my scripts, it helps alot!",
        TextColor3 = Color3.fromRGB(255, 235, 240),
        TextSize = 12,
        TextWrapped = true,
        ZIndex = 100
    }, gui)
    round(toast, 10)
    outline(toast, Color3.fromRGB(190, 35, 65), 1.5)

    toast.BackgroundTransparency = 1
    toast.TextTransparency = 1
    TweenService:Create(toast, TweenInfo.new(0.25), {
        BackgroundTransparency = 0,
        TextTransparency = 0
    }):Play()

    task.delay(5, function()
        if toast and toast.Parent then
            local fade = TweenService:Create(toast, TweenInfo.new(0.3), {
                BackgroundTransparency = 1,
                TextTransparency = 1
            })
            fade:Play()
            fade.Completed:Wait()
            if toast and toast.Parent then
                toast:Destroy()
            end
        end
    end)
end

task.spawn(function()
    while gui.Parent do
        task.wait(300)
        if gui.Parent then
            showReminder()
        end
    end
end)

-- Clean up listeners and effects if the GUI is removed.
track(gui.Destroying:Connect(function()
    rainRunning = false
    openerSpin:Cancel()
    for _, connection in ipairs(connections) do
        if connection.Connected then
            connection:Disconnect()
        end
    end
end))

print("🌟 | Finnvolt's Chat Sound GUI loaded!")
