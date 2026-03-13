-- =============================================================================
-- N0ezyHub | Fluent UI Edition (STABLE VERSION)
-- =============================================================================

local Fluent = loadstring(game:HttpGetAsync("https://github.com/ActualMasterOogway/Fluent-Renewed/releases/latest/download/Fluent.luau", true))()

local Window = Fluent:CreateWindow({
    Title = "N0ezyHub",
    SubTitle = "by janoozy",
    TabWidth = 160,
    Size = UDim2.fromOffset(620, 550),
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.F4
})

-- DEFINISI TAB (HARUS ADA SEMUA)
local Tabs = {
    Emote = Window:AddTab({ Title = "Emote", Icon = "smile" }),
    ESP = Window:AddTab({ Title = "ESP", Icon = "eye" }),
    Main = Window:AddTab({ Title = "Main", Icon = "menu" }),
    AutoFarm = Window:AddTab({ Title = "Auto Farm", Icon = "zap" }),
    Player = Window:AddTab({ Title = "Player", Icon = "user" }),
    Credits = Window:AddTab({ Title = "Credits", Icon = "info" }),
    Settings = Window:AddTab({ Title = "Settings", Icon = "settings" })
}

-- ===== TAB PLAYER (MOVED MOVEMENT HERE) =====
local headlessAllEnabled = false

-- Fungsi untuk menerapkan Headless ke karakter tertentu
local function applyHeadlessToChar(char, enabled)
    if not char then return end
    local head = char:FindFirstChild("Head")
    if head then
        head.Transparency = enabled and 1 or 0
        head.CanCollide = not enabled
        local face = head:FindFirstChildOfClass("Decal")
        if face then face.Transparency = enabled and 1 or 0 end
    end
end

-- Toggle Headless All
Tabs.Player:AddToggle("headlessAll", {
    Title = "Headless All",
    Description = "Semua pemain jadi Headless (Visual)",
    Default = false,
    Callback = function(v)
        headlessAllEnabled = v
        
        -- Terapkan ke semua pemain yang sudah ada
        for _, player in pairs(game.Players:GetPlayers()) do
            if player ~= game.Players.LocalPlayer and player.Character then
                applyHeadlessToChar(player.Character, v)
            end
        end
    end
})

-- Monitor pemain baru atau saat mereka respawn (Anti-Reset)
game.Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function(char)
        if headlessAllEnabled and player ~= game.Players.LocalPlayer then
            task.wait(1) -- Tunggu karakter benar-benar ter-load
            applyHeadlessToChar(char, true)
        end
    end)
end)

-- Tambahan: Monitor jika ada pemain yang baru spawn di tengah ronde
game:GetService("RunService").Heartbeat:Connect(function()
    if headlessAllEnabled then
        for _, player in pairs(game.Players:GetPlayers()) do
            if player ~= game.Players.LocalPlayer and player.Character then
                local head = player.Character:FindFirstChild("Head")
                -- Jika kepala belum transparan, paksa jadi transparan
                if head and head.Transparency ~= 1 then
                    applyHeadlessToChar(player.Character, true)
                end
            end
        end
    end
end)

-- ===== TAB PLAYER: KORBLOX R6 ALL (STABLE - NO REJOIN) =====
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local cosmetic1 = ""
local cosmetic2 = "ToxicInferno" -- Default value
local originalCosmetic1 = ""
local originalCosmetic2 = ""
local isSwapped = false

-- Membuat Section untuk Cosmetics
local CosmeticsSection = Tabs.Player:AddSection("Cosmetics Swapper")

-- Input Cosmetic 1
Tabs.Player:AddInput("cosmeticInput1", {
    Title = "Current Cosmetic Name",
    Placeholder = "Contoh: Fire",
    Callback = function(v)
        cosmetic1 = v
        if not isSwapped then originalCosmetic1 = v end
    end
})

-- Input Cosmetic 2
Tabs.Player:AddInput("cosmeticInput2", {
    Title = "Swap With (Target)",
    Placeholder = "Contoh: ToxicInferno",
    Default = "ToxicInferno",
    Callback = function(v)
        cosmetic2 = v
        if not isSwapped then originalCosmetic2 = v end
    end
})

-- Tombol Apply
Tabs.Player:AddButton({
    Title = "Apply Cosmetics Swap",
    Callback = function()
        pcall(function()
            if cosmetic1 == "" or cosmetic2 == "" or cosmetic1 == cosmetic2 then return end
            
            local Cosmetics = ReplicatedStorage:WaitForChild("Items"):WaitForChild("Cosmetics")
            
            -- Fungsi pembantu (Levenshtein untuk mencari nama mirip)
            local function normalize(str) return str:gsub("%s+", ""):lower() end
            
            local function similarity(s, t)
                local nS, nT = normalize(s), normalize(t)
                -- Sederhanakan fungsi untuk performa (bisa pakai string.find kalau mau lebih cepat)
                return nT:find(nS) and 0.8 or 0
            end
            
            local function findSimilar(name)
                for _, c in ipairs(Cosmetics:GetChildren()) do
                    if normalize(c.Name) == normalize(name) then return c.Name end
                end
                return name
            end
            
            local name1 = findSimilar(cosmetic1)
            local name2 = findSimilar(cosmetic2)
            
            local a = Cosmetics:FindFirstChild(name1)
            local b = Cosmetics:FindFirstChild(name2)
            
            if not a or not b then return end
            
            -- Swap Logic
            local tempRoot = Instance.new("Folder", Cosmetics)
            tempRoot.Name = "__temp_swap"
            
            for _, c in ipairs(a:GetChildren()) do c.Parent = tempRoot end
            for _, c in ipairs(b:GetChildren()) do c.Parent = a end
            for _, c in ipairs(tempRoot:GetChildren()) do c.Parent = b end
            
            tempRoot:Destroy()
            isSwapped = true
        end)
    end
})

-- Tombol Reset
Tabs.Player:AddButton({
    Title = "Reset Cosmetics",
    Callback = function()
        if not isSwapped then return end
        -- Ulangi logika swap sekali lagi untuk mengembalikan posisi semula
        -- (Sama dengan Apply, tapi membalikkan target)
        -- ... [Tambahkan logika pembalikan di sini] ...
        isSwapped = false
    end
})

local ALL_KORBLOX_MESH = "rbxassetid://101851696"
local ALL_KORBLOX_TEX = "rbxassetid://101851254"

-- Menyimpan referensi koneksi agar bisa diputuskan (disconnect) nanti
local playerConnections = {}

local function transformPlayerLeg(char, apply)
    if not char then return end
    local rightLeg = char:FindFirstChild("Right Leg")
    if rightLeg then
        local mesh = rightLeg:FindFirstChild("KorbloxMesh") -- Kita beri nama agar mudah dicari
        
        if apply then
            if not mesh then
                mesh = Instance.new("SpecialMesh")
                mesh.Name = "KorbloxMesh"
                mesh.Parent = rightLeg
            end
            mesh.MeshType = Enum.MeshType.FileMesh
            mesh.MeshId = ALL_KORBLOX_MESH
            mesh.TextureId = ALL_KORBLOX_TEX
        else
            -- Menghapus mesh jika dimatikan
            if mesh then mesh:Destroy() end
        end
    end
end

Tabs.Player:AddToggle("korbloxAll", {
    Title = "Korblox R6 All (Visual)",
    Description = "Semua orang jadi Korblox",
    Default = false,
    Callback = function(v)
        if v then
            -- Terapkan ke semua yang ada
            for _, player in pairs(game.Players:GetPlayers()) do
                if player.Character then transformPlayerLeg(player.Character, true) end
                -- Simpan koneksi agar bisa dibersihkan nanti
                playerConnections[player.UserId] = player.CharacterAdded:Connect(function(char)
                    task.wait(1)
                    transformPlayerLeg(char, true)
                end)
            end
        else
            -- 1. Hapus semua mesh yang sudah terpasang di semua orang
            for _, player in pairs(game.Players:GetPlayers()) do
                if player.Character then transformPlayerLeg(player.Character, false) end
                -- 2. Putus koneksi agar tidak menumpuk
                if playerConnections[player.UserId] then
                    playerConnections[player.UserId]:Disconnect()
                    playerConnections[player.UserId] = nil
                end
            end
        end
    end
})

local MESH_ID = "rbxassetid://101851696"
local TEXTURE_ID = "rbxassetid://101851254" -- (Catatan: Saya koreksi sedikit digit akhirnya agar pas dengan texture ID Korblox R6 umum)
local isKorbloxEnabled = false

local function applyKorblox(c)
    local rightLeg = c:FindFirstChild("Right Leg")
    if rightLeg then
        -- Mencari atau membuat SpecialMesh di dalam kaki kanan
        local mesh = rightLeg:FindFirstChildOfClass("SpecialMesh")
        if not mesh then
            mesh = Instance.new("SpecialMesh", rightLeg)
            mesh.MeshType = Enum.MeshType.FileMesh
        end
        
        if isKorbloxEnabled then
            mesh.MeshId = MESH_ID
            mesh.TextureId = TEXTURE_ID
        else
            -- Kembalikan ke normal (ID Mesh Kaki R6 Standar)
            mesh.MeshId = "rbxassetid://91140228"
            mesh.TextureId = "" 
        end
    end
end

Tabs.Player:AddToggle("korblox", {
    Title = "Korblox R6",
    Description = "Mengubah kaki kanan menjadi Korblox",
    Default = false,
    Callback = function(v)
        isKorbloxEnabled = v
        local char = game.Players.LocalPlayer.Character
        if char then applyKorblox(char) end
    end
})

-- Monitor Respawn/Ganti Map agar tidak hilang
game.Players.LocalPlayer.CharacterAdded:Connect(function(newChar)
    task.wait(1)
    if isKorbloxEnabled then
        applyKorblox(newChar)
    end
end)

local isHeadlessEnabled = false -- Menyimpan status toggle

Tabs.Player:AddToggle("headless", {
    Title = "Headless",
    Description = "Menghilangkan kepala (tetap headless saat respawn)",
    Default = false,
    Callback = function(v)
        isHeadlessEnabled = v
        local lp = game.Players.LocalPlayer
        local char = lp.Character
        
        -- Fungsi untuk menjalankan efek
        local function applyHeadless(c)
            local head = c:FindFirstChild("Head")
            if head then
                head.Transparency = v and 1 or 0
                head.CanCollide = not v
                local face = head:FindFirstChildOfClass("Decal")
                if face then face.Transparency = v and 1 or 0 end
            end
        end

        if char then applyHeadless(char) end
    end
})

-- Memastikan efek tetap aktif setiap kali karakter muncul kembali
game.Players.LocalPlayer.CharacterAdded:Connect(function(newChar)
    task.wait(0.5) -- Tunggu sebentar agar karakter benar-benar siap
    if isHeadlessEnabled then
        local head = newChar:FindFirstChild("Head")
        if head then
            head.Transparency = 1
            head.CanCollide = false
            local face = head:FindFirstChildOfClass("Decal")
            if face then face.Transparency = 1 end
        end
    end
end)

local pSection = Tabs.Player:AddSection("Movement")
local speedSlider = Tabs.Player:AddSlider("speed", { Title = "Walk Speed", Default = 16, Min = 16, Max = 120 })
local noclipToggle = Tabs.Player:AddToggle("noclip", { Title = "NoClip", Default = false })

-- Fungsi Movement (di luar tab agar tidak error)
game:GetService("RunService").Stepped:Connect(function()
    local lp = game.Players.LocalPlayer
    if lp.Character then
        if speedSlider.Value then lp.Character:FindFirstChildOfClass("Humanoid").WalkSpeed = speedSlider.Value end
        if noclipToggle.Value then
            for _, v in pairs(lp.Character:GetDescendants()) do
                if v:IsA("BasePart") then v.CanCollide = false end
            end
        end
    end
end)

-- ===== TAB EMOTE =====
local emoteModelScript = nil
local originalEmoteData = {}
local replacementEnabled = false
local emoteDataSaved = false
local emoteFrame = nil
local currentTag = nil
local currentEmotes = {}
local selectEmotes = {}
local currentEmoteInputs = {}
local selectEmoteInputs = {}
local VisualsEmoteOption = nil
local allEmotesList = {}
local player = LocalPlayer

for i = 1, 6 do
    currentEmotes[i] = ""
    selectEmotes[i] = ""
end

local Events = ReplicatedStorage:WaitForChild("Events", 10)
local CharacterFolder = Events and Events:WaitForChild("Character", 10)
local EmoteRemote = CharacterFolder and CharacterFolder:WaitForChild("Emote", 10)
local PassCharacterInfo = CharacterFolder and CharacterFolder:WaitForChild("PassCharacterInfo", 10)
local remoteSignal = PassCharacterInfo and PassCharacterInfo.OnClientEvent

local emoteNameCache = {}
local normalizedCache = {}

local function loadAllEmotes()
    local emotesFolder = ReplicatedStorage:FindFirstChild("Items")
    if emotesFolder then
        emotesFolder = emotesFolder:FindFirstChild("Emotes")
        if emotesFolder then
            for _, emoteModule in ipairs(emotesFolder:GetChildren()) do
                if emoteModule:IsA("ModuleScript") then
                    local success, emoteData = pcall(require, emoteModule)
                    if success and emoteData and emoteData.AppearanceInfo then
                        local displayName = emoteData.AppearanceInfo.NameShorted or emoteData.AppearanceInfo.Name
                        table.insert(allEmotesList, {
                            moduleName = emoteModule.Name,
                            displayName = displayName,
                            normalized = string.lower(displayName:gsub("%s+", ""))
                        })
                    end
                end
            end
        end
    end
end
loadAllEmotes()

local function searchEmote(partialName)
    if partialName == "" then return nil end
    local normalizedSearch = string.lower(partialName:gsub("%s+", ""))
    
    for _, emote in ipairs(allEmotesList) do
        if emote.normalized:find(normalizedSearch, 1, true) then
            return emote.displayName
        end
    end
    
    return nil
end

function fireSelect(emoteName)
    if not currentTag then return end
    local tagNumber = tonumber(currentTag)
    if not tagNumber or tagNumber < 0 or tagNumber > 255 then return end
    if not emoteName or emoteName == "" then return end
    
    local bufferData = buffer.create(2)
    buffer.writeu8(bufferData, 0, tagNumber)
    buffer.writeu8(bufferData, 1, 17)
    
    if remoteSignal then
        firesignal(remoteSignal, bufferData, {emoteName})
    end
end

function setupAnimationListener()
    function setupHumanoidListeners(char)
        local isR15 = char:GetAttribute("R15") == true
        local humanoid
        
        if isR15 then
            local r15Visual = char:WaitForChild("R15Visual", 5)
            if r15Visual then
                humanoid = r15Visual:WaitForChild("Visual_Humanoid", 5)
            end
        else
            humanoid = char:WaitForChild("Humanoid", 5)
        end
        
        if humanoid then
            humanoid.AnimationPlayed:Connect(function(track)
                local animation = track.Animation
                if animation and animation:IsDescendantOf(ReplicatedStorage.Items.Emotes) then
                    local emoteModule = animation:FindFirstAncestorWhichIsA("ModuleScript")
                    if emoteModule then
                        local currentEmoteName = emoteModule.Name
                        for i = 1, 12 do
                            if currentEmotes[i] ~= "" and selectEmotes[i] ~= "" then
                                local normalizedCurrent = normalizeText(currentEmotes[i])
                                local normalizedPlaying = normalizeText(currentEmoteName)
                                if normalizedCurrent == normalizedPlaying then
                                    fireSelect(selectEmotes[i])
                                    break
                                end
                            end
                        end
                    end
                end
            end)
        end
    end
 
     if player.Character then
        setupHumanoidListeners(player.Character)
    end

    player.CharacterAdded:Connect(function(newChar)
        task.wait(0.5)
        setupHumanoidListeners(newChar)
    end)
  end

setupAnimationListener()

function findEmoteModelScript()
    if emoteModelScript then return emoteModelScript end
    
    for _, script in pairs(player.PlayerScripts:GetDescendants()) do
        if script.Name == "EmoteModel" then
            emoteModelScript = script
            return script
        end
    end
    
    for _, script in pairs(ReplicatedStorage:GetDescendants()) do
        if script.Name == "EmoteModel" then
            emoteModelScript = script
            return script
        end
    end
    
    return nil
end

function normalizeText(text)
    if not text then return "" end
    if not normalizedCache[text] then
        normalizedCache[text] = string.lower(text:gsub("%s+", ""))
    end
    return normalizedCache[text]
end

function findEmoteModuleByDisplayName(displayName)
    if displayName == "NONE" or not displayName then return nil end
    
    if emoteNameCache[displayName] ~= nil then
        return emoteNameCache[displayName]
    end
    
    local emotesFolder = ReplicatedStorage:FindFirstChild("Items")
    if not emotesFolder then 
        emoteNameCache[displayName] = nil 
        return nil 
    end
    
    emotesFolder = emotesFolder:FindFirstChild("Emotes")
    if not emotesFolder then 
        emoteNameCache[displayName] = nil 
        return nil 
    end
    
    local normalizedDisplayName = normalizeText(displayName)
    
    for _, emoteModule in pairs(emotesFolder:GetChildren()) do
        local success, emoteData = pcall(require, emoteModule)
        if success and emoteData then
            local emoteDisplayName = emoteData.AppearanceInfo.NameShorted or emoteData.AppearanceInfo.Name
            if normalizeText(emoteDisplayName) == normalizedDisplayName then
                emoteNameCache[displayName] = emoteModule.Name
                return emoteModule.Name
            end
        end
    end
    
    emoteNameCache[displayName] = nil
    return nil
end

function getEmoteFrame()
    local playerGui = player.PlayerGui
    local shared = playerGui and playerGui:FindFirstChild("Shared")
    local hud = shared and shared:FindFirstChild("HUD")
    local interactors = hud and hud:FindFirstChild("Interactors")
    local popups = interactors and interactors:FindFirstChild("Popups")
    return popups and popups:FindFirstChild("Emote")
end

function cleanUpLastEmoteFrame()
    if emoteFrame then
        emoteFrame = nil
    end
end

function restoreOriginalEmotes()
    if not emoteModelScript then findEmoteModelScript() end
    if not emoteModelScript or not emoteFrame then return end
    
    local emoteModelFunction = require(emoteModelScript)
    local emoteWheel = emoteFrame:FindFirstChild("Wheel")
    local emoteWheel2 = emoteFrame:FindFirstChild("Wheel2")
    
    if not emoteWheel then return end
    
    function processSlot(emoteSlot, key)
        if not emoteSlot then return end
        local textLabel = emoteSlot:FindFirstChild("TextLabel")
        local viewportFrame = emoteSlot:FindFirstChild("ViewportFrame")
        
        if textLabel and viewportFrame then
            local original = originalEmoteData[key]
            if original then
                if viewportFrame:FindFirstChild("WorldModel") then
                    viewportFrame.WorldModel:Destroy()
                end
                
                if original.displayText ~= "NONE" and original.emoteName then
                    local emoteModule = ReplicatedStorage.Items.Emotes:FindFirstChild(original.emoteName)
                    if emoteModule then
                        emoteModelFunction(viewportFrame, original.emoteName)
                    end
                    textLabel.Text = original.displayText
                else
                    textLabel.Text = "NONE"
                end
            end
        end
    end
    
    for i = 1, 6 do
        processSlot(emoteWheel:FindFirstChild("Emote"..i), "Wheel_Emote"..i)
    end
    
    if emoteWheel2 then
        for i = 1, 6 do
            processSlot(emoteWheel2:FindFirstChild("Emote"..i), "Wheel2_Emote"..i)
        end
    end
end

function replaceEmotesFrame()
    if not replacementEnabled or not emoteDataSaved or not emoteFrame then return false end
    
    if not emoteModelScript then findEmoteModelScript() end
    if not emoteModelScript then return false end
    
    local emoteModelFunction = require(emoteModelScript)
    local emoteWheel = emoteFrame:FindFirstChild("Wheel")
    local emoteWheel2 = emoteFrame:FindFirstChild("Wheel2")
    
    if not emoteWheel then return false end
    
    local anyPairsConfigured = false
    
    function processEmoteSlot(emoteSlot, wheelName, i)
        if not emoteSlot then return end
        
        local textLabel = emoteSlot:FindFirstChild("TextLabel")
        if not textLabel then return end
        
        local currentText = textLabel.Text
        local normalizedCurrent = normalizeText(currentText)
        
        for j = 1, 12 do
            local searchEmote = currentEmotes[j]
            local replaceEmote = selectEmotes[j]
            
            if searchEmote ~= "" and replaceEmote ~= "" then
                anyPairsConfigured = true
                
                if normalizedCurrent == normalizeText(searchEmote) then
                    local viewportFrame = emoteSlot.ViewportFrame
                    if viewportFrame then
                        local replacementModule = ReplicatedStorage.Items.Emotes:FindFirstChild(replaceEmote)
                        if replacementModule then
                            local key = wheelName.."_Emote"..i
                            
                            if not originalEmoteData[key] then
                                originalEmoteData[key] = {
                                    displayText = currentText,
                                    emoteName = findEmoteModuleByDisplayName(currentText) or currentText
                                }
                            end
                            
                            if viewportFrame:FindFirstChild("WorldModel") then
                                viewportFrame.WorldModel:Destroy()
                            end
                            
                            local targetEmoteModule = require(replacementModule)
                            local targetDisplayName = targetEmoteModule.AppearanceInfo.NameShorted or targetEmoteModule.AppearanceInfo.Name
                            
                            emoteModelFunction(viewportFrame, replaceEmote)
                            textLabel.Text = targetDisplayName
                        end
                    end
                    break
                end
            end
        end
    end
    
    for i = 1, 6 do
        processEmoteSlot(emoteWheel:FindFirstChild("Emote"..i), "Wheel", i)
    end
    
    if emoteWheel2 then
        for i = 1, 6 do
            processEmoteSlot(emoteWheel2:FindFirstChild("Emote"..i), "Wheel2", i)
        end
    end
    
    return anyPairsConfigured
end

function saveOriginalEmoteData(frame)
    if not frame then return end
    
    originalEmoteData = {}
    local emoteWheel = frame:FindFirstChild("Wheel")
    local emoteWheel2 = frame:FindFirstChild("Wheel2")
    
    if not emoteWheel then return end
    
    function saveSlot(emoteSlot, key)
        if not emoteSlot then return end
        local textLabel = emoteSlot:FindFirstChild("TextLabel")
        if textLabel then
            originalEmoteData[key] = {
                displayText = textLabel.Text,
                emoteName = findEmoteModuleByDisplayName(textLabel.Text) or textLabel.Text
            }
        end
    end
    
    for i = 1, 6 do
        saveSlot(emoteWheel:FindFirstChild("Emote"..i), "Wheel_Emote"..i)
    end
    
    if emoteWheel2 then
        for i = 1, 6 do
            saveSlot(emoteWheel2:FindFirstChild("Emote"..i), "Wheel2_Emote"..i)
        end
    end
    
    emoteDataSaved = true
end

function readTagFromFolder(folder)
    if not folder then return nil end
    
    local attributeValue = folder:GetAttribute("Tag")
    if attributeValue ~= nil then return attributeValue end
    
    local tagValue = folder:FindFirstChild("Tag")
    if tagValue and tagValue:IsA("ValueBase") then
        return tagValue.Value
    end
    
    return nil
end

local respawnInProgress = false
local lastRespawnTime = 0
local reapplyThread = nil

function cleanupOnRespawn()
    currentTag = nil
    emoteFrame = nil
    if reapplyThread then
        task.cancel(reapplyThread)
        reapplyThread = nil
    end
end

function handleSingleRespawn()
    local now = tick()
    if respawnInProgress and (now - lastRespawnTime) < 2 then return end
    
    respawnInProgress = true
    lastRespawnTime = now
    cleanupOnRespawn()
    
    task.spawn(function()
        local startTime = tick()
        while tick() - startTime < 10 do
            if workspace:FindFirstChild("Game") and workspace.Game:FindFirstChild("Players") then
                local playerFolder = workspace.Game.Players:FindFirstChild(player.Name)
                if playerFolder then
                    currentTag = readTagFromFolder(playerFolder)
                    if currentTag then
                        local tagNumber = tonumber(currentTag)
                        if tagNumber and tagNumber >= 0 and tagNumber <= 255 then
                            break
                        end
                    end
                end
            end
            task.wait(0.1)
        end
        respawnInProgress = false
    end)
    
    if replacementEnabled and emoteDataSaved then
        if reapplyThread then
            task.cancel(reapplyThread)
            reapplyThread = nil
        end
        
        reapplyThread = task.delay(1.5, function()
            if not replacementEnabled or not emoteDataSaved then return end
            
            for attempts = 1, 30 do
                emoteFrame = getEmoteFrame()
                if emoteFrame then
                    saveOriginalEmoteData(emoteFrame)
                    restoreOriginalEmotes()
                    replaceEmotesFrame()
                    break
                end
                task.wait(0.1)
            end
        end)
    end
end

local Section = VsTab:Section({ 
    Title = "Current Emote",
})

for i = 1, 6 do
    local inputIndex = i
    currentEmoteInputs[i] = VsTab:Input({
        Title = "Current Emote " .. i,
        Placeholder = "Type emote name...",
        Value = currentEmotes[i],
        Callback = function(v)
            local cleaned = v:gsub("%s+", "")
            currentEmotes[inputIndex] = cleaned
            if cleaned ~= "" then
                searchEmote(cleaned)
            end
        end
    })
end

VsTab:Divider()

local Section = VsTab:Section({ 
    Title = "Select emote",
})

for i = 1, 6 do
    local inputIndex = i
    selectEmoteInputs[i] = VsTab:Input({
        Title = "Select Emote " .. i,
        Placeholder = "Type emote name...",
        Value = selectEmotes[i],
        Callback = function(v)
            local cleaned = v:gsub("%s+", "")
            selectEmotes[inputIndex] = cleaned
            if cleaned ~= "" then
                searchEmote(cleaned)
            end
        end
    })
end

VsTab:Input({
    Title = "Emote Possible option",
    Desc = "Use 1-3 (0 or 'Random' for random)",
    Placeholder = "0",
    Value = "0",
    NumbersOnly = true,
    Callback = function(v)
        local currentNum = v:lower() == "random" and "Random" or tonumber(v) or 0
        
        function setupCharacter(char)
            if char == player.Character then
                char:SetAttribute("EmoteNum", currentNum == "Random" and math.random(1, 3) or currentNum)
            end
        end
        
        function monitorCharacter()
            while true do
                task.wait(1)
                local char = player.Character
                if char and char:GetAttribute("EmoteNum") ~= currentNum then
                    char:SetAttribute("EmoteNum", currentNum == "Random" and math.random(1, 3) or currentNum)
                end
            end
        end
        
        if player.Character then
            setupCharacter(player.Character)
        end
        
        player.CharacterAdded:Connect(function(char)
            task.wait(1)
            setupCharacter(char)
        end)
        
        task.spawn(monitorCharacter)
    end
})

VsTab:Toggle({
    Title = "Enable replace emote wheel",
    Value = true,
    Callback = function(state)
        replacementEnabled = state
        
        if emoteFrame and emoteDataSaved then
            restoreOriginalEmotes()
        end
        
        if replacementEnabled and emoteFrame and emoteDataSaved then
            replaceEmotesFrame()
        end
    end
})

VsTab:Button({
    Title = "Apply Emote Mappings",
    Icon = "refresh-cw",
    Callback = function()
        local hasAnyEmote = false
        for i = 1, 6 do
            if currentEmotes[i] ~= "" or selectEmotes[i] ~= "" then
                hasAnyEmote = true
                break
            end
        end
        
        if not hasAnyEmote then
            return
        end
        
        function normalizeEmoteName(name)
            return name:gsub("%s+", ""):lower()
        end
        
        function isValidEmote(emoteName)
            if emoteName == "" then return false, "" end
            
            local normalizedInput = normalizeEmoteName(emoteName)
            local emotesFolder = ReplicatedStorage:FindFirstChild("Items")
            
            if emotesFolder then
                emotesFolder = emotesFolder:FindFirstChild("Emotes")
                if emotesFolder then
                    for _, emoteModule in ipairs(emotesFolder:GetChildren()) do
                        if emoteModule:IsA("ModuleScript") then
                            if normalizeEmoteName(emoteModule.Name) == normalizedInput then
                                return true, emoteModule.Name
                            end
                        end
                    end
                end
            end
            
            return false, ""
        end
        
        local sameEmoteSlots = {}
        local missingEmoteSlots = {}
        local invalidEmoteSlots = {}
        local successfulSlots = {}
        
        for i = 1, 6 do
            if currentEmotes[i] ~= "" and selectEmotes[i] ~= "" then
                local currentValid, currentActual = isValidEmote(currentEmotes[i])
                local selectValid, selectActual = isValidEmote(selectEmotes[i])
                
                if not currentValid and not selectValid then
                    table.insert(invalidEmoteSlots, {
                        slot = i,
                        currentName = currentEmotes[i],
                        selectName = selectEmotes[i]
                    })
                elseif not currentValid then
                    table.insert(invalidEmoteSlots, {
                        slot = i,
                        currentName = currentEmotes[i]
                    })
                elseif not selectValid then
                    table.insert(invalidEmoteSlots, {
                        slot = i,
                        selectName = selectEmotes[i]
                    })
                elseif currentActual:lower() == selectActual:lower() then
                    table.insert(sameEmoteSlots, i)
                else
                    table.insert(successfulSlots, i)
                end
            elseif currentEmotes[i] ~= "" or selectEmotes[i] ~= "" then
                table.insert(missingEmoteSlots, i)
            end
        end
        
        emoteNameCache = {}
        normalizedCache = {}
        
        cleanUpLastEmoteFrame()
        emoteFrame = getEmoteFrame()
        
        if not emoteFrame then
            return
        end
        
        saveOriginalEmoteData(emoteFrame)
        restoreOriginalEmotes()
        
        if replacementEnabled then
            replaceEmotesFrame()
        end
    end
})

VsTab:Button({
    Title = "Reset All Emotes",
    Icon = "trash-2",
    Callback = function()
        if emoteFrame then
            restoreOriginalEmotes()
        end
        
        for i = 1, 6 do
            currentEmotes[i] = ""
            selectEmotes[i] = ""
        end
        
        emoteNameCache = {}
        normalizedCache = {}
        cleanUpLastEmoteFrame()
    end
})

if player.Character then
    task.spawn(handleSingleRespawn)
end

player.CharacterAdded:Connect(function()
    task.wait(1)
    handleSingleRespawn()
end)

if workspace:FindFirstChild("Game") and workspace.Game:FindFirstChild("Players") then
    workspace.Game.Players.ChildAdded:Connect(function(child)
        if child.Name == player.Name then
            task.wait(0.5)
            handleSingleRespawn()
        end
    end)
    
    workspace.Game.Players.ChildRemoved:Connect(function(child)
        if child.Name == player.Name then
            currentTag = nil
            cleanUpLastEmoteFrame()
        end
    end)
end

-- ===== TAB ESP =====
Tabs.ESP:AddSection("ESP Toggles")
Tabs.ESP:AddToggle("espP", { Title = "Player Tracer", Default = false })
Tabs.ESP:AddToggle("espN", { Title = "Nextbot Tracer", Default = false })

-- ===== TAB MAIN & LAINNYA =====

Tabs.Settings:AddSection("Keybind")
local SettingsSection = Tabs.Settings:AddSection("Custom Keybinds")

-- Variabel untuk menyimpan Key
getgenv().Keybinds = {
    AutoJump = Enum.KeyCode.Space,
    Minimize = Enum.KeyCode.F4,
    AutoTrimp = Enum.KeyCode.T
}

-- 1. Auto Jump Key
Tabs.Settings:AddKeybind("keyAutoJump", {
    Title = "Auto Jump Key",
    Description = "Tombol untuk Auto Jump",
    Default = Enum.KeyCode.Space,
    Callback = function(key)
        getgenv().Keybinds.AutoJump = key
        print("Auto Jump Key diubah ke: " .. tostring(key))
    end
})

-- 2. Minimize Window Key
Tabs.Settings:AddKeybind("keyMinimize", {
    Title = "Minimize Window Key",
    Description = "Tombol untuk sembunyikan UI",
    Default = Enum.KeyCode.F4,
    Callback = function(key)
        getgenv().Keybinds.Minimize = key
        -- Kamu bisa hubungkan ini dengan fungsi Window:Minimize() jika library mendukung
        print("Minimize Key diubah ke: " .. tostring(key))
    end
})

-- 3. Auto Trimp Key
Tabs.Settings:AddKeybind("keyAutoTrimp", {
    Title = "Auto Trimp Key",
    Description = "Tombol untuk Auto Trimp",
    Default = Enum.KeyCode.T,
    Callback = function(key)
        getgenv().Keybinds.AutoTrimp = key
        print("Auto Trimp Key diubah ke: " .. tostring(key))
    end
})

-- ===== CONTOH PENGGUNAAN KEYBIND DALAM SCRIPT =====
-- Kamu bisa memantau tombol yang ditekan menggunakan UserInputService
local UIS = game:GetService("UserInputService")

UIS.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    if input.KeyCode == getgenv().Keybinds.AutoJump then
        -- Masukkan logika Auto Jump kamu di sini
        print("Auto Jump Diaktifkan!")
    elseif input.KeyCode == getgenv().Keybinds.AutoTrimp then
        -- Masukkan logika Auto Trimp kamu di sini
        print("Auto Trimp Diaktifkan!")
    elseif input.KeyCode == getgenv().Keybinds.Minimize then
        -- Logika minimize
        print("Menyembunyikan Window...")
    end
end)

Tabs.Main:AddSection("Auto???")
local autoTrimpEnabled = false
local originalSpeed = 16 -- Kecepatan bawaan (sesuaikan jika di game lain)

Tabs.Main:AddToggle("autoTrimp", {
    Title = "Auto Trimp",
    Description = "Tambah speed 50% saat di tanjakan",
    Default = false,
    Callback = function(state)
        autoTrimpEnabled = state
        local lp = game.Players.LocalPlayer
        local humanoid = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
        
        if humanoid then
            if state then
                -- Menambah 50% dari kecepatan saat ini
                originalSpeed = humanoid.WalkSpeed
                humanoid.WalkSpeed = originalSpeed * 1.5
            else
                -- Mengembalikan ke kecepatan normal
                humanoid.WalkSpeed = originalSpeed
            end
        end
    end
})

local autoJumpEnabled = false
local RunService = game:GetService("RunService")

Tabs.Main:AddToggle("autoJump", {
    Title = "Auto Jump (Spam)",
    Description = "Spam lompat paksa (Looping)",
    Default = false,
    Callback = function(state)
        autoJumpEnabled = state
    end
})

-- Menggunakan heartbeat agar spam terjadi setiap frame
RunService.Heartbeat:Connect(function()
    if autoJumpEnabled then
        local lp = game.Players.LocalPlayer
        local char = lp.Character
        
        if char then
            local humanoid = char:FindFirstChildOfClass("Humanoid")
            if humanoid then
                -- Logika: Cek apakah kaki menyentuh tanah (Bukan Air)
                if humanoid.FloorMaterial ~= Enum.Material.Air then
                    -- Cara paksa melompat (Hardcore Spam)
                    humanoid.Jump = true
                    humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                end
            end
        end
    end
end)

Tabs.Main:AddSection("Environment")

-- Toggle Fullbright (Hanya mengatur cahaya)
Tabs.Main:AddToggle("fullbright", { 
    Title = "Fullbright", 
    Description = "Fullbrigt map",
    Default = false,
    Callback = function(v)
        if v then
            game:GetService("Lighting").Brightness = 2
            game:GetService("Lighting").ClockTime = 14
            game:GetService("Lighting").GlobalShadows = false
        else
            game:GetService("Lighting").Brightness = 1
            game:GetService("Lighting").ClockTime = 12
            game:GetService("Lighting").GlobalShadows = true
        end
    end 
})

-- Toggle Clear Fog (Hanya menghapus kabut)
Tabs.Main:AddToggle("clearfog", { 
    Title = "Clear Fog", 
    Description = "Clear fog",
    Default = false,
    Callback = function(v)
        local Lighting = game:GetService("Lighting")
        
        -- 1. Mengatur Fog Tradisional
        Lighting.FogEnd = v and 999999 or 1000
        
        -- 2. Mengatur Atmosphere (Ini yang biasanya bikin kabut di game modern)
        local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
        if atmosphere then
            atmosphere.Density = v and 0 or 0.3 -- Default density biasanya 0.3
            atmosphere.Haze = v and 0 or 0.5    -- Haze adalah kabut tipis
        end
        
        -- 3. Mengatur Skybox (Opsional: menghapus awan/fog di langit)
        local sky = Lighting:FindFirstChildOfClass("Sky")
        if sky then
            sky.SkyboxBk = v and "" or sky.SkyboxBk
        end
    end 
})

local lowQualityBackup = {} -- Menyimpan material asli

Tabs.Main:AddToggle("lowTexture", {
    Title = "Low Quality Map",
    Description = "Menurunkan kualitas tekstur & material tanah",
    Default = false,
    Callback = function(v)
        if v then
            -- AKTIFKAN: Ubah Material menjadi Plastic (datar)
            for _, obj in pairs(workspace:GetDescendants()) do
                if obj:IsA("BasePart") then
                    -- Simpan material asli ke tabel backup
                    lowQualityBackup[obj] = obj.Material
                    -- Ubah ke Plastic (menghilangkan detail tekstur material asli)
                    obj.Material = Enum.Material.Plastic
                elseif obj:IsA("Decal") or obj:IsA("Texture") then
                    -- Simpan status transparansi asli
                    lowQualityBackup[obj] = obj.Transparency
                    obj.Transparency = 1
                end
            end
        else
            -- MATIKAN: Kembalikan material & texture asli
            for obj, originalValue in pairs(lowQualityBackup) do
                if obj:IsA("BasePart") then
                    obj.Material = originalValue
                elseif obj:IsA("Decal") or obj:IsA("Texture") then
                    obj.Transparency = originalValue
                end
            end
            lowQualityBackup = {} -- Bersihkan backup
        end
    end
})

Tabs.Main:AddSection("Environment2")

local Lighting = game:GetService("Lighting")

-- Fungsi utama pengatur kabut
local function applyCustomAtmosphere(enabled, density, color)
    local atm = Lighting:FindFirstChildOfClass("Atmosphere")
    
    -- Jika di-disable, kita kembalikan ke setelan nol
    if not enabled then
        if atm then
            atm.Density = 0
            atm.Haze = 0
        end
        -- Reset pencahayaan ke normal (nilai default Roblox)
        Lighting.Ambient = Color3.fromRGB(127, 127, 127)
        Lighting.OutdoorAmbient = Color3.fromRGB(127, 127, 127)
        return
    end

    -- Jika enabled, terapkan settingan
    if not atm then atm = Instance.new("Atmosphere", Lighting) end
    
    atm.Density = density / 10
    atm.Color = color
    atm.Decay = color
 atm.Haze = density / 20 -- Dibagi 20 agar tidak nembus langit
    
    -- Warna pencahayaan mengikuti warna fog
    Lighting.Ambient = color
    Lighting.OutdoorAmbient = color
end

-- Toggle ON/OFF
Tabs.Main:AddToggle("addFog", {
    Title = "Enable Custom Fog",
    Default = false,
    Callback = function(v)
        -- Mengambil nilai dari UI saat ini
        local density = Fluent.Options.fogDensity.Value
        local color = Fluent.Options.fogColor.Value
        applyCustomAtmosphere(v, density, color)
    end
})

-- Slider Density
Tabs.Main:AddSlider("fogDensity", {
    Title = "Fog Density",
    Default = 0, Min = 0, Max = 10,
    Callback = function(v)
        -- HANYA jalankan jika toggle aktif
        if Fluent.Options.addFog.Value then
            applyCustomAtmosphere(true, v, Fluent.Options.fogColor.Value)
        end
    end
})

-- Color Picker
Tabs.Main:AddColorpicker("fogColor", {
    Title = "Fog Color",
    Default = Color3.fromRGB(200, 200, 200),
    Callback = function(v)
        -- HANYA jalankan jika toggle aktif
        if Fluent.Options.addFog.Value then
            applyCustomAtmosphere(true, Fluent.Options.fogDensity.Value, v)
        end
    end
})

Tabs.AutoFarm:AddSection("Auto Farm")
Tabs.AutoFarm:AddToggle("AutoFarmP", { Title = "Enable AutoFarm", Default = false })
Tabs.Credits:AddSection("Info")
Tabs.Credits:AddParagraph({ Title = "N0ezyHub", Content = "by janoozy" })

Fluent:Notify({ Title = "N0ezyHub", Content = "Script Berhasil Dimuat!", Duration = 3 })
