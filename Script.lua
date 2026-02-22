-- [[ BRING PARTS SYSTEM - By Cubers95 ]] --
-- [[ Fitur: Menarik parts ke player dengan ON/OFF toggle ]] --

-- ==================================================
-- INISIALISASI
-- ==================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Player = Players.LocalPlayer

-- ==================================================
-- KONFIGURASI
-- ==================================================
local CONFIG = {
    BringRange = 100,               -- Jarak maksimal part yang dibawa
    BringSpeed = 0.3,                -- Kecepatan part bergerak
    EffectColor = Color3.fromRGB(0, 200, 255), -- Biru
    Creator = "@Cubers95",
    Version = "1.0"
}

-- ==================================================
-- VARIABEL
-- ==================================================
local isActive = false
local character = nil
local rootPart = nil
local connections = {}
local gui = {}
local targetedPlayer = nil
local broughtParts = {}

-- ==================================================
-- FUNGSI GET TARGET PLAYER
-- ==================================================
local function getTargetPlayer(name)
    if name == "Me" or name == "me" or name == "Player" or name == "" then
        return Player
    end
    
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.Name:lower():find(name:lower()) or plr.DisplayName:lower():find(name:lower()) then
            return plr
        end
    end
    return nil
end

-- ==================================================
-- FUNGSI BRING PARTS
-- ==================================================
local function bringParts()
    if not isActive then return end
    if not targetedPlayer then
        targetedPlayer = Player -- Default ke diri sendiri
    end
    
    local targetChar = targetedPlayer.Character
    if not targetChar then return end
    
    local targetRoot = targetChar:FindFirstChild("HumanoidRootPart")
    if not targetRoot then return end
    
    -- Cari semua part di workspace
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Part") or obj:IsA("MeshPart") or obj:IsA("UnionOperation") then
            -- Cek apakah part valid (bukan karakter, bukan baseplate, dll)
            if obj.Parent ~= targetChar and obj.Name ~= "Baseplate" and not obj:IsDescendantOf(Player.Character) then
                local distance = (obj.Position - targetRoot.Position).Magnitude
                
                -- Jika part dalam jangkauan
                if distance < CONFIG.BringRange and distance > 5 then
                    -- Tandai part
                    if not broughtParts[obj] then
                        broughtParts[obj] = true
                        
                        -- Efek highlight
                        local highlight = Instance.new("SelectionBox")
                        highlight.Parent = obj
                        highlight.Adornee = obj
                        highlight.Color3 = CONFIG.EffectColor
                        highlight.LineThickness = 0.2
                        
                        -- Simpan untuk cleanup nanti
                        task.delay(0.5, function()
                            highlight:Destroy()
                        end)
                    end
                    
                    -- Bring part ke target
                    local tween = TweenService:Create(
                        obj,
                        TweenInfo.new(CONFIG.BringSpeed, Enum.EasingStyle.Linear),
                        {CFrame = targetRoot.CFrame * CFrame.new(0, 5, 5)}
                    )
                    tween:Play()
                end
            end
        end
    end
end

-- ==================================================
-- FUNGSI TOGGLE ON/OFF
-- ==================================================
local function toggleBring()
    isActive = not isActive
    
    if isActive then
        -- Start bringing parts
        local bringConnection = RunService.Heartbeat:Connect(bringParts)
        table.insert(connections, bringConnection)
        
        -- Efek notifikasi
        showNotification("🔧 BRING PARTS: ON", Color3.fromRGB(0, 255, 0))
        
        -- Update GUI
        if gui.status then
            gui.status.Text = "🔧 BRING: ON"
            gui.status.TextColor3 = Color3.fromRGB(0, 255, 0)
        end
        if gui.toggleBtn then
            gui.toggleBtn.Text = "🔴 TURN OFF"
            gui.toggleBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        end
        
        print("🔧 BRING PARTS AKTIF - Menarik parts ke " .. targetedPlayer.Name)
    else
        -- Stop bringing parts
        for _, conn in ipairs(connections) do
            conn:Disconnect()
        end
        connections = {}
        broughtParts = {}
        
        showNotification("🔧 BRING PARTS: OFF", Color3.fromRGB(255, 0, 0))
        
        -- Update GUI
        if gui.status then
            gui.status.Text = "🔧 BRING: OFF"
            gui.status.TextColor3 = Color3.fromRGB(255, 0, 0)
        end
        if gui.toggleBtn then
            gui.toggleBtn.Text = "🟢 TURN ON"
            gui.toggleBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 100)
        end
        
        print("🔧 BRING PARTS DIMATIKAN")
    end
end

-- ==================================================
-- FUNGSI SET TARGET
-- ==================================================
local function setTarget(targetName)
    local target = getTargetPlayer(targetName)
    if target then
        targetedPlayer = target
        showNotification("✅ Target: " .. target.DisplayName, Color3.fromRGB(0, 255, 0))
        if gui.targetDisplay then
            gui.targetDisplay.Text = "🎯 Target: " .. target.DisplayName
        end
    else
        showNotification("❌ Player tidak ditemukan!", Color3.fromRGB(255, 0, 0))
    end
end

-- ==================================================
-- NOTIFICATION
-- ==================================================
function showNotification(text, color)
    if not gui.main then return end
    
    local notif = Instance.new("TextLabel")
    notif.Parent = gui.main
    notif.Size = UDim2.new(0, 300, 0, 40)
    notif.Position = UDim2.new(0.5, -150, 0.1, 0)
    notif.BackgroundColor3 = color
    notif.BackgroundTransparency = 0.1
    notif.Text = text
    notif.TextColor3 = Color3.new(1, 1, 1)
    notif.TextSize = 14
    notif.Font = Enum.Font.GothamBold
    notif.ZIndex = 10
    
    local corner = Instance.new("UICorner")
    corner.Parent = notif
    corner.CornerRadius = UDim.new(0, 10)
    
    task.wait(2)
    
    local fadeTween = TweenService:Create(
        notif,
        TweenInfo.new(0.5),
        {BackgroundTransparency = 1, TextTransparency = 1}
    )
    fadeTween:Play()
    fadeTween.Completed:Connect(function()
        notif:Destroy()
    end)
end

-- ==================================================
-- BLUE CONTACT UI
-- ==================================================
local function createGUI()
    -- ScreenGui
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "BringParts_ByCubers95"
    screenGui.Parent = Player:WaitForChild("PlayerGui")
    screenGui.ResetOnSpawn = false
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    
    -- MAIN FRAME
    local mainFrame = Instance.new("Frame")
    mainFrame.Parent = screenGui
    mainFrame.Size = UDim2.new(0, 400, 0, 350)
    mainFrame.Position = UDim2.new(0.5, -200, 0.5, -175)
    mainFrame.BackgroundColor3 = Color3.fromRGB(0, 40, 120)
    mainFrame.BackgroundTransparency = 0.05
    mainFrame.BorderSizePixel = 0
    mainFrame.Active = true
    mainFrame.Draggable = true
    gui.main = screenGui
    
    -- Rounded corners
    local corner = Instance.new("UICorner")
    corner.Parent = mainFrame
    corner.CornerRadius = UDim.new(0, 20)
    
    -- Stroke biru
    local stroke = Instance.new("UIStroke")
    stroke.Parent = mainFrame
    stroke.Color = Color3.fromRGB(0, 200, 255)
    stroke.Thickness = 4
    
    -- Gradient
    local gradient = Instance.new("UIGradient")
    gradient.Parent = mainFrame
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 80, 200)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 150, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 200, 255))
    })
    gradient.Rotation = 45
    
    -- Glow effect
    local glow = Instance.new("Frame")
    glow.Parent = mainFrame
    glow.Size = UDim2.new(1.1, 0, 1.1, 0)
    glow.Position = UDim2.new(-0.05, 0, -0.05, 0)
    glow.BackgroundColor3 = Color3.fromRGB(0, 100, 255)
    glow.BackgroundTransparency = 0.7
    glow.BorderSizePixel = 0
    glow.ZIndex = -1
    
    local glowCorner = Instance.new("UICorner")
    glowCorner.Parent = glow
    glowCorner.CornerRadius = UDim.new(0, 25)
    
    -- Animasi glow
    local glowTween = TweenService:Create(
        glow,
        TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        {
            BackgroundTransparency = 0.5,
            Size = UDim2.new(1.15, 0, 1.15, 0)
        }
    )
    glowTween:Play()
    
    -- HEADER
    local header = Instance.new("Frame")
    header.Parent = mainFrame
    header.Size = UDim2.new(1, 0, 0, 80)
    header.BackgroundColor3 = Color3.fromRGB(0, 30, 100)
    header.BackgroundTransparency = 0.2
    
    local headerCorner = Instance.new("UICorner")
    headerCorner.Parent = header
    headerCorner.CornerRadius = UDim.new(0, 20)
    
    -- Icon
    local icon = Instance.new("TextLabel")
    icon.Parent = header
    icon.Size = UDim2.new(0, 60, 0, 60)
    icon.Position = UDim2.new(0, 15, 0.5, -30)
    icon.BackgroundTransparency = 1
    icon.Text = "🔧"
    icon.TextColor3 = Color3.fromRGB(255, 255, 255)
    icon.TextSize = 40
    icon.Font = Enum.Font.GothamBlack
    
    -- Title
    local title = Instance.new("TextLabel")
    title.Parent = header
    title.Size = UDim2.new(1, -90, 0, 35)
    title.Position = UDim2.new(0, 85, 0, 15)
    title.BackgroundTransparency = 1
    title.Text = "BRING PARTS"
    title.TextColor3 = Color3.fromRGB(200, 230, 255)
    title.TextSize = 26
    title.Font = Enum.Font.GothamBlack
    title.TextXAlignment = Enum.TextXAlignment.Left
    
    local creator = Instance.new("TextLabel")
    creator.Parent = header
    creator.Size = UDim2.new(1, -90, 0, 20)
    creator.Position = UDim2.new(0, 85, 0, 45)
    creator.BackgroundTransparency = 1
    creator.Text = "By: " .. CONFIG.Creator
    creator.TextColor3 = Color3.fromRGB(150, 200, 255)
    creator.TextSize = 14
    creator.Font = Enum.Font.Gotham
    creator.TextXAlignment = Enum.TextXAlignment.Left
    
    -- TARGET SECTION
    local targetFrame = Instance.new("Frame")
    targetFrame.Parent = mainFrame
    targetFrame.Size = UDim2.new(1, -40, 0, 90)
    targetFrame.Position = UDim2.new(0, 20, 0, 100)
    targetFrame.BackgroundColor3 = Color3.fromRGB(0, 20, 80)
    targetFrame.BackgroundTransparency = 0.2
    
    local targetCorner = Instance.new("UICorner")
    targetCorner.Parent = targetFrame
    targetCorner.CornerRadius = UDim.new(0, 15)
    
    local targetLabel = Instance.new("TextLabel")
    targetLabel.Parent = targetFrame
    targetLabel.Size = UDim2.new(1, -20, 0, 25)
    targetLabel.Position = UDim2.new(0, 10, 0, 5)
    targetLabel.BackgroundTransparency = 1
    targetLabel.Text = "🎯 TARGET PLAYER"
    targetLabel.TextColor3 = CONFIG.EffectColor
    targetLabel.TextSize = 14
    targetLabel.Font = Enum.Font.GothamBold
    targetLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    local targetBox = Instance.new("TextBox")
    targetBox.Parent = targetFrame
    targetBox.Size = UDim2.new(1, -80, 0, 35)
    targetBox.Position = UDim2.new(0, 10, 0, 35)
    targetBox.BackgroundColor3 = Color3.fromRGB(0, 40, 100)
    targetBox.PlaceholderText = "Nama player (Me = sendiri)"
    targetBox.PlaceholderColor3 = Color3.fromRGB(150, 150, 150)
    targetBox.Text = "Me"
    targetBox.TextColor3 = Color3.new(1, 1, 1)
    targetBox.TextSize = 14
    targetBox.Font = Enum.Font.Gotham
    
    local targetCorner2 = Instance.new("UICorner")
    targetCorner2.Parent = targetBox
    targetCorner2.CornerRadius = UDim.new(0, 8)
    
    local setBtn = Instance.new("TextButton")
    setBtn.Parent = targetFrame
    setBtn.Size = UDim2.new(0, 60, 0, 35)
    setBtn.Position = UDim2.new(1, -70, 0, 35)
    setBtn.BackgroundColor3 = CONFIG.EffectColor
    setBtn.Text = "SET"
    setBtn.TextColor3 = Color3.new(1, 1, 1)
    setBtn.TextSize = 14
    setBtn.Font = Enum.Font.GothamBold
    
    local setCorner = Instance.new("UICorner")
    setCorner.Parent = setBtn
    setCorner.CornerRadius = UDim.new(0, 8)
    
    local targetDisplay = Instance.new("TextLabel")
    targetDisplay.Parent = targetFrame
    targetDisplay.Size = UDim2.new(1, -20, 0, 20)
    targetDisplay.Position = UDim2.new(0, 10, 0, 70)
    targetDisplay.BackgroundTransparency = 1
    targetDisplay.Text = "🎯 Target: Me"
    targetDisplay.TextColor3 = Color3.fromRGB(200, 230, 255)
    targetDisplay.TextSize = 12
    targetDisplay.Font = Enum.Font.Gotham
    targetDisplay.TextXAlignment = Enum.TextXAlignment.Left
    gui.targetDisplay = targetDisplay
    
    -- STATUS
    local statusFrame = Instance.new("Frame")
    statusFrame.Parent = mainFrame
    statusFrame.Size = UDim2.new(1, -40, 0, 50)
    statusFrame.Position = UDim2.new(0, 20, 0, 200)
    statusFrame.BackgroundColor3 = Color3.fromRGB(0, 20, 80)
    statusFrame.BackgroundTransparency = 0.3
    
    local statusCorner = Instance.new("UICorner")
    statusCorner.Parent = statusFrame
    statusCorner.CornerRadius = UDim.new(0, 12)
    
    local statusText = Instance.new("TextLabel")
    statusText.Parent = statusFrame
    statusText.Size = UDim2.new(1, 0, 1, 0)
    statusText.BackgroundTransparency = 1
    statusText.Text = "🔧 BRING: OFF"
    statusText.TextColor3 = Color3.fromRGB(255, 0, 0)
    statusText.TextSize = 22
    statusText.Font = Enum.Font.GothamBold
    gui.status = statusText
    
    -- TOGGLE BUTTON
    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Parent = mainFrame
    toggleBtn.Size = UDim2.new(1, -40, 0, 60)
    toggleBtn.Position = UDim2.new(0, 20, 0, 260)
    toggleBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 100)
    toggleBtn.Text = "🟢 TURN ON"
    toggleBtn.TextColor3 = Color3.new(1, 1, 1)
    toggleBtn.TextSize = 24
    toggleBtn.Font = Enum.Font.GothamBlack
    gui.toggleBtn = toggleBtn
    
    local toggleCorner = Instance.new("UICorner")
    toggleCorner.Parent = toggleBtn
    toggleCorner.CornerRadius = UDim.new(0, 15)
    
    -- CONTACT INFO
    local contactFrame = Instance.new("Frame")
    contactFrame.Parent = mainFrame
    contactFrame.Size = UDim2.new(1, -40, 0, 30)
    contactFrame.Position = UDim2.new(0, 20, 1, -35)
    contactFrame.BackgroundColor3 = Color3.fromRGB(0, 30, 100)
    contactFrame.BackgroundTransparency = 0.3
    
    local contactCorner = Instance.new("UICorner")
    contactCorner.Parent = contactFrame
    contactCorner.CornerRadius = UDim.new(0, 10)
    
    local contactText = Instance.new("TextLabel")
    contactText.Parent = contactFrame
    contactText.Size = UDim2.new(1, 0, 1, 0)
    contactText.BackgroundTransparency = 1
    contactText.Text = "📱 Contact: " .. CONFIG.Creator .. " | Bring Parts v" .. CONFIG.Version
    contactText.TextColor3 = Color3.fromRGB(150, 200, 255)
    contactText.TextSize = 11
    contactText.Font = Enum.Font.Gotham
    
    -- CLOSE BUTTON
    local closeBtn = Instance.new("TextButton")
    closeBtn.Parent = mainFrame
    closeBtn.Size = UDim2.new(0, 30, 0, 30)
    closeBtn.Position = UDim2.new(1, -40, 0, 10)
    closeBtn.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
    closeBtn.Text = "✕"
    closeBtn.TextColor3 = Color3.new(1, 1, 1)
    closeBtn.TextSize = 16
    closeBtn.Font = Enum.Font.GothamBold
    
    local closeCorner = Instance.new("UICorner")
    closeCorner.Parent = closeBtn
    closeCorner.CornerRadius = UDim.new(1, 0)
    
    -- BUTTON FUNCTIONS
    setBtn.MouseButton1Click:Connect(function()
        setTarget(targetBox.Text)
    end)
    
    targetBox.FocusLost:Connect(function(enterPressed)
        if enterPressed then
            setTarget(targetBox.Text)
        end
    end)
    
    toggleBtn.MouseButton1Click:Connect(toggleBring)
    
    closeBtn.MouseButton1Click:Connect(function()
        mainFrame.Visible = false
    end)
    
    -- Toggle with F9
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if input.KeyCode == Enum.KeyCode.F9 then
            mainFrame.Visible = not mainFrame.Visible
        end
    end)
end

-- ==================================================
-- INITIALIZATION
-- ==================================================

-- Set target default ke Player
targetedPlayer = Player

-- Create GUI
createGUI()

-- Welcome message
print("")
print("╔══════════════════════════════════════════════════╗")
print("║     🔧 BRING PARTS - By @Cubers95 🔧            ║")
print("╠══════════════════════════════════════════════════╣")
print("║  ✅ FITUR:                                       ║")
print("║  • Bring parts ke player                         ║")
print("║  • Target bisa diganti (Me / nama player)        ║")
print("║  • Tombol ON/OFF                                 ║")
print("║  • Efek highlight biru                           ║")
print("╠══════════════════════════════════════════════════╣")
print("║  🎮 CARA PAKAI:                                   ║")
print("║  1. Ketik target player (Me = sendiri)           ║")
print("║  2. Klik SET                                      ║")
print("║  3. Klik TURN ON untuk mulai bring               ║")
print("║  4. Klik TURN OFF untuk berhenti                 ║")
print("║  5. F9 untuk show/hide GUI                        ║")
print("╚══════════════════════════════════════════════════╝")
print("")

-- Return
return {
    Toggle = toggleBring,
    SetTarget = setTarget
}
