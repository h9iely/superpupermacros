-- Очистка старого UI перед запуском нового
if game:GetService("CoreGui"):FindFirstChild("SakuraPremiumHub") then
    game:GetService("CoreGui").SakuraPremiumHub:Destroy()
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer

-- Создание базового интерфейса
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SakuraPremiumHub"
ScreenGui.Parent = game:GetService("CoreGui")
ScreenGui.ResetOnSpawn = false

-- Мультиязычная база данных (Локализация)
local langData = {
    RU = {title = "🌸 SAKURA HUB", record = "● Записать", play = "🌸 Воспроизвести", stop = "■ Стоп", playing = "✨ Играет...", clear = "🗑 Сбросить", theme = "Тема", lang = "Язык"},
    EN = {title = "🌸 SAKURA HUB", record = "● Record", play = "🌸 Play Macro", stop = "■ Stop", playing = "✨ Playing...", clear = "🗑 Clear Memory", theme = "Theme", lang = "Lang"},
    AR = {title = "🌸 ساكورا هاب", record = "● تسجيل", play = "🌸 تشغيل المكرو", stop = "■ إيقاف", playing = "✨ جاري التشغيل...", clear = "🗑 مسح الذاكرة", theme = "المظهر", lang = "اللغة"},
    ZH = {title = "🌸 樱花宏", record = "● 录制", play = "🌸 播放宏", stop = "■ 停止", playing = "✨ 播放中...", clear = "🗑 清除内存", theme = "主题", lang = "语言"}
}
local currentLang = "RU"

-- Конфигурация тем оформления
local themes = {
    Cute = {
        BgColor = Color3.fromRGB(255, 235, 240), Trans = 0.2, Stroke = Color3.fromRGB(255, 182, 193), 
        Text = Color3.fromRGB(150, 60, 80), BtnBg = Color3.fromRGB(255, 255, 255), BtnTrans = 0.4,
        AnimeVisible = true
    },
    Dark = {
        BgColor = Color3.fromRGB(25, 25, 30), Trans = 0.15, Stroke = Color3.fromRGB(60, 60, 75), 
        Text = Color3.fromRGB(230, 230, 240), BtnBg = Color3.fromRGB(45, 45, 55), BtnTrans = 0.2,
        AnimeVisible = false
    },
    White = {
        BgColor = Color3.fromRGB(255, 255, 255), Trans = 0.1, Stroke = Color3.fromRGB(220, 220, 225), 
        Text = Color3.fromRGB(40, 40, 45), BtnBg = Color3.fromRGB(245, 245, 250), BtnTrans = 0.1,
        AnimeVisible = false
    }
}
local currentTheme = "Cute"

-- ГЛАВНОЕ ОКНО
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 190, 0, 190)
MainFrame.Position = UDim2.new(0.15, 0, 0.35, 0)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.ClipsDescendants = false
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 18)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Thickness = 1.5
MainStroke.Transparency = 0.3
MainStroke.Parent = MainFrame

-- Задний фон-картинка с твоей аниме-девочкой
local AnimeBg = Instance.new("ImageLabel")
AnimeBg.Size = UDim2.new(0, 160, 0, 160)
AnimeBg.Position = UDim2.new(0.5, -80, 0.5, -65)
AnimeBg.Image = "rbxassetid://126380448426585" -- Твой ID установлен сюда!
AnimeBg.BackgroundTransparency = 1
AnimeBg.ImageTransparency = 0.6 -- Оптимальная прозрачность для читаемости
AnimeBg.ZIndex = 0
AnimeBg.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 35)
Title.Position = UDim2.new(0, 0, 0, 8)
Title.BackgroundTransparency = 1
Title.Font = Enum.Font.Garamond
Title.TextSize = 18
Title.ZIndex = 2
Title.Parent = MainFrame

-- ВСПОМОГАТЕЛЬНАЯ ФУНКЦИЯ ДЛЯ КНОПОК
local function createButton(posy, zindex)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 160, 0, 34)
    btn.Position = UDim2.new(0, 15, 0, posy)
    btn.Font = Enum.Font.Garamond
    btn.TextSize = 15
    btn.ZIndex = zindex or 2
    btn.Parent = MainFrame
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)
    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 1
    stroke.Name = "BStroke"
    stroke.Parent = btn
    return btn
end

local RecordBtn = createButton(48)
local PlayBtn = createButton(90)
local ClearBtn = createButton(132)

-- БОКОВАЯ ПАНЕЛЬ НАСТРОЕК (ВЫДВИЖНАЯ)
local SideFrame = Instance.new("Frame")
SideFrame.Size = UDim2.new(0, 130, 0, 170)
SideFrame.Position = UDim2.new(1, -15, 0, 10) -- Мягко спрятана по умолчанию
SideFrame.BorderSizePixel = 0
SideFrame.ZIndex = -1
SideFrame.Parent = MainFrame

local SideCorner = Instance.new("UICorner")
SideCorner.CornerRadius = UDim.new(0, 14)
SideCorner.Parent = SideFrame

local SideStroke = Instance.new("UIStroke")
SideStroke.Thickness = 1
SideStroke.Transparency = 0.4
SideStroke.Parent = SideFrame

-- Логика плавного выезда боковой панели при клике на меню
local settingsOpen = false
MainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        settingsOpen = not settingsOpen
        local targetX = settingsOpen and UDim2.new(1, 5, 0, 10) or UDim2.new(1, -15, 0, 10)
        TweenService:Create(SideFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = targetX}):Play()
    end
end)

-- Элементы боковой панели
local function createSettingsLabel(text, posy)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -10, 0, 20)
    lbl.Position = UDim2.new(0, 8, 0, posy)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Garamond
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = SideFrame
    return lbl
end

local ThemeLabel = createSettingsLabel("Theme", 5)
local LangLabel = createSettingsLabel("Language", 80)

local function createSettingsToggle(text, posy)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -16, 0, 24)
    btn.Position = UDim2.new(0, 8, 0, posy)
    btn.Font = Enum.Font.Garamond
    btn.TextSize = 13
    btn.Parent = SideFrame
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 0.8
    stroke.Name = "BStroke"
    stroke.Parent = btn
    return btn
end

local ThemeBtn = createSettingsToggle("Cute", 28)
local LangBtn = createSettingsToggle("RU", 103)

-- РЕАКТИВНОЕ ОБНОВЛЕНИЕ UI ТЕМ/ЯЗЫКОВ
local function updateUI()
    local t = themes[currentTheme]
    local l = langData[currentLang]
    
    MainFrame.BackgroundColor3 = t.BgColor
    MainFrame.BackgroundTransparency = t.Trans
    MainStroke.Color = t.Stroke
    AnimeBg.Visible = t.AnimeVisible
    Title.TextColor3 = t.Text
    
    SideFrame.BackgroundColor3 = t.BgColor
    SideFrame.BackgroundTransparency = t.Trans + 0.05
    SideStroke.Color = t.Stroke
    ThemeLabel.TextColor3 = t.Text
    LangLabel.TextColor3 = t.Text
    
    Title.Text = l.title
    ThemeLabel.Text = l.theme
    LangLabel.Text = l.lang
    ThemeBtn.Text = currentTheme == "Cute" and "🌸 Cute" or currentTheme
    LangBtn.Text = currentLang
    
    local function styleBtn(b, txt)
        b.BackgroundColor3 = t.BtnBg
        b.BackgroundTransparency = t.BtnTrans
        b.TextColor3 = t.Text
        b.Text = txt
        if b:FindFirstChild("BStroke") then b.BStroke.Color = t.Stroke end
    end
    
    styleBtn(RecordBtn, _G.IsMacroRecording and l.stop or l.record)
    styleBtn(PlayBtn, _G.IsMacroPlaying and l.playing or l.play)
    styleBtn(ClearBtn, l.clear)
    styleBtn(ThemeBtn, ThemeBtn.Text)
    styleBtn(LangBtn, LangBtn.Text)
end

ThemeBtn.MouseButton1Click:Connect(function()
    currentTheme = currentTheme == "Cute" and "Dark" or (currentTheme == "Dark" and "White" or "Cute")
    updateUI()
end)

LangBtn.MouseButton1Click:Connect(function()
    currentLang = currentLang == "RU" and "EN" or (currentLang == "EN" and "AR" or (currentLang == "AR" and "ZH" or "RU"))
    updateUI()
end)

-- ТОЧНАЯ ЛОГИКА ОТНОСИТЕЛЬНОГО МАКРОСА
local macroData = {}
_G.IsMacroRecording = false
_G.IsMacroPlaying = false
local startCFrame = nil
local lastRecordTime = 0
local activeTracks = {}

local function stopAnims()
    for _, track in pairs(activeTracks) do if track then track:Stop() end end
    activeTracks = {}
end

local function recordFrame()
    if not _G.IsMacroRecording then return end
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("HumanoidRootPart") and char:FindFirstChild("Humanoid") then
        local currentTime = os.clock()
        local deltaTime = currentTime - lastRecordTime
        lastRecordTime = currentTime
        
        local anims = {}
        local animator = char.Humanoid:FindFirstChildOfClass("Animator")
        if animator then
            for _, track in pairs(animator:GetPlayingAnimationTracks()) do
                table.insert(anims, {Id = track.Animation.AnimationId, TimePos = track.TimePosition})
            end
        end
        
        table.insert(macroData, {
            RelativeCF = startCFrame:ToObjectSpace(char.HumanoidRootPart.CFrame),
            Anims = anims,
            Delay = deltaTime
        })
    end
end

RecordBtn.MouseButton1Click:Connect(function()
    if _G.IsMacroPlaying then return end
    _G.IsMacroRecording = not _G.IsMacroRecording
    
    if _G.IsMacroRecording then
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            macroData = {}
            startCFrame = char.HumanoidRootPart.CFrame
            lastRecordTime = os.clock()
            if _G.MacroHeartbeat then _G.MacroHeartbeat:Disconnect() end
            _G.MacroHeartbeat = RunService.Heartbeat:Connect(recordFrame)
        end
    else
        if _G.MacroHeartbeat then _G.MacroHeartbeat:Disconnect() end
    end
    updateUI()
end)

PlayBtn.MouseButton1Click:Connect(function()
    if _G.IsMacroRecording or #macroData == 0 or _G.IsMacroPlaying then return end
    _G.IsMacroPlaying = true
    updateUI()
    
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("HumanoidRootPart") and char:FindFirstChild("Humanoid") then
        local hrp = char.HumanoidRootPart
        local animator = char.Humanoid:FindFirstChildOfClass("Animator")
        local currentStartCFrame = hrp.CFrame
        
        hrp.Anchored = true
        stopAnims()
        
        task.spawn(function()
            -- Проход ОДИН РАЗ (без бесконечного цикла) со скоростью как при записи
            for i = 1, #macroData do
                if not _G.IsMacroPlaying then break end
                local data = macroData[i]
                
                hrp.CFrame = currentStartCFrame:ToWorldSpace(data.RelativeCF)
                
                if animator then
                    for _, animInfo in pairs(data.Anims) do
                        local playing = false
                        for _, track in pairs(animator:GetPlayingAnimationTracks()) do
                            if track.Animation.AnimationId == animInfo.Id then playing = true break end
                        end
                        if not playing then
                            local anim = Instance.new("Animation")
                            anim.AnimationId = animInfo.Id
                            local track = animator:LoadAnimation(anim)
                            track:Play()
                            track.TimePosition = animInfo.TimePos
                            table.insert(activeTracks, track)
                        end
                    end
                end
                task.wait(data.Delay)
            end
            hrp.Anchored = false
            stopAnims()
            _G.IsMacroPlaying = false
            updateUI()
        end)
    end
end)

ClearBtn.MouseButton1Click:Connect(function()
    if _G.IsMacroRecording or _G.IsMacroPlaying then return end
    macroData = {}
    stopAnims()
end)

-- Инициализация меню при запуске
updateUI()
