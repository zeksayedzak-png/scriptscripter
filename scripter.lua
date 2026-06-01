-- =====================================================
-- 💀 MOZER - SCRIPT HUNTER
-- ⚡ يعرض كل السكريبتات في اللعبة
-- 🔪 أزرار: 1 | 6 | EXEC | COPY
-- 📱 واجهة صغيرة | سحب باللمس | زر تصغير
-- =====================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local MarketplaceService = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local plr = Players.LocalPlayer

-- =====================================================
-- المتغيرات
-- =====================================================
local allScripts = {}
local mainFrame = nil
local scrollFrame = nil
local miniBtn = nil

-- =====================================================
-- 1. جلب كل السكريبتات من اللعبة
-- =====================================================
local function fetchAllScripts()
    allScripts = {}
    
    local function scan(container, sourcePath)
        for _, obj in pairs(container:GetChildren()) do
            if obj:IsA("LocalScript") or obj:IsA("Script") or obj:IsA("ModuleScript") then
                table.insert(allScripts, {
                    name = obj.Name,
                    source = obj.Source or "-- No source code available --",
                    class = obj.ClassName,
                    path = obj:GetFullName(),
                    ref = obj
                })
            end
            scan(obj, sourcePath .. "/" .. obj.Name)
        end
    end
    
    scan(ReplicatedStorage, "ReplicatedStorage")
    scan(ServerScriptService, "ServerScriptService")
    scan(plr.PlayerGui, "PlayerGui")
    scan(plr.Character, "Character")
    scan(workspace, "Workspace")
    
    return allScripts
end

-- =====================================================
-- 2. طرق الهجوم (Method 1 و 6)
-- =====================================================
local function method1_ClientBypass(scriptName)
    local payload = {
        action = "trigger",
        playerId = plr.UserId,
        timestamp = os.time(),
        signature = HttpService:GenerateGUID(false)
    }
    
    for _, remote in pairs(ReplicatedStorage:GetDescendants()) do
        if remote:IsA("RemoteEvent") then
            pcall(function() remote:FireServer(payload) end)
        end
    end
    
    pcall(function() MarketplaceService:PromptProductPurchase(plr, 12345678) end)
    print("💀 [Method 1] Executed on: " .. scriptName)
end

local function method6_RemoteReplay(scriptName)
    local payload = {
        action = "replay",
        signature = tostring(os.time()),
        data = { test = true }
    }
    
    for _, remote in pairs(ReplicatedStorage:GetDescendants()) do
        if remote:IsA("RemoteEvent") or remote:IsA("RemoteFunction") then
            pcall(function()
                remote:FireServer(payload)
                remote:FireServer({payload})
                remote:FireServer(payload, 123)
            end)
        end
    end
    print("💀 [Method 6] Executed on: " .. scriptName)
end

-- =====================================================
-- 3. تنفيذ السكريبت
-- =====================================================
local function executeScript(scriptRef, scriptName)
    if not scriptRef then return end
    pcall(function()
        local clone = scriptRef:Clone()
        clone.Parent = plr.Character or plr
        print("💀 [EXEC] Script executed: " .. scriptName)
        task.wait(2)
        clone:Destroy()
    end)
end

-- =====================================================
-- 4. وظيفة السحب
-- =====================================================
local function makeDraggable(frame)
    local dragging = false
    local dragStart = nil
    local startPos = nil
    
    frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    
    frame.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

-- =====================================================
-- 5. بناء الواجهة
-- =====================================================
local function buildUI()
    local oldGui = plr.PlayerGui:FindFirstChild("ScriptHunter")
    if oldGui then oldGui:Destroy() end
    
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "ScriptHunter"
    screenGui.Parent = plr.PlayerGui
    screenGui.ResetOnSpawn = false
    
    -- الإطار الرئيسي
    mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0, 480, 0, 520)
    mainFrame.Position = UDim2.new(0.5, -240, 0.15, 0)
    mainFrame.BackgroundColor3 = Color3.fromRGB(8, 0, 0)
    mainFrame.BorderSizePixel = 0
    mainFrame.Parent = screenGui
    Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 14)
    
    -- شريط العنوان
    local titleBar = Instance.new("Frame")
    titleBar.Size = UDim2.new(1, 0, 0, 45)
    titleBar.BackgroundColor3 = Color3.fromRGB(20, 0, 0)
    titleBar.Parent = mainFrame
    Instance.new("UICorner", titleBar).CornerRadius = UDim.new(0, 14)
    
    -- أيقونة السحب
    local dragIcon = Instance.new("TextLabel")
    dragIcon.Size = UDim2.new(0, 40, 1, 0)
    dragIcon.Position = UDim2.new(0, 5, 0, 0)
    dragIcon.BackgroundTransparency = 1
    dragIcon.Text = "☰"
    dragIcon.TextColor3 = Color3.fromRGB(200, 0, 0)
    dragIcon.Font = Enum.Font.Gotham
    dragIcon.TextSize = 24
    dragIcon.Parent = titleBar
    
    -- العنوان
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(0.7, 0, 1, 0)
    title.Position = UDim2.new(0, 50, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = "💀 SCRIPT HUNTER 💀"
    title.TextColor3 = Color3.fromRGB(255, 0, 0)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 16
    title.Parent = titleBar
    
    -- زر التصغير
    local minimizeBtn = Instance.new("TextButton")
    minimizeBtn.Size = UDim2.new(0, 38, 0, 38)
    minimizeBtn.Position = UDim2.new(1, -45, 0, 3)
    minimizeBtn.Text = "✕"
    minimizeBtn.TextColor3 = Color3.fromRGB(255, 0, 0)
    minimizeBtn.BackgroundTransparency = 1
    minimizeBtn.Font = Enum.Font.GothamBold
    minimizeBtn.TextSize = 22
    minimizeBtn.Parent = titleBar
    
    -- منطقة القائمة
    scrollFrame = Instance.new("ScrollingFrame")
    scrollFrame.Size = UDim2.new(1, -10, 1, -60)
    scrollFrame.Position = UDim2.new(0, 5, 0, 55)
    scrollFrame.BackgroundColor3 = Color3.fromRGB(8, 8, 15)
    scrollFrame.ScrollBarThickness = 4
    scrollFrame.Parent = mainFrame
    Instance.new("UICorner", scrollFrame).CornerRadius = UDim.new(0, 10)
    
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 6)
    layout.Parent = scrollFrame
    
    -- عرض السكريبتات
    for i, script in ipairs(allScripts) do
        -- البطاقة
        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, -10, 0, 105)
        card.BackgroundColor3 = Color3.fromRGB(20, 10, 10)
        card.Parent = scrollFrame
        Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
        
        -- اسم السكريبت ونوعه
        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(1, -140, 0, 24)
        nameLabel.Position = UDim2.new(0, 8, 0, 5)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = "📜 " .. script.name .. " (" .. script.class .. ")"
        nameLabel.TextColor3 = Color3.fromRGB(255, 150, 100)
        nameLabel.Font = Enum.Font.GothamBold
        nameLabel.TextSize = 11
        nameLabel.TextXAlignment = Enum.TextXAlignment.Left
        nameLabel.Parent = card
        
        -- المسار
        local pathLabel = Instance.new("TextLabel")
        pathLabel.Size = UDim2.new(1, -140, 0, 36)
        pathLabel.Position = UDim2.new(0, 8, 0, 30)
        pathLabel.BackgroundTransparency = 1
        pathLabel.Text = script.path
        pathLabel.TextColor3 = Color3.fromRGB(140, 140, 160)
        pathLabel.Font = Enum.Font.Gotham
        pathLabel.TextSize = 8
        pathLabel.TextWrapped = true
        pathLabel.TextXAlignment = Enum.TextXAlignment.Left
        pathLabel.Parent = card
        
        -- صف الأزرار
        local btnFrame = Instance.new("Frame")
        btnFrame.Size = UDim2.new(1, -16, 0, 34)
        btnFrame.Position = UDim2.new(0, 8, 0, 68)
        btnFrame.BackgroundTransparency = 1
        btnFrame.Parent = card
        
        -- زر 1
        local m1Btn = Instance.new("TextButton")
        m1Btn.Size = UDim2.new(0, 45, 0, 30)
        m1Btn.Position = UDim2.new(0, 0, 0, 2)
        m1Btn.BackgroundColor3 = Color3.fromRGB(80, 20, 20)
        m1Btn.Text = "1"
        m1Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        m1Btn.Font = Enum.Font.GothamBold
        m1Btn.TextSize = 14
        m1Btn.Parent = btnFrame
        Instance.new("UICorner", m1Btn).CornerRadius = UDim.new(0, 6)
        
        m1Btn.MouseButton1Click:Connect(function()
            method1_ClientBypass(script.name)
            m1Btn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
            task.delay(0.5, function()
                if m1Btn and m1Btn.Parent then
                    m1Btn.BackgroundColor3 = Color3.fromRGB(80, 20, 20)
                end
            end)
        end)
        
        -- زر 6
        local m6Btn = Instance.new("TextButton")
        m6Btn.Size = UDim2.new(0, 45, 0, 30)
        m6Btn.Position = UDim2.new(0, 52, 0, 2)
        m6Btn.BackgroundColor3 = Color3.fromRGB(80, 20, 20)
        m6Btn.Text = "6"
        m6Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        m6Btn.Font = Enum.Font.GothamBold
        m6Btn.TextSize = 14
        m6Btn.Parent = btnFrame
        Instance.new("UICorner", m6Btn).CornerRadius = UDim.new(0, 6)
        
        m6Btn.MouseButton1Click:Connect(function()
            method6_RemoteReplay(script.name)
            m6Btn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
            task.delay(0.5, function()
                if m6Btn and m6Btn.Parent then
                    m6Btn.BackgroundColor3 = Color3.fromRGB(80, 20, 20)
                end
            end)
        end)
        
        -- زر EXEC (تنفيذ السكريبت)
        local execBtn = Instance.new("TextButton")
        execBtn.Size = UDim2.new(0, 55, 0, 30)
        execBtn.Position = UDim2.new(0, 104, 0, 2)
        execBtn.BackgroundColor3 = Color3.fromRGB(100, 20, 20)
        execBtn.Text = "EXEC"
        execBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        execBtn.Font = Enum.Font.GothamBold
        execBtn.TextSize = 10
        execBtn.Parent = btnFrame
        Instance.new("UICorner", execBtn).CornerRadius = UDim.new(0, 6)
        
        execBtn.MouseButton1Click:Connect(function()
            executeScript(script.ref, script.name)
            execBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
            task.delay(0.5, function()
                if execBtn and execBtn.Parent then
                    execBtn.BackgroundColor3 = Color3.fromRGB(100, 20, 20)
                end
            end)
        end)
        
        -- زر COPY (نسخ الكود)
        local copyBtn = Instance.new("TextButton")
        copyBtn.Size = UDim2.new(0, 55, 0, 30)
        copyBtn.Position = UDim2.new(1, -60, 0, 2)
        copyBtn.BackgroundColor3 = Color3.fromRGB(60, 20, 20)
        copyBtn.Text = "COPY"
        copyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        copyBtn.Font = Enum.Font.GothamBold
        copyBtn.TextSize = 9
        copyBtn.Parent = btnFrame
        Instance.new("UICorner", copyBtn).CornerRadius = UDim.new(0, 6)
        
        copyBtn.MouseButton1Click:Connect(function()
            setclipboard(script.source)
            copyBtn.Text = "✓"
            copyBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
            task.delay(1, function()
                if copyBtn and copyBtn.Parent then
                    copyBtn.Text = "COPY"
                    copyBtn.BackgroundColor3 = Color3.fromRGB(60, 20, 20)
                end
            end)
            print("💀 Copied " .. script.name .. " source code")
        end)
    end
    
    -- عدد السكريبتات
    local countLabel = Instance.new("TextLabel")
    countLabel.Size = UDim2.new(1, -10, 0, 28)
    countLabel.Position = UDim2.new(0, 5, 0, 5)
    countLabel.BackgroundTransparency = 1
    countLabel.Text = "💀 SCRIPTS FOUND: " .. #allScripts
    countLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
    countLabel.Font = Enum.Font.GothamBold
    countLabel.TextSize = 12
    countLabel.Parent = scrollFrame
    
    -- تحديث حجم التمرير
    local function updateCanvas()
        scrollFrame.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 40)
    end
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateCanvas)
    task.wait(0.05)
    updateCanvas()
    
    makeDraggable(mainFrame)
    
    -- زر التصغير
    minimizeBtn.MouseButton1Click:Connect(function()
        mainFrame.Visible = false
        if miniBtn then miniBtn.Visible = true end
    end)
end

-- =====================================================
-- 6. زر التصغير العالمي (دائرة M)
-- =====================================================
local function createMinimizeButton()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "MinimizeBtn"
    screenGui.Parent = plr.PlayerGui
    screenGui.ResetOnSpawn = false
    
    miniBtn = Instance.new("TextButton")
    miniBtn.Size = UDim2.new(0, 65, 0, 65)
    miniBtn.Position = UDim2.new(0.03, 0, 0.75, 0)
    miniBtn.BackgroundColor3 = Color3.fromRGB(20, 0, 0)
    miniBtn.Text = "M"
    miniBtn.TextColor3 = Color3.fromRGB(255, 0, 0)
    miniBtn.Font = Enum.Font.FredokaOne
    miniBtn.TextSize = 34
    miniBtn.Visible = false
    miniBtn.Parent = screenGui
    Instance.new("UICorner", miniBtn).CornerRadius = UDim.new(0, 14)
    
    -- تأثير قوس قزح
    task.spawn(function()
        while true do
            local hue = tick() % 5 / 5
            miniBtn.TextColor3 = Color3.fromHSV(hue, 1, 1)
            task.wait(0.15)
        end
    end)
    
    miniBtn.MouseButton1Click:Connect(function()
        local hunterGui = plr.PlayerGui:FindFirstChild("ScriptHunter")
        if hunterGui and hunterGui:FindFirstChildWhichIsA("Frame") then
            hunterGui:FindFirstChildWhichIsA("Frame").Visible = true
            miniBtn.Visible = false
        else
            buildUI()
            miniBtn.Visible = false
        end
    end)
    
    makeDraggable(miniBtn)
end

-- =====================================================
-- 7. التشغيل الرئيسي
-- =====================================================
fetchAllScripts()
if #allScripts > 0 then
    createMinimizeButton()
    buildUI()
    print("\n💀 =====================================================")
    print("💀 MOZER - SCRIPT HUNTER")
    print("💀 Scripts Found: " .. #allScripts)
    print("💀 =====================================================")
    print("💀 Each script has: 1 | 6 | EXEC | COPY")
    print("💀 1 = Client Bypass | 6 = Remote Replay")
    print("💀 EXEC = Run script | COPY = Copy source code")
    print("💀 =====================================================")
else
    print("❌ No scripts found in this game")
end
