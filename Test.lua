--[[
    LOCUST MORPH SCRIPT FOR DELTA EXECUTOR
    Оптимизированная версия с визуальными эффектами
    Нажмите M для трансформации
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")

-- Конфигурация монстра
local CONFIG = {
    WalkSpeed = 22,
    JumpPower = 65,
    HipHeight = 3.5,
    Size = Vector3.new(2.5, 3.5, 5),
    Color = Color3.fromRGB(50, 200, 50), -- Зеленый Locust
    GlowColor = Color3.fromRGB(0, 255, 100),
    AnimationSpeed = 1.5
}

-- Создание модели Locust
local function createLocustModel()
    local model = Instance.new("Model")
    model.Name = "LocustMonster"
    
    -- Humanoid
    local newHumanoid = Instance.new("Humanoid")
    newHumanoid.Parent = model
    newHumanoid.WalkSpeed = CONFIG.WalkSpeed
    newHumanoid.JumpPower = CONFIG.JumpPower
    newHumanoid.HipHeight = CONFIG.HipHeight
    newHumanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.AlwaysRender
    
    -- HumanoidRootPart
    local rootPart = Instance.new("Part")
    rootPart.Name = "HumanoidRootPart"
    rootPart.Size = CONFIG.Size
    rootPart.Shape = Enum.PartType.Block
    rootPart.Material = Enum.Material.SmoothPlastic
    rootPart.Color = CONFIG.Color
    rootPart.Anchored = false
    rootPart.CanCollide = true
    rootPart.Parent = model
    newHumanoid.RootPart = rootPart
    
    -- Голова
    local head = Instance.new("Part")
    head.Name = "Head"
    head.Size = Vector3.new(1.5, 1.5, 1.5)
    head.Shape = Enum.PartType.Ball
    head.Material = Enum.Material.SmoothPlastic
    head.Color = CONFIG.Color
    head.Anchored = false
    head.CanCollide = true
    head.Parent = model
    
    local headWeld = Instance.new("Weld")
    headWeld.Part0 = rootPart
    headWeld.Part1 = head
    headWeld.C0 = CFrame.new(0, 1.8, 0)
    headWeld.Parent = head
    
    -- Глаза (светящиеся)
    local eye1 = Instance.new("Part")
    eye1.Name = "Eye1"
    eye1.Size = Vector3.new(0.3, 0.3, 0.3)
    eye1.Shape = Enum.PartType.Ball
    eye1.Material = Enum.Material.Neon
    eye1.Color = CONFIG.GlowColor
    eye1.Anchored = false
    eye1.CanCollide = false
    eye1.Parent = model
    
    local eyeWeld1 = Instance.new("Weld")
    eyeWeld1.Part0 = head
    eyeWeld1.Part1 = eye1
    eyeWeld1.C0 = CFrame.new(-0.4, 0.2, -0.7)
    eyeWeld1.Parent = eye1
    
    local eye2 = eye1:Clone()
    eye2.Name = "Eye2"
    eye2.Parent = model
    local eyeWeld2 = Instance.new("Weld")
    eyeWeld2.Part0 = head
    eyeWeld2.Part1 = eye2
    eyeWeld2.C0 = CFrame.new(0.4, 0.2, -0.7)
    eyeWeld2.Parent = eye2
    
    -- Крылья
    local wing1 = Instance.new("Part")
    wing1.Name = "Wing1"
    wing1.Size = Vector3.new(3, 0.2, 1.5)
    wing1.Shape = Enum.PartType.Block
    wing1.Material = Enum.Material.Neon
    wing1.Color = CONFIG.GlowColor
    wing1.Transparency = 0.3
    wing1.Anchored = false
    wing1.CanCollide = false
    wing1.Parent = model
    
    local wingWeld1 = Instance.new("Weld")
    wingWeld1.Part0 = rootPart
    wingWeld1.Part1 = wing1
    wingWeld1.C0 = CFrame.new(-1.5, 0.5, 0) * CFrame.Angles(0, 0, math.rad(30))
    wingWeld1.Parent = wing1
    
    local wing2 = wing1:Clone()
    wing2.Name = "Wing2"
    wing2.Parent = model
    local wingWeld2 = Instance.new("Weld")
    wingWeld2.Part0 = rootPart
    wingWeld2.Part1 = wing2
    wingWeld2.C0 = CFrame.new(1.5, 0.5, 0) * CFrame.Angles(0, 0, math.rad(-30))
    wingWeld2.Parent = wing2
    
    -- Хвост
    local tail = Instance.new("Part")
    tail.Name = "Tail"
    tail.Size = Vector3.new(0.5, 0.5, 2)
    tail.Shape = Enum.PartType.Cylinder
    tail.Material = Enum.Material.SmoothPlastic
    tail.Color = CONFIG.Color
    tail.Anchored = false
    tail.CanCollide = true
    tail.Parent = model
    
    local tailWeld = Instance.new("Weld")
    tailWeld.Part0 = rootPart
    tailWeld.Part1 = tail
    tailWeld.C0 = CFrame.new(0, -0.5, -2.5) * CFrame.Angles(math.rad(-30), 0, 0)
    tailWeld.Parent = tail
    
    -- Частицы для Locust
    local particleEmitter = Instance.new("ParticleEmitter")
    particleEmitter.Parent = rootPart
    particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    particleEmitter.Rate = 15
    particleEmitter.Lifetime = NumberRange.new(0.5, 1.5)
    particleEmitter.SpreadAngle = Vector2.new(180, 180)
    particleEmitter.VelocityInheritance = 0.1
    particleEmitter.Transparency = NumberSequence.new(0.3, 1)
    particleEmitter.Color = ColorSequence.new(CONFIG.GlowColor)
    particleEmitter.Size = NumberSequence.new(0.3, 0.8)
    particleEmitter.Speed = NumberRange.new(0.5, 2)
    
    -- Свет вокруг
    local pointLight = Instance.new("PointLight")
    pointLight.Parent = rootPart
    pointLight.Color = CONFIG.GlowColor
    pointLight.Range = 20
    pointLight.Brightness = 3
    
    return model
end

-- Анимация ходьбы для Locust
local function createWalkAnimation()
    local animTrack = Instance.new("AnimationTrack")
    local animator = Instance.new("Animator")
    
    -- Создаем анимацию через твины
    local function playWalkAnimation(model)
        local rootPart = model:FindFirstChild("HumanoidRootPart")
        local wing1 = model:FindFirstChild("Wing1")
        local wing2 = model:FindFirstChild("Wing2")
        local tail = model:FindFirstChild("Tail")
        local head = model:FindFirstChild("Head")
        
        if not (rootPart and wing1 and wing2 and tail and head) then return end
        
        local isWalking = false
        local lastPosition = rootPart.Position
        
        -- Следим за движением
        RunService.Heartbeat:Connect(function()
            local currentPos = rootPart.Position
            local velocity = (currentPos - lastPosition).Magnitude
            
            if velocity > 0.5 and humanoid.MoveDirection.Magnitude > 0 then
                if not isWalking then
                    isWalking = true
                end
                
                -- Анимация крыльев (взмахи)
                local wingAngle = math.sin(tick() * 8 * CONFIG.AnimationSpeed) * 45
                wing1.Orientation = Vector3.new(wingAngle, 0, 30)
                wing2.Orientation = Vector3.new(-wingAngle, 0, -30)
                
                -- Анимация хвоста
                local tailSway = math.sin(tick() * 4 * CONFIG.AnimationSpeed) * 20
                tail.Orientation = Vector3.new(-30 + tailSway * 0.5, tailSway, 0)
                
                -- Анимация головы (легкое покачивание)
                local headBob = math.sin(tick() * 6 * CONFIG.AnimationSpeed) * 3
                head.Orientation = Vector3.new(headBob, 0, 0)
                
                -- Эффект шагов (частицы)
                if rootPart:FindFirstChildOfClass("ParticleEmitter") then
                    local particles = rootPart:FindFirstChildOfClass("ParticleEmitter")
                    particles.Rate = 25 + math.random(0, 10)
                end
            else
                if isWalking then
                    isWalking = false
                    -- Возврат в исходное положение
                    wing1.Orientation = Vector3.new(0, 0, 30)
                    wing2.Orientation = Vector3.new(0, 0, -30)
                    tail.Orientation = Vector3.new(-30, 0, 0)
                    head.Orientation = Vector3.new(0, 0, 0)
                    
                    if rootPart:FindFirstChildOfClass("ParticleEmitter") then
                        local particles = rootPart:FindFirstChildOfClass("ParticleEmitter")
                        particles.Rate = 5
                    end
                end
            end
            
            lastPosition = currentPos
        end)
    end
    
    return playWalkAnimation
end

-- Функция морфа
local function morphIntoLocust()
    if not character then return end
    
    -- Сохраняем оригинальные данные
    local originalData = {
        WalkSpeed = humanoid.WalkSpeed,
        JumpPower = humanoid.JumpPower,
        HipHeight = humanoid.HipHeight
    }
    
    -- Создаем Locust
    local locust = createLocustModel()
    locust.Parent = workspace
    locust:SetPrimaryPartCFrame(character.PrimaryPart.CFrame)
    
    -- Копируем физику
    local locustRoot = locust:FindFirstChild("HumanoidRootPart")
    if locustRoot then
        locustRoot.Velocity = character.PrimaryPart.Velocity
        locustRoot.RotVelocity = character.PrimaryPart.RotVelocity
    end
    
    -- Получаем Humanoid Locust
    local locustHumanoid = locust:FindFirstChildOfClass("Humanoid")
    if locustHumanoid then
        locustHumanoid.WalkSpeed = CONFIG.WalkSpeed
        locustHumanoid.JumpPower = CONFIG.JumpPower
        locustHumanoid.HipHeight = CONFIG.HipHeight
    end
    
    -- Запускаем анимацию ходьбы
    local animFunction = createWalkAnimation()
    animFunction(locust)
    
    -- Скрываем оригинал
    character.Archivable = true
    character.Parent = nil
    
    -- Делаем Locust персонажем
    player.Character = locust
    
    -- Сохраняем данные для отката
    player:SetAttribute("OriginalCharacter", character)
    player:SetAttribute("OriginalData", originalData)
    player:SetAttribute("IsMorphed", true)
    
    -- Визуальный эффект при трансформации
    local tween = TweenService:Create(
        locustRoot,
        TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {Size = CONFIG.Size * 1.2}
    )
    tween:Play()
    tween.Completed:Wait()
    
    TweenService:Create(
        locustRoot,
        TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
        {Size = CONFIG.Size}
    ):Play()
    
    print("🦗 Трансформация в Locust завершена!")
end

-- Функция деморфа
local function unmorph()
    local locust = player.Character
    local originalChar = player:GetAttribute("OriginalCharacter")
    local originalData = player:GetAttribute("OriginalData")
    
    if not (locust and originalChar and originalData) then return end
    
    -- Удаляем Locust
    locust:Destroy()
    
    -- Восстанавливаем оригинал
    originalChar.Parent = workspace
    player.Character = originalChar
    
    local humanoid = originalChar:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.WalkSpeed = originalData.WalkSpeed
        humanoid.JumpPower = originalData.JumpPower
        humanoid.HipHeight = originalData.HipHeight
    end
    
    player:SetAttribute("IsMorphed", false)
    print("🔄 Возврат к исходной форме")
end

-- GUI для морфа
local function createUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "LocustMorphGUI"
    screenGui.Parent = player:WaitForChild("PlayerGui")
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 200, 0, 60)
    frame.Position = UDim2.new(0.5, -100, 0.9, 0)
    frame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    frame.BackgroundTransparency = 0.2
    frame.BorderSizePixel = 0
    frame.Parent = screenGui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = frame
    
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -20, 1, -10)
    button.Position = UDim2.new(0, 10, 0, 5)
    button.Text = "🦗 MORPH"
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.TextSize = 18
    button.BackgroundColor3 = Color3.fromRGB(0, 200, 50)
    button.BorderSizePixel = 0
    button.Parent = frame
    
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 8)
    btnCorner.Parent = button
    
    button.MouseButton1Click:Connect(function()
        if player:GetAttribute("IsMorphed") then
            unmorph()
            button.Text = "🦗 MORPH"
            button.BackgroundColor3 = Color3.fromRGB(0, 200, 50)
        else
            morphIntoLocust()
            button.Text = "🔄 UNMORPH"
            button.BackgroundColor3 = Color3.fromRGB(200, 50, 0)
        end
    end)
end

-- Хоткей M
local function setupHotkey()
    local UserInputService = game:GetService("UserInputService")
    
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        
        if input.KeyCode == Enum.KeyCode.M then
            if player:GetAttribute("IsMorphed") then
                unmorph()
            else
                morphIntoLocust()
            end
        end
    end)
end

-- Инициализация
local function init()
    -- Ожидаем персонажа
    if not player.Character then
        player.CharacterAdded:Wait()
    end
    
    -- Создаем UI
    createUI()
    
    -- Настраиваем хоткей
    setupHotkey()
    
    print("🦗 Locust Morph System загружен!")
    print("Нажмите M или используйте кнопку на экране")
end

-- Запуск
init()

-- Очистка при выходе
player:GetPropertyChangedSignal("Character"):Connect(function()
    if not player.Character then
        player:SetAttribute("IsMorphed", false)
    end
end)
