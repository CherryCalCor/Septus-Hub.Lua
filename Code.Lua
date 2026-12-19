/local SeУЫАЫАЫrvices = {
    Http = game:GetService("HttpService"),
    TP = game:GetService("TeleportService"),
    TS = game:GetService("TweenService"),
    UIS = game:GetService("UserInputService"),
    Run = game:GetService("RunService"),
    VU = game:GetService("VirtualUser"),
    Players = game:GetService("Players"),
    Core = game:GetService("CoreGui"),
    Log = game:GetService("LogService")
}

local LP = Services.Players.LocalPlayer
local UI = { ActiveNotifs = {}, Pages = {}, NavBtns = {}, Connections = {} }
_G.pDrawings = {}

_G.CurrentGradientColors = {Color3.fromRGB(15, 15, 20), Color3.fromRGB(130, 90, 180)}
_G.NotificationsEnabled = true
_G.NotificationAssetID = "rbxthumb://type=Asset&id=115669221263328&w=150&h=150"
_G.MainMenuLoaded = false
_G.UseNewNotifications = false

_G.ConfigState = {}
_G.ConfigUpdaters = {}

local function applyGradient(obj)
    local grad = Instance.new("UIGradient", obj)
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, _G.CurrentGradientColors[1]),
        ColorSequenceKeypoint.new(1, _G.CurrentGradientColors[2])
    })
    grad.Rotation = 45
end
_G.applyGradient = applyGradient

_G.changeTheme = function(c1, c2)
    _G.CurrentGradientColors = {c1, c2}
    if not UI.Screen then return end
    for _, v in pairs(UI.Screen:GetDescendants()) do
        if v:IsA("UIGradient") then 
           v.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, c1), ColorSequenceKeypoint.new(1, c2)}) 
        elseif v:IsA("UIStroke") then
            v.Color = c2
        end
    end
end

local function showNotification(message)
    if not _G.NotificationsEnabled then return end
    
    if _G.UseNewNotifications then
        local notifFrame = Instance.new("Frame", UI.Screen)
        notifFrame.Size = UDim2.new(0, 260, 0, 35)
        notifFrame.Position = UDim2.new(0.5, -130, 0, -50) 
        notifFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
        notifFrame.BackgroundTransparency = 0.1
        notifFrame.BorderSizePixel = 0
        
        Instance.new("UICorner", notifFrame).CornerRadius = UDim.new(1, 0) 
        local stroke = Instance.new("UIStroke", notifFrame)
        stroke.Color = _G.CurrentGradientColors[2]
        stroke.Thickness = 1.2
     
        local msgLabel = Instance.new("TextLabel", notifFrame)
        msgLabel.Size = UDim2.new(1, -20, 1, 0)
        msgLabel.Position = UDim2.new(0, 10, 0, 0)
        msgLabel.BackgroundTransparency = 1
        msgLabel.Text = message
        msgLabel.Font = Enum.Font.GothamBold
        msgLabel.TextSize = 13
        msgLabel.TextColor3 = Color3.fromRGB(240, 240, 240)
        msgLabel.TextWrapped = true
        msgLabel.TextXAlignment = Enum.TextXAlignment.Center

        for _, oldNotif in ipairs(UI.ActiveNotifs) do
            if oldNotif and oldNotif.Parent and oldNotif.Position.X.Scale == 0.5 then
                Services.TS:Create(oldNotif, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.new(0.5, -130, 0, oldNotif.Position.Y.Offset + 45)}):Play()
            end
        end
       
        table.insert(UI.ActiveNotifs, notifFrame)
        Services.TS:Create(notifFrame, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position = UDim2.new(0.5, -130, 0, 20)}):Play()

        task.delay(3.5, function()
            if not notifFrame or not notifFrame.Parent then return end
            Services.TS:Create(notifFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = UDim2.new(0.5, -130, 0, -50), BackgroundTransparency = 1}):Play()
            Services.TS:Create(msgLabel, TweenInfo.new(0.2), {TextTransparency = 1}):Play()
            Services.TS:Create(stroke, TweenInfo.new(0.2), {Transparency = 1}):Play()
            task.wait(0.3)
            local index = table.find(UI.ActiveNotifs, notifFrame)
            if index then table.remove(UI.ActiveNotifs, index) end
            notifFrame:Destroy()
        end)
    else
        local notifFrame = Instance.new("Frame", UI.Screen)
        notifFrame.Size = UDim2.new(0, 290, 0, 75)
        notifFrame.Position = UDim2.new(1, 310, 1, -95)
        notifFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        notifFrame.BackgroundTransparency = 0.1
        notifFrame.BorderSizePixel = 0
        
        applyGradient(notifFrame)
        Instance.new("UICorner", notifFrame).CornerRadius = UDim.new(0, 10)
        Instance.new("UIStroke", notifFrame).Color = _G.CurrentGradientColors[2]
        notifFrame.UIStroke.Thickness = 1.2

        local girlIcon = Instance.new("ImageLabel", notifFrame)
        girlIcon.Size = UDim2.new(0, 55, 0, 55)
        girlIcon.Position = UDim2.new(0, 10, 0, 10)
        girlIcon.BackgroundTransparency = 1
        girlIcon.Image = _G.NotificationAssetID
        Instance.new("UICorner", girlIcon).CornerRadius = UDim.new(0, 8)

        local titleLabel = Instance.new("TextLabel", notifFrame)
        titleLabel.Size = UDim2.new(1, -85, 0, 20)
        titleLabel.Position = UDim2.new(0, 75, 0, 10)
        titleLabel.BackgroundTransparency = 1
        titleLabel.Text = "Notification" 
        titleLabel.Font = Enum.Font.GothamBold
        titleLabel.TextSize = 14
        titleLabel.TextColor3 = Color3.fromRGB(220, 190, 255) 
        titleLabel.TextXAlignment = Enum.TextXAlignment.Left

        local msgLabel = Instance.new("TextLabel", notifFrame)
        msgLabel.Size = UDim2.new(1, -90, 0, 38)
        msgLabel.Position = UDim2.new(0, 75, 0, 27)
        msgLabel.BackgroundTransparency = 1
        msgLabel.Text = message 
        msgLabel.Font = Enum.Font.Gotham
        msgLabel.TextSize = 12
        msgLabel.TextColor3 = Color3.fromRGB(240, 240, 240)
        msgLabel.TextWrapped = true 
        msgLabel.TextXAlignment = Enum.TextXAlignment.Left
        msgLabel.TextYAlignment = Enum.TextYAlignment.Top

        for _, oldNotif in ipairs(UI.ActiveNotifs) do
             if oldNotif and oldNotif.Parent and oldNotif.Position.X.Scale == 1 then 
                Services.TS:Create(oldNotif, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.new(1, -300, 1, oldNotif.Position.Y.Offset - 85)}):Play() 
            end
        end
  
        table.insert(UI.ActiveNotifs, notifFrame)
        Services.TS:Create(notifFrame, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position = UDim2.new(1, -300, 1, -95)}):Play()

        task.delay(3.5, function()
            if not notifFrame or not notifFrame.Parent then return end
            Services.TS:Create(notifFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = UDim2.new(1, 310, 1, notifFrame.Position.Y.Offset), BackgroundTransparency = 1}):Play()
            Services.TS:Create(titleLabel, TweenInfo.new(0.2), {TextTransparency = 1}):Play()
            Services.TS:Create(msgLabel, TweenInfo.new(0.2), {TextTransparency = 1}):Play()
            Services.TS:Create(girlIcon, TweenInfo.new(0.2), {ImageTransparency = 1}):Play()
            Services.TS:Create(notifFrame.UIStroke, TweenInfo.new(0.2), {Transparency = 1}):Play()
            task.wait(0.3)
            local index = table.find(UI.ActiveNotifs, notifFrame)
            if index then table.remove(UI.ActiveNotifs, index) end
            notifFrame:Destroy()
        end)
    end
end

local function makeDraggable(guiObj, dragHandle)
    dragHandle = dragHandle or guiObj
    local dragging, dragStart, startPos
    dragHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = true; dragStart = input.Position; startPos = guiObj.Position end
    end)
    dragHandle.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
    Services.UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            guiObj.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

local function createToggle(parent, name, y, defaultState, callback)
    local label = Instance.new("TextLabel", parent)
    label.Text = name
    label.Size = UDim2.new(0, 150, 0, 30); label.Position = UDim2.new(0, 0, 0, y); label.BackgroundTransparency = 1; label.TextColor3 = Color3.fromRGB(220, 190, 255)
    label.Font = Enum.Font.Gotham
    
    local bg = Instance.new("TextButton", parent)
    bg.Text = ""
    bg.Size = UDim2.new(0, 60, 0, 30); bg.Position = UDim2.new(1, -65, 0, y); bg.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
    applyGradient(bg)
    local bgCorner = Instance.new("UICorner", bg)
    bgCorner.CornerRadius = UDim.new(1, 0)
    
    local circle = Instance.new("Frame", bg)
    circle.Size = UDim2.new(0, 24, 0, 24)
    circle.Position = UDim2.new(0, 3, 0.5, -12); circle.BackgroundColor3 = Color3.new(1, 1, 1)
    local circleCorner = Instance.new("UICorner", circle)
    circleCorner.CornerRadius = UDim.new(1, 0)
    
    local state = defaultState or false
    
    local function updateVisuals(st, showNotif)
        if _G.NewDesignActive then

            bgCorner.CornerRadius = UDim.new(0, 4)
            circleCorner.CornerRadius = UDim.new(0, 2)
            
            bg.Size = UDim2.new(0, 24, 0, 24)
            bg.Position = UDim2.new(1, -29, 0, y + 3)
            circle.Size = UDim2.new(0, 12, 0, 12)
            circle.Position = UDim2.new(0.5, -6, 0.5, -6)
            
            for _, v in pairs(bg:GetChildren()) do if v:IsA("UIGradient") then v:Destroy() end end
            
            local stroke = bg:FindFirstChildOfClass("UIStroke")
            if not stroke then
                stroke = Instance.new("UIStroke", bg)
                stroke.Thickness = 1.2
            end
            stroke.Color = Color3.fromRGB(255, 255, 255)
            stroke.Enabled = true
            
            if st then
                bg.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                circle.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                circle.BackgroundTransparency = 0
            else
                bg.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                circle.BackgroundTransparency = 1
            end
            
            label.TextColor3 = Color3.fromRGB(255, 255, 255)
        else

            bgCorner.CornerRadius = UDim.new(1, 0)
            circleCorner.CornerRadius = UDim.new(1, 0)
            
            bg.Size = UDim2.new(0, 60, 0, 30)
            bg.Position = UDim2.new(1, -65, 0, y)
            circle.Size = UDim2.new(0, 24, 0, 24)
            circle.Position = st and UDim2.new(1, -27, 0.5, -12) or UDim2.new(0, 3, 0.5, -12)
            circle.BackgroundTransparency = 0
            circle.BackgroundColor3 = Color3.new(1, 1, 1)
            
            local stroke = bg:FindFirstChildOfClass("UIStroke")
            if stroke then stroke.Enabled = false end
            
            if st then
                bg.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                if not bg:FindFirstChildOfClass("UIGradient") then
                    applyGradient(bg)
                end
            else
                for _, v in pairs(bg:GetChildren()) do if v:IsA("UIGradient") then v:Destroy() end end
                bg.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
            end
            
            label.TextColor3 = Color3.fromRGB(220, 190, 255)
        end
        
        if showNotif then showNotification(name .. (st and " включен!" or " выключен.")) end
    end

    local function setState(newState, isLoad)
        state = newState
        updateVisuals(state, not isLoad)
        _G.ConfigState[name] = state
        if callback then callback(state) end
    end

    bg.MouseButton1Click:Connect(function() setState(not state, false) end)
    _G.ConfigUpdaters[name] = function(val) setState(val, true) end
    
    updateVisuals(state, false)
    _G.ConfigState[name] = state
    
    UI.Toggles = UI.Toggles or {}
    table.insert(UI.Toggles, {
        update = updateVisuals,
        getState = function() return state end,
        label = label
    })
    
    return bg, circle, setState
end

local function createSlider(parent, yPos, name, min, max, default, callback)
    local bg = Instance.new("TextButton", parent)
    bg.Text = ""
    bg.AutoButtonColor = false
    bg.Size = UDim2.new(1,-20,0,8); bg.Position = UDim2.new(0, 10, 0, yPos + 25); bg.BackgroundColor3 = Color3.fromRGB(50,50,60)
    Instance.new("UICorner", bg)
    local lbl = Instance.new("TextLabel", parent); lbl.Size = UDim2.new(1,0,0,25)
    lbl.Position = UDim2.new(0, 0, 0, yPos); lbl.BackgroundTransparency = 1; lbl.Text = name .. ": " .. default
    lbl.TextColor3 = Color3.fromRGB(220, 190, 255)
    lbl.Font = Enum.Font.GothamBold; lbl.TextXAlignment = Enum.TextXAlignment.Left
    local fill = Instance.new("Frame", bg); fill.Size = UDim2.new((default-min)/(max-min),0,1,0)
    fill.BackgroundColor3 = Color3.fromRGB(220,190,255); Instance.new("UICorner", fill)
    local knob = Instance.new("Frame", bg)
    knob.Size = UDim2.new(0, 16, 0, 16); knob.Position = UDim2.new((default-min)/(max-min), -8, 0.5, -8); knob.BackgroundColor3 = Color3.new(1, 1, 1)
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
    
    local dragging = false
    local function update(x, isValue)
        local p, val
        if isValue then
            val = math.clamp(x, min, max)
            p = (val - min) / (max - min)
        else
            p = math.clamp((x - bg.AbsolutePosition.X) / bg.AbsoluteSize.X, 0, 1)
            val = math.floor(min + (max - min) * p)
        end
        lbl.Text = name .. ": " .. val
        fill.Size = UDim2.new(p, 0, 1, 0); knob.Position = UDim2.new(p, -8, 0.5, -8)
        _G.ConfigState[name] = val
        if callback then callback(val) end
    end
    
    bg.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = true; update(i.Position.X) end end)
    Services.UIS.InputChanged:Connect(function(i) if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then update(i.Position.X) end end)
    Services.UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end end)
    
    _G.ConfigUpdaters[name] = function(val) update(val, true) end
    _G.ConfigState[name] = default
end

local function createMenuBtn(parent, text, posY, showArrow)
    local btn = Instance.new("TextButton", parent)
    btn.Size = UDim2.new(1,-20,0,35)
    btn.Position = UDim2.new(0,10,0,posY); btn.BackgroundColor3 = Color3.fromRGB(255,255,255); btn.Text = ""; applyGradient(btn)
    Instance.new("UICorner", btn)
    local lbl = Instance.new("TextLabel", btn)
    lbl.Size = UDim2.new(1,0,1,0); lbl.BackgroundTransparency = 1
    lbl.Text = text; lbl.TextColor3 = Color3.fromRGB(255, 255, 255); lbl.Font = Enum.Font.GothamBold
    local arrow = nil
    if showArrow then
        arrow = Instance.new("TextLabel", btn)
        arrow.Size = UDim2.new(0,20,1,0); arrow.Position = UDim2.new(1,-25,0,0); arrow.BackgroundTransparency = 1; arrow.Text = "▼"
        arrow.TextColor3 = Color3.fromRGB(255, 255, 255)
    end
    return btn, arrow, lbl
end

UI.Screen = Instance.new("ScreenGui")
UI.Screen.Parent = Services.Core:FindFirstChild("RobloxGui") or LP:WaitForChild("PlayerGui")
UI.Screen.ResetOnSpawn = false
UI.Screen.Name = "MainGUI"

local ManualOpPanel = Instance.new("Frame", UI.Screen)
ManualOpPanel.Size = UDim2.new(0, 300, 0, 40)
ManualOpPanel.Position = UDim2.new(0.5, -150, 0, 10) 
ManualOpPanel.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
ManualOpPanel.BackgroundTransparency = 0.1
ManualOpPanel.Visible = false
applyGradient(ManualOpPanel)
Instance.new("UICorner", ManualOpPanel).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", ManualOpPanel).Color = _G.CurrentGradientColors[2]
ManualOpPanel.UIStroke.Thickness = 1.2

local ManualInput = Instance.new("TextBox", ManualOpPanel)
ManualInput.Size = UDim2.new(1, -70, 1, -10)
ManualInput.Position = UDim2.new(0, 10, 0, 5)
ManualInput.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
ManualInput.TextColor3 = Color3.new(1, 1, 1)
ManualInput.Font = Enum.Font.Gotham
ManualInput.TextSize = 14
ManualInput.PlaceholderText = "Enter function name..."
ManualInput.Text = ""
ManualInput.ClearTextOnFocus = false
Instance.new("UICorner", ManualInput).CornerRadius = UDim.new(0, 6)

local ManualEnterBtn = Instance.new("TextButton", ManualOpPanel)
ManualEnterBtn.Size = UDim2.new(0, 50, 1, -10)
ManualEnterBtn.Position = UDim2.new(1, -55, 0, 5)
ManualEnterBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
ManualEnterBtn.Text = "Enter"
ManualEnterBtn.Font = Enum.Font.GothamBold
ManualEnterBtn.TextColor3 = Color3.new(1, 1, 1)
applyGradient(ManualEnterBtn)
Instance.new("UICorner", ManualEnterBtn).CornerRadius = UDim.new(0, 6)

local InstrWin = Instance.new("Frame", UI.Screen)
InstrWin.Size = UDim2.new(0, 350, 0, 300)
InstrWin.Position = UDim2.new(0.5, -175, 0.5, -150)
InstrWin.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
applyGradient(InstrWin)
InstrWin.BackgroundTransparency = 0.1
InstrWin.Visible = false
InstrWin.ClipsDescendants = true
Instance.new("UICorner", InstrWin).CornerRadius = UDim.new(0, 10)
Instance.new("UIStroke", InstrWin).Color = _G.CurrentGradientColors[2]
InstrWin.UIStroke.Thickness = 1.2

local InstrTopBar = Instance.new("Frame", InstrWin)
InstrTopBar.Size = UDim2.new(1, 0, 0, 30)
InstrTopBar.BackgroundTransparency = 1
makeDraggable(InstrWin, InstrTopBar)

local InstrTitle = Instance.new("TextLabel", InstrTopBar)
InstrTitle.Size = UDim2.new(0, 200, 1, 0)
InstrTitle.Position = UDim2.new(0, 15, 0, 0)
InstrTitle.BackgroundTransparency = 1
InstrTitle.Text = "Instruction Manual"
InstrTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
InstrTitle.Font = Enum.Font.GothamBold
InstrTitle.TextXAlignment = Enum.TextXAlignment.Left

local InstrCloseBtn = Instance.new("TextButton", InstrTopBar)
InstrCloseBtn.Size = UDim2.new(0, 25, 0, 25)
InstrCloseBtn.Position = UDim2.new(1, -30, 0, 2)
InstrCloseBtn.BackgroundTransparency = 1
InstrCloseBtn.Text = "X"
InstrCloseBtn.TextColor3 = Color3.new(1, 1, 1)
InstrCloseBtn.Font = Enum.Font.GothamBold

local InstrText = Instance.new("TextLabel", InstrWin)
InstrText.Size = UDim2.new(1, -20, 0, 60)
InstrText.Position = UDim2.new(0, 10, 0, 35)
InstrText.BackgroundTransparency = 1
InstrText.Text = "In the text input field, enter the name of any function, for example Noclip, then press enter and the function turns on automatically."
InstrText.TextColor3 = Color3.fromRGB(240, 240, 240)
InstrText.Font = Enum.Font.Gotham
InstrText.TextSize = 13
InstrText.TextWrapped = true
InstrText.TextXAlignment = Enum.TextXAlignment.Left
InstrText.TextYAlignment = Enum.TextYAlignment.Top

local FuncListScroll = Instance.new("ScrollingFrame", InstrWin)
FuncListScroll.Size = UDim2.new(1, -20, 1, -105)
FuncListScroll.Position = UDim2.new(0, 10, 0, 95)
FuncListScroll.BackgroundTransparency = 1
FuncListScroll.ScrollBarThickness = 4
FuncListScroll.BorderSizePixel = 0
local FuncListLayout = Instance.new("UIListLayout", FuncListScroll)
FuncListLayout.Padding = UDim.new(0, 5)

local function refreshFunctionList()
    for _, v in pairs(FuncListScroll:GetChildren()) do
        if v:IsA("TextLabel") then v:Destroy() end
    end
    for name, _ in pairs(_G.ConfigUpdaters) do
        local lbl = Instance.new("TextLabel", FuncListScroll)
        lbl.Size = UDim2.new(1, 0, 0, 25)
        lbl.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
        lbl.BackgroundTransparency = 0.5
        lbl.Text = " " .. name
        lbl.TextColor3 = Color3.fromRGB(220, 190, 255)
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 13
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 4)
    end
    FuncListScroll.CanvasSize = UDim2.new(0, 0, 0, FuncListLayout.AbsoluteContentSize.Y + 5)
end

local function executeManualCommand()
    local cmd = ManualInput.Text:lower()
    local found = false
  
    for name, updater in pairs(_G.ConfigUpdaters) do
        if name:lower() == cmd then
            
            updater(not _G.ConfigState[name])
            showNotification(name .. " toggled manually!")
            found = true
            break
        end
    end
    if not found then
        showNotification("Function not found: " .. ManualInput.Text)
    end
    ManualInput.Text = ""
end

ManualEnterBtn.MouseButton1Click:Connect(executeManualCommand)
ManualInput.FocusLost:Connect(function(enterPressed)
    if enterPressed then executeManualCommand() end
end)

do 
    local WelcomeGui = Instance.new("Frame", UI.Screen)
    WelcomeGui.Size = UDim2.new(0, 440, 0, 200)
    WelcomeGui.Position = UDim2.new(0.5, -220, 0.5, -100); WelcomeGui.BackgroundColor3 = Color3.fromRGB(255, 255, 255); WelcomeGui.BackgroundTransparency = 0.15; WelcomeGui.BorderSizePixel = 0; applyGradient(WelcomeGui)
    Instance.new("UICorner", WelcomeGui).CornerRadius = UDim.new(0, 12)
    Instance.new("UIStroke", WelcomeGui).Color = _G.CurrentGradientColors[2]
    WelcomeGui.UIStroke.Thickness = 1.5
    local txt = Instance.new("TextLabel", WelcomeGui); txt.Size = UDim2.new(1, -40, 0, 70)
    txt.Position = UDim2.new(0, 20, 0, 30); txt.BackgroundTransparency = 1; txt.Text = "The script is currently in beta testing, so there may be bugs and flaws."
    txt.Font = Enum.Font.GothamBold; txt.TextSize = 16; txt.TextColor3 = Color3.fromRGB(255, 255, 255)
    txt.TextWrapped = true
    
    local GithubBtn = Instance.new("TextButton", WelcomeGui)
    GithubBtn.Size = UDim2.new(0, 180, 0, 40); GithubBtn.Position = UDim2.new(0, 25, 0, 125); GithubBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255); GithubBtn.Text = ""
    applyGradient(GithubBtn); Instance.new("UICorner", GithubBtn).CornerRadius = UDim.new(0, 8)
    local glbl = Instance.new("TextLabel", GithubBtn); glbl.Size = UDim2.new(1, 0, 1, 0)
    glbl.BackgroundTransparency = 1; glbl.Text = "our GitHub"; glbl.Font = Enum.Font.GothamBold; glbl.TextSize = 14
    glbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    GithubBtn.MouseButton1Click:Connect(function() pcall(function() setclipboard("https://github.com/CherryCalCor") end) end)

    local LaunchBtn = Instance.new("TextButton", WelcomeGui)
    LaunchBtn.Size = UDim2.new(0, 190, 0, 40); LaunchBtn.Position = UDim2.new(1, -215, 0, 125); LaunchBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255); LaunchBtn.Text = ""
    applyGradient(LaunchBtn); Instance.new("UICorner", LaunchBtn).CornerRadius = UDim.new(0, 8)
    local llbl = Instance.new("TextLabel", LaunchBtn); llbl.Size = UDim2.new(1, 0, 1, 0)
    llbl.BackgroundTransparency = 1; llbl.Text = "Launching the main menu"; llbl.Font = Enum.Font.GothamBold; llbl.TextSize = 13
    llbl.TextColor3 = Color3.fromRGB(255, 255, 255)

    local welcomeDone = false
    LaunchBtn.MouseButton1Click:Connect(function() welcomeDone = true; WelcomeGui.Visible = false; WelcomeGui:Destroy() end); makeDraggable(WelcomeGui)
    repeat task.wait() until welcomeDone
end

do 
    local LoadingFrame = Instance.new("Frame", UI.Screen)
    LoadingFrame.Size = UDim2.new(0,500,0,300)
    LoadingFrame.Position = UDim2.new(0.5,-250,0.5,-150); LoadingFrame.BackgroundColor3 = Color3.fromRGB(255,255,255); applyGradient(LoadingFrame); LoadingFrame.BackgroundTransparency = 0.15; Instance.new("UICorner", LoadingFrame).CornerRadius = UDim.new(0,20); Instance.new("UIStroke", LoadingFrame).Color = _G.CurrentGradientColors[2]
    LoadingFrame.UIStroke.Thickness = 1.5

    local LoadingTitle = Instance.new("TextLabel", LoadingFrame); LoadingTitle.Size = UDim2.new(1,0,0,60); LoadingTitle.Position = UDim2.new(0,0,0.55,0); LoadingTitle.BackgroundTransparency = 1
    LoadingTitle.Text = "SEPTUS HUB"; LoadingTitle.Font = Enum.Font.GothamBlack; LoadingTitle.TextSize = 34
    LoadingTitle.TextColor3 = Color3.fromRGB(220,190,255)
    
    local LoadingLogo = Instance.new("ImageLabel", LoadingFrame)
    LoadingLogo.Size = UDim2.new(0, 80, 0, 80)
    LoadingLogo.Position = UDim2.new(0.5, -40, 0.35, -55)
    LoadingLogo.BackgroundTransparency = 1
    LoadingLogo.Image = _G.NotificationAssetID
    Instance.new("UICorner", LoadingLogo).CornerRadius = UDim.new(0, 8)

    local LoadingBarBG = Instance.new("Frame", LoadingFrame)
    LoadingBarBG.Size = UDim2.new(0,250,0,10); LoadingBarBG.Position = UDim2.new(0.5,-125,0.75,0); LoadingBarBG.BackgroundColor3 = Color3.fromRGB(40,40,50); LoadingBarBG.BorderSizePixel = 0
    Instance.new("UICorner", LoadingBarBG)
    local LoadingBar = Instance.new("Frame", LoadingBarBG); LoadingBar.Size = UDim2.new(0,0,1,0); LoadingBar.BackgroundColor3 = Color3.fromRGB(210,180,255); LoadingBar.BorderSizePixel = 0
    Instance.new("UICorner", LoadingBar)

    Services.TS:Create(LoadingBar, TweenInfo.new(4, Enum.EasingStyle.Linear), {Size = UDim2.new(1,0,1,0)}):Play(); task.wait(4)
    Services.TS:Create(LoadingFrame, TweenInfo.new(0.8), {BackgroundTransparency = 1}):Play()
    Services.TS:Create(LoadingTitle, TweenInfo.new(0.8), {TextTransparency = 1}):Play(); Services.TS:Create(LoadingBarBG, TweenInfo.new(0.8), {BackgroundTransparency = 1}):Play(); Services.TS:Create(LoadingBar, TweenInfo.new(0.8), {BackgroundTransparency = 1}):Play()
    Services.TS:Create(LoadingLogo, TweenInfo.new(0.8), {ImageTransparency = 1}):Play()
    task.wait(1); LoadingFrame:Destroy()
    _G.MainMenuLoaded = true
end

UI.Frame = Instance.new("Frame", UI.Screen)
UI.Frame.Size = UDim2.new(0, 437, 0, 238); UI.Frame.Position = UDim2.new(0.5, -218.5, 0.5, -119)
UI.Frame.BackgroundColor3 = Color3.fromRGB(255, 255, 255); UI.Frame.BackgroundTransparency = 0.1; UI.Frame.BorderSizePixel = 0; UI.Frame.ClipsDescendants = true; UI.Frame.Visible = false
applyGradient(UI.Frame)
Instance.new("UICorner", UI.Frame).CornerRadius = UDim.new(0,10)
local mainStroke = Instance.new("UIStroke", UI.Frame); mainStroke.Color = _G.CurrentGradientColors[2]
mainStroke.Thickness = 1.2

local Watermark = Instance.new("ImageLabel", UI.Frame)
Watermark.Size = UDim2.new(0, 160, 0, 160)
Watermark.Position = UDim2.new(1, -150, 1, -150)
Watermark.BackgroundTransparency = 1
Watermark.ImageTransparency = 0.85 
Watermark.Image = _G.NotificationAssetID 
Watermark.ZIndex = 0

local TopBar = Instance.new("Frame", UI.Frame)
TopBar.Size = UDim2.new(1, -2, 0, 1); TopBar.Position = UDim2.new(0, 1, 0.12, 0)
TopBar.BackgroundColor3 = Color3.fromRGB(140,140,140); TopBar.BackgroundTransparency = 0.35; TopBar.BorderSizePixel = 0

UI.SideBar = Instance.new("Frame", UI.Frame)
UI.SideBar.Size = UDim2.new(0, 1, 1, -30)
UI.SideBar.Position = UDim2.new(0, 100, 0, 30); UI.SideBar.BackgroundColor3 = Color3.fromRGB(140,140,140); UI.SideBar.BackgroundTransparency = 0.35
UI.SideBar.BorderSizePixel = 0

UI.SideMenuScroll = Instance.new("ScrollingFrame", UI.Frame)
UI.SideMenuScroll.Size = UDim2.new(0, 105, 1, -35); UI.SideMenuScroll.Position = UDim2.new(0, 0, 0, 35); UI.SideMenuScroll.BackgroundTransparency = 1
UI.SideMenuScroll.ScrollBarThickness = 2; UI.SideMenuScroll.ScrollBarImageColor3 = Color3.fromRGB(220,190,255); UI.SideMenuScroll.BorderSizePixel = 0
local SideLayout = Instance.new("UIListLayout", UI.SideMenuScroll); SideLayout.Padding = UDim.new(0, 7); SideLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
SideLayout.SortOrder = Enum.SortOrder.LayoutOrder
SideLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() UI.SideMenuScroll.CanvasSize = UDim2.new(0, 0, 0, SideLayout.AbsoluteContentSize.Y + 10) end)

local function createNavBtn(text, order)
    local btn = Instance.new("TextButton", UI.SideMenuScroll)
    btn.Size = UDim2.new(0,80,0,28); btn.BackgroundColor3 = Color3.fromRGB(255,255,255); applyGradient(btn); btn.Text = ""; btn.LayoutOrder = order
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0,8)
    local lbl = Instance.new("TextLabel", btn); lbl.Size = UDim2.new(1,0,1,0); lbl.BackgroundTransparency = 1
    lbl.Text = text; lbl.TextColor3 = Color3.fromRGB(255, 255, 255); lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 14
    local indicator = Instance.new("Frame", btn); indicator.Name = "Indicator"; indicator.Size = UDim2.new(0, 3, 0.6, 0)
    indicator.Position = UDim2.new(1, -6, 0.2, 0); indicator.BackgroundColor3 = Color3.fromRGB(220, 190, 255); indicator.BackgroundTransparency = 1
    Instance.new("UICorner", indicator).CornerRadius = UDim.new(1, 0)
    return btn
end

local function createPage(canvasY)
    local page = Instance.new("ScrollingFrame", UI.Frame)
    page.Position = UDim2.new(0,110,0,40)
    page.Size = UDim2.new(1,-120,1,-50); page.CanvasSize = UDim2.new(0,0,0,canvasY); page.ScrollBarThickness = 4; page.BackgroundTransparency = 1; page.Visible = false
    page.BorderSizePixel = 0
    return page
end

UI.NavBtns.Home = createNavBtn("Home", 1); UI.NavBtns.Server = createNavBtn("Server", 2)
UI.NavBtns.Visuals = createNavBtn("Visuals", 3)
UI.NavBtns.Teleport = createNavBtn("Teleport", 4); UI.NavBtns.Moved = createNavBtn("Moved", 5); UI.NavBtns.Misc = createNavBtn("Misc", 6)
UI.NavBtns.Settings = createNavBtn("Settings", 7) 
UI.NavBtns.Shaders = createNavBtn("Shaders", 8)
UI.NavBtns.Protect = createNavBtn("Protect", 9)
UI.NavBtns.Funny = createNavBtn("Funny", 10)
UI.NavBtns.Config = createNavBtn("Config", 11)
UI.NavBtns.QoL = createNavBtn("QoL", 12)
UI.NavBtns.Help = createNavBtn("Help", 13)

UI.Pages.Home = createPage(400); UI.Pages.Server = Instance.new("Frame", UI.Frame)
UI.Pages.Visuals = createPage(900)
UI.Pages.Teleport = createPage(700)
UI.Pages.Moved = createPage(500)
UI.Pages.Misc = createPage(700) 
UI.Pages.Shaders = createPage(400)
UI.Pages.Protect = createPage(300)
UI.Pages.Funny = createPage(500)
UI.Pages.Config = createPage(500)
UI.Pages.QoL = createPage(600)
UI.Pages.Help = createPage(1000)

UI.Pages.Server.Visible = false; UI.Pages.Server.Position = UDim2.new(0,110,0,40)
UI.Pages.Server.Size = UDim2.new(1,-120,1,-50)
UI.Pages.Server.BackgroundTransparency = 1

do 
    local PlayerCard = Instance.new("Frame", UI.Pages.Home)
    PlayerCard.Size = UDim2.new(1,-10,0,80)
    PlayerCard.BackgroundColor3 = Color3.fromRGB(255, 255, 255); applyGradient(PlayerCard); PlayerCard.BackgroundTransparency = .15; Instance.new("UICorner", PlayerCard)
    local Avatar = Instance.new("ImageLabel", PlayerCard)
    Avatar.Size = UDim2.new(0,55,0,55); Avatar.Position = UDim2.new(0,10,0.5,-27); Avatar.BackgroundTransparency = 1
    pcall(function() Avatar.Image = Services.Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420) end)
    local Welcome = Instance.new("TextLabel", PlayerCard)
    Welcome.Position = UDim2.new(0,75,0,20); Welcome.Size = UDim2.new(1,-80,0,30); Welcome.BackgroundTransparency = 1; Welcome.Text = "Welcome, " .. LP.Name; Welcome.TextColor3 = Color3.fromRGB(255,255,255)
    Welcome.Font = Enum.Font.GothamBold; Welcome.TextSize = 18; Welcome.TextXAlignment = Enum.TextXAlignment.Left

    local Status = Instance.new("Frame", UI.Pages.Home); Status.Position = UDim2.new(0,0,0,95)
    Status.Size = UDim2.new(1,-10,0,160); Status.BackgroundColor3 = Color3.fromRGB(255, 255, 255); applyGradient(Status); Status.BackgroundTransparency = .15
    Instance.new("UICorner", Status)
    local StatusTitle = Instance.new("TextLabel", Status); StatusTitle.Text = "Status"; StatusTitle.Position = UDim2.new(0,10,0,5); StatusTitle.Size = UDim2.new(1,0,0,20)
    StatusTitle.BackgroundTransparency = 1; StatusTitle.TextColor3 = Color3.fromRGB(255,255,255); StatusTitle.Font = Enum.Font.GothamBold; StatusTitle.TextXAlignment = Enum.TextXAlignment.Left
    local GameLabel = Instance.new("TextLabel", Status)
    local FPSLabel = Instance.new("TextLabel", Status); local PingLabel = Instance.new("TextLabel", Status)
    local PlayersLabel = Instance.new("TextLabel", Status)
    for i, v in pairs({GameLabel, FPSLabel, PingLabel, PlayersLabel}) do v.Position = UDim2.new(0, 10, 0, 30 + (i * 25))
    v.Size = UDim2.new(1,-20, 0,20); v.BackgroundTransparency = 1; v.TextColor3 = Color3.fromRGB(255,255,255); v.Font = Enum.Font.Gotham
    v.TextXAlignment = Enum.TextXAlignment.Left end
    pcall(function() GameLabel.Text = "Game      " .. game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name end)
    task.spawn(function() while UI.Screen and UI.Screen.Parent do FPSLabel.Text = "FPS     " .. math.floor(workspace:GetRealPhysicsFPS()); PingLabel.Text = "Ping     " .. math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()) .. " ms"; PlayersLabel.Text = "Players      " .. #Services.Players:GetPlayers(); task.wait(1) end end)

    local NoteCont = Instance.new("Frame", UI.Pages.Home)
    NoteCont.Size = UDim2.new(1, -10, 0, 35)
    NoteCont.Position = UDim2.new(0, 0, 0, 265)
    NoteCont.BackgroundTransparency = 1
    
    local NotepadWin = Instance.new("Frame", UI.Screen)
    NotepadWin.Size = UDim2.new(0, 300, 0, 250); NotepadWin.Position = UDim2.new(0.5, 100, 0.5, -125);
    NotepadWin.BackgroundColor3 = Color3.fromRGB(255, 255, 255); applyGradient(NotepadWin)
    NotepadWin.BackgroundTransparency = 0.1; NotepadWin.Visible = false; NotepadWin.ClipsDescendants = true
    Instance.new("UICorner", NotepadWin).CornerRadius = UDim.new(0, 10)
    Instance.new("UIStroke", NotepadWin).Color = _G.CurrentGradientColors[2]
    
    local NoteTopBar = Instance.new("Frame", NotepadWin)
    NoteTopBar.Size = UDim2.new(1, 0, 0, 30); NoteTopBar.BackgroundTransparency = 1
    makeDraggable(NotepadWin, NoteTopBar)
    
    local NoteTitle = Instance.new("TextLabel", NoteTopBar)
    NoteTitle.Size = UDim2.new(0, 100, 1, 0); NoteTitle.Position = UDim2.new(0, 15, 0, 0)
    NoteTitle.BackgroundTransparency = 1; NoteTitle.Text = "Notepad"; NoteTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
    NoteTitle.Font = Enum.Font.GothamBold; NoteTitle.TextXAlignment = Enum.TextXAlignment.Left
    
    local NoteMinBtn = Instance.new("TextButton", NoteTopBar)
    NoteMinBtn.Size = UDim2.new(0, 25, 0, 25); NoteMinBtn.Position = UDim2.new(1, -55, 0, 2)
    NoteMinBtn.BackgroundTransparency = 1; NoteMinBtn.Text = "-"; NoteMinBtn.TextColor3 = Color3.new(1,1,1)
    
    local NoteCloseBtn = Instance.new("TextButton", NoteTopBar)
    NoteCloseBtn.Size = UDim2.new(0, 25, 0, 25); NoteCloseBtn.Position = UDim2.new(1, -30, 0, 2)
    NoteCloseBtn.BackgroundTransparency = 1; NoteCloseBtn.Text = "X"; NoteCloseBtn.TextColor3 = Color3.new(1,1,1)
    NoteCloseBtn.Font = Enum.Font.GothamBold
    
    local NoteBox = Instance.new("TextBox", NotepadWin)
    NoteBox.Size = UDim2.new(1, -20, 1, -45); NoteBox.Position = UDim2.new(0, 10, 0, 35)
    NoteBox.BackgroundColor3 = Color3.fromRGB(30, 30, 35); NoteBox.BackgroundTransparency = 0.5
    NoteBox.TextColor3 = Color3.new(1, 1, 1); NoteBox.Font = Enum.Font.Gotham; NoteBox.TextSize = 14
    NoteBox.TextXAlignment = Enum.TextXAlignment.Left; NoteBox.TextYAlignment = Enum.TextYAlignment.Top
    NoteBox.ClearTextOnFocus = false; NoteBox.MultiLine = true; NoteBox.TextWrapped = true
    NoteBox.Text = "Write your notes here..."
    Instance.new("UICorner", NoteBox).CornerRadius = UDim.new(0, 6)
    
    local noteMinimized = false
    NoteMinBtn.MouseButton1Click:Connect(function() 
        noteMinimized = not noteMinimized
        NotepadWin:TweenSize(UDim2.new(0, 300, 0, noteMinimized and 30 or 250), "Out", "Quad", 0.2, true)
        NoteBox.Visible = not noteMinimized 
    end)
    
    local NotepadToggle, NotepadCircle, setNotepad = createToggle(NoteCont, "Notepad", 0, false, function(state)
        NotepadWin.Visible = state
    end)
    NoteCloseBtn.MouseButton1Click:Connect(function() setNotepad(false, true); NotepadWin.Visible = false end)

    local ManualOpCont = Instance.new("Frame", UI.Pages.Home)
    ManualOpCont.Size = UDim2.new(1, -10, 0, 35)
    ManualOpCont.Position = UDim2.new(0, 0, 0, 305) -- Под Notepad
    ManualOpCont.BackgroundTransparency = 1
    
    local ManualToggle, ManualCircle, setManual = createToggle(ManualOpCont, "Manual operation", 0, false, function(state)
        ManualOpPanel.Visible = state
    end)

    local InstrCont = Instance.new("Frame", UI.Pages.Home)
    InstrCont.Size = UDim2.new(1, -10, 0, 35)
    InstrCont.Position = UDim2.new(0, 0, 0, 345) 
    InstrCont.BackgroundTransparency = 1

    local InstrToggle, InstrCircle, setInstr = createToggle(InstrCont, "Instruction manual", 0, false, function(state)
        InstrWin.Visible = state
        if state then refreshFunctionList() end
    end)
    
    InstrCloseBtn.MouseButton1Click:Connect(function() setInstr(false, true); InstrWin.Visible = false end)

    local TopStatusPanel = Instance.new("Frame", UI.Screen)
    TopStatusPanel.Size = UDim2.new(0.3, 0, 0, 35)
    TopStatusPanel.Position = UDim2.new(0.5, 0, 0, 5)
    TopStatusPanel.AnchorPoint = Vector2.new(0.5, 0)
    TopStatusPanel.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
    TopStatusPanel.BackgroundTransparency = 0.2
    TopStatusPanel.Visible = false
    applyGradient(TopStatusPanel)
    Instance.new("UICorner", TopStatusPanel).CornerRadius = UDim.new(0, 8)
    Instance.new("UIStroke", TopStatusPanel).Color = _G.CurrentGradientColors[2]
    TopStatusPanel.UIStroke.Thickness = 1.2

    local TopStatusLayout = Instance.new("UIListLayout", TopStatusPanel)
    TopStatusLayout.FillDirection = Enum.FillDirection.Horizontal
    TopStatusLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    TopStatusLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    TopStatusLayout.Padding = UDim.new(0, 15)

    local function createStatusLabel(text)
        local lbl = Instance.new("TextLabel", TopStatusPanel)
        lbl.Size = UDim2.new(0, 0, 1, 0)
        lbl.AutomaticSize = Enum.AutomaticSize.X
        lbl.BackgroundTransparency = 1
        lbl.Text = text
        lbl.TextColor3 = Color3.fromRGB(240, 240, 240)
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 13
        return lbl
    end

    local topFPSLabel = createStatusLabel("FPS: 0")
    local topPingLabel = createStatusLabel("Ping: 0 ms")
    local topTimeLabel = createStatusLabel("Time: 00:00")

    task.spawn(function()
        while task.wait(1) do
            if TopStatusPanel.Visible then
                
                local fps = math.floor(workspace:GetRealPhysicsFPS())
                local ping = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue())
                
                local totalSeconds = math.floor(workspace.DistributedGameTime)
                local hours = math.floor(totalSeconds / 3600)
                local minutes = math.floor((totalSeconds % 3600) / 60)
                local seconds = totalSeconds % 60
                local timeStr = hours > 0 and string.format("%02d:%02d:%02d", hours, minutes, seconds) or string.format("%02d:%02d", minutes, seconds)
               
                topFPSLabel.Text = "FPS: " .. tostring(fps)
                topPingLabel.Text = "Ping: " .. tostring(ping) .. " ms"
                topTimeLabel.Text = "Time: " .. timeStr
            end
        end
    end)

    local StatusDisplayCont = Instance.new("Frame", UI.Pages.Home)
    StatusDisplayCont.Size = UDim2.new(1, -10, 0, 35)
    StatusDisplayCont.Position = UDim2.new(0, 0, 0, 385) -- Ровно под Instruction manual (+40 пикселей)
    StatusDisplayCont.BackgroundTransparency = 1

    local StatusToggle, StatusCircle, setStatus = createToggle(StatusDisplayCont, "Status display", 0, false, function(state)
        TopStatusPanel.Visible = state
    end)

    UI.Pages.Home.CanvasSize = UDim2.new(0, 0, 0, 490)
end

do 
    local RejoinBtn = Instance.new("TextButton", UI.Pages.Server)
    RejoinBtn.Size = UDim2.new(1,-20,0,35); RejoinBtn.Position = UDim2.new(0,10,0,10); RejoinBtn.BackgroundColor3 = Color3.fromRGB(255,255,255); RejoinBtn.Text = ""; applyGradient(RejoinBtn)
    Instance.new("UICorner", RejoinBtn)
    local rejLbl = Instance.new("TextLabel", RejoinBtn); rejLbl.Size = UDim2.new(1,0,1,0); rejLbl.BackgroundTransparency = 1; rejLbl.Text = "🖱 Rejoin"
    rejLbl.Font = Enum.Font.GothamBold; rejLbl.TextColor3 = Color3.new(1,1,1)
RejoinBtn.MouseButton1Click:Connect(function() 
showNotification("Перезаход на сервер...")
    Services.TP:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) 
end)

    local HopBtn = Instance.new("TextButton", UI.Pages.Server)
    HopBtn.Size = UDim2.new(1,-20,0,35); HopBtn.Position = UDim2.new(0,10,0,55); HopBtn.BackgroundColor3 = Color3.fromRGB(255,255,255); HopBtn.Text = ""; applyGradient(HopBtn)
    Instance.new("UICorner", HopBtn)
    local hopLbl = Instance.new("TextLabel", HopBtn); hopLbl.Size = UDim2.new(1,0,1,0); hopLbl.BackgroundTransparency = 1
    hopLbl.Text = "🖱 Server Hop"; hopLbl.Font = Enum.Font.GothamBold; hopLbl.TextColor3 = Color3.new(1,1,1)

    local ServerWidget = Instance.new("Frame", UI.Screen)
    ServerWidget.Visible = false; ServerWidget.Size = UDim2.new(0, 110, 0, 35); ServerWidget.Position = UDim2.new(0.5, -55, 0, 20); ServerWidget.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    applyGradient(ServerWidget); ServerWidget.BackgroundTransparency = 0.1; Instance.new("UICorner", ServerWidget).CornerRadius = UDim.new(0, 8); Instance.new("UIStroke", ServerWidget).Color = _G.CurrentGradientColors[2]
    local ServerDot = Instance.new("Frame", ServerWidget)
    ServerDot.Size = UDim2.new(0, 10, 0, 10); ServerDot.Position = UDim2.new(0, 10, 0.5, -5); ServerDot.BackgroundColor3 = Color3.fromRGB(220, 190, 255)
    Instance.new("UICorner", ServerDot).CornerRadius = UDim.new(1, 0)
    local ServerWidgetBtn = Instance.new("TextButton", ServerWidget); ServerWidgetBtn.Size = UDim2.new(1, -25, 1, 0)
    ServerWidgetBtn.Position = UDim2.new(0, 25, 0, 0); ServerWidgetBtn.BackgroundTransparency = 1; ServerWidgetBtn.Text = "Servers"; ServerWidgetBtn.TextColor3 = Color3.fromRGB(255, 255, 255); ServerWidgetBtn.Font = Enum.Font.GothamBold
    ServerWidgetBtn.TextSize = 14; makeDraggable(ServerWidget, ServerWidgetBtn)

    local ServerMenu = Instance.new("Frame", UI.Screen); ServerMenu.Visible = false
    ServerMenu.Size = UDim2.new(0, 380, 0, 260); ServerMenu.Position = UDim2.new(0.5, -190, 0.5, -130); ServerMenu.BackgroundColor3 = Color3.fromRGB(255, 255, 255); applyGradient(ServerMenu)
    ServerMenu.BackgroundTransparency = 0.1; Instance.new("UICorner", ServerMenu).CornerRadius = UDim.new(0, 10); Instance.new("UIStroke", ServerMenu).Color = _G.CurrentGradientColors[2]
    local SrvMenuTopBar = Instance.new("Frame", ServerMenu)
    SrvMenuTopBar.Size = UDim2.new(1, 0, 0, 30); SrvMenuTopBar.BackgroundTransparency = 1; local SrvMenuTitle = Instance.new("TextLabel", SrvMenuTopBar); SrvMenuTitle.Size = UDim2.new(0, 120, 1, 0)
    SrvMenuTitle.Position = UDim2.new(0, 15, 0, 0); SrvMenuTitle.BackgroundTransparency = 1; SrvMenuTitle.Text = "Server List"; SrvMenuTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
    SrvMenuTitle.Font = Enum.Font.GothamBold; SrvMenuTitle.TextXAlignment = Enum.TextXAlignment.Left; makeDraggable(ServerMenu, SrvMenuTopBar)
    local SrvSortBtn = Instance.new("TextButton", SrvMenuTopBar)
    SrvSortBtn.Size = UDim2.new(0, 130, 0, 20); SrvSortBtn.Position = UDim2.new(1, -200, 0, 5); SrvSortBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    SrvSortBtn.Text = "Sort: Ascending"; SrvSortBtn.TextColor3 = Color3.new(1, 1, 1); SrvSortBtn.Font = Enum.Font.Gotham; SrvSortBtn.TextSize = 12
    Instance.new("UICorner", SrvSortBtn).CornerRadius = UDim.new(0, 6)
    local SrvMinBtn = Instance.new("TextButton", SrvMenuTopBar); SrvMinBtn.Size = UDim2.new(0, 25, 0, 25)
    SrvMinBtn.Position = UDim2.new(1, -60, 0, 2); SrvMinBtn.BackgroundTransparency = 1; SrvMinBtn.Text = "-"; SrvMinBtn.TextColor3 = Color3.new(1,1,1); SrvMinBtn.TextSize = 18
    local SrvCloseBtn = Instance.new("TextButton", SrvMenuTopBar); SrvCloseBtn.Size = UDim2.new(0, 25, 0, 25); SrvCloseBtn.Position = UDim2.new(1, -30, 0, 2); SrvCloseBtn.BackgroundTransparency = 1
    SrvCloseBtn.Text = "X"; SrvCloseBtn.TextColor3 = Color3.new(1,1,1); SrvCloseBtn.Font = Enum.Font.GothamBold
    local SrvListScroll = Instance.new("ScrollingFrame", ServerMenu)
    SrvListScroll.Size = UDim2.new(1, -20, 1, -40); SrvListScroll.Position = UDim2.new(0, 10, 0, 35); SrvListScroll.BackgroundTransparency = 1; SrvListScroll.ScrollBarThickness = 4
    SrvListScroll.BorderSizePixel = 0; local srvListLayout = Instance.new("UIListLayout", SrvListScroll); srvListLayout.Padding = UDim.new(0, 5)

    local srvSortAscending = true
    local srvMinimized = false
    local function populateServers()
        for _, v in pairs(SrvListScroll:GetChildren()) do if v:IsA("Frame") then v:Destroy() end end
        local s, r = pcall(function() return Services.Http:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Asc&limit=100")) end)
        if s and r and r.data then
            local servers = {}
            for _, srv in pairs(r.data) do if srv.playing and srv.maxPlayers and srv.playing < srv.maxPlayers then table.insert(servers, srv) end end
            table.sort(servers, function(a, b) return srvSortAscending and a.playing < b.playing or a.playing > b.playing end)
            for _, srv in ipairs(servers) do
                local item = Instance.new("Frame", SrvListScroll)
                item.Size = UDim2.new(1, -10, 0, 35); item.BackgroundColor3 = Color3.fromRGB(30, 30, 35); item.BackgroundTransparency = 0.5
                Instance.new("UICorner", item).CornerRadius = UDim.new(0, 6)
                local info = Instance.new("TextLabel", item)
                info.Size = UDim2.new(0, 200, 1, 0); info.Position = UDim2.new(0, 10, 0, 0); info.BackgroundTransparency = 1
                info.Text = "Players: " .. srv.playing .. "/" .. srv.maxPlayers .. "  | Ping: " .. (srv.ping or "?")
                info.TextColor3 = Color3.new(1, 1, 1); info.Font = Enum.Font.Gotham; info.TextSize = 13
                info.TextXAlignment = Enum.TextXAlignment.Left
                local joinBtn = Instance.new("TextButton", item)
                joinBtn.Size = UDim2.new(0, 60, 0, 25); joinBtn.Position = UDim2.new(1, -70, 0.5, -12.5); joinBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255); joinBtn.Text = ""
                applyGradient(joinBtn); Instance.new("UICorner", joinBtn).CornerRadius = UDim.new(0, 6)
                local joinLbl = Instance.new("TextLabel", joinBtn)
                joinLbl.Size = UDim2.new(1,0,1,0); joinLbl.BackgroundTransparency = 1; joinLbl.Text = "Join"; joinLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
                joinLbl.Font = Enum.Font.GothamBold
                joinBtn.MouseButton1Click:Connect(function() showNotification("Подключение..."); Services.TP:TeleportToPlaceInstance(game.PlaceId, srv.id, LP) end)
            end
        end
        SrvListScroll.CanvasSize = UDim2.new(0, 0, 0, srvListLayout.AbsoluteContentSize.Y + 10)
    end
    SrvSortBtn.MouseButton1Click:Connect(function() srvSortAscending = not srvSortAscending; SrvSortBtn.Text = srvSortAscending and "Sort: Ascending" or "Sort: Descending"; task.spawn(populateServers) end)
    SrvMinBtn.MouseButton1Click:Connect(function() srvMinimized = not srvMinimized; ServerMenu:TweenSize(UDim2.new(0, 380, 0, srvMinimized and 30 or 260), "Out", "Quad", 0.2, true); SrvListScroll.Visible = not srvMinimized end)
    SrvCloseBtn.MouseButton1Click:Connect(function() ServerMenu.Visible = false end)
    ServerWidgetBtn.MouseButton1Click:Connect(function() ServerMenu.Visible = not ServerMenu.Visible; if ServerMenu.Visible then task.spawn(populateServers) end end)
    HopBtn.MouseButton1Click:Connect(function() 
    showNotification("Ищем другой сервер...")
    task.spawn(function()
        local s, r = pcall(function() 
            return Services.Http:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Asc&limit=100")) 
        end)
        
        if s and r and r.data then
            for _, srv in ipairs(r.data) do
                if srv.playing and srv.maxPlayers and srv.playing < srv.maxPlayers and srv.id ~= game.JobId then
                    Services.TP:TeleportToPlaceInstance(game.PlaceId, srv.id, LP)
                    return
                end
            end
        end
        showNotification("Не удалось найти подходящий сервер")
    end)
end)

    createToggle(UI.Pages.Server, "Servers Toggle", 100, false, function(state)
        ServerWidget.Visible = state
        if not state then ServerMenu.Visible = false end
    end)
end

do 
    local TPCard = Instance.new("Frame", UI.Pages.Teleport)
    TPCard.Size = UDim2.new(1, -10, 0, 90); TPCard.BackgroundColor3 = Color3.fromRGB(255, 255, 255); applyGradient(TPCard); TPCard.BackgroundTransparency = .15
    Instance.new("UICorner", TPCard)
    local SelectedAvatar = Instance.new("ImageLabel", TPCard); SelectedAvatar.Size = UDim2.new(0, 60, 0, 60)
    SelectedAvatar.Position = UDim2.new(0, 10, 0.5, -30); SelectedAvatar.BackgroundTransparency = 1
    local SelectedName = Instance.new("TextLabel", TPCard)
    SelectedName.Position = UDim2.new(0, 80, 0, 15); SelectedName.Size = UDim2.new(1, -90, 0, 20); SelectedName.BackgroundTransparency = 1; SelectedName.Text = "Player"
    SelectedName.Font = Enum.Font.GothamBold; SelectedName.TextColor3 = Color3.new(1, 1, 1)

    local TPPlayer = nil
    local function makeTPBtn(text, x)
        local b = Instance.new("TextButton", TPCard)
        b.Size = UDim2.new(0, 100, 0, 30); b.Position = UDim2.new(0, x, 0, 50); b.BackgroundColor3 = Color3.fromRGB(255, 255, 255); b.Text = ""
        applyGradient(b); Instance.new("UICorner", b)
        local lbl = Instance.new("TextLabel", b); lbl.Size = UDim2.new(1,0,1,0)
        lbl.BackgroundTransparency = 1; lbl.Text = text; lbl.TextColor3 = Color3.fromRGB(255, 255, 255); lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 14
        return b
    end
    local TPBtn = makeTPBtn("Teleport", 80)
    local SpectateBtn = makeTPBtn("Spectate", 190)

    local PlayersBtn, _, PlayersLbl = createMenuBtn(UI.Pages.Teleport, "Players", 110, false)
    local ToolBtn, _, ToolLbl = createMenuBtn(UI.Pages.Teleport, "Teleport Tool", 160, false)
    local PlayersMenu = Instance.new("ScrollingFrame", UI.Pages.Teleport)
    PlayersMenu.Position = UDim2.new(0, 10, 0, 150); PlayersMenu.Size = UDim2.new(1, -20, 0, 0); PlayersMenu.Visible = false; PlayersMenu.BackgroundTransparency = 1
    PlayersMenu.ScrollBarThickness = 2
    local playersOpen = false

    local function refreshPlayers()
        PlayersMenu:ClearAllChildren()
        local layout = Instance.new("UIListLayout", PlayersMenu); layout.Padding = UDim.new(0, 5)
        for _, plr in ipairs(Services.Players:GetPlayers()) do
            if plr ~= LP then
                local btn = Instance.new("TextButton", PlayersMenu)
                btn.Size = UDim2.new(1, 0, 0, 35); btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255); btn.Text = ""; applyGradient(btn)
                Instance.new("UICorner", btn)
                local lbl = Instance.new("TextLabel", btn)
                lbl.Size = UDim2.new(1,0,1,0); lbl.BackgroundTransparency = 1; lbl.Text = plr.Name; lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
                lbl.Font = Enum.Font.GothamBold
                btn.MouseButton1Click:Connect(function() TPPlayer = plr; SelectedName.Text = plr.Name; pcall(function() SelectedAvatar.Image = Services.Players:GetUserThumbnailAsync(plr.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420) end) end)
            end
        end
        PlayersMenu.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y)
    end

    ToolBtn.MouseButton1Click:Connect(function()
        showNotification("Teleport Tool выдан!")
        local tool = Instance.new("Tool"); tool.Name = "Teleport Tool"; tool.RequiresHandle = false; tool.Parent = LP.Backpack
        table.insert(UI.Connections, tool.Activated:Connect(function() local mouse = LP:GetMouse(); if mouse.Hit and LP.Character then LP.Character:MoveTo(mouse.Hit.Position) end end))
    end)
    PlayersBtn.MouseButton1Click:Connect(function()
        playersOpen = not playersOpen; refreshPlayers(); PlayersMenu.Visible = true; local menuHeight = playersOpen and 200 or 0
        Services.TS:Create(PlayersMenu, TweenInfo.new(0.2), {Size = UDim2.new(1, -20, 0, menuHeight)}):Play()
        Services.TS:Create(ToolBtn, TweenInfo.new(0.2), {Position = UDim2.new(0, 10, 0, 160 + menuHeight)}):Play()
    end)
    TPBtn.MouseButton1Click:Connect(function() if TPPlayer and LP.Character and TPPlayer.Character and TPPlayer.Character:FindFirstChild("HumanoidRootPart") then LP.Character:MoveTo(TPPlayer.Character.HumanoidRootPart.Position); showNotification("Телепортирован к " .. TPPlayer.Name) end end)
    SpectateBtn.MouseButton1Click:Connect(function() if TPPlayer and TPPlayer.Character then local hum = TPPlayer.Character:FindFirstChildOfClass("Humanoid"); if hum then workspace.CurrentCamera.CameraSubject = hum; showNotification("Наблюдение за " .. TPPlayer.Name) end end end)
end

local SettingsWin = Instance.new("Frame", UI.Screen)
SettingsWin.Size = UDim2.new(0, 525, 0, 285)
SettingsWin.Position = UDim2.new(0.5, -262, 0.5, -142)
SettingsWin.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
SettingsWin.BackgroundTransparency = 0.1
SettingsWin.BorderSizePixel = 0
SettingsWin.Visible = false
SettingsWin.ClipsDescendants = true
applyGradient(SettingsWin)
Instance.new("UICorner", SettingsWin).CornerRadius = UDim.new(0, 10)
local setStroke = Instance.new("UIStroke", SettingsWin)
setStroke.Color = _G.CurrentGradientColors[2]
setStroke.Thickness = 1.2

local SetTopBar = Instance.new("Frame", SettingsWin)
SetTopBar.Size = UDim2.new(1, 0, 0, 35)
SetTopBar.BackgroundTransparency = 1
makeDraggable(SettingsWin, SetTopBar)

local SetCloseBtn = Instance.new("TextButton", SetTopBar)
SetCloseBtn.Size = UDim2.new(0, 25, 0, 25)
SetCloseBtn.Position = UDim2.new(1, -30, 0, 5)
SetCloseBtn.BackgroundTransparency = 1
SetCloseBtn.Text = "X"
SetCloseBtn.TextColor3 = Color3.new(1,1,1)
SetCloseBtn.Font = Enum.Font.GothamBold

local SetMinBtn = Instance.new("TextButton", SetTopBar)
SetMinBtn.Size = UDim2.new(0, 25, 0, 25)
SetMinBtn.Position = UDim2.new(1, -60, 0, 5)
SetMinBtn.BackgroundTransparency = 1
SetMinBtn.Text = "-"
SetMinBtn.TextColor3 = Color3.new(1,1,1)
SetMinBtn.TextSize = 18

local ThemeScroll = Instance.new("ScrollingFrame", SettingsWin)
local NotifScroll = Instance.new("ScrollingFrame", SettingsWin)
local GraphicsScroll = Instance.new("ScrollingFrame", SettingsWin)
local activeSettingsScroll = ThemeScroll 

local setMinimized = false
local SetTabsCont = Instance.new("Frame", SettingsWin)
SetTabsCont.Size = UDim2.new(1, -100, 0, 30)
SetTabsCont.Position = UDim2.new(0, 10, 0, 5)
SetTabsCont.BackgroundTransparency = 1
local SetTabsLayout = Instance.new("UIListLayout", SetTabsCont)
SetTabsLayout.FillDirection = Enum.FillDirection.Horizontal
SetTabsLayout.Padding = UDim.new(0, 10)

SetMinBtn.MouseButton1Click:Connect(function()
    setMinimized = not setMinimized
    SettingsWin:TweenSize(UDim2.new(0, 525, 0, setMinimized and 35 or 285), "Out", "Quad", 0.2, true)
    SetTabsCont.Visible = not setMinimized
    if setMinimized then
        ThemeScroll.Visible = false; NotifScroll.Visible = false; GraphicsScroll.Visible = false
    else
        if activeSettingsScroll then activeSettingsScroll.Visible = true end
    end
end)
SetCloseBtn.MouseButton1Click:Connect(function() SettingsWin.Visible = false end)

local function createSetTabBtn(name)
    local btn = Instance.new("TextButton", SetTabsCont)
    btn.Size = UDim2.new(0, 120, 1, 0)
    btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    applyGradient(btn) 
    btn.Text = "" 
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    local lbl = Instance.new("TextLabel", btn)
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = name
    lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 12
    return btn
end

local TabThemeBtn = createSetTabBtn("Theme") 
local TabNotifBtn = createSetTabBtn("Notification")
local TabGraphicsBtn = createSetTabBtn("Graphics")

for _, sf in pairs({ThemeScroll, NotifScroll, GraphicsScroll}) do
    sf.Size = UDim2.new(1, -20, 1, -50)
    sf.Position = UDim2.new(0, 10, 0, 45)
    sf.BackgroundTransparency = 1
    sf.ScrollBarThickness = 4
    sf.BorderSizePixel = 0
    sf.Visible = false
    local layout = Instance.new("UIListLayout", sf)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 5)
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() sf.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 10) end)
end
ThemeScroll.Visible = true

TabThemeBtn.MouseButton1Click:Connect(function() activeSettingsScroll = ThemeScroll; if not setMinimized then ThemeScroll.Visible = true; NotifScroll.Visible = false; GraphicsScroll.Visible = false end end)
TabNotifBtn.MouseButton1Click:Connect(function() activeSettingsScroll = NotifScroll; if not setMinimized then ThemeScroll.Visible = false; NotifScroll.Visible = true; GraphicsScroll.Visible = false end end)
TabGraphicsBtn.MouseButton1Click:Connect(function() activeSettingsScroll = GraphicsScroll; if not setMinimized then ThemeScroll.Visible = false; NotifScroll.Visible = false; GraphicsScroll.Visible = true end end)

local IconToggleCont = Instance.new("Frame", ThemeScroll)
IconToggleCont.LayoutOrder = 1
IconToggleCont.Size = UDim2.new(1, 0, 0, 35); IconToggleCont.BackgroundTransparency = 1

local IconCustWin = Instance.new("Frame", UI.Screen)
IconCustWin.Size = UDim2.new(0, 300, 0, 150); IconCustWin.Position = UDim2.new(0.5, -150, 0.5, 80);
IconCustWin.BackgroundColor3 = Color3.fromRGB(255, 255, 255); IconCustWin.Visible = false
IconCustWin.BorderSizePixel = 0; applyGradient(IconCustWin);
Instance.new("UICorner", IconCustWin).CornerRadius = UDim.new(0, 10); Instance.new("UIStroke", IconCustWin).Color = _G.CurrentGradientColors[2]
local IconTopBar = Instance.new("Frame", IconCustWin)
IconTopBar.Size = UDim2.new(1, 0, 0, 30); IconTopBar.BackgroundTransparency = 1; makeDraggable(IconCustWin, IconTopBar)
local IconTitle = Instance.new("TextLabel", IconTopBar)
IconTitle.Size = UDim2.new(0, 180, 1, 0); IconTitle.Position = UDim2.new(0, 10, 0, 0);
IconTitle.BackgroundTransparency = 1; IconTitle.Text = "Toggle Icon Settings"
IconTitle.TextColor3 = Color3.fromRGB(255, 255, 255); IconTitle.Font = Enum.Font.GothamBold; IconTitle.TextXAlignment = Enum.TextXAlignment.Left
local IconMinBtn = Instance.new("TextButton", IconTopBar)
IconMinBtn.Size = UDim2.new(0, 25, 0, 25); IconMinBtn.Position = UDim2.new(1, -55, 0, 2);
IconMinBtn.BackgroundTransparency = 1; IconMinBtn.Text = "-"; IconMinBtn.TextColor3 = Color3.new(1, 1, 1)
local IconCloseBtn = Instance.new("TextButton", IconTopBar);
IconCloseBtn.Size = UDim2.new(0, 25, 0, 25); IconCloseBtn.Position = UDim2.new(1, -30, 0, 2); IconCloseBtn.BackgroundTransparency = 1; IconCloseBtn.Text = "X";
IconCloseBtn.TextColor3 = Color3.new(1, 1, 1)

local IconContent = Instance.new("Frame", IconCustWin)
IconContent.Size = UDim2.new(1, 0, 1, -30); IconContent.Position = UDim2.new(0, 0, 0, 30); IconContent.BackgroundTransparency = 1
local IconTextBox = Instance.new("TextBox", IconContent); IconTextBox.Size = UDim2.new(1, -20, 0, 35)
IconTextBox.Position = UDim2.new(0, 10, 0, 10); IconTextBox.BackgroundColor3 = Color3.fromRGB(30, 30, 35); IconTextBox.Text = ""; IconTextBox.PlaceholderText = "Paste Toggle Asset ID here..."
IconTextBox.TextColor3 = Color3.new(1, 1, 1); IconTextBox.Font = Enum.Font.Gotham; Instance.new("UICorner", IconTextBox).CornerRadius = UDim.new(0, 6)
IconTextBox:GetPropertyChangedSignal("Text"):Connect(function() 
    local v = IconTextBox.Text; 
    if v ~= "" then 
        local newId = tonumber(v) and "rbxassetid://" .. v or v
        if _G.UpdateToggleIcon then _G.UpdateToggleIcon(newId) end
    end 
end)
local ResetIconBtn = Instance.new("TextButton", IconContent)
ResetIconBtn.Size = UDim2.new(1, -20, 0, 35); ResetIconBtn.Position = UDim2.new(0, 10, 0, 55); ResetIconBtn.BackgroundColor3 = Color3.fromRGB(50, 45, 60)
ResetIconBtn.Text = "Reset Icon ID"; ResetIconBtn.Font = Enum.Font.GothamBold; ResetIconBtn.TextColor3 = Color3.fromRGB(220, 190, 255)
Instance.new("UICorner", ResetIconBtn).CornerRadius = UDim.new(0, 6)
ResetIconBtn.MouseButton1Click:Connect(function() 
    if _G.UpdateToggleIcon then _G.UpdateToggleIcon("rbxassetid://115575023065505") end
    IconTextBox.Text = ""; showNotification("Toggle Icon возвращен по умолчанию!") 
end)

local IconToggle, IconCircle, setIconToggleState = createToggle(IconToggleCont, "Changing the icon", 0, false, function(state)
    IconCustWin.Visible = state
end)
IconCloseBtn.MouseButton1Click:Connect(function() IconCustWin.Visible = false; setIconToggleState(false, true) end)
local iconMinimized = false
IconMinBtn.MouseButton1Click:Connect(function() iconMinimized = not iconMinimized; IconCustWin:TweenSize(UDim2.new(0, 300, 0, iconMinimized and 30 or 150), "Out", "Quad", 0.2, true); IconContent.Visible = not iconMinimized end)

local ColorsBtn, ColorsArrow, ColorsLbl = createMenuBtn(ThemeScroll, "Colors", 0, true)
ColorsBtn.LayoutOrder = 10
local ColorsMenu = Instance.new("Frame", ThemeScroll)
ColorsMenu.LayoutOrder = 11
ColorsMenu.BackgroundTransparency = 1; ColorsMenu.ClipsDescendants = true
ColorsMenu.Size = UDim2.new(1, 0, 0, 0); ColorsMenu.Visible = false
local colorsLayout = Instance.new("UIListLayout", ColorsMenu); colorsLayout.Padding = UDim.new(0, 5)

local colorsOpened = false
ColorsBtn.MouseButton1Click:Connect(function()
    colorsOpened = not colorsOpened
    Services.TS:Create(ColorsArrow, TweenInfo.new(.2), {Rotation = colorsOpened and 180 or 0}):Play()
    ColorsArrow.Text = colorsOpened and "▲" or "▼"
    ColorsMenu.Visible = true
    Services.TS:Create(ColorsMenu, TweenInfo.new(.2), {Size = colorsOpened and UDim2.new(1, 0, 0, 390) or UDim2.new(1, 0, 0, 0)}):Play()
end)

local function createThemeOption(name, c1, c2)
    local btn = Instance.new("TextButton", ColorsMenu)
    btn.Size = UDim2.new(1, 0, 0, 30); btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255); btn.Text = ""
    local grad = Instance.new("UIGradient", btn)
    grad.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, c1), ColorSequenceKeypoint.new(1, c2)}); grad.Rotation = 45; Instance.new("UICorner", btn)
    local lbl = Instance.new("TextLabel", btn)
    lbl.Size = UDim2.new(1, 0, 1, 0); lbl.BackgroundTransparency = 1; lbl.Text = name; lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 13
    lbl.TextColor3 = Color3.new(1, 1, 1)
    btn.MouseButton1Click:Connect(function() _G.changeTheme(c1, c2) end)
end
createThemeOption("Black & Orange", Color3.fromRGB(15, 15, 20), Color3.fromRGB(255, 120, 0))
createThemeOption("Black & Red", Color3.fromRGB(15, 15, 20), Color3.fromRGB(255, 50, 50))
createThemeOption("Black & Green", Color3.fromRGB(15, 15, 20), Color3.fromRGB(50, 255, 50))
createThemeOption("Black & Blue", Color3.fromRGB(15, 15, 20), Color3.fromRGB(50, 100, 255))
createThemeOption("Black & Yellow", Color3.fromRGB(15, 15, 20), Color3.fromRGB(255, 215, 0))
createThemeOption("Black & Cyan", Color3.fromRGB(15, 15, 20), Color3.fromRGB(0, 255, 255))
createThemeOption("Black & Pink", Color3.fromRGB(15, 15, 20), Color3.fromRGB(255, 105, 180))
createThemeOption("Black & White", Color3.fromRGB(15, 15, 20), Color3.fromRGB(240, 240, 240))
createThemeOption("Indigo Night & Gold", Color3.fromRGB(20, 10, 40), Color3.fromRGB(255, 200, 50))
createThemeOption("Deep Aqua & Mint", Color3.fromRGB(10, 35, 40), Color3.fromRGB(100, 255, 180))

local ResetThemeBtn = Instance.new("TextButton", ColorsMenu)
ResetThemeBtn.Size = UDim2.new(1, 0, 0, 30); ResetThemeBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55); ResetThemeBtn.Text = "Reset the theme"; ResetThemeBtn.Font = Enum.Font.GothamBold
ResetThemeBtn.TextSize = 13; ResetThemeBtn.TextColor3 = Color3.fromRGB(220, 190, 255); Instance.new("UICorner", ResetThemeBtn)
ResetThemeBtn.MouseButton1Click:Connect(function() _G.changeTheme(Color3.fromRGB(15, 15, 20), Color3.fromRGB(130, 90, 180)) end)

local WatermarkToggleCont = Instance.new("Frame", ThemeScroll)
WatermarkToggleCont.LayoutOrder = 12 
WatermarkToggleCont.Size = UDim2.new(1, 0, 0, 35)
WatermarkToggleCont.BackgroundTransparency = 1

createToggle(WatermarkToggleCont, "Watermark", 0, true, function(state)
    if Watermark then Watermark.Visible = state end
end)

local OldDesignToggleCont = Instance.new("Frame", ThemeScroll)
OldDesignToggleCont.LayoutOrder = 13
OldDesignToggleCont.Size = UDim2.new(1, 0, 0, 35)
OldDesignToggleCont.BackgroundTransparency = 1

local savedColors = {}
local OldDesignToggle, OldDesignCircle, setOldDesign
local NewDesignToggle, NewDesignCircle, setNewDesign

OldDesignToggle, OldDesignCircle, setOldDesign = createToggle(OldDesignToggleCont, "Old design", 0, false, function(state)
    if state and _G.ConfigState["New design"] then
        showNotification("Сначала выключите New design!")
        task.spawn(function() setOldDesign(false, true) end)
        return
    end

    local injectorColor = Color3.fromRGB(220, 190, 255) 
    local darkBackgroundColor = Color3.fromRGB(25, 25, 30)
    
    for _, obj in pairs(UI.Screen:GetDescendants()) do  
        if obj:IsA("UIGradient") then
            obj.Enabled = not state
        elseif obj:IsA("Frame") or obj:IsA("ScrollingFrame") or obj:IsA("TextButton") or obj:IsA("TextBox") then
            if obj.BackgroundTransparency < 1 then
                if state then
                    if not savedColors[obj] then savedColors[obj] = obj.BackgroundColor3 end
                    
                    local isMainWindow = (obj == UI.Frame) or (obj.Parent == UI.Screen and obj:IsA("Frame"))
                    
                    if isMainWindow then
                        obj.BackgroundColor3 = darkBackgroundColor
                    else
                        obj.BackgroundColor3 = injectorColor
                    end
                else
                    if savedColors[obj] then
                        obj.BackgroundColor3 = savedColors[obj]
                    end
                end
            end
        end
    end
    if not state then savedColors = {} end
end)

_G.NewDesignActive = false
local newDesignSavedColors = {}

local function getTags()
    local versionTag, injectorTag
    if UI.Frame then
        for _, child in ipairs(UI.Frame:GetChildren()) do
            if child:IsA("Frame") then
                local lbl = child:FindFirstChildOfClass("TextLabel")
                if lbl and (lbl.Text:sub(1,2) == "V2" or lbl.Text:find("^V%d")) then
                    versionTag = child
                end
            elseif child:IsA("TextLabel") then
                local text = child.Text:lower()
                if text ~= "septus hub" and text ~= "" and not child.Name:find("Title") then
                    injectorTag = child
                end
            end
        end
    end
    return versionTag, injectorTag
end

local function applyNewDesignTheme()
    if not _G.NewDesignActive then return end
    
    for _, win in ipairs(UI.Screen:GetChildren()) do
        if win:IsA("Frame") then
            win.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            win.BackgroundTransparency = 0
            
            local grad = win:FindFirstChildOfClass("UIGradient")
            if grad then grad.Enabled = false end
            
            local stroke = win:FindFirstChildOfClass("UIStroke")
            if stroke then stroke.Color = Color3.fromRGB(255, 255, 255) end
        end
    end

    for _, v in ipairs(UI.Screen:GetDescendants()) do
        if v:IsA("UIGradient") then
            v.Enabled = false
        end
        
        if v:IsA("ScrollingFrame") then
            v.BackgroundTransparency = 1
            v.ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255)
        end

        if v:IsA("TextLabel") and v.Text and type(v.Text) == "string" then
            local txt = v.Text:lower()
            
            if txt == "notification" then
                v.TextColor3 = Color3.fromRGB(255, 255, 255)
            end

            if string.find(txt, "septus") then
                v.TextColor3 = Color3.fromRGB(255, 255, 255)
            end
        end
        
        if v:IsA("TextButton") and v.Parent ~= UI.SideMenuScroll then
            local isToggle = v:FindFirstChild("circle") or v:FindFirstChildOfClass("Frame")
            if not isToggle then
                if v.BackgroundTransparency < 1 or v.BackgroundColor3 == Color3.fromRGB(255, 255, 255) then
                    v.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    v.BackgroundTransparency = 0
                    v.TextColor3 = Color3.fromRGB(0, 0, 0)
                    
                    for _, lbl in ipairs(v:GetChildren()) do
                        if lbl:IsA("TextLabel") then 
                            lbl.TextColor3 = Color3.fromRGB(0, 0, 0) 
                        end
                    end
                end
            end
        end
    end

    if UI.Pages and UI.Pages.Help then
        for _, elem in ipairs(UI.Pages.Help:GetDescendants()) do
            if elem:IsA("Frame") and elem.BackgroundTransparency < 1 then
                elem.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                local stroke = elem:FindFirstChildOfClass("UIStroke")
                if stroke then stroke.Color = Color3.fromRGB(255, 255, 255) end
            elseif elem:IsA("TextLabel") or elem:IsA("TextBox") then
                elem.TextColor3 = Color3.fromRGB(255, 255, 255)
            end
        end
    end

    local versionTag, injectorTag = getTags()
    if versionTag then
        versionTag.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        versionTag.BackgroundTransparency = 0
        local lbl = versionTag:FindFirstChildOfClass("TextLabel")
        if lbl then lbl.TextColor3 = Color3.fromRGB(0, 0, 0) end
    end
    if injectorTag then
        injectorTag.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        injectorTag.BackgroundTransparency = 0
        injectorTag.TextColor3 = Color3.fromRGB(0, 0, 0)
    end

    if UI.Pages and UI.Pages.Home then
        for _, card in ipairs(UI.Pages.Home:GetChildren()) do
            if card:IsA("Frame") and card.BackgroundTransparency < 1 and card ~= NewDesignToggleCont and card ~= OldDesignToggleCont then
                card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                card.BackgroundTransparency = 0
                for _, t in ipairs(card:GetDescendants()) do
                    if t:IsA("TextLabel") then
                        t.TextColor3 = Color3.fromRGB(0, 0, 0)
                    end
                end
            end
        end
    end

    if UI.SideMenuScroll then
        for _, btn in ipairs(UI.SideMenuScroll:GetChildren()) do
            if btn:IsA("TextButton") then
                btn.BackgroundTransparency = 1
                local lbl = btn:FindFirstChildOfClass("TextLabel")
                if lbl then lbl.TextColor3 = Color3.fromRGB(255, 255, 255) end
                
                local leftLine = btn:FindFirstChild("NewDesignLeftLine")
                if not leftLine then
                    leftLine = Instance.new("Frame", btn)
                    leftLine.Name = "NewDesignLeftLine"
                    leftLine.BorderSizePixel = 0
                    Instance.new("UICorner", leftLine).CornerRadius = UDim.new(0, 2)
                end
                leftLine.Size = UDim2.new(0, 4, 1, 0)
                leftLine.Position = UDim2.new(0, 0, 0, 0)
                
                local defaultInd = btn:FindFirstChild("Indicator")
                if defaultInd then
                    defaultInd.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                    if defaultInd.BackgroundTransparency < 0.5 then
                        leftLine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                        leftLine.BackgroundTransparency = 0
                    else
                        leftLine.BackgroundTransparency = 1
                    end
                end
            end
        end
    end
end

NewDesignToggle, NewDesignCircle, setNewDesign = createToggle(NewDesignToggleCont, "New design", 0, false, function(state)
    if state and _G.ConfigState["Old design"] then
        showNotification("Сначала выключите Old design!")
        task.spawn(function() setNewDesign(false, true) end)
        return
    end

    _G.NewDesignActive = state
    if state then
        for _, v in ipairs(UI.Screen:GetDescendants()) do
            if v:IsA("Frame") or v:IsA("TextButton") or v:IsA("TextLabel") or v:IsA("TextBox") or v:IsA("ScrollingFrame") then
                newDesignSavedColors[v] = {
                    BgColor = v.BackgroundColor3,
                    BgTrans = v.BackgroundTransparency,
                    TextColor = v:IsA("TextLabel") and v.TextColor3 or nil,
                    ScrollBarColor = v:IsA("ScrollingFrame") and v.ScrollBarImageColor3 or nil
                }
            end
        end
        applyNewDesignTheme()
    else

        for obj, info in pairs(newDesignSavedColors) do
            if obj and obj.Parent then
                obj.BackgroundColor3 = info.BgColor
                obj.BackgroundTransparency = info.BgTrans
                if obj:IsA("TextLabel") and info.TextColor then
                    obj.TextColor3 = info.TextColor
                end
                if obj:IsA("ScrollingFrame") and info.ScrollBarColor then
                    obj.ScrollBarImageColor3 = info.ScrollBarColor
                end
            end
        end
        newDesignSavedColors = {}
        
        local versionTag, injectorTag = getTags()
        if versionTag then
            versionTag.BackgroundColor3 = Color3.fromRGB(220, 190, 255)
            versionTag.BackgroundTransparency = 0
            local lbl = versionTag:FindFirstChildOfClass("TextLabel")
            if lbl then lbl.TextColor3 = Color3.fromRGB(0, 0, 0) end
        end
        if injectorTag then
            injectorTag.BackgroundColor3 = Color3.fromRGB(220, 190, 255)
            injectorTag.BackgroundTransparency = 0
            injectorTag.TextColor3 = Color3.fromRGB(20, 20, 25)
        end
        
        for _, v in ipairs(UI.Screen:GetDescendants()) do
            if v:IsA("UIGradient") then v.Enabled = true end
            if v.Name == "NewDesignLeftLine" then v:Destroy() end
            if v.Name == "Indicator" then 
                v.BackgroundColor3 = Color3.fromRGB(255, 255, 255) 
            end
        end
        _G.changeTheme(_G.CurrentGradientColors[1], _G.CurrentGradientColors[2])
    end

    if UI.Toggles then
        for _, toggle in ipairs(UI.Toggles) do
            toggle.update(toggle.getState(), false)
        end
    end
end)

local NotifToggleCont = Instance.new("Frame", NotifScroll); NotifToggleCont.Size = UDim2.new(1, 0, 0, 35); NotifToggleCont.BackgroundTransparency = 1
createToggle(NotifToggleCont, "Enable Notifications", 0, true, function(state) _G.NotificationsEnabled = state end)

local NewNotifCont = Instance.new("Frame", NotifScroll); NewNotifCont.Size = UDim2.new(1, 0, 0, 35); NewNotifCont.BackgroundTransparency = 1
createToggle(NewNotifCont, "New notification system", 0, _G.UseNewNotifications, function(state) _G.UseNewNotifications = state end)

local PlayerNotifCont = Instance.new("Frame", NotifScroll)
PlayerNotifCont.Size = UDim2.new(1, 0, 0, 35); PlayerNotifCont.BackgroundTransparency = 1
local playerNotifsEnabled = false
createToggle(PlayerNotifCont, "Player Notifications", 0, false, function(state) playerNotifsEnabled = state end)

table.insert(UI.Connections, Services.Players.PlayerAdded:Connect(function(plr)
    if playerNotifsEnabled then showNotification(plr.Name .. " зашёл на сервер") end
end))
table.insert(UI.Connections, Services.Players.PlayerRemoving:Connect(function(plr)
    if playerNotifsEnabled then showNotification(plr.Name .. " вышел с сервера") end
end))

local OpenCustBtn = Instance.new("TextButton", NotifScroll)
OpenCustBtn.Size = UDim2.new(1, 0, 0, 35); OpenCustBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255); OpenCustBtn.Text = ""; applyGradient(OpenCustBtn)
Instance.new("UICorner", OpenCustBtn)
local OpenCustLbl = Instance.new("TextLabel", OpenCustBtn); OpenCustLbl.Size = UDim2.new(1, 0, 1, 0); OpenCustLbl.BackgroundTransparency = 1
OpenCustLbl.Text = "Character Customization Menu"; OpenCustLbl.Font = Enum.Font.GothamBold; OpenCustLbl.TextSize = 13
OpenCustLbl.TextColor3 = Color3.new(1, 1, 1)

local CharCustWin = Instance.new("Frame", UI.Screen)
CharCustWin.Size = UDim2.new(0, 300, 0, 150); CharCustWin.Position = UDim2.new(0.5, -150, 0.5, -75); CharCustWin.BackgroundColor3 = Color3.fromRGB(255, 255, 255); CharCustWin.Visible = false
CharCustWin.BorderSizePixel = 0; applyGradient(CharCustWin); Instance.new("UICorner", CharCustWin).CornerRadius = UDim.new(0, 10); Instance.new("UIStroke", CharCustWin).Color = _G.CurrentGradientColors[2]
local CustTopBar = Instance.new("Frame", CharCustWin)
CustTopBar.Size = UDim2.new(1, 0, 0, 30); CustTopBar.BackgroundTransparency = 1; makeDraggable(CharCustWin, CustTopBar)
local CustTitle = Instance.new("TextLabel", CustTopBar)
CustTitle.Size = UDim2.new(0, 180, 1, 0); CustTitle.Position = UDim2.new(0, 10, 0, 0); CustTitle.BackgroundTransparency = 1; CustTitle.Text = "Character Customization"
CustTitle.TextColor3 = Color3.fromRGB(255, 255, 255); CustTitle.Font = Enum.Font.GothamBold; CustTitle.TextXAlignment = Enum.TextXAlignment.Left
local CustMinBtn = Instance.new("TextButton", CustTopBar)
CustMinBtn.Size = UDim2.new(0, 25, 0, 25); CustMinBtn.Position = UDim2.new(1, -55, 0, 2); CustMinBtn.BackgroundTransparency = 1; CustMinBtn.Text = "-"; CustMinBtn.TextColor3 = Color3.new(1, 1, 1)
local CustCloseBtn = Instance.new("TextButton", CustTopBar); CustCloseBtn.Size = UDim2.new(0, 25, 0, 25)
CustCloseBtn.Position = UDim2.new(1, -30, 0, 2); CustCloseBtn.BackgroundTransparency = 1; CustCloseBtn.Text = "X"
CustCloseBtn.TextColor3 = Color3.new(1, 1, 1)

local CustContent = Instance.new("Frame", CharCustWin)
CustContent.Size = UDim2.new(1, 0, 1, -30); CustContent.Position = UDim2.new(0, 0, 0, 30)
CustContent.BackgroundTransparency = 1
local AssetTextBox = Instance.new("TextBox", CustContent); AssetTextBox.Size = UDim2.new(1, -20, 0, 35)
AssetTextBox.Position = UDim2.new(0, 10, 0, 10); AssetTextBox.BackgroundColor3 = Color3.fromRGB(30, 30, 35); AssetTextBox.Text = ""; AssetTextBox.PlaceholderText = "Paste Asset ID here..."
AssetTextBox.TextColor3 = Color3.new(1, 1, 1); AssetTextBox.Font = Enum.Font.Gotham; Instance.new("UICorner", AssetTextBox).CornerRadius = UDim.new(0, 6)
AssetTextBox:GetPropertyChangedSignal("Text"):Connect(function() local v = AssetTextBox.Text; if v ~= "" then _G.NotificationAssetID = tonumber(v) and "rbxthumb://type=Asset&id=" .. v .. "&w=150&h=150" or v end end)
local ResetAssetBtn = Instance.new("TextButton", CustContent)
ResetAssetBtn.Size = UDim2.new(1, -20, 0, 35); ResetAssetBtn.Position = UDim2.new(0, 10, 0, 55); ResetAssetBtn.BackgroundColor3 = Color3.fromRGB(50, 45, 60)
ResetAssetBtn.Text = "Reset Asset ID"; ResetAssetBtn.Font = Enum.Font.GothamBold; ResetAssetBtn.TextColor3 = Color3.fromRGB(220, 190, 255)
Instance.new("UICorner", ResetAssetBtn).CornerRadius = UDim.new(0, 6)
ResetAssetBtn.MouseButton1Click:Connect(function() _G.NotificationAssetID = "rbxthumb://type=Asset&id=115669221263328&w=150&h=150"; AssetTextBox.Text = ""; showNotification("Asset ID возвращен по умолчанию!") end)

OpenCustBtn.MouseButton1Click:Connect(function() CharCustWin.Visible = not CharCustWin.Visible end)
CustCloseBtn.MouseButton1Click:Connect(function() CharCustWin.Visible = false end)
local custMinimized = false
CustMinBtn.MouseButton1Click:Connect(function() custMinimized = not custMinimized; CharCustWin:TweenSize(UDim2.new(0, 300, 0, custMinimized and 30 or 150), "Out", "Quad", 0.2, true); CustContent.Visible = not custMinimized end)

local GraphSliderCont = Instance.new("Frame", GraphicsScroll)
GraphSliderCont.Size = UDim2.new(1, 0, 0, 40); GraphSliderCont.BackgroundTransparency = 1
createSlider(GraphSliderCont, 0, "Map render distance", 10, 5000, 1000, function(val)
    game:GetService("Lighting").FogEnd = val
    game:GetService("Lighting").FogStart = val * 0.5
end)

local DrawCharsCont = Instance.new("Frame", GraphicsScroll); DrawCharsCont.Size = UDim2.new(1, 0, 0, 35); DrawCharsCont.BackgroundTransparency = 1
createToggle(DrawCharsCont, "Drawing characters", 0, true, function(state)
    for _, plr in ipairs(Services.Players:GetPlayers()) do
        if plr ~= LP and plr.Character then
            for _, v in ipairs(plr.Character:GetDescendants()) do
                if v:IsA("BasePart") or v:IsA("Decal") then v.Transparency = state and 0 or 1 end
            end
        end
    end
end)

local DrawAccsCont = Instance.new("Frame", GraphicsScroll); DrawAccsCont.Size = UDim2.new(1, 0, 0, 35); DrawAccsCont.BackgroundTransparency = 1
createToggle(DrawAccsCont, "Drawing accessories", 0, true, function(state)
    for _, plr in ipairs(Services.Players:GetPlayers()) do
        if plr.Character then
            for _, v in ipairs(plr.Character:GetChildren()) do
                if v:IsA("Accessory") and v:FindFirstChild("Handle") then v.Handle.Transparency = state and 0 or 1 end
            end
        end
    end
end)

local RayCont = Instance.new("Frame", GraphicsScroll); RayCont.Size = UDim2.new(1, 0, 0, 35); RayCont.BackgroundTransparency = 1
createToggle(RayCont, "Ray drawing", 0, true, function(state)
    for _, v in pairs(game:GetService("Lighting"):GetChildren()) do
        if v:IsA("SunRaysEffect") then v.Enabled = state end
    end
end)

local ShadowsCont = Instance.new("Frame", GraphicsScroll); ShadowsCont.Size = UDim2.new(1, 0, 0, 35); ShadowsCont.BackgroundTransparency = 1
createToggle(ShadowsCont, "Drawing shadows", 0, true, function(state)
    game:GetService("Lighting").GlobalShadows = state
end)

do 
    createSlider(UI.Pages.Moved, 10, "Speed", 16, 200, 16, function(v) if LP.Character and LP.Character:FindFirstChild("Humanoid") then LP.Character.Humanoid.WalkSpeed = v end end)
    createSlider(UI.Pages.Moved, 80, "Jump", 50, 200, 50, function(v) 
    if LP.Character and LP.Character:FindFirstChild("Humanoid") then LP.Character.Humanoid.UseJumpPower = true; LP.Character.Humanoid.JumpPower = v end end)

    local endless = false
    createToggle(UI.Pages.Moved, "Endless Jump", 160, false, function(state) endless = state end)
    table.insert(UI.Connections, Services.UIS.JumpRequest:Connect(function() if endless and LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") then LP.Character:FindFirstChildOfClass("Humanoid"):ChangeState(Enum.HumanoidStateType.Jumping) end end))

    local wall = false
    createToggle(UI.Pages.Moved, "Climbing Walls", 205, false, function(state) wall = state end)
    task.spawn(function() while UI.Screen and UI.Screen.Parent do task.wait() if wall and LP.Character and LP.Character:FindFirstChild("Humanoid") then LP.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Climbing) end end end)

    local flySpeed = 50
    local FlySpeedLbl = Instance.new("TextLabel", UI.Pages.Moved)
    FlySpeedLbl.Size = UDim2.new(1, -70, 0, 30); FlySpeedLbl.Position = UDim2.new(0, 10, 0, 250); FlySpeedLbl.BackgroundTransparency = 1
    FlySpeedLbl.Text = "Flight Speed:"; FlySpeedLbl.TextColor3 = Color3.fromRGB(220, 190, 255)
    FlySpeedLbl.Font = Enum.Font.Gotham; FlySpeedLbl.TextXAlignment = Enum.TextXAlignment.Left

    local FlySpeedInput = Instance.new("TextBox", UI.Pages.Moved)
    FlySpeedInput.Size = UDim2.new(0, 50, 0, 30); FlySpeedInput.Position = UDim2.new(1, -60, 0, 250)
    FlySpeedInput.BackgroundColor3 = Color3.fromRGB(50, 50, 60); FlySpeedInput.TextColor3 = Color3.new(1, 1, 1)
    FlySpeedInput.Font = Enum.Font.Gotham; FlySpeedInput.Text = tostring(flySpeed)
    Instance.new("UICorner", FlySpeedInput).CornerRadius = UDim.new(0, 6)
    FlySpeedInput.FocusLost:Connect(function()
        local v = tonumber(FlySpeedInput.Text)
        if v then flySpeed = v else FlySpeedInput.Text = tostring(flySpeed) end
    end)

    local flying = false
    local bg, bv
    createToggle(UI.Pages.Moved, "Flight (PC & Mobile)", 290, false, function(state)
        flying = state
        local char = LP.Character
        if flying and char and char:FindFirstChild("HumanoidRootPart") then
            local hrp = char.HumanoidRootPart
            bg = Instance.new("BodyGyro", hrp); bg.P = 9e4; bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9); bg.CFrame = hrp.CFrame
            bv = Instance.new("BodyVelocity", hrp); bv.Velocity = Vector3.new(0,0,0); bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
            char.Humanoid.PlatformStand = true
        else
            if bg then bg:Destroy() end; if bv then bv:Destroy() end
            if char and char:FindFirstChild("Humanoid") then char.Humanoid.PlatformStand = false end
        end
    end)

    table.insert(UI.Connections, Services.Run.RenderStepped:Connect(function()
        if flying and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
            local hum = LP.Character:FindFirstChild("Humanoid")
            if not hum then return end
            local cam = workspace.CurrentCamera
            local moveDir = hum.MoveDirection; local vel = Vector3.new()
            if moveDir.Magnitude > 0 then
                local camLook = cam.CFrame.LookVector
                local camRight = cam.CFrame.RightVector
                local flatLook = Vector3.new(camLook.X, 0, camLook.Z).Unit
                local flatRight = Vector3.new(camRight.X, 0, camRight.Z).Unit
                local forwardInput = moveDir:Dot(flatLook)
                local rightInput = moveDir:Dot(flatRight)
                vel = (camLook * forwardInput) + (camRight * rightInput)
            end
            if Services.UIS:IsKeyDown(Enum.KeyCode.Space) then vel = vel + Vector3.new(0, 1, 0) end
            if Services.UIS:IsKeyDown(Enum.KeyCode.LeftShift) then vel = vel + Vector3.new(0, -1, 0) end
            if bv then bv.Velocity = vel.Magnitude > 0 and vel.Unit * flySpeed or Vector3.new(0,0,0) end
            if bg then bg.CFrame = cam.CFrame end
        end
    end))
end

do 
    local ESPBtn, Arrow = createMenuBtn(UI.Pages.Visuals, "ESP", 10, true)
    local ESPMenu = Instance.new("Frame", UI.Pages.Visuals)
    ESPMenu.Visible = false; ESPMenu.Position = UDim2.new(0,10,0,50); ESPMenu.BackgroundTransparency = 1; ESPMenu.ClipsDescendants = true
    ESPMenu.Size = UDim2.new(1,-20,0,0)
    local BoostBtn, BoostArrow = createMenuBtn(UI.Pages.Visuals, "Boostfps", 55, true)
    local BoostMenu = Instance.new("Frame", UI.Pages.Visuals)
    BoostMenu.Visible = false; BoostMenu.Position = UDim2.new(0,10,0,95); BoostMenu.BackgroundTransparency = 1; BoostMenu.ClipsDescendants = true
    BoostMenu.Size = UDim2.new(1,-20,0,0)
    local MiscBtn, MiscArrow = createMenuBtn(UI.Pages.Visuals, "Misc", 95, true)
    local MiscMenu = Instance.new("Frame", UI.Pages.Visuals)
    MiscMenu.Visible = false; MiscMenu.Position = UDim2.new(0,10,0,135); MiscMenu.BackgroundTransparency = 1; MiscMenu.ClipsDescendants = true
    MiscMenu.Size = UDim2.new(1,-20,0,0)

    local espOpened, boostOpened, miscOpened = false, false, false
    local function updatePositions()
        local espHeight = espOpened and 250 or 0
        local boostHeight = boostOpened and 260 or 0
        Services.TS:Create(BoostBtn, TweenInfo.new(.2), {Position = UDim2.new(0,10,0, 55 + espHeight)}):Play()
        Services.TS:Create(BoostMenu, TweenInfo.new(.2), {Position = UDim2.new(0,10,0, 95 + espHeight)}):Play()
        Services.TS:Create(MiscBtn, TweenInfo.new(.2), {Position = UDim2.new(0,10,0, 95 + espHeight + boostHeight)}):Play()
        Services.TS:Create(MiscMenu, TweenInfo.new(.2), {Position = UDim2.new(0,10,0, 135 + espHeight + boostHeight)}):Play()
    end

    MiscBtn.MouseButton1Click:Connect(function() miscOpened = not miscOpened; Services.TS:Create(MiscArrow, TweenInfo.new(.2), {Rotation = miscOpened and 180 or 0}):Play(); MiscArrow.Text = miscOpened and "▲" or "▼"; MiscMenu.Visible = true; Services.TS:Create(MiscMenu, TweenInfo.new(.2), {Size = miscOpened and UDim2.new(1,-20,0,225) or UDim2.new(1,-20,0,0)}):Play() end)
    BoostBtn.MouseButton1Click:Connect(function() boostOpened = not boostOpened; Services.TS:Create(BoostArrow, TweenInfo.new(.2), {Rotation = boostOpened and 180 or 0}):Play(); BoostArrow.Text = boostOpened and "▲" or "▼"; BoostMenu.Visible = true; Services.TS:Create(BoostMenu, TweenInfo.new(.2), {Size = boostOpened and UDim2.new(1,-20,0,260) or UDim2.new(1,-20,0,0)}):Play(); updatePositions() end)
    ESPBtn.MouseButton1Click:Connect(function() espOpened = not espOpened; Services.TS:Create(Arrow, TweenInfo.new(.2), {Rotation = espOpened and 180 or 0}):Play(); Arrow.Text = espOpened and "▲" or "▼"; ESPMenu.Visible = true; Services.TS:Create(ESPMenu, TweenInfo.new(.2), {Size = espOpened and UDim2.new(1,-20,0,250) or UDim2.new(1,-20,0,0)}):Play(); updatePositions() end)

    local headless, korblox, skyboxEnabled, thirdPersonEnabled = false, false, false, false
    local oldSkybox = nil

    createToggle(MiscMenu, "Headless", 0, false, function(state) headless = state; if LP.Character and LP.Character:FindFirstChild("Head") then LP.Character.Head.Transparency = state and 1 or 0; for _, v in pairs(LP.Character.Head:GetChildren()) do if v:IsA("Decal") then v.Transparency = state and 1 or 0 end end end end)
    createToggle(MiscMenu, "Korblox", 45, false, function(state) korblox = state; if LP.Character then local leg = LP.Character:FindFirstChild("Right Leg") or LP.Character:FindFirstChild("RightLowerLeg"); if leg then leg.Transparency = state and 1 or 0 end end end)
    createToggle(MiscMenu, "Skybox Changer", 90, false, function(state)
        skyboxEnabled = state
        local lighting = game:GetService("Lighting")
        if state then
            oldSkybox = lighting:FindFirstChildOfClass("Sky")
            if oldSkybox then oldSkybox.Parent = nil end
            local newSky = Instance.new("Sky", lighting)
            newSky.Name = "CustomSky"
            newSky.SkyboxBk = "rbxassetid://600886090"; newSky.SkyboxDn = "rbxassetid://600886090"; newSky.SkyboxFt = "rbxassetid://600886090"; newSky.SkyboxLf = "rbxassetid://600886090"; newSky.SkyboxRt = "rbxassetid://600886090"
            newSky.SkyboxUp = "rbxassetid://600886090"
        else
            local currSky = lighting:FindFirstChild("CustomSky")
            if currSky then currSky:Destroy() end
            if oldSkybox then oldSkybox.Parent = lighting end
        end
    end)
    createToggle(MiscMenu, "Third Person Mode", 135, false, function(state)
        thirdPersonEnabled = state
        if state then LP.CameraMode = Enum.CameraMode.Classic; LP.CameraMaxZoomDistance = 12; LP.CameraMinZoomDistance = 12
        else LP.CameraMaxZoomDistance = 400; LP.CameraMinZoomDistance = 0.5 end
    end)

local RadarWin = Instance.new("Frame", UI.Screen)
RadarWin.Size = UDim2.new(0, 150, 0, 150)
RadarWin.Position = UDim2.new(1, -170, 0, 20)
RadarWin.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
RadarWin.BackgroundTransparency = 0.2
RadarWin.Visible = false
applyGradient(RadarWin)
Instance.new("UICorner", RadarWin).CornerRadius = UDim.new(1, 0)
Instance.new("UIStroke", RadarWin).Color = _G.CurrentGradientColors[2]

local RadarCenter = Instance.new("Frame", RadarWin)
RadarCenter.Size = UDim2.new(0, 4, 0, 4)
RadarCenter.Position = UDim2.new(0.5, -2, 0.5, -2)
RadarCenter.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Instance.new("UICorner", RadarCenter).CornerRadius = UDim.new(1, 0)

makeDraggable(RadarWin)

local radarEnabled = false
createToggle(MiscMenu, "Radar", 180, false, function(state)
    radarEnabled = state
    RadarWin.Visible = state
end)

local radarDots = {}
table.insert(UI.Connections, Services.Run.RenderStepped:Connect(function()
    if not radarEnabled then return end
    local myHrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not myHrp then return end
    
    for _, plr in ipairs(Services.Players:GetPlayers()) do
        if plr ~= LP then
            local char = plr.Character
            if char and char:FindFirstChild("HumanoidRootPart") and char:FindFirstChild("Humanoid") and char.Humanoid.Health > 0 then
                local dot = radarDots[plr]
                if not dot then
                    dot = Instance.new("Frame", RadarWin)
                    dot.Size = UDim2.new(0, 4, 0, 4)
                    dot.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
                    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
                    radarDots[plr] = dot
                end
               
                local offset = myHrp.CFrame:ToObjectSpace(char.HumanoidRootPart.CFrame).Position
                local distance = offset.Magnitude
                local maxDist = 200 -- Радиус охвата радара в стадах
                
                if distance <= maxDist then
                    local x = (offset.X / maxDist) * 75
                    local z = (offset.Z / maxDist) * 75
                    dot.Position = UDim2.new(0.5, x - 2, 0.5, z - 2)
                    dot.Visible = true
                else
                    dot.Visible = false
                end
            else
                if radarDots[plr] then radarDots[plr].Visible = false end
            end
        end
    end
end))

table.insert(UI.Connections, Services.Players.PlayerRemoving:Connect(function(plr)
    if radarDots[plr] then radarDots[plr]:Destroy(); radarDots[plr] = nil end
end))


    local boostFPS, skinReplace, potatoEnabled, removeEnabled, fullbright, effectsEnabled = false, false, false, false, false, false
    local RemoveTool, oldLighting = nil, {}

    createToggle(BoostMenu, "Boostfps", 0, false, function(state) boostFPS = state; if state then for _, obj in pairs(workspace:GetDescendants()) do if obj:IsA("Texture") or obj:IsA("Decal") then obj.Transparency = 1 end; if obj:IsA("BasePart") then obj.Material = Enum.Material.Plastic; obj.Reflectance = 0 end end end end)
    createToggle(BoostMenu, "Skin Replacement", 40, false, function(state) skinReplace = state; for _, plr in pairs(Services.Players:GetPlayers()) do if plr ~= LP and plr.Character then for _, v in pairs(plr.Character:GetDescendants()) do if v:IsA("MeshPart") and state then v.MeshId = ""; v.Size = Vector3.new(1, 1, 1) end end end end end)
    createToggle(BoostMenu, "Potato Mode", 80, false, function(state) potatoEnabled = state; if state then for _, obj in pairs(workspace:GetDescendants()) do if obj:IsA("Texture") or obj:IsA("Decal") then obj.Transparency = 1 end; if obj:IsA("BasePart") then obj.Material = Enum.Material.SmoothPlastic; obj.Reflectance = 0; obj.CastShadow = false end; if obj:IsA("MeshPart") then obj.TextureID = ""; obj.Material = Enum.Material.Plastic end; if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke") or obj:IsA("Fire") then obj.Enabled = false end end end end)
    createToggle(BoostMenu, "Removing Textures", 120, false, function(state) removeEnabled = state; if state then RemoveTool = Instance.new("Tool"); RemoveTool.Name = "Texture Remover"; RemoveTool.RequiresHandle = false; RemoveTool.Parent = LP.Backpack; table.insert(UI.Connections, RemoveTool.Activated:Connect(function() local t = LP:GetMouse().Target; if t then for _, v in pairs(t:GetDescendants()) do if v:IsA("Texture") or v:IsA("Decal") then v:Destroy() end end; if t:IsA("MeshPart") then t.TextureID = "" end end end)) else if RemoveTool then RemoveTool:Destroy(); RemoveTool = nil end end end)
    createToggle(BoostMenu, "FullBright", 160, false, function(state) fullbright = state; local Lighting = game:GetService("Lighting"); if state then oldLighting.Brightness = Lighting.Brightness; oldLighting.ClockTime = Lighting.ClockTime; oldLighting.GlobalShadows = Lighting.GlobalShadows; oldLighting.FogEnd = Lighting.FogEnd; Lighting.Brightness = 3; Lighting.ClockTime = 14; Lighting.GlobalShadows = false; Lighting.FogEnd = 999999 else Lighting.Brightness = oldLighting.Brightness or 1; Lighting.ClockTime = oldLighting.ClockTime or 14; Lighting.GlobalShadows = oldLighting.GlobalShadows; Lighting.FogEnd = oldLighting.FogEnd or 1000 end end)
    createToggle(BoostMenu, "Remove Effects", 200, false, function(state) effectsEnabled = state; for _, v in pairs(game:GetService("Lighting"):GetChildren()) do if v:IsA("BlurEffect") or v:IsA("BloomEffect") or v:IsA("ColorCorrectionEffect") or v:IsA("SunRaysEffect") or v:IsA("DepthOfFieldEffect") or v:IsA("Atmosphere") then v.Enabled = not state end end end)

    local nameESP, outlineESP, itemESP, boxESP, tracersESP = false, false, false, false, false
    
    createToggle(ESPMenu, "ESP Name", 0, false, function(state) nameESP = state end)
    createToggle(ESPMenu, "ESP Outline", 40, false, function(state) outlineESP = state end)
    createToggle(ESPMenu, "Item ESP", 80, false, function(state) itemESP = state end)
    createToggle(ESPMenu, "Box ESP", 120, false, function(state) boxESP = state end)
    createToggle(ESPMenu, "Tracers", 160, false, function(state) tracersESP = state end)

    local xrayOriginals = {}
    createToggle(ESPMenu, "X-Ray", 200, false, function(state)
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") and not obj.Parent:FindFirstChild("Humanoid") then
                if state then
                    if not xrayOriginals[obj] then
                        xrayOriginals[obj] = obj.Transparency
                    end
                    obj.Transparency = 0.6
                else
                    if xrayOriginals[obj] then
                        obj.Transparency = xrayOriginals[obj]
                        xrayOriginals[obj] = nil
                    end
                end
            end
        end
    end)


    task.spawn(function()
        while UI.Screen and UI.Screen.Parent do
            task.wait(.5)
            for _, plr in pairs(Services.Players:GetPlayers()) do
                if plr ~= LP then
                    if itemESP then
                         for _, obj in pairs(workspace:GetDescendants()) do
                            if (obj:IsA("Tool") or obj.Name:lower():find("gun") or obj.Name:lower():find("key")) and not obj:FindFirstChild("ItemESP") then
                                local part = obj:FindFirstChildWhichIsA("BasePart")
                                if part then
                                    local bb = Instance.new("BillboardGui", obj)
                                    bb.Name = "ItemESP"; bb.Size = UDim2.new(0, 100, 0, 30); bb.AlwaysOnTop = true
                                    bb.Adornee = part
                                    local txt = Instance.new("TextLabel", bb)
                                    txt.Size = UDim2.new(1,0,1,0); txt.BackgroundTransparency = 1
                                    txt.Text = obj.Name; txt.TextScaled = true
                                    txt.TextColor3 = Color3.fromRGB(220, 190, 255)
                                end
                            end
                        end
                    end
                    local char = plr.Character
                    if char and char:FindFirstChild("Head") and char:FindFirstChild("HumanoidRootPart") then
                         if nameESP then
                            local gui = char.Head:FindFirstChild("ESP") or Instance.new("BillboardGui", char.Head)
                            gui.Name = "ESP"; gui.Size = UDim2.new(0,100,0,40); gui.AlwaysOnTop = true; gui.StudsOffset = Vector3.new(0,2,0)
                            gui.Adornee = char.Head
                            local txt = gui:FindFirstChild("TXT") or Instance.new("TextLabel", gui)
                            txt.Name = "TXT"; txt.Size = UDim2.new(1,0,1,0); txt.BackgroundTransparency = 1; txt.TextColor3 = Color3.fromRGB(220, 190, 255); txt.TextStrokeTransparency = 0; txt.Font = Enum.Font.GothamBold
                            txt.TextScaled = true
                            if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then txt.Text = plr.Name .. "\n" .. math.floor((LP.Character.HumanoidRootPart.Position - char.HumanoidRootPart.Position).Magnitude) .. "m" end
                        else if char.Head:FindFirstChild("ESP") then char.Head.ESP:Destroy() end end
                        
                        if outlineESP then
                            if not char:FindFirstChild("ESPHighlight") then local hl = Instance.new("Highlight", char)
                            hl.Name = "ESPHighlight"; hl.FillColor = Color3.fromRGB(220, 190, 255); hl.FillTransparency = 0.7; hl.OutlineColor = Color3.fromRGB(220, 190, 255)
                            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop end
                        else if char:FindFirstChild("ESPHighlight") then char.ESPHighlight:Destroy() end end
                    end
                 end
            end
        end
    end)
    
    table.insert(UI.Connections, Services.Run.RenderStepped:Connect(function()
        for _, plr in ipairs(Services.Players:GetPlayers()) do
            if plr ~= LP then
                if not _G.pDrawings[plr] then
                    _G.pDrawings[plr] = { box = Drawing.new("Square"), tracer = Drawing.new("Line") }
                    _G.pDrawings[plr].box.Color = Color3.fromRGB(220, 190, 255); _G.pDrawings[plr].box.Thickness = 1.5; _G.pDrawings[plr].box.Filled = false
                    _G.pDrawings[plr].tracer.Color = Color3.fromRGB(220, 190, 255); _G.pDrawings[plr].tracer.Thickness = 1.5
                end
                local d = _G.pDrawings[plr]
                local char = plr.Character
                if char and char:FindFirstChild("HumanoidRootPart") and char:FindFirstChild("Humanoid") and char.Humanoid.Health > 0 then
                    local hrp = char.HumanoidRootPart
                    local pos, vis = workspace.CurrentCamera:WorldToViewportPoint(hrp.Position)
                    if vis then
                        if boxESP then
                            local head = char:FindFirstChild("Head")
                            if head then
                                local headPos = workspace.CurrentCamera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
                                local legPos = workspace.CurrentCamera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))
                                local height = math.abs(headPos.Y - legPos.Y)
                                local width = height / 2
                                d.box.Size = Vector2.new(width, height)
                                d.box.Position = Vector2.new(pos.X - width / 2, headPos.Y)
                                d.box.Visible = true
                            else d.box.Visible = false end
                        else d.box.Visible = false end

                        if tracersESP then
                            d.tracer.From = Vector2.new(workspace.CurrentCamera.ViewportSize.X / 2, workspace.CurrentCamera.ViewportSize.Y)
                            d.tracer.To = Vector2.new(pos.X, pos.Y)
                            d.tracer.Visible = true
                        else d.tracer.Visible = false end
                    else
                        d.box.Visible = false
                        d.tracer.Visible = false
                    end
                else
                    d.box.Visible = false
                    d.tracer.Visible = false
                end
            end
        end
    end))
    table.insert(UI.Connections, Services.Players.PlayerRemoving:Connect(function(plr)
        if _G.pDrawings[plr] then _G.pDrawings[plr].box:Remove(); _G.pDrawings[plr].tracer:Remove(); _G.pDrawings[plr] = nil end
    end))
end

local function createFloatingMenu(titleText)
    local win = Instance.new("Frame", UI.Screen)
    win.Size = UDim2.new(0, 200, 0, 250); win.Position = UDim2.new(0.5, -100, 0.5, -125); win.BackgroundColor3 = Color3.fromRGB(255, 255, 255); applyGradient(win)
    win.BackgroundTransparency = 0.1; win.Visible = false; win.ClipsDescendants = true; Instance.new("UICorner", win).CornerRadius = UDim.new(0, 10)
    Instance.new("UIStroke", win).Color = _G.CurrentGradientColors[2]
    local topBar = Instance.new("Frame", win)
    topBar.Size = UDim2.new(1, 0, 0, 30); topBar.BackgroundTransparency = 1; topBar.Active = true
    makeDraggable(win, topBar)
    local title = Instance.new("TextLabel", topBar); title.Size = UDim2.new(0, 120, 1, 0)
    title.Position = UDim2.new(0, 15, 0, 0); title.BackgroundTransparency = 1; title.Text = titleText; title.TextColor3 = Color3.fromRGB(255, 255, 255); title.Font = Enum.Font.GothamBold
    title.TextXAlignment = Enum.TextXAlignment.Left
    local minBtn = Instance.new("TextButton", topBar)
    minBtn.Size = UDim2.new(0, 25, 0, 25); minBtn.Position = UDim2.new(1, -60, 0, 2); minBtn.BackgroundTransparency = 1; minBtn.Text = "-"; minBtn.TextColor3 = Color3.new(1,1,1)
    local closeBtn = Instance.new("TextButton", topBar)
    closeBtn.Size = UDim2.new(0, 25, 0, 25); closeBtn.Position = UDim2.new(1, -30, 0, 2); closeBtn.BackgroundTransparency = 1; closeBtn.Text = "X"; closeBtn.TextColor3 = Color3.new(1,1,1); closeBtn.Font = Enum.Font.GothamBold
    
    local scroll = Instance.new("ScrollingFrame", win)
    scroll.Size = UDim2.new(1, -10, 1, -80); scroll.Position = UDim2.new(0, 5, 0, 35); scroll.BackgroundTransparency = 1; scroll.ScrollBarThickness = 2
    scroll.BorderSizePixel = 0; local layout = Instance.new("UIListLayout", scroll); layout.Padding = UDim.new(0, 5)
    
    local actionBtn = Instance.new("TextButton", win)
    actionBtn.Size = UDim2.new(1, -20, 0, 30); actionBtn.Position = UDim2.new(0, 10, 0, 212); actionBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255); applyGradient(actionBtn)
    actionBtn.Text = ""; Instance.new("UICorner", actionBtn).CornerRadius = UDim.new(0, 6)
    local actionLbl = Instance.new("TextLabel", actionBtn)
    actionLbl.Size = UDim2.new(1, 0, 1, 0); actionLbl.BackgroundTransparency = 1; actionLbl.Text = titleText .. ": [None]"; actionLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    actionLbl.Font = Enum.Font.GothamBold; actionLbl.TextSize = 14
    
    local isMin = false
    minBtn.MouseButton1Click:Connect(function() 
        isMin = not isMin
        win:TweenSize(UDim2.new(0, 200, 0, isMin and 30 or 250), "Out", "Quad", 0.2, true) 
        scroll.Visible = not isMin
        actionBtn.Visible = not isMin
    end)
    return win, closeBtn, scroll, layout, actionBtn, actionLbl
end

local function populatePlayers(scroll, layout, actionLbl, defaultText, targetCallback)
    for _, v in pairs(scroll:GetChildren()) do if v:IsA("TextButton") then v:Destroy() end end
    for _, plr in ipairs(Services.Players:GetPlayers()) do
        if plr ~= LP then
            local btn = Instance.new("TextButton", scroll)
            btn.Size = UDim2.new(1, -5, 0, 25)
            btn.BackgroundColor3 = Color3.fromRGB(50, 50, 60); btn.TextColor3 = Color3.new(1, 1, 1); btn.Font = Enum.Font.Gotham
            btn.TextSize = 13; btn.Text = plr.Name
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
            btn.MouseButton1Click:Connect(function() targetCallback(plr); actionLbl.Text = defaultText .. ": " .. plr.Name end)
        end
    end
    task.delay(0.05, function() scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 5) end)
end

do 
    local DiffBtn, DiffArrow = createMenuBtn(UI.Pages.Misc, "Different", 10, true)
    local DiffMenu = Instance.new("Frame", UI.Pages.Misc)
    DiffMenu.Visible = false
    DiffMenu.Position = UDim2.new(0,10,0,50); DiffMenu.BackgroundTransparency = 1; DiffMenu.ClipsDescendants = true
    DiffMenu.Size = UDim2.new(1,-20,0,0)
    local OtherBtn, OtherArrow = createMenuBtn(UI.Pages.Misc, "Other", 55, true)
    local OtherMenu = Instance.new("Frame", UI.Pages.Misc)
    OtherMenu.Visible = false; OtherMenu.Position = UDim2.new(0,10,0,95); OtherMenu.BackgroundTransparency = 1; OtherMenu.ClipsDescendants = true
    OtherMenu.Size = UDim2.new(1,-20,0,0)

    local diffOpened, otherOpened = false, false
    local function updateMainMiscPositions()
        local diffHeight = diffOpened and 240 or 0
        Services.TS:Create(OtherBtn, TweenInfo.new(.2), {Position = UDim2.new(0,10,0, 55 + diffHeight)}):Play()
        Services.TS:Create(OtherMenu, TweenInfo.new(.2), {Position = UDim2.new(0,10,0, 95 + diffHeight)}):Play()
    end
    
    DiffBtn.MouseButton1Click:Connect(function() diffOpened = not diffOpened; Services.TS:Create(DiffArrow, TweenInfo.new(.2), {Rotation = diffOpened and 180 or 0}):Play(); DiffArrow.Text = diffOpened and "▲" or "▼"; DiffMenu.Visible = true; Services.TS:Create(DiffMenu, TweenInfo.new(.2), {Size = diffOpened and UDim2.new(1,-20,0,240) or UDim2.new(1,-20,0,0)}):Play(); updateMainMiscPositions() end)
    OtherBtn.MouseButton1Click:Connect(function() otherOpened = not otherOpened; Services.TS:Create(OtherArrow, TweenInfo.new(.2), {Rotation = otherOpened and 180 or 0}):Play(); OtherArrow.Text = otherOpened and "▲" or "▼"; OtherMenu.Visible = true; Services.TS:Create(OtherMenu, TweenInfo.new(.2), {Size = otherOpened and UDim2.new(1,-20,0,160) or UDim2.new(1,-20,0,0)}):Play() end)

    local antiAfkEnabled, noclipEnabled, autoReconEnabled, freeCamEnabled = false, false, false, false
    
    createToggle(DiffMenu, "Anti-AFK", 0, false, function(state) antiAfkEnabled = state end)
    createToggle(DiffMenu, "Noclip", 40, false, function(state) noclipEnabled = state end)
    createToggle(DiffMenu, "Auto Reconnect", 80, false, function(state) autoReconEnabled = state end)

    table.insert(UI.Connections, LP.Idled:Connect(function() if antiAfkEnabled then Services.VU:CaptureController(); Services.VU:ClickButton2(Vector2.new()) end end))
    table.insert(UI.Connections, Services.Run.Stepped:Connect(function() if noclipEnabled and LP.Character then for _, part in pairs(LP.Character:GetDescendants()) do if part:IsA("BasePart") and part.CanCollide then part.CanCollide = false end end end end))
    table.insert(UI.Connections, game:GetService("GuiService").ErrorMessageChanged:Connect(function() if autoReconEnabled then task.wait(0.5); Services.TP:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) end end))

    local cam = workspace.CurrentCamera
    local fcSpeed = 2; local fcKeys = {W = false, A = false, S = false, D = false, Space = false, LeftShift = false}
    
    createToggle(DiffMenu, "Free camera", 120, false, function(state)
        freeCamEnabled = state
        if state then 
            cam.CameraType = Enum.CameraType.Scriptable; if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then LP.Character.HumanoidRootPart.Anchored = true end 
        else 
            cam.CameraType = Enum.CameraType.Custom; if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then LP.Character.HumanoidRootPart.Anchored = false end 
        end 
    end)

    local invisEnabled = false
    createToggle(DiffMenu, "Invisibility", 160, false, function(state)
        invisEnabled = state
        if LP.Character then
            for _, v in pairs(LP.Character:GetDescendants()) do
                if v:IsA("BasePart") and v.Name ~= "HumanoidRootPart" then
                    v.Transparency = state and 1 or 0
                elseif v:IsA("Decal") then
                    v.Transparency = state and 1 or 0
                end
            end
        end
    end)

    local cinematicEnabled = false
    local cinemCam = workspace.CurrentCamera
    local PlayerModule = require(LP.PlayerScripts:WaitForChild("PlayerModule"))
    local Controls = PlayerModule:GetControls()
    
    local cinemPart = nil
    local oldMinZoom, oldMaxZoom = 0.5, 400

    createToggle(DiffMenu, "Cinematic Mode", 200, false, function(state)
        cinematicEnabled = state
        
        pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.All, not state) end)
        
        for _, gui in pairs(LP.PlayerGui:GetChildren()) do
            if gui ~= UI.Screen and gui:IsA("ScreenGui") then
                gui.Enabled = not state
            end
        end

        if state then

            if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
                LP.Character.HumanoidRootPart.Anchored = true
            end
            oldMinZoom = LP.CameraMinZoomDistance
            oldMaxZoom = LP.CameraMaxZoomDistance
            
            cinemPart = Instance.new("Part")
            cinemPart.Name = "CinemPart"
            cinemPart.Transparency = 1
            cinemPart.Anchored = true
            cinemPart.CanCollide = false
            cinemPart.CFrame = cinemCam.CFrame
            cinemPart.Parent = workspace
            
            cinemCam.CameraSubject = cinemPart
            LP.CameraMinZoomDistance = 0.5
            LP.CameraMaxZoomDistance = 0.5
        else
            
            if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
                LP.Character.HumanoidRootPart.Anchored = false
                if LP.Character:FindFirstChild("Humanoid") then
                    cinemCam.CameraSubject = LP.Character.Humanoid
                end
            end
            if cinemPart then cinemPart:Destroy() end
            LP.CameraMinZoomDistance = oldMinZoom
            LP.CameraMaxZoomDistance = oldMaxZoom
        end
    end)

    table.insert(UI.Connections, Services.Run.RenderStepped:Connect(function()
        
        if cinematicEnabled and cinemPart then
            local moveVector = Controls:GetMoveVector() 
            local lookVector = cinemCam.CFrame.LookVector
            local rightVector = cinemCam.CFrame.RightVector
            
            local moveDir = (lookVector * moveVector.Z * -1) + (rightVector * moveVector.X)
            cinemPart.CFrame = cinemPart.CFrame + (moveDir * 1.5)
        end
    end))


    table.insert(UI.Connections, Services.UIS.InputBegan:Connect(function(i, g) if not g then if i.KeyCode == Enum.KeyCode.W then fcKeys.W = true elseif i.KeyCode == Enum.KeyCode.A then fcKeys.A = true elseif i.KeyCode == Enum.KeyCode.S then fcKeys.S = true elseif i.KeyCode == Enum.KeyCode.D then fcKeys.D = true elseif i.KeyCode == Enum.KeyCode.Space then fcKeys.Space = true elseif i.KeyCode == Enum.KeyCode.LeftShift then fcKeys.LeftShift = true end end end))
    table.insert(UI.Connections, Services.UIS.InputEnded:Connect(function(i) if i.KeyCode == Enum.KeyCode.W then fcKeys.W = false elseif i.KeyCode == Enum.KeyCode.A then fcKeys.A = false elseif i.KeyCode == Enum.KeyCode.S then fcKeys.S = false elseif i.KeyCode == Enum.KeyCode.D then fcKeys.D = false elseif i.KeyCode == Enum.KeyCode.Space then fcKeys.Space = false elseif i.KeyCode == Enum.KeyCode.LeftShift then fcKeys.LeftShift = false end end))
    table.insert(UI.Connections, Services.Run.RenderStepped:Connect(function() if freeCamEnabled then local v = Vector3.new()
    if fcKeys.W then v = v + Vector3.new(0, 0, -1) end
    if fcKeys.S then v = v + Vector3.new(0, 0, 1) end
    if fcKeys.A then v = v + Vector3.new(-1, 0, 0) end
    if fcKeys.D then v = v + Vector3.new(1, 0, 0) end
    if fcKeys.Space then v = v + Vector3.new(0, 1, 0) end
    if fcKeys.LeftShift then v = v + Vector3.new(0, -1, 0) end
    cam.CFrame = cam.CFrame * CFrame.new(v * fcSpeed) end end))

    local flingEnabled, bringMenuEnabled, consoleEnabled = false, false, false
    local FlingWin, FlingClose, FlingScroll, FlingLayout, FlingActionBtn, FlingActionLbl = createFloatingMenu("Fling")
    local BringWin, BringClose, BringScroll, BringLayout, BringActionBtn, BringActionLbl = createFloatingMenu("Bring")
    local currentFlingTarget, currentBringTarget = nil, nil

    local ConsoleWin = Instance.new("Frame", UI.Screen)
    ConsoleWin.Size = UDim2.new(0, 500, 0, 300)
    ConsoleWin.Position = UDim2.new(0.5, -250, 0.5, -150)
    ConsoleWin.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    ConsoleWin.BackgroundTransparency = 0.1
    ConsoleWin.BorderSizePixel = 0
    ConsoleWin.Visible = false
    ConsoleWin.ClipsDescendants = true
    applyGradient(ConsoleWin)
    Instance.new("UICorner", ConsoleWin).CornerRadius = UDim.new(0, 10)
    Instance.new("UIStroke", ConsoleWin).Color = _G.CurrentGradientColors[2]
    
    local ConTopBar = Instance.new("Frame", ConsoleWin)
    ConTopBar.Size = UDim2.new(1, 0, 0, 30)
    ConTopBar.BackgroundTransparency = 1
    makeDraggable(ConsoleWin, ConTopBar)

    local ConTitle = Instance.new("TextLabel", ConTopBar)
    ConTitle.Size = UDim2.new(0, 200, 1, 0)
    ConTitle.Position = UDim2.new(0, 15, 0, 0)
    ConTitle.BackgroundTransparency = 1
    ConTitle.Text = "Developer Console"
    ConTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
    ConTitle.Font = Enum.Font.GothamBold
    ConTitle.TextXAlignment = Enum.TextXAlignment.Left

    local ConMinBtn = Instance.new("TextButton", ConTopBar)
    ConMinBtn.Size = UDim2.new(0, 25, 0, 25)
    ConMinBtn.Position = UDim2.new(1, -60, 0, 2)
    ConMinBtn.BackgroundTransparency = 1
    ConMinBtn.Text = "-"
    ConMinBtn.TextColor3 = Color3.new(1, 1, 1)
    ConMinBtn.TextSize = 18

    local ConCloseBtn = Instance.new("TextButton", ConTopBar)
    ConCloseBtn.Size = UDim2.new(0, 25, 0, 25)
    ConCloseBtn.Position = UDim2.new(1, -30, 0, 2)
    ConCloseBtn.BackgroundTransparency = 1
    ConCloseBtn.Text = "X"
    ConCloseBtn.TextColor3 = Color3.new(1, 1, 1)
    ConCloseBtn.Font = Enum.Font.GothamBold

    local conMinimized = false
    ConMinBtn.MouseButton1Click:Connect(function()
        conMinimized = not conMinimized
        ConsoleWin:TweenSize(UDim2.new(0, 500, 0, conMinimized and 30 or 300), "Out", "Quad", 0.2, true)
    end)

    local ConScroll = Instance.new("ScrollingFrame", ConsoleWin)
    ConScroll.Size = UDim2.new(1, -20, 1, -40)
    ConScroll.Position = UDim2.new(0, 10, 0, 35)
    ConScroll.BackgroundTransparency = 1
    ConScroll.ScrollBarThickness = 4
    ConScroll.BorderSizePixel = 0
    local conLayout = Instance.new("UIListLayout", ConScroll)
    conLayout.Padding = UDim.new(0, 2)

    local function addConsoleLine(msg, msgType)
        local lbl = Instance.new("TextLabel", ConScroll)
        lbl.Size = UDim2.new(1, 0, 0, 0)
        lbl.AutomaticSize = Enum.AutomaticSize.Y
        lbl.BackgroundTransparency = 1
        lbl.Text = msg
        lbl.TextWrapped = true
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Font = Enum.Font.Gotham
        lbl.TextSize = 12

        if msgType == Enum.MessageType.MessageError then lbl.TextColor3 = Color3.fromRGB(255, 80, 80)
        elseif msgType == Enum.MessageType.MessageWarning then lbl.TextColor3 = Color3.fromRGB(255, 200, 80)
        elseif msgType == Enum.MessageType.MessageInfo then lbl.TextColor3 = Color3.fromRGB(150, 200, 255)
        else lbl.TextColor3 = Color3.fromRGB(240, 240, 240) end
        
        task.wait()
        ConScroll.CanvasSize = UDim2.new(0, 0, 0, conLayout.AbsoluteContentSize.Y)
        ConScroll.CanvasPosition = Vector2.new(0, ConScroll.CanvasSize.Y.Offset)
    end

    table.insert(UI.Connections, Services.Log.MessageOut:Connect(addConsoleLine))
    for _, log in ipairs(Services.Log:GetLogHistory()) do
        addConsoleLine(log.message, log.messageType)
    end

    local _, _, setConsoleState = createToggle(OtherMenu, "Console", 80, false, function(state) consoleEnabled = state; ConsoleWin.Visible = state end)
    ConCloseBtn.MouseButton1Click:Connect(function() setConsoleState(false, true); ConsoleWin.Visible = false end)

local SpyWin = Instance.new("Frame", UI.Screen)
SpyWin.Size = UDim2.new(0, 500, 0, 300)
SpyWin.Position = UDim2.new(0.5, -250, 0.5, -150)
SpyWin.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
SpyWin.BackgroundTransparency = 0.1
SpyWin.BorderSizePixel = 0
SpyWin.Visible = false
SpyWin.ClipsDescendants = true
applyGradient(SpyWin)
Instance.new("UICorner", SpyWin).CornerRadius = UDim.new(0, 10)
Instance.new("UIStroke", SpyWin).Color = _G.CurrentGradientColors[2]

local SpyTopBar = Instance.new("Frame", SpyWin)
SpyTopBar.Size = UDim2.new(1, 0, 0, 30)
SpyTopBar.BackgroundTransparency = 1
makeDraggable(SpyWin, SpyTopBar)

local SpyTitle = Instance.new("TextLabel", SpyTopBar)
SpyTitle.Size = UDim2.new(0, 200, 1, 0)
SpyTitle.Position = UDim2.new(0, 15, 0, 0)
SpyTitle.BackgroundTransparency = 1
SpyTitle.Text = "Remote Spy"
SpyTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
SpyTitle.Font = Enum.Font.GothamBold
SpyTitle.TextXAlignment = Enum.TextXAlignment.Left

local SpyMinBtn = Instance.new("TextButton", SpyTopBar)
SpyMinBtn.Size = UDim2.new(0, 25, 0, 25)
SpyMinBtn.Position = UDim2.new(1, -60, 0, 2)
SpyMinBtn.BackgroundTransparency = 1
SpyMinBtn.Text = "-"
SpyMinBtn.TextColor3 = Color3.new(1, 1, 1)
SpyMinBtn.TextSize = 18

local SpyCloseBtn = Instance.new("TextButton", SpyTopBar)
SpyCloseBtn.Size = UDim2.new(0, 25, 0, 25)
SpyCloseBtn.Position = UDim2.new(1, -30, 0, 2)
SpyCloseBtn.BackgroundTransparency = 1
SpyCloseBtn.Text = "X"
SpyCloseBtn.TextColor3 = Color3.new(1, 1, 1)
SpyCloseBtn.Font = Enum.Font.GothamBold

local spyMinimized = false
SpyMinBtn.MouseButton1Click:Connect(function()
    spyMinimized = not spyMinimized
    SpyWin:TweenSize(UDim2.new(0, 500, 0, spyMinimized and 30 or 300), "Out", "Quad", 0.2, true)
end)

local SpyScroll = Instance.new("ScrollingFrame", SpyWin)
SpyScroll.Size = UDim2.new(1, -20, 1, -40)
SpyScroll.Position = UDim2.new(0, 10, 0, 35)
SpyScroll.BackgroundTransparency = 1
SpyScroll.ScrollBarThickness = 4
SpyScroll.BorderSizePixel = 0
local spyLayout = Instance.new("UIListLayout", SpyScroll)
spyLayout.Padding = UDim.new(0, 5)

spyLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    SpyScroll.CanvasSize = UDim2.new(0, 0, 0, spyLayout.AbsoluteContentSize.Y + 10)
end)

local function logRemote(remoteName, method, argsCount)
    local lbl = Instance.new("TextLabel", SpyScroll)
    lbl.Size = UDim2.new(1, 0, 0, 0)
    lbl.AutomaticSize = Enum.AutomaticSize.Y
    lbl.BackgroundTransparency = 1
    lbl.Text = string.format("[%s] %s | Args: %d", method, tostring(remoteName), argsCount)
    lbl.TextWrapped = true
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextColor3 = Color3.fromRGB(255, 180, 255)
    SpyScroll.CanvasPosition = Vector2.new(0, 99999) 
end

local spyEnabled = false
local _, _, setSpyState = createToggle(OtherMenu, "Remote Spy", 120, false, function(state) 
    spyEnabled = state
    SpyWin.Visible = state 
end)
SpyCloseBtn.MouseButton1Click:Connect(function() setSpyState(false, true); SpyWin.Visible = false end)

local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
    local method = getnamecallmethod()
    if spyEnabled and not checkcaller() and (method == "FireServer" or method == "InvokeServer") then
        local args = {...}
        task.spawn(function() logRemote(self.Name, method, #args) end)
    end
    return oldNamecall(self, ...)
end)


    local _, _, setFlingState = createToggle(OtherMenu, "Fling", 0, false, function(state) flingEnabled = state; FlingWin.Visible = state; if state then populatePlayers(FlingScroll, FlingLayout, FlingActionLbl, "Fling", function(p) currentFlingTarget = p end) end end)
    local _, _, setBringState = createToggle(OtherMenu, "Bring parts", 40, false, function(state) bringMenuEnabled = state; BringWin.Visible = state; if state then populatePlayers(BringScroll, BringLayout, BringActionLbl, "Bring", function(p) currentBringTarget = p end) end end)
    
    FlingClose.MouseButton1Click:Connect(function() setFlingState(false, true); FlingWin.Visible = false end)
    BringClose.MouseButton1Click:Connect(function() setBringState(false, true); BringWin.Visible = false end)

    local isFlinging = false
    FlingActionBtn.MouseButton1Click:Connect(function()
        if not currentFlingTarget or not currentFlingTarget.Character or isFlinging then return end; if not LP.Character or not LP.Character:FindFirstChild("HumanoidRootPart") then return end
        isFlinging = true; showNotification("Fling применяется к " .. currentFlingTarget.Name)
        local hrp = LP.Character.HumanoidRootPart; local oldPos = hrp.CFrame
        local bv = Instance.new("BodyAngularVelocity", hrp); bv.AngularVelocity = Vector3.new(0, 99999, 0); bv.MaxTorque = Vector3.new(math.huge, math.huge, math.huge); bv.P = math.huge
        local bt = Instance.new("BodyThrust", hrp); bt.Force = Vector3.new(9999, 9999, 9999); LP.Character.Humanoid.Sit = true
        local flingTime = 0; local flingCon
        flingCon = Services.Run.Stepped:Connect(function(_, dt)
            flingTime = flingTime + dt
            if flingTime > 2.5 or not currentFlingTarget.Character or not currentFlingTarget.Character:FindFirstChild("HumanoidRootPart") then
                if bv then bv:Destroy() end
                if bt then bt:Destroy() end; hrp.Velocity = Vector3.new(); hrp.RotVelocity = Vector3.new(); hrp.CFrame = oldPos; LP.Character.Humanoid.Sit = false
                isFlinging = false
                flingCon:Disconnect(); return
            end
            hrp.CFrame = currentFlingTarget.Character.HumanoidRootPart.CFrame
        end)
        table.insert(UI.Connections, flingCon)
    end)

    local bringConnection = nil
    local BringFolder = nil
    local descConn = nil
    local isBringing = false

    BringActionBtn.MouseButton1Click:Connect(function()
        if not currentBringTarget or not currentBringTarget.Character then return end
        if isBringing then 
            isBringing = false
            if bringConnection then bringConnection:Disconnect(); bringConnection = nil end 
            if BringFolder then BringFolder:Destroy(); BringFolder = nil end
            if descConn then descConn:Disconnect(); descConn = nil end
            showNotification("Притяжение деталей остановлено")
            return 
        end
        isBringing = true
        showNotification("Сбор физических объектов к " .. currentBringTarget.Name)
        
        if not _G.SeptusNetwork then
            _G.SeptusNetwork = { BaseParts = {}, Velocity = Vector3.new(14.46262424, 14.46262424, 14.46262424) }
            _G.SeptusNetwork.RetainPart = function(Part)
                if Part:IsA("BasePart") and Part:IsDescendantOf(workspace) then
                    table.insert(_G.SeptusNetwork.BaseParts, Part)
                    Part.CustomPhysicalProperties = PhysicalProperties.new(0, 0, 0, 0, 0)
                    Part.CanCollide = false
                end
            end
            table.insert(UI.Connections, Services.Run.Heartbeat:Connect(function()
                pcall(function() sethiddenproperty(LP, "SimulationRadius", math.huge) end)
                for _, Part in pairs(_G.SeptusNetwork.BaseParts) do
                    if Part:IsDescendantOf(workspace) then Part.Velocity = _G.SeptusNetwork.Velocity end
                end
            end))
        end

        BringFolder = Instance.new("Folder", workspace)
        local attPart = Instance.new("Part", BringFolder)
        attPart.Anchored = true; attPart.CanCollide = false; attPart.Transparency = 1
        local Attachment1 = Instance.new("Attachment", attPart)

        local function ForcePart(v)
            if v:IsA("BasePart") and not v.Anchored and not v.Parent:FindFirstChildOfClass("Humanoid") and not v.Parent:FindFirstChild("Head") and v.Name ~= "Handle" then
                for _, x in ipairs(v:GetChildren()) do
                    if x:IsA("BodyMover") or x:IsA("RocketPropulsion") then x:Destroy() end
                end
                v.CanCollide = false
                _G.SeptusNetwork.RetainPart(v)
                
                local Torque = Instance.new("Torque", v)
                Torque.Torque = Vector3.new(100000, 100000, 100000)
                local AlignPosition = Instance.new("AlignPosition", v)
                local Attachment2 = Instance.new("Attachment", v)
                Torque.Attachment0 = Attachment2
                AlignPosition.MaxForce = math.huge
                AlignPosition.MaxVelocity = math.huge
                AlignPosition.Responsiveness = 200
                AlignPosition.Attachment0 = Attachment2
                AlignPosition.Attachment1 = Attachment1
            end
        end

        for _, v in ipairs(workspace:GetDescendants()) do ForcePart(v) end
        descConn = workspace.DescendantAdded:Connect(ForcePart)
        table.insert(UI.Connections, descConn)

        bringConnection = Services.Run.RenderStepped:Connect(function()
            if not isBringing or not currentBringTarget.Character then
                if descConn then descConn:Disconnect() end
                if BringFolder then BringFolder:Destroy(); BringFolder = nil end
                if bringConnection then bringConnection:Disconnect() end
                return
            end
            local hrp = currentBringTarget.Character:FindFirstChild("HumanoidRootPart")
            if hrp then Attachment1.WorldCFrame = hrp.CFrame end
        end)
        table.insert(UI.Connections, bringConnection)
    end)
end

do 
    local antiFling, antiSit, antiVoid, antiStun, antiRagdoll = false, false, false, false, false

    createToggle(UI.Pages.Protect, "Anti Fling", 10, false, function(state) antiFling = state end)
    createToggle(UI.Pages.Protect, "Anti Sit", 55, false, function(state) antiSit = state end)
    createToggle(UI.Pages.Protect, "Anti void", 100, false, function(state) antiVoid = state end)
    createToggle(UI.Pages.Protect, "Anti Stun", 145, false, function(state) antiStun = state end)
    createToggle(UI.Pages.Protect, "Anti Ragdoll", 190, false, function(state) antiRagdoll = state end)

    table.insert(UI.Connections, Services.Run.Stepped:Connect(function()
        if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") and LP.Character:FindFirstChild("Humanoid") then
            local hrp = LP.Character.HumanoidRootPart
            local hum = LP.Character.Humanoid
            
            if antiFling then
                for _, plr in ipairs(Services.Players:GetPlayers()) do
                    if plr ~= LP and plr.Character then
                        for _, p in ipairs(plr.Character:GetDescendants()) do
                            if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
                        end
                    end
                end
            end
            if antiSit and hum.Sit then
                hum.Sit = false
                hum.Jump = true
            end
            if antiVoid and hrp.Position.Y < (workspace.FallenPartsDestroyHeight + 50) then
                hrp.Velocity = Vector3.new(0, 0, 0)
                hrp.CFrame = hrp.CFrame + Vector3.new(0, 250, 0)
            end
            if antiStun then
                if hum.PlatformStand then hum.PlatformStand = false end
                hum:SetStateEnabled(Enum.HumanoidStateType.StrafingNoPhysics, false)
            end
            if antiRagdoll then
                local state = hum:GetState()
                if state == Enum.HumanoidStateType.Ragdoll or state == Enum.HumanoidStateType.FallingDown or state == Enum.HumanoidStateType.Physics then
                    hum:ChangeState(Enum.HumanoidStateType.Running)
                end
            end
        end
    end))
end

do 
    local origLighting = {
        Ambient = game:GetService("Lighting").Ambient,
        OutdoorAmbient = game:GetService("Lighting").OutdoorAmbient,
        ClockTime = game:GetService("Lighting").ClockTime,
        FogEnd = game:GetService("Lighting").FogEnd,
        FogStart = game:GetService("Lighting").FogStart,
        FogColor = game:GetService("Lighting").FogColor
    }

    local retroEnabled = false
    local ccEffect = Instance.new("ColorCorrectionEffect")
    ccEffect.Name = "RetroCC"; ccEffect.Brightness = 0.1; ccEffect.Contrast = 0.5; ccEffect.Saturation = -0.4; ccEffect.TintColor = Color3.fromRGB(255, 230, 200)

    createToggle(UI.Pages.Shaders, "Retro Game", 10, false, function(state)
        retroEnabled = state
        ccEffect.Parent = state and game:GetService("Lighting") or nil
    end)

   
    local rtxEnabled = false
   
    local rCC = Instance.new("ColorCorrectionEffect")
    rCC.Name = "RTX_CC"
    rCC.Contrast = 0.3; rCC.Saturation = 0.6; rCC.Brightness = 0.1; rCC.TintColor = Color3.fromRGB(255, 255, 255)
    
    local rBloom = Instance.new("BloomEffect")
    rBloom.Name = "RTX_Bloom"
    rBloom.Intensity = 0.8; rBloom.Size = 24
    
    local rDof = Instance.new("DepthOfFieldEffect")
    rDof.Name = "RTX_DoF"
    rDof.FocusDistance = 10; rDof.InFocusRadius = 20; rDof.NearIntensity = 0.1; rDof.FarIntensity = 0.5
    
    local rSun = Instance.new("SunRaysEffect")
    rSun.Name = "RTX_Sun"
    rSun.Intensity = 0.1

    createToggle(UI.Pages.Shaders, "RTX / Vibrant", 55, false, function(state)
        rtxEnabled = state
        
        rCC.Parent = state and game:GetService("Lighting") or nil
        rBloom.Parent = state and game:GetService("Lighting") or nil
        rDof.Parent = state and game:GetService("Lighting") or nil
        rSun.Parent = state and game:GetService("Lighting") or nil
    end)

    local cyberEnabled = false
    local CyberFolder = Instance.new("Folder")
    CyberFolder.Name = "CyberShaders"
    local cCC = Instance.new("ColorCorrectionEffect", CyberFolder); cCC.Contrast = 0.4; cCC.Saturation = 0.8; cCC.TintColor = Color3.fromRGB(255, 200, 255)
    Instance.new("BloomEffect", CyberFolder).Intensity = 1.2
    local cyberConn = nil

    createToggle(UI.Pages.Shaders, "Cyberpunk Neon", 100, false, function(state)
        cyberEnabled = state
        CyberFolder.Parent = state and game:GetService("Lighting") or nil
        if state then
            cyberConn = Services.Run.RenderStepped:Connect(function() game:GetService("Lighting").ClockTime = 0 end)
        else
            if cyberConn then cyberConn:Disconnect(); cyberConn = nil end
            game:GetService("Lighting").ClockTime = origLighting.ClockTime
        end
    end)

    local silentEnabled = false
    local SilentFolder = Instance.new("Folder")
    SilentFolder.Name = "SilentShaders"
    local sCC = Instance.new("ColorCorrectionEffect", SilentFolder); sCC.Contrast = 0.1; sCC.Saturation = -0.8; sCC.TintColor = Color3.fromRGB(200, 200, 200)
    Instance.new("BlurEffect", SilentFolder).Size = 4

    createToggle(UI.Pages.Shaders, "Silent Hill", 145, false, function(state)
        silentEnabled = state
        SilentFolder.Parent = state and game:GetService("Lighting") or nil
        local l = game:GetService("Lighting")
        if state then
            l.FogColor = Color3.fromRGB(150, 150, 150); l.FogEnd = 150; l.FogStart = 0; l.ClockTime = 18
        else
            l.FogColor = origLighting.FogColor; l.FogEnd = origLighting.FogEnd; l.FogStart = origLighting.FogStart; l.ClockTime = origLighting.ClockTime
        end
    end)

    local friedEnabled = false
    local fCC = Instance.new("ColorCorrectionEffect")
    fCC.Name = "Fried_CC"
    fCC.Brightness = 0.2; fCC.Contrast = 2.0; fCC.Saturation = 2.0; fCC.TintColor = Color3.fromRGB(255, 150, 50)
    
    createToggle(UI.Pages.Shaders, "Deep Fried", 190, false, function(state)
        friedEnabled = state
        fCC.Parent = state and game:GetService("Lighting") or nil
    end)

    local nvEnabled = false
    local NVFolder = Instance.new("Folder")
    NVFolder.Name = "NightVisionShaders"
    local nvCC = Instance.new("ColorCorrectionEffect", NVFolder); nvCC.Brightness = 0.3; nvCC.Contrast = 0.5; nvCC.Saturation = -0.5; nvCC.TintColor = Color3.fromRGB(50, 255, 50)
    Instance.new("BloomEffect", NVFolder).Intensity = 0.5

    createToggle(UI.Pages.Shaders, "Night Vision", 235, false, function(state)
        nvEnabled = state
        NVFolder.Parent = state and game:GetService("Lighting") or nil
        local l = game:GetService("Lighting")
        if state then
            l.Ambient = Color3.fromRGB(50, 255, 50); l.OutdoorAmbient = Color3.fromRGB(50, 255, 50)
        else
            l.Ambient = origLighting.Ambient; l.OutdoorAmbient = origLighting.OutdoorAmbient
        end
    end)
end

do 
    local stalkMenuEnabled = false
    local StalkWin, StalkClose, StalkScroll, StalkLayout, StalkActionBtn, StalkActionLbl = createFloatingMenu("Stalk")
    local currentStalkTarget = nil
    local stalking = false
    local stalkTarget = nil
    local stalkConnection = nil

    local function StartStalk(targetPlayer)
        if not targetPlayer.Character or not targetPlayer.Character:FindFirstChild("HumanoidRootPart") then return end
        local myChar = LP.Character
        if not myChar or not myChar:FindFirstChild("HumanoidRootPart") then return end
        
        stalking = true
        stalkTarget = targetPlayer
        myChar.HumanoidRootPart.CFrame = targetPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0,0,3)
        
        if stalkConnection then stalkConnection:Disconnect() end
        stalkConnection = Services.Run.RenderStepped:Connect(function()
            if not stalking or not stalkTarget then return end
            local targetChar = stalkTarget.Character
            local myCharacter = LP.Character
            if targetChar and myCharacter and targetChar:FindFirstChild("HumanoidRootPart") and myCharacter:FindFirstChild("HumanoidRootPart") then
                myCharacter.HumanoidRootPart.CFrame = targetChar.HumanoidRootPart.CFrame * CFrame.new(0,0,3)
                if targetChar:FindFirstChild("Humanoid") then
                    workspace.CurrentCamera.CameraSubject = targetChar.Humanoid
                end
            end
        end)
        table.insert(UI.Connections, stalkConnection)
    end

    local function StopStalk()
        stalking = false; stalkTarget = nil
        if stalkConnection then stalkConnection:Disconnect(); stalkConnection = nil end
        if LP.Character and LP.Character:FindFirstChild("Humanoid") then workspace.CurrentCamera.CameraSubject = LP.Character.Humanoid end
    end

    local _, _, setStalkState = createToggle(UI.Pages.Funny, "Stalk Mode", 10, false, function(state)
        stalkMenuEnabled = state
        StalkWin.Visible = state
        if state then populatePlayers(StalkScroll, StalkLayout, StalkActionLbl, "Stalk", function(p) currentStalkTarget = p end)
        else StopStalk(); StalkActionBtn.Text = ""; StalkActionLbl.Text = "Stalk: [None]" end
    end)

    StalkClose.MouseButton1Click:Connect(function() setStalkState(false, true); StalkWin.Visible = false; StopStalk(); currentStalkTarget = nil; StalkActionBtn.Text = ""; StalkActionLbl.Text = "Stalk: [None]" end)

    StalkActionBtn.MouseButton1Click:Connect(function()
        if not currentStalkTarget then return end
        if stalking and stalkTarget == currentStalkTarget then StopStalk(); showNotification("Преследование остановлено")
        else StartStalk(currentStalkTarget); showNotification("Преследование: " .. currentStalkTarget.Name) end
    end)

    local FakeLagBtn, FakeLagArrow, FakeLagLbl = createMenuBtn(UI.Pages.Funny, "Fake lag", 55, true)
    local FakeLagMenu = Instance.new("Frame", UI.Pages.Funny)
    FakeLagMenu.Visible = false; FakeLagMenu.Position = UDim2.new(0, 10, 0, 95); FakeLagMenu.BackgroundTransparency = 1; FakeLagMenu.ClipsDescendants = true; FakeLagMenu.Size = UDim2.new(1, -20, 0, 0)

    local fakeLagOpened = false
    FakeLagBtn.MouseButton1Click:Connect(function()
        fakeLagOpened = not fakeLagOpened
        Services.TS:Create(FakeLagArrow, TweenInfo.new(.2), {Rotation = fakeLagOpened and 180 or 0}):Play()
        FakeLagArrow.Text = fakeLagOpened and "▲" or "▼"
        FakeLagMenu.Visible = true
        Services.TS:Create(FakeLagMenu, TweenInfo.new(.2), {Size = fakeLagOpened and UDim2.new(1, -20, 0, 85) or UDim2.new(1, -20, 0, 0)}):Play()
    end)

    local suspEnabled = false
    createToggle(FakeLagMenu, "Complete suspension", 0, false, function(state)
        suspEnabled = state
        if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then LP.Character.HumanoidRootPart.Anchored = state end
    end)

    local usualEnabled = false
    createToggle(FakeLagMenu, "The usual lag", 40, false, function(state)
        usualEnabled = state
        if not state and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then LP.Character.HumanoidRootPart.Anchored = false end
    end)
    
    task.spawn(function()
        while UI.Screen and UI.Screen.Parent do
            task.wait(math.random(1, 3))
            if usualEnabled and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
                LP.Character.HumanoidRootPart.Anchored = true
                task.wait(math.random(1, 3) * 0.5)
                if usualEnabled and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then LP.Character.HumanoidRootPart.Anchored = false end
            end
        end
    end)
end

do 
    local ConfigsBtn, ConfigsArrow, ConfigsLbl = createMenuBtn(UI.Pages.Config, "Configs (Select to load)", 10, true)
    local ConfigsMenu = Instance.new("ScrollingFrame", UI.Pages.Config)
    ConfigsMenu.Visible = false; ConfigsMenu.Position = UDim2.new(0, 10, 0, 50); ConfigsMenu.BackgroundTransparency = 1; ConfigsMenu.ClipsDescendants = true; ConfigsMenu.Size = UDim2.new(1, -20, 0, 0)
    ConfigsMenu.ScrollBarThickness = 2
    local cfgLayout = Instance.new("UIListLayout", ConfigsMenu); cfgLayout.Padding = UDim.new(0, 5)

    local ConfigNameInput = Instance.new("TextBox", UI.Pages.Config)
    ConfigNameInput.Size = UDim2.new(1, -20, 0, 35); ConfigNameInput.Position = UDim2.new(0, 10, 0, 55); ConfigNameInput.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    ConfigNameInput.TextColor3 = Color3.new(1, 1, 1); ConfigNameInput.PlaceholderText = "Enter config name..."; ConfigNameInput.Font = Enum.Font.Gotham
    Instance.new("UICorner", ConfigNameInput).CornerRadius = UDim.new(0, 6)

   local SaveConfigBtn = Instance.new("TextButton", UI.Pages.Config)
    SaveConfigBtn.Size = UDim2.new(1, -20, 0, 35)
    SaveConfigBtn.Position = UDim2.new(0, 10, 0, 95)
    SaveConfigBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    applyGradient(SaveConfigBtn)
    SaveConfigBtn.Text = "" -- Убираем родной текст
    Instance.new("UICorner", SaveConfigBtn).CornerRadius = UDim.new(0, 6)
    
    local SaveConfigLbl = Instance.new("TextLabel", SaveConfigBtn)
    SaveConfigLbl.Size = UDim2.new(1, 0, 1, 0)
    SaveConfigLbl.BackgroundTransparency = 1
    SaveConfigLbl.Text = "Save Config"
    SaveConfigLbl.TextColor3 = Color3.new(1, 1, 1)
    SaveConfigLbl.Font = Enum.Font.GothamBold

    local AutoUploadToggleCont = Instance.new("Frame", UI.Pages.Config)
    AutoUploadToggleCont.Size = UDim2.new(1, 0, 0, 35); AutoUploadToggleCont.Position = UDim2.new(0, 10, 0, 135); AutoUploadToggleCont.BackgroundTransparency = 1

    local cfgOpened = false
    local function updateConfigPos()
        local h = cfgOpened and 120 or 0
        Services.TS:Create(ConfigNameInput, TweenInfo.new(.2), {Position = UDim2.new(0, 10, 0, 55 + h)}):Play()
        Services.TS:Create(SaveConfigBtn, TweenInfo.new(.2), {Position = UDim2.new(0, 10, 0, 95 + h)}):Play()
        Services.TS:Create(AutoUploadToggleCont, TweenInfo.new(.2), {Position = UDim2.new(0, 10, 0, 135 + h)}):Play()
    end

    local folderName = "SeptusHub_Configs"
    local autoLoadFile = folderName .. "/autoload.txt"
    local selectedConfigToLoad = nil

    pcall(function() if makefolder and not isfolder(folderName) then makefolder(folderName) end end)

    local function refreshConfigs()
        for _, v in pairs(ConfigsMenu:GetChildren()) do if v:IsA("TextButton") then v:Destroy() end end
        pcall(function()
            if listfiles then
                local files = listfiles(folderName)
                for _, file in ipairs(files) do
                    if file:match("%.json$") then
                        local btn = Instance.new("TextButton", ConfigsMenu)
                        btn.Size = UDim2.new(1, 0, 0, 30); btn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
                        local confName = file:match("([^/\\]+)%.json$") or "Unknown"
                        btn.Text = confName; btn.TextColor3 = Color3.new(1, 1, 1); btn.Font = Enum.Font.Gotham
                        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
                        
                        btn.MouseButton1Click:Connect(function()
                            selectedConfigToLoad = confName
                            ConfigsLbl.Text = "Configs: " .. confName
                            cfgOpened = false
                            Services.TS:Create(ConfigsMenu, TweenInfo.new(.2), {Size = UDim2.new(1,-20,0,0)}):Play()
                            Services.TS:Create(ConfigsArrow, TweenInfo.new(.2), {Rotation = 0}):Play()
                            updateConfigPos()
                            
                            local rawData = readfile(file)
                            local decoded = Services.Http:JSONDecode(rawData)
                            if decoded.ThemeC1 and decoded.ThemeC2 then
                                _G.changeTheme(Color3.fromHex(decoded.ThemeC1), Color3.fromHex(decoded.ThemeC2))
                            end
                            if decoded.Settings then
                                for k, v in pairs(decoded.Settings) do
                                    if _G.ConfigUpdaters[k] then _G.ConfigUpdaters[k](v) end
                                end
                            end
                            showNotification("Загружен конфиг: " .. confName)
                        end)
                    end
                end
                ConfigsMenu.CanvasSize = UDim2.new(0, 0, 0, cfgLayout.AbsoluteContentSize.Y + 5)
            end
        end)
    end

    ConfigsBtn.MouseButton1Click:Connect(function()
        cfgOpened = not cfgOpened
        Services.TS:Create(ConfigsArrow, TweenInfo.new(.2), {Rotation = cfgOpened and 180 or 0}):Play()
        ConfigsMenu.Visible = true
        Services.TS:Create(ConfigsMenu, TweenInfo.new(.2), {Size = cfgOpened and UDim2.new(1,-20,0,120) or UDim2.new(1,-20,0,0)}):Play()
        updateConfigPos()
        refreshConfigs()
    end)

    SaveConfigBtn.MouseButton1Click:Connect(function()
        local txt = ConfigNameInput.Text
        if txt == "" then txt = "DefaultConfig" end
        pcall(function()
            if writefile then
                local dataToSave = {
                    ThemeC1 = _G.CurrentGradientColors[1]:ToHex(),
                    ThemeC2 = _G.CurrentGradientColors[2]:ToHex(),
                    Settings = _G.ConfigState
                }
                local data = Services.Http:JSONEncode(dataToSave)
                writefile(folderName .. "/" .. txt .. ".json", data)
                showNotification("Конфиг '" .. txt .. "' успешно сохранен!")
                refreshConfigs()
            else showNotification("Ваш инжектор не поддерживает сохранение файлов!") end
        end)
    end)

    local isAutoUpload = false
    pcall(function()
        if isfile and isfile(autoLoadFile) then
            local autoCfg = readfile(autoLoadFile)
            if autoCfg and autoCfg ~= "" then
                isAutoUpload = true
                selectedConfigToLoad = autoCfg
                ConfigsLbl.Text = "Configs: " .. autoCfg
                showNotification("Авто-загрузка конфига: " .. autoCfg)

                pcall(function()
                    local cpath = folderName .. "/" .. autoCfg .. ".json"
                    if isfile(cpath) then
                        local decoded = Services.Http:JSONDecode(readfile(cpath))
                        if decoded.ThemeC1 and decoded.ThemeC2 then _G.changeTheme(Color3.fromHex(decoded.ThemeC1), Color3.fromHex(decoded.ThemeC2)) end
                        if decoded.Settings then
                            for k, v in pairs(decoded.Settings) do if _G.ConfigUpdaters[k] then _G.ConfigUpdaters[k](v) end end
                        end
                    end
                end)
            end
        end
    end)

    createToggle(AutoUploadToggleCont, "Auto upload", 0, isAutoUpload, function(state)
        isAutoUpload = state
        pcall(function()
            if isAutoUpload and selectedConfigToLoad then
                if writefile then writefile(autoLoadFile, selectedConfigToLoad) end
                showNotification("Auto upload установлен на: " .. selectedConfigToLoad)
            else
                if writefile then writefile(autoLoadFile, "") end
                if isfile and isfile(autoLoadFile) and delfile then delfile(autoLoadFile) end
                showNotification("Auto upload отключен.")
            end
        end)
    end)
end

do
    local BindLbl = Instance.new("TextLabel", UI.Pages.QoL)
    BindLbl.Size = UDim2.new(1, -20, 0, 30); BindLbl.Position = UDim2.new(0, 10, 0, 10)
    BindLbl.BackgroundTransparency = 1; BindLbl.Text = "Custom Keybinds"
    BindLbl.TextColor3 = Color3.fromRGB(220, 190, 255); BindLbl.Font = Enum.Font.GothamBold
    BindLbl.TextSize = 16; BindLbl.TextXAlignment = Enum.TextXAlignment.Left

    local BindKeyInput = Instance.new("TextBox", UI.Pages.QoL)
    BindKeyInput.Size = UDim2.new(0, 50, 0, 35); BindKeyInput.Position = UDim2.new(0, 10, 0, 45)
    BindKeyInput.BackgroundColor3 = Color3.fromRGB(30, 30, 35); BindKeyInput.TextColor3 = Color3.new(1,1,1)
    BindKeyInput.PlaceholderText = "Key"; BindKeyInput.Font = Enum.Font.Gotham
    Instance.new("UICorner", BindKeyInput).CornerRadius = UDim.new(0, 6)

    local BindFuncInput = Instance.new("TextBox", UI.Pages.QoL)
    BindFuncInput.Size = UDim2.new(1, -150, 0, 35); BindFuncInput.Position = UDim2.new(0, 70, 0, 45)
    BindFuncInput.BackgroundColor3 = Color3.fromRGB(30, 30, 35); BindFuncInput.TextColor3 = Color3.new(1,1,1)
    BindFuncInput.PlaceholderText = "Function Name (e.g. Noclip)"; BindFuncInput.Font = Enum.Font.Gotham
    Instance.new("UICorner", BindFuncInput).CornerRadius = UDim.new(0, 6)

    local AddBindBtn = Instance.new("TextButton", UI.Pages.QoL)
    AddBindBtn.Size = UDim2.new(0, 60, 0, 35); AddBindBtn.Position = UDim2.new(1, -70, 0, 45)
    AddBindBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255); applyGradient(AddBindBtn)
    AddBindBtn.Text = "Add"; AddBindBtn.Font = Enum.Font.GothamBold; AddBindBtn.TextColor3 = Color3.new(1,1,1)
    Instance.new("UICorner", AddBindBtn).CornerRadius = UDim.new(0, 6)

    _G.UserBinds = {}
    AddBindBtn.MouseButton1Click:Connect(function()
        local key = BindKeyInput.Text:upper()
        local func = BindFuncInput.Text
        if key ~= "" and func ~= "" then
            _G.UserBinds[key] = func
            showNotification("Байнд установлен: " .. key .. " -> " .. func)
            BindKeyInput.Text = ""; BindFuncInput.Text = ""
        end
    end)

    table.insert(UI.Connections, Services.UIS.InputBegan:Connect(function(input, isProcessed)
        if isProcessed then return end
        local keyName = input.KeyCode.Name
        if _G.UserBinds[keyName] then
            local funcName = _G.UserBinds[keyName]
            local found = false
            for name, updater in pairs(_G.ConfigUpdaters) do
                if name:lower() == funcName:lower() then
                    updater(not _G.ConfigState[name])
                    showNotification(name .. " toggled via Bind!")
                    found = true; break
                end
            end
            if not found then showNotification("Функция не найдена: " .. funcName) end
        end
    end))

    
    local MacroLbl = Instance.new("TextLabel", UI.Pages.QoL)
    MacroLbl.Size = UDim2.new(1, -20, 0, 30); MacroLbl.Position = UDim2.new(0, 10, 0, 100)
    MacroLbl.BackgroundTransparency = 1; MacroLbl.Text = "Macro Recorder (Movement)"
    MacroLbl.TextColor3 = Color3.fromRGB(220, 190, 255); MacroLbl.Font = Enum.Font.GothamBold
    MacroLbl.TextSize = 16; MacroLbl.TextXAlignment = Enum.TextXAlignment.Left

    local macroFrames = {}
    local isRecording, isPlaying = false, false
    local recConnection, playConnection

    local RecBtn = Instance.new("TextButton", UI.Pages.QoL)
    RecBtn.Size = UDim2.new(0.5, -15, 0, 35); RecBtn.Position = UDim2.new(0, 10, 0, 140)
    RecBtn.BackgroundColor3 = Color3.fromRGB(255, 80, 80); RecBtn.Text = "Start Record"
    RecBtn.Font = Enum.Font.GothamBold; RecBtn.TextColor3 = Color3.new(1,1,1)
    Instance.new("UICorner", RecBtn).CornerRadius = UDim.new(0, 6)

    local PlayBtn = Instance.new("TextButton", UI.Pages.QoL)
    PlayBtn.Size = UDim2.new(0.5, -15, 0, 35); PlayBtn.Position = UDim2.new(0.5, 5, 0, 140)
    PlayBtn.BackgroundColor3 = Color3.fromRGB(80, 255, 80); PlayBtn.Text = "Play Macro"
    PlayBtn.Font = Enum.Font.GothamBold; PlayBtn.TextColor3 = Color3.new(1,1,1)
    Instance.new("UICorner", PlayBtn).CornerRadius = UDim.new(0, 6)

    RecBtn.MouseButton1Click:Connect(function()
        if isPlaying then return end
        isRecording = not isRecording
        if isRecording then
            macroFrames = {}
            RecBtn.Text = "Stop Record"; RecBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
            showNotification("Запись макроса началась")
            recConnection = Services.Run.Heartbeat:Connect(function()
                if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
                    table.insert(macroFrames, LP.Character.HumanoidRootPart.CFrame)
                end
            end)
        else
            RecBtn.Text = "Start Record"; RecBtn.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
            if recConnection then recConnection:Disconnect() end
            showNotification("Запись сохранена! Фреймов: " .. #macroFrames)
        end
    end)

    local macroLoop = false
    createToggle(UI.Pages.QoL, "Loop Macro Playback", 185, false, function(state) macroLoop = state end)

    PlayBtn.MouseButton1Click:Connect(function()
        if isRecording or #macroFrames == 0 then return end
        isPlaying = not isPlaying
        if isPlaying then
            PlayBtn.Text = "Stop Playback"; PlayBtn.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
            local frameIndex = 1
            playConnection = Services.Run.Heartbeat:Connect(function()
                if not LP.Character or not LP.Character:FindFirstChild("HumanoidRootPart") then return end
                LP.Character.HumanoidRootPart.CFrame = macroFrames[frameIndex]
                frameIndex = frameIndex + 1
                if frameIndex > #macroFrames then
                    if macroLoop then frameIndex = 1 else
                        isPlaying = false
                        PlayBtn.Text = "Play Macro"; PlayBtn.BackgroundColor3 = Color3.fromRGB(80, 255, 80)
                        playConnection:Disconnect()
                    end
                end
            end)
        else
            PlayBtn.Text = "Play Macro"; PlayBtn.BackgroundColor3 = Color3.fromRGB(80, 255, 80)
            if playConnection then playConnection:Disconnect() end
        end
    end)
end


do
    local HelpLayout = Instance.new("UIListLayout", UI.Pages.Help)
    HelpLayout.Padding = UDim.new(0, 10); HelpLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

    local function createHelpCard(q, a, btnText, btnLink)
        local card = Instance.new("Frame", UI.Pages.Help)
        card.Size = UDim2.new(1, -20, 0, 0); card.AutomaticSize = Enum.AutomaticSize.Y; card.BackgroundColor3 = Color3.fromRGB(30, 30, 35); card.BackgroundTransparency = 0.5
        Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8); Instance.new("UIStroke", card).Color = Color3.fromRGB(100, 80, 140)

        local layout = Instance.new("UIListLayout", card); layout.Padding = UDim.new(0, 5); layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        local spacer1 = Instance.new("Frame", card); spacer1.Size = UDim2.new(1,0,0,5); spacer1.BackgroundTransparency = 1

        local qLbl = Instance.new("TextLabel", card); qLbl.Size = UDim2.new(1, -20, 0, 0); qLbl.AutomaticSize = Enum.AutomaticSize.Y; qLbl.BackgroundTransparency = 1
        qLbl.Text = "Q: " .. q; qLbl.Font = Enum.Font.GothamBold; qLbl.TextSize = 13; qLbl.TextColor3 = Color3.fromRGB(220, 190, 255); qLbl.TextWrapped = true; qLbl.TextXAlignment = Enum.TextXAlignment.Left

        if a ~= "" then
            local aLbl = Instance.new("TextLabel", card); aLbl.Size = UDim2.new(1, -20, 0, 0); aLbl.AutomaticSize = Enum.AutomaticSize.Y; aLbl.BackgroundTransparency = 1
            aLbl.Text = "A: " .. a; aLbl.Font = Enum.Font.Gotham; aLbl.TextSize = 12; aLbl.TextColor3 = Color3.new(1, 1, 1); aLbl.TextWrapped = true; aLbl.TextXAlignment = Enum.TextXAlignment.Left
        end
        
        if btnText then
            local linkBtn = Instance.new("TextButton", card); linkBtn.Size = UDim2.new(1, -20, 0, 30); linkBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255); applyGradient(linkBtn); linkBtn.Text = ""
            Instance.new("UICorner", linkBtn).CornerRadius = UDim.new(0, 6)
            local btnLbl = Instance.new("TextLabel", linkBtn); btnLbl.Size = UDim2.new(1,0,1,0); btnLbl.BackgroundTransparency = 1
            btnLbl.Text = btnText; btnLbl.TextColor3 = Color3.new(1,1,1); btnLbl.Font = Enum.Font.GothamBold
            linkBtn.MouseButton1Click:Connect(function() pcall(function() if setclipboard then setclipboard(btnLink) elseif toclipboard then toclipboard(btnLink) end end); showNotification("Ссылка скопирована!") end)
        end
        
        local spacer2 = Instance.new("Frame", card); spacer2.Size = UDim2.new(1,0,0,5); spacer2.BackgroundTransparency = 1
    end

    createHelpCard("Why is the menu taking a long time to load?", "Loading the menu depends on your internet connection.")
    createHelpCard("Why is the mascot not loaded in the notification?", "It also depends on your Internet connection, or on the roblox/injector itself if it does not support image uploading.")
    createHelpCard("Why are the menus lagging/hanging?", "This is also due to the fact that fixes are released daily and because of this we cannot notice all the bugs in the new versions, we continue to work on optimizing the GUI.")
    createHelpCard("Why is there a server List with a single player?", "We are aware of this issue and are already working to fix the situation. Different servers will be displayed soon.")
    createHelpCard("Why aren't the servers displayed?", "If your servers are not displayed, then your injector does not support server loading, this is not a bug!")
    createHelpCard("How do I create my own Notification Mascot?", "Go to the create section on the roblox website, then go to Creations, then go to Decals, click on the plus sign, you will be redirected to the publication menu. You select the image you need, the main thing is that it should be without a background and in PNG format.\nAfter creation, you go to the images section, click on the 3 dots on the desired image, then copy the Asset ID and insert it in the script.")
    createHelpCard("How do I remove the background and make a PNG format?", "Go into any AI and throw him a picture with the following message: Remove the background and make a PNG Format for this picture.")
    createHelpCard("How to contact us?", "So far, not as possible, we will soon create a Telegram channel or a discord channel.")
    createHelpCard("How to bypass the system key from injectors or scripts:", "", "Bypass Bot", "https://t.me/OrxBypass_not")

    task.spawn(function() task.wait(1); UI.Pages.Help.CanvasSize = UDim2.new(0, 0, 0, HelpLayout.AbsoluteContentSize.Y + 20) end)
end

local currentPage = UI.Pages.Home
UI.NavBtns.Home.Indicator.BackgroundTransparency = 0 

local function switchTab(btn, page)
    if UI.Frame.Size.Y.Offset < 100 or currentPage == page then return end 
    for _, b in pairs(UI.SideMenuScroll:GetChildren()) do if b:IsA("TextButton") and b:FindFirstChild("Indicator") then Services.TS:Create(b.Indicator, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play() end end
    Services.TS:Create(btn.Indicator, TweenInfo.new(0.3), {BackgroundTransparency = 0}):Play()
    
    if currentPage then local oldPage = currentPage
        Services.TS:Create(oldPage, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.new(0, 110, 0, 50)}):Play()
        task.delay(0.2, function() if currentPage ~= oldPage then oldPage.Visible = false end end) end
    page.Visible = true
    page.Position = UDim2.new(0, 110, 0, 30); Services.TS:Create(page, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.new(0, 110, 0, 40)}):Play()
    currentPage = page
end

UI.NavBtns.Home.MouseButton1Click:Connect(function() switchTab(UI.NavBtns.Home, UI.Pages.Home) end)
UI.NavBtns.Server.MouseButton1Click:Connect(function() switchTab(UI.NavBtns.Server, UI.Pages.Server) end)
UI.NavBtns.Visuals.MouseButton1Click:Connect(function() switchTab(UI.NavBtns.Visuals, UI.Pages.Visuals) end)
UI.NavBtns.Teleport.MouseButton1Click:Connect(function() switchTab(UI.NavBtns.Teleport, UI.Pages.Teleport) end)
UI.NavBtns.Moved.MouseButton1Click:Connect(function() switchTab(UI.NavBtns.Moved, UI.Pages.Moved) end)
UI.NavBtns.Misc.MouseButton1Click:Connect(function() switchTab(UI.NavBtns.Misc, UI.Pages.Misc) end)
UI.NavBtns.Settings.MouseButton1Click:Connect(function() SettingsWin.Visible = true end)
UI.NavBtns.Shaders.MouseButton1Click:Connect(function() switchTab(UI.NavBtns.Shaders, UI.Pages.Shaders) end)
UI.NavBtns.Protect.MouseButton1Click:Connect(function() switchTab(UI.NavBtns.Protect, UI.Pages.Protect) end)
UI.NavBtns.Funny.MouseButton1Click:Connect(function() switchTab(UI.NavBtns.Funny, UI.Pages.Funny) end)
UI.NavBtns.Config.MouseButton1Click:Connect(function() switchTab(UI.NavBtns.Config, UI.Pages.Config) end)
UI.NavBtns.QoL.MouseButton1Click:Connect(function() switchTab(UI.NavBtns.QoL, UI.Pages.QoL) end)
UI.NavBtns.Help.MouseButton1Click:Connect(function() switchTab(UI.NavBtns.Help, UI.Pages.Help) end)

local Title = Instance.new("TextLabel", UI.Frame)
Title.Size = UDim2.new(0, 140, 0, 30)
Title.Position = UDim2.new(0, 12, 0, 4); Title.BackgroundTransparency = 1
Title.Text = "SEPTUS HUB"; Title.TextColor3 = Color3.fromRGB(220, 190, 255); Title.TextSize = 20
Title.Font = Enum.Font.GothamBold; Title.TextXAlignment = Enum.TextXAlignment.Left

local TitleLogo = Instance.new("ImageLabel", UI.Frame)
TitleLogo.Size = UDim2.new(0, 22, 0, 22) 
TitleLogo.Position = UDim2.new(0, 125, 0, 8)
TitleLogo.BackgroundTransparency = 1
TitleLogo.Image = "rbxassetid://103278376636044"


local VersionTag = Instance.new("Frame", UI.Frame)
VersionTag.Size = UDim2.new(0, 45, 0, 20)
VersionTag.Position = UDim2.new(1, -195, 0, 6)
VersionTag.BackgroundColor3 = Color3.fromRGB(220, 190, 255)
Instance.new("UICorner", VersionTag).CornerRadius = UDim.new(0, 6)

local VTagLbl = Instance.new("TextLabel", VersionTag)
VTagLbl.Size = UDim2.new(1,0,1,0)
VTagLbl.BackgroundTransparency = 1
VTagLbl.Text = "V2.31B"
VTagLbl.TextColor3 = Color3.fromRGB(0, 0, 0)
VTagLbl.Font = Enum.Font.GothamBold
VTagLbl.TextSize = 11

local InjectorTag = Instance.new("TextLabel", UI.Frame)
local executor = "Unknown"
pcall(function() if identifyexecutor then executor = identifyexecutor() elseif getexecutorname then executor = getexecutorname() end end)
InjectorTag.Size = UDim2.new(0, 90, 0, 20)
InjectorTag.Position = UDim2.new(1, -145, 0, 6); InjectorTag.BackgroundColor3 = Color3.fromRGB(220,190,255)
InjectorTag.Text = executor; InjectorTag.TextColor3 = Color3.fromRGB(20,20,25); InjectorTag.TextSize = 11
InjectorTag.Font = Enum.Font.GothamBold
Instance.new("UICorner", InjectorTag).CornerRadius = UDim.new(0,8)

local MinBtn = Instance.new("TextButton", UI.Frame)
MinBtn.Size = UDim2.new(0, 20, 0, 20)
MinBtn.Position = UDim2.new(1, -50, 0, 6);
MinBtn.Text = "-"; MinBtn.TextColor3 = Color3.fromRGB(255,255,255); MinBtn.TextSize = 18
MinBtn.BackgroundTransparency = 1
local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    UI.Frame:TweenSize(UDim2.new(0,437,0, minimized and 35 or 238), "Out", "Quad", 0.2, true)
    UI.SideMenuScroll.Visible = not minimized
    UI.SideBar.Visible = not minimized
    TopBar.Visible = not minimized
    if currentPage then currentPage.Visible = not minimized end

    local currentBlur = game:GetService("Lighting"):FindFirstChild("SeptusBlur")
    if currentBlur then
        Services.TS:Create(currentBlur, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = minimized and 0 or 15}):Play()
    end
end)

local ConfirmCloseWin = Instance.new("Frame", UI.Screen)
ConfirmCloseWin.Size = UDim2.new(0, 260, 0, 120)
ConfirmCloseWin.Position = UDim2.new(0.5, -130, 0.5, -60)
ConfirmCloseWin.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
ConfirmCloseWin.Visible = false
ConfirmCloseWin.ZIndex = 999 
applyGradient(ConfirmCloseWin)
Instance.new("UICorner", ConfirmCloseWin).CornerRadius = UDim.new(0, 10)
Instance.new("UIStroke", ConfirmCloseWin).Color = _G.CurrentGradientColors[2]

local confLbl = Instance.new("TextLabel", ConfirmCloseWin)
confLbl.Size = UDim2.new(1, 0, 0, 50)
confLbl.BackgroundTransparency = 1
confLbl.Text = "Close the script?"
confLbl.TextColor3 = Color3.new(1,1,1)
confLbl.Font = Enum.Font.GothamBold
confLbl.TextSize = 16
confLbl.ZIndex = 1000

local btnYes = Instance.new("TextButton", ConfirmCloseWin)
btnYes.Size = UDim2.new(0, 100, 0, 35)
btnYes.Position = UDim2.new(0, 20, 0, 65)
btnYes.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
applyGradient(btnYes)
btnYes.Text = ""
btnYes.ZIndex = 1000
Instance.new("UICorner", btnYes)

local lblYes = Instance.new("TextLabel", btnYes)
lblYes.Size = UDim2.new(1, 0, 1, 0)
lblYes.BackgroundTransparency = 1
lblYes.Text = "Yes"
lblYes.TextColor3 = Color3.new(1,1,1)
lblYes.Font = Enum.Font.GothamBold
lblYes.ZIndex = 1000

local btnNo = Instance.new("TextButton", ConfirmCloseWin)
btnNo.Size = UDim2.new(0, 100, 0, 35)
btnNo.Position = UDim2.new(1, -120, 0, 65)
btnNo.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
applyGradient(btnNo)
btnNo.Text = "" 
btnNo.ZIndex = 1000
Instance.new("UICorner", btnNo)

local lblNo = Instance.new("TextLabel", btnNo)
lblNo.Size = UDim2.new(1, 0, 1, 0)
lblNo.BackgroundTransparency = 1
lblNo.Text = "No"
lblNo.TextColor3 = Color3.new(1,1,1)
lblNo.Font = Enum.Font.GothamBold
lblNo.ZIndex = 1000

btnNo.MouseButton1Click:Connect(function() ConfirmCloseWin.Visible = false end)
btnYes.MouseButton1Click:Connect(function()
    for name, updater in pairs(_G.ConfigUpdaters) do
        if _G.ConfigState[name] then
            pcall(function() updater(false) end)
        end
    end

    for _, conn in pairs(UI.Connections) do if conn.Disconnect then conn:Disconnect() end end
    for _, draw in pairs(_G.pDrawings) do draw.box:Remove(); draw.tracer:Remove() end
    if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then LP.Character.HumanoidRootPart.Anchored = false end
    
    local lighting = game:GetService("Lighting")
    lighting.GlobalShadows = true
    for _, obj in pairs(lighting:GetChildren()) do
        if obj.Name == "RetroCC" or obj.Name == "CustomSky" or obj.Name == "RTXShaders" or obj.Name == "CyberShaders" or obj.Name == "SilentShaders" or obj.Name == "FriedShaders" or obj.Name == "NightVisionShaders" or obj.Name == "SeptusBlur" then 
            obj:Destroy() 
        end
    end
    UI.Screen:Destroy()
end)

local CloseBtn = Instance.new("TextButton", UI.Frame)
CloseBtn.Size = UDim2.new(0, 20, 0, 20)
CloseBtn.Position = UDim2.new(1, -25, 0, 6); CloseBtn.Text = "X"; CloseBtn.TextColor3 = Color3.fromRGB(255,255,255); CloseBtn.TextSize = 14
CloseBtn.BackgroundTransparency = 1
CloseBtn.MouseButton1Click:Connect(function() ConfirmCloseWin.Visible = true end)

local ToggleBtn = Instance.new("TextButton", UI.Screen)
ToggleBtn.Size = UDim2.new(0,50,0,50); ToggleBtn.Position = UDim2.new(0,50,0.5,-25)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
ToggleBtn.Text = ""; applyGradient(ToggleBtn); ToggleBtn.Visible = false
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0,12)
Instance.new("UIStroke", ToggleBtn).Color = _G.CurrentGradientColors[2]

local toggleIcon = Instance.new("ImageLabel", ToggleBtn)
toggleIcon.Size = UDim2.new(1, -14, 1, -14)
toggleIcon.Position = UDim2.new(0, 7, 0, 7)
toggleIcon.BackgroundTransparency = 1
toggleIcon.Image = "rbxassetid://83309664199973"

_G.UpdateToggleIcon = function(id) if toggleIcon then toggleIcon.Image = id end end

local UpdateWin = Instance.new("Frame", UI.Screen)
UpdateWin.Size = UDim2.new(0, 270, 0, 190)
UpdateWin.Position = UDim2.new(1, -290, 0.5, -95)
UpdateWin.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
UpdateWin.BackgroundTransparency = 0.1
UpdateWin.BorderSizePixel = 0
applyGradient(UpdateWin)
Instance.new("UICorner", UpdateWin).CornerRadius = UDim.new(0, 10)
local upStroke = Instance.new("UIStroke", UpdateWin)
upStroke.Color = _G.CurrentGradientColors[2]
upStroke.Thickness = 1.2

local UpTitle = Instance.new("TextLabel", UpdateWin)
UpTitle.Size = UDim2.new(1, 0, 0, 35)
UpTitle.BackgroundTransparency = 1
UpTitle.Text = "⚡ Update V2.3.1B ⚡"
UpTitle.TextColor3 = Color3.fromRGB(220, 190, 255)
UpTitle.Font = Enum.Font.GothamBold
UpTitle.TextSize = 15

local UpText = Instance.new("TextLabel", UpdateWin)
UpText.Size = UDim2.new(1, -20, 1, -80)
UpText.Position = UDim2.new(0, 10, 0, 35)
UpText.BackgroundTransparency = 1
UpText.Text = "- A new design has been added to the settings. \n- Fixed Bugs. \n- Fixed Rejoin and ServerHop. "
UpText.TextColor3 = Color3.fromRGB(240, 240, 240)
UpText.Font = Enum.Font.Gotham
UpText.TextSize = 12
UpText.TextXAlignment = Enum.TextXAlignment.Left
UpText.TextYAlignment = Enum.TextYAlignment.Top
UpText.TextWrapped = true

local UpCloseBtn = Instance.new("TextButton", UpdateWin)
UpCloseBtn.Size = UDim2.new(1, -40, 0, 30)
UpCloseBtn.Position = UDim2.new(0, 20, 1, -35)
UpCloseBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
applyGradient(UpCloseBtn)
Instance.new("UICorner", UpCloseBtn).CornerRadius = UDim.new(0, 6)
UpCloseBtn.Text = ""

local UpCloseLbl = Instance.new("TextLabel", UpCloseBtn)
UpCloseLbl.Size = UDim2.new(1, 0, 1, 0)
UpCloseLbl.BackgroundTransparency = 1
UpCloseLbl.Text = "Close"
UpCloseLbl.TextColor3 = Color3.new(1, 1, 1)
UpCloseLbl.Font = Enum.Font.GothamBold

UpCloseBtn.MouseButton1Click:Connect(function()
    UpdateWin:Destroy()
end)

task.spawn(function()
    repeat task.wait() until _G.MainMenuLoaded == true
    ToggleBtn.Visible = true
    showNotification("SEPTUS HUB успешно загружен!")
end)

local isGuiVisible = false
local blurEffect = Instance.new("BlurEffect", game:GetService("Lighting"))
blurEffect.Size = 0
blurEffect.Name = "SeptusBlur"

local isGuiVisible = false
ToggleBtn.MouseButton1Click:Connect(function()
    isGuiVisible = not isGuiVisible
    if isGuiVisible then
        UI.Frame.Visible = true
        Services.TS:Create(UI.Frame, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = minimized and UDim2.new(0, 437, 0, 35) or UDim2.new(0, 437, 0, 238), Position = UDim2.new(0.5, -218.5, 0.5, -119)
        }):Play()
        Services.TS:Create(blurEffect, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = 15}):Play()
    else
        Services.TS:Create(UI.Frame, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
            Size = UDim2.new(0, 0, 0, 0), Position = UDim2.new(0.5, 0, 0.5, 0)
        }):Play()
        Services.TS:Create(blurEffect, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Size = 0}):Play()
        task.delay(0.4, function() if not isGuiVisible then UI.Frame.Visible = false end end)
    end
end)

makeDraggable(ToggleBtn)
