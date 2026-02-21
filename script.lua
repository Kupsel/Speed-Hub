local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "Speed Hub | by Kupsel",
   Icon = 0,
   LoadingTitle = "Speed Hub",
   LoadingSubtitle = "by Kupsel",
   Theme = "Default",
   DisableRayfieldPrompts = false,
   DisableBuildWarnings = false,
})

local Tab = Window:CreateTab("Ruch", 4483362458)
local VisualsTab = Window:CreateTab("Visuals", 4483362458)
local AimbotTab = Window:CreateTab("Aimbot", 4483362458)
local RivalsTab = Window:CreateTab("Rivals", 4483362458)
local SkinTab = Window:CreateTab("Skin", 4483362458)
local UtilTab = Window:CreateTab("Utility", 4483362458)

-- =====================
-- ZMIENNE GLOBALNE
-- =====================
local infiniteJumpEnabled = false
local invisibleEnabled = false
local flyEnabled = false
local flyConn = nil
local flySpeed = 50
local bodyVelocity = nil
local bodyGyro = nil
local espEnabled = false
local espObjects = {}
local fullbrightEnabled = false
local originalBrightness = nil
local originalAmbient = nil
local originalOutdoorAmbient = nil

-- Aimbot ogólny
local aimbotEnabled = false
local aimbotFOV = 150
local aimbotSmooth = 5
local aimbotFriends = {}
local aimbotConn = nil
local fovCircle = nil
local friendListLabel = nil
local friendInput = ""

-- Rivals aimbot
local rivalsAimbotEnabled = false
local rivalsAimbotConn = nil
local rivalsFovCircle = nil
local rivalsAimbotFOV = 150
local rivalsAimbotSmooth = 5
local rivalsAimbotFriends = {}
local rivalsFriendInput = ""
local rivalsFriendLabel = nil

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local camera = workspace.CurrentCamera
local localPlayer = Players.LocalPlayer
local lighting = game:GetService("Lighting")

local function getHumanoid()
   if localPlayer and localPlayer.Character then
      return localPlayer.Character:FindFirstChildOfClass("Humanoid")
   end
end

local function getRootPart()
   if localPlayer and localPlayer.Character then
      return localPlayer.Character:FindFirstChild("HumanoidRootPart")
   end
end

-- =====================
-- ESP
-- =====================
local function getTeamColor(player)
   local Teams = game:GetService("Teams")
   if Teams and player.Team then
      local tc = player.TeamColor
      if tc then return tc.Color end
   end
   return Color3.fromRGB(0, 120, 255)
end

local function getTeamName(player)
   if player.Team then return player.Team.Name end
   return nil
end

local function createESP(player)
   if player == localPlayer then return end
   if espObjects[player] then return end

   local folder = Instance.new("Folder")
   folder.Name = "ESP_" .. player.Name
   espObjects[player] = {folder = folder}

   local function buildESP(character)
      for _, v in pairs(folder:GetChildren()) do v:Destroy() end
      local hrp = character:FindFirstChild("HumanoidRootPart")
      local hum = character:FindFirstChildOfClass("Humanoid")
      if not hrp or not hum then return end

      local teamColor = getTeamColor(player)
      local teamName = getTeamName(player)

      local box = Instance.new("BoxHandleAdornment")
      box.Adornee = hrp
      box.Size = Vector3.new(4, 6, 2)
      box.CFrame = CFrame.new(0, 0, 0)
      box.AlwaysOnTop = true
      box.ZIndex = 5
      box.Transparency = 0.5
      box.Color3 = teamColor
      box.Parent = folder

      local billboard = Instance.new("BillboardGui")
      billboard.Adornee = hrp
      billboard.Size = UDim2.new(0, 200, 0, 60)
      billboard.StudsOffset = Vector3.new(0, 4, 0)
      billboard.AlwaysOnTop = true
      billboard.Parent = folder

      local frame = Instance.new("Frame")
      frame.Size = UDim2.new(1, 0, 1, 0)
      frame.BackgroundTransparency = 1
      frame.Parent = billboard

      local nameLabel = Instance.new("TextLabel")
      nameLabel.Size = UDim2.new(1, 0, 0.4, 0)
      nameLabel.Position = UDim2.new(0, 0, 0, 0)
      nameLabel.BackgroundTransparency = 1
      nameLabel.Text = player.Name
      nameLabel.TextColor3 = teamColor
      nameLabel.TextStrokeTransparency = 0
      nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
      nameLabel.TextScaled = true
      nameLabel.Font = Enum.Font.GothamBold
      nameLabel.Parent = frame

      local hpLabel = Instance.new("TextLabel")
      hpLabel.Size = UDim2.new(1, 0, 0.35, 0)
      hpLabel.Position = UDim2.new(0, 0, 0.38, 0)
      hpLabel.BackgroundTransparency = 1
      hpLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
      hpLabel.TextStrokeTransparency = 0
      hpLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
      hpLabel.TextScaled = true
      hpLabel.Font = Enum.Font.Gotham
      hpLabel.Parent = frame

      local teamLabel = nil
      if teamName then
         teamLabel = Instance.new("TextLabel")
         teamLabel.Size = UDim2.new(1, 0, 0.3, 0)
         teamLabel.Position = UDim2.new(0, 0, 0.72, 0)
         teamLabel.BackgroundTransparency = 1
         teamLabel.Text = "[" .. teamName .. "]"
         teamLabel.TextColor3 = teamColor
         teamLabel.TextStrokeTransparency = 0
         teamLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
         teamLabel.TextScaled = true
         teamLabel.Font = Enum.Font.GothamBold
         teamLabel.Parent = frame
      end

      local conn
      conn = RunService.Heartbeat:Connect(function()
         if not espEnabled or not character or not character.Parent then
            conn:Disconnect()
            return
         end
         local h = character:FindFirstChildOfClass("Humanoid")
         if h then
            local hp = math.floor(h.Health)
            local maxHp = math.floor(h.MaxHealth)
            hpLabel.Text = "❤ " .. hp .. " / " .. maxHp
            local ratio = hp / math.max(maxHp, 1)
            if ratio > 0.5 then
               hpLabel.TextColor3 = Color3.fromRGB(math.floor(255*(1-ratio)*2), 255, 0)
            else
               hpLabel.TextColor3 = Color3.fromRGB(255, math.floor(255*ratio*2), 0)
            end
         end
         local newColor = getTeamColor(player)
         if box and box.Parent then box.Color3 = newColor end
         if nameLabel and nameLabel.Parent then nameLabel.TextColor3 = newColor end
         if teamLabel and teamLabel.Parent then
            teamLabel.TextColor3 = newColor
            local tn = getTeamName(player)
            teamLabel.Text = tn and ("[" .. tn .. "]") or ""
         end
      end)
   end

   if player.Character then buildESP(player.Character) end
   player.CharacterAdded:Connect(function(char)
      task.wait(0.5)
      if espEnabled then buildESP(char) end
   end)
   folder.Parent = workspace
end

local function removeESP(player)
   if espObjects[player] then
      if espObjects[player].folder then espObjects[player].folder:Destroy() end
      espObjects[player] = nil
   end
end

local function enableESP()
   for _, player in pairs(Players:GetPlayers()) do createESP(player) end
   Players.PlayerAdded:Connect(function(player)
      if espEnabled then task.wait(1) createESP(player) end
   end)
end

local function disableESP()
   for player, _ in pairs(espObjects) do removeESP(player) end
   espObjects = {}
end

-- =====================
-- FULLBRIGHT
-- =====================
local function enableFullbright()
   originalBrightness = lighting.Brightness
   originalAmbient = lighting.Ambient
   originalOutdoorAmbient = lighting.OutdoorAmbient
   lighting.Brightness = 10
   lighting.Ambient = Color3.fromRGB(255, 255, 255)
   lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
   for _, effect in pairs(lighting:GetChildren()) do
      if effect:IsA("BlurEffect") or effect:IsA("ColorCorrectionEffect") or
         effect:IsA("SunRaysEffect") or effect:IsA("DepthOfFieldEffect") then
         effect.Enabled = false
      end
   end
end

local function disableFullbright()
   if originalBrightness then lighting.Brightness = originalBrightness end
   if originalAmbient then lighting.Ambient = originalAmbient end
   if originalOutdoorAmbient then lighting.OutdoorAmbient = originalOutdoorAmbient end
   for _, effect in pairs(lighting:GetChildren()) do
      if effect:IsA("BlurEffect") or effect:IsA("ColorCorrectionEffect") or
         effect:IsA("SunRaysEffect") or effect:IsA("DepthOfFieldEffect") then
         effect.Enabled = true
      end
   end
end

-- =====================
-- NIEBO
-- =====================
local originalSky = nil
for _, v in pairs(lighting:GetChildren()) do
   if v:IsA("Sky") then
      originalSky = {
         SkyboxBk = v.SkyboxBk, SkyboxDn = v.SkyboxDn,
         SkyboxFt = v.SkyboxFt, SkyboxLf = v.SkyboxLf,
         SkyboxRt = v.SkyboxRt, SkyboxUp = v.SkyboxUp,
      }
      break
   end
end

local currentColorSky = nil

local function removeSky()
   for _, v in pairs(lighting:GetChildren()) do
      if v:IsA("Sky") then v:Destroy() end
   end
   if currentColorSky then currentColorSky:Destroy() currentColorSky = nil end
end

local function setSky(skyboxId)
   removeSky()
   local sky = Instance.new("Sky")
   sky.SkyboxBk = "rbxassetid://" .. skyboxId
   sky.SkyboxDn = "rbxassetid://" .. skyboxId
   sky.SkyboxFt = "rbxassetid://" .. skyboxId
   sky.SkyboxLf = "rbxassetid://" .. skyboxId
   sky.SkyboxRt = "rbxassetid://" .. skyboxId
   sky.SkyboxUp = "rbxassetid://" .. skyboxId
   sky.Parent = lighting
end

local function setSkyColor(r, g, b)
   removeSky()
   lighting.Ambient = Color3.fromRGB(r, g, b)
   lighting.OutdoorAmbient = Color3.fromRGB(r, g, b)
   lighting.FogColor = Color3.fromRGB(r, g, b)
   lighting.FogEnd = 100000
   local cc = Instance.new("ColorCorrectionEffect")
   cc.Name = "SkyColorEffect"
   cc.TintColor = Color3.fromRGB(r, g, b)
   cc.Parent = lighting
   currentColorSky = cc
end

local function resetSky()
   removeSky()
   if originalSky then
      local sky = Instance.new("Sky")
      sky.SkyboxBk = originalSky.SkyboxBk
      sky.SkyboxDn = originalSky.SkyboxDn
      sky.SkyboxFt = originalSky.SkyboxFt
      sky.SkyboxLf = originalSky.SkyboxLf
      sky.SkyboxRt = originalSky.SkyboxRt
      sky.SkyboxUp = originalSky.SkyboxUp
      sky.Parent = lighting
   end
   if originalAmbient then lighting.Ambient = originalAmbient end
   if originalOutdoorAmbient then lighting.OutdoorAmbient = originalOutdoorAmbient end
   lighting.FogEnd = 100000
end

local skyPresets = {
   {name = "🌌 Galaktyka",         id = "159454299"},
   {name = "🌅 Zachód słońca",      id = "159454296"},
   {name = "🌃 Noc miejska",        id = "159454293"},
   {name = "❄️ Arktyka",            id = "159454286"},
   {name = "🏜️ Pustynia",           id = "159454297"},
   {name = "🌊 Ocean",              id = "159454300"},
   {name = "🌲 Las",                id = "159454294"},
   {name = "🌋 Wulkan",             id = "159454298"},
   {name = "☁️ Chmury",             id = "159454292"},
   {name = "🔴 Czerwona planeta",   id = "159454295"},
   {name = "🌙 Księżycowa noc",     id = "159454291"},
   {name = "🟣 Fioletowa mgławica", id = "159454289"},
   {name = "⚡ Burza",              id = "159454287"},
   {name = "🟡 Złoty świt",         id = "159454288"},
   {name = "🔵 Niebieska otchłań",  id = "159454290"},
}

-- =====================
-- AIMBOT OGÓLNY
-- =====================
local function isFriend(playerName)
   for _, name in pairs(aimbotFriends) do
      if name:lower() == playerName:lower() then return true end
   end
   return false
end

local function getClosestTarget()
   local closestPlayer = nil
   local closestDistance = aimbotFOV
   local closestPart = nil
   local screenCenter = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)

   for _, player in pairs(Players:GetPlayers()) do
      if player == localPlayer then continue end
      if isFriend(player.Name) then continue end
      if localPlayer.Team and player.Team then
         if localPlayer.Team == player.Team then continue end
      end

      local char = player.Character
      if not char then continue end

      local hum = char:FindFirstChildOfClass("Humanoid")
      if not hum or hum.Health <= 0 then continue end

      local targetPart = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
      if not targetPart then continue end

      local screenPos, onScreen = camera:WorldToViewportPoint(targetPart.Position)
      if not onScreen then continue end

      local dist = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
      if dist < closestDistance then
         closestDistance = dist
         closestPlayer = player
         closestPart = targetPart
      end
   end

   return closestPlayer, closestPart
end

local function createFOVCircle()
   if fovCircle then fovCircle:Remove() end
   fovCircle = Drawing.new("Circle")
   fovCircle.Visible = true
   fovCircle.Radius = aimbotFOV
   fovCircle.Color = Color3.fromRGB(255, 255, 255)
   fovCircle.Thickness = 1.5
   fovCircle.Filled = false
   fovCircle.Transparency = 0.8
   fovCircle.Position = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
end

local function removeFOVCircle()
   if fovCircle then fovCircle:Remove() fovCircle = nil end
end

local function startAimbot()
   if aimbotConn then aimbotConn:Disconnect() end
   createFOVCircle()
   aimbotConn = RunService.Heartbeat:Connect(function()
      if fovCircle then
         fovCircle.Position = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
         fovCircle.Radius = aimbotFOV
      end
      if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then return end
      local target, targetPart = getClosestTarget()
      if not target or not targetPart then return end
      local targetCFrame = CFrame.new(camera.CFrame.Position, targetPart.Position)
      camera.CFrame = camera.CFrame:Lerp(targetCFrame, 1 / aimbotSmooth)
   end)
end

local function stopAimbot()
   if aimbotConn then aimbotConn:Disconnect() aimbotConn = nil end
   removeFOVCircle()
end

local function getFriendListText()
   if #aimbotFriends == 0 then return "Lista pusta" end
   local text = ""
   for i, name in ipairs(aimbotFriends) do
      text = text .. i .. ". " .. name
      if i < #aimbotFriends then text = text .. "\n" end
   end
   return text
end

-- =====================
-- RIVALS AIMBOT
-- =====================
local RIVALS_PART_NAMES = {
   "Head", "HumanoidRootPart", "UpperTorso", "Torso"
}

local function isRivalsFriend(playerName)
   for _, name in pairs(rivalsAimbotFriends) do
      if name:lower() == playerName:lower() then return true end
   end
   return false
end

local function getRivalsTargetPart(character)
   if not character then return nil end
   -- Szukaj po znanych nazwach
   for _, name in ipairs(RIVALS_PART_NAMES) do
      local part = character:FindFirstChild(name)
      if part and part:IsA("BasePart") then return part end
   end
   -- Fallback: pierwszy BasePart który nie jest HRP
   for _, part in pairs(character:GetDescendants()) do
      if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
         return part
      end
   end
   return nil
end

local function isRivalsPlayerAlive(character)
   if not character then return false end
   local hum = character:FindFirstChildOfClass("Humanoid")
   if hum and hum.Health > 0 then return true end
   -- Rivals może używać własnego systemu HP - sprawdź ValueBase
   local hp = character:FindFirstChild("Health") or character:FindFirstChild("HP")
   if hp and hp:IsA("NumberValue") and hp.Value > 0 then return true end
   -- Ostatni fallback - czy postać jest w workspace
   return character.Parent ~= nil
end

local function getRivalsClosestTarget()
   local closestPlayer = nil
   local closestDist = rivalsAimbotFOV
   local closestPart = nil
   local screenCenter = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)

   for _, player in pairs(Players:GetPlayers()) do
      if player == localPlayer then continue end
      if isRivalsFriend(player.Name) then continue end

      -- Sprawdź team
      if localPlayer.Team and player.Team then
         if localPlayer.Team == player.Team then continue end
      end

      local char = player.Character
      if not char then continue end
      if not isRivalsPlayerAlive(char) then continue end

      local part = getRivalsTargetPart(char)
      if not part then continue end

      local screenPos, onScreen = camera:WorldToViewportPoint(part.Position)
      if not onScreen then continue end
      if screenPos.Z <= 0 then continue end

      local dist = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
      if dist < closestDist then
         closestDist = dist
         closestPlayer = player
         closestPart = part
      end
   end

   return closestPlayer, closestPart
end

local function createRivalsFOV()
   if rivalsFovCircle then rivalsFovCircle:Remove() end
   rivalsFovCircle = Drawing.new("Circle")
   rivalsFovCircle.Visible = true
   rivalsFovCircle.Radius = rivalsAimbotFOV
   rivalsFovCircle.Color = Color3.fromRGB(255, 50, 50)
   rivalsFovCircle.Thickness = 1.5
   rivalsFovCircle.Filled = false
   rivalsFovCircle.Transparency = 0.8
   rivalsFovCircle.Position = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
end

local function removeRivalsFOV()
   if rivalsFovCircle then rivalsFovCircle:Remove() rivalsFovCircle = nil end
end

local function startRivalsAimbot()
   if rivalsAimbotConn then rivalsAimbotConn:Disconnect() end
   createRivalsFOV()
   rivalsAimbotConn = RunService.Heartbeat:Connect(function()
      if rivalsFovCircle then
         rivalsFovCircle.Position = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
         rivalsFovCircle.Radius = rivalsAimbotFOV
      end
      if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then return end
      local target, targetPart = getRivalsClosestTarget()
      if not target or not targetPart then return end
      local targetCFrame = CFrame.new(camera.CFrame.Position, targetPart.Position)
      camera.CFrame = camera.CFrame:Lerp(targetCFrame, 1 / rivalsAimbotSmooth)
   end)
end

local function stopRivalsAimbot()
   if rivalsAimbotConn then rivalsAimbotConn:Disconnect() rivalsAimbotConn = nil end
   removeRivalsFOV()
end

local function getRivalsFriendListText()
   if #rivalsAimbotFriends == 0 then return "Lista pusta" end
   local text = ""
   for i, name in ipairs(rivalsAimbotFriends) do
      text = text .. i .. ". " .. name
      if i < #rivalsAimbotFriends then text = text .. "\n" end
   end
   return text
end

-- =====================
-- SKIN CHANGER
-- =====================
local skinPresets = {
   {name = "⬛ Czarny kombinezon",    shirt = "rbxassetid://6380832952",  pants = "rbxassetid://6380834087"},
   {name = "👔 Garnitur biznesowy",   shirt = "rbxassetid://7078309609",  pants = "rbxassetid://7078313071"},
   {name = "👕 Casualowy niebieski",  shirt = "rbxassetid://6022668740",  pants = "rbxassetid://6022670879"},
   {name = "🎽 Strój wojskowy",       shirt = "rbxassetid://474312879",   pants = "rbxassetid://474312905"},
   {name = "🩱 Ninja czarny",         shirt = "rbxassetid://2775607838",  pants = "rbxassetid://2775615132"},
   {name = "🌈 Tęczowy",             shirt = "rbxassetid://855777268",   pants = "rbxassetid://855780365"},
   {name = "🔴 Czerwony strój",       shirt = "rbxassetid://671945898",   pants = "rbxassetid://671944693"},
   {name = "🟢 Zielony strój",        shirt = "rbxassetid://671945267",   pants = "rbxassetid://671944358"},
   {name = "🟡 Żółty strój",          shirt = "rbxassetid://671945564",   pants = "rbxassetid://671944532"},
   {name = "🔵 Niebieski strój",      shirt = "rbxassetid://671945116",   pants = "rbxassetid://671944218"},
   {name = "🏴‍☠️ Pirat",              shirt = "rbxassetid://86896555",    pants = "rbxassetid://86896754"},
   {name = "🤖 Robot",               shirt = "rbxassetid://1302249397",  pants = "rbxassetid://1302250097"},
   {name = "🥷 Shinobi",             shirt = "rbxassetid://2775607838",  pants = "rbxassetid://2775615132"},
   {name = "🧥 Hoodie szary",         shirt = "rbxassetid://3936722045",  pants = "rbxassetid://3936724289"},
   {name = "🎖️ Komandos",            shirt = "rbxassetid://474312879",   pants = "rbxassetid://474312905"},
}

local function applySkin(shirtId, pantsId)
   local char = localPlayer.Character
   if not char then return end
   local shirt = char:FindFirstChildOfClass("Shirt")
   if not shirt then shirt = Instance.new("Shirt") shirt.Parent = char end
   shirt.ShirtTemplate = shirtId
   local pants = char:FindFirstChildOfClass("Pants")
   if not pants then pants = Instance.new("Pants") pants.Parent = char end
   pants.PantsTemplate = pantsId
end

local function applyBodyColor(r, g, b)
   local char = localPlayer.Character
   if not char then return end
   local color = Color3.fromRGB(r, g, b)
   local bodyColors = char:FindFirstChildOfClass("BodyColors")
   if bodyColors then
      bodyColors.HeadColor3 = color
      bodyColors.LeftArmColor3 = color
      bodyColors.RightArmColor3 = color
      bodyColors.TorsoColor3 = color
      bodyColors.LeftLegColor3 = color
      bodyColors.RightLegColor3 = color
   end
   for _, part in pairs(char:GetDescendants()) do
      if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
         part.Color = color
      end
   end
end

-- =====================
-- VISUALS TAB
-- =====================
VisualsTab:CreateToggle({
   Name = "ESP / Hitboxy", CurrentValue = false, Flag = "ESP",
   Callback = function(Value)
      espEnabled = Value
      if Value then enableESP() Rayfield:Notify({Title="ESP",Content="Hitboxy włączone!",Duration=2})
      else disableESP() Rayfield:Notify({Title="ESP",Content="Hitboxy wyłączone!",Duration=2}) end
   end,
})

VisualsTab:CreateToggle({
   Name = "☀️ Fullbright", CurrentValue = false, Flag = "Fullbright",
   Callback = function(Value)
      fullbrightEnabled = Value
      if Value then enableFullbright() Rayfield:Notify({Title="Fullbright",Content="Fullbright włączony!",Duration=2})
      else disableFullbright() Rayfield:Notify({Title="Fullbright",Content="Fullbright wyłączony!",Duration=2}) end
   end,
})

VisualsTab:CreateSection("🌤️ Zmiana Nieba")

local presetNames = {}
for _, preset in ipairs(skyPresets) do table.insert(presetNames, preset.name) end

VisualsTab:CreateDropdown({
   Name = "Wybierz niebo", Options = presetNames,
   CurrentOption = {"🌌 Galaktyka"}, MultipleOptions = false, Flag = "SkyPreset",
   Callback = function(Option)
      local chosen = type(Option) == "table" and Option[1] or Option
      for _, preset in ipairs(skyPresets) do
         if preset.name == chosen then
            setSky(preset.id)
            Rayfield:Notify({Title="Niebo",Content="Ustawiono: "..chosen,Duration=2})
            break
         end
      end
   end,
})

VisualsTab:CreateSection("🎨 Własny kolor nieba")
local skyR, skyG, skyB = 135, 206, 235

VisualsTab:CreateSlider({Name="Czerwony (R)",Range={0,255},Increment=1,Suffix="",CurrentValue=135,Flag="SkyR",Callback=function(v) skyR=v end})
VisualsTab:CreateSlider({Name="Zielony (G)",Range={0,255},Increment=1,Suffix="",CurrentValue=206,Flag="SkyG",Callback=function(v) skyG=v end})
VisualsTab:CreateSlider({Name="Niebieski (B)",Range={0,255},Increment=1,Suffix="",CurrentValue=235,Flag="SkyB",Callback=function(v) skyB=v end})

VisualsTab:CreateButton({
   Name = "✅ Zastosuj własny kolor",
   Callback = function()
      setSkyColor(skyR, skyG, skyB)
      Rayfield:Notify({Title="Niebo",Content="Ustawiono kolor RGB("..skyR..", "..skyG..", "..skyB..")",Duration=3})
   end,
})

VisualsTab:CreateButton({
   Name = "🔄 Reset nieba (oryginalne)",
   Callback = function()
      resetSky()
      Rayfield:Notify({Title="Niebo",Content="Przywrócono oryginalne niebo!",Duration=2})
   end,
})

-- =====================
-- AIMBOT TAB
-- =====================
AimbotTab:CreateToggle({
   Name = "🎯 Aimbot (PPM = celowanie)", CurrentValue = false, Flag = "Aimbot",
   Callback = function(Value)
      aimbotEnabled = Value
      if Value then startAimbot() Rayfield:Notify({Title="Aimbot",Content="Aimbot włączony! Trzymaj PPM.",Duration=3})
      else stopAimbot() Rayfield:Notify({Title="Aimbot",Content="Aimbot wyłączony!",Duration=2}) end
   end,
})

AimbotTab:CreateSlider({Name="FOV (zasięg)",Range={50,500},Increment=10,Suffix="px",CurrentValue=150,Flag="AimbotFOV",
   Callback=function(v) aimbotFOV=v if fovCircle then fovCircle.Radius=v end end})

AimbotTab:CreateSlider({Name="Smoothness (płynność)",Range={1,20},Increment=1,Suffix="",CurrentValue=5,Flag="AimbotSmooth",
   Callback=function(v) aimbotSmooth=v end})

AimbotTab:CreateSection("👥 Lista znajomych (whitelist)")

AimbotTab:CreateInput({
   Name="Nick znajomego", PlaceholderText="Wpisz nick...",
   RemoveTextAfterFocusLost=false, Flag="FriendInput",
   Callback=function(v) friendInput=v end,
})

AimbotTab:CreateButton({
   Name = "➕ Dodaj znajomego",
   Callback = function()
      if friendInput == "" then Rayfield:Notify({Title="Aimbot",Content="Wpisz nick!",Duration=2}) return end
      for _, name in pairs(aimbotFriends) do
         if name:lower() == friendInput:lower() then
            Rayfield:Notify({Title="Aimbot",Content=friendInput.." już jest na liście!",Duration=2}) return
         end
      end
      table.insert(aimbotFriends, friendInput)
      Rayfield:Notify({Title="Aimbot",Content="Dodano: "..friendInput,Duration=2})
      if friendListLabel then friendListLabel:Set(getFriendListText()) end
      friendInput = ""
   end,
})

AimbotTab:CreateButton({
   Name = "➖ Usuń ostatniego",
   Callback = function()
      if #aimbotFriends == 0 then Rayfield:Notify({Title="Aimbot",Content="Lista jest pusta!",Duration=2}) return end
      local removed = table.remove(aimbotFriends)
      Rayfield:Notify({Title="Aimbot",Content="Usunięto: "..removed,Duration=2})
      if friendListLabel then friendListLabel:Set(getFriendListText()) end
   end,
})

AimbotTab:CreateButton({
   Name = "🗑️ Wyczyść listę",
   Callback = function()
      aimbotFriends = {}
      Rayfield:Notify({Title="Aimbot",Content="Lista wyczyszczona!",Duration=2})
      if friendListLabel then friendListLabel:Set("Lista pusta") end
   end,
})

friendListLabel = AimbotTab:CreateParagraph({Title="📋 Lista znajomych", Content="Lista pusta"})

-- =====================
-- RIVALS TAB
-- =====================
RivalsTab:CreateSection("🎯 Rivals Aimbot")

RivalsTab:CreateToggle({
   Name = "🎯 Rivals Aimbot (PPM = celowanie)", CurrentValue = false, Flag = "RivalsAimbot",
   Callback = function(Value)
      rivalsAimbotEnabled = Value
      if Value then
         startRivalsAimbot()
         Rayfield:Notify({Title="Rivals Aimbot",Content="Aimbot włączony! Trzymaj PPM.",Duration=3})
      else
         stopRivalsAimbot()
         Rayfield:Notify({Title="Rivals Aimbot",Content="Aimbot wyłączony!",Duration=2})
      end
   end,
})

RivalsTab:CreateSlider({Name="FOV (zasięg wykrywania)",Range={50,600},Increment=10,Suffix="px",CurrentValue=150,Flag="RivalsAimbotFOV",
   Callback=function(v) rivalsAimbotFOV=v if rivalsFovCircle then rivalsFovCircle.Radius=v end end})

RivalsTab:CreateSlider({Name="Smoothness (płynność)",Range={1,20},Increment=1,Suffix="",CurrentValue=5,Flag="RivalsAimbotSmooth",
   Callback=function(v) rivalsAimbotSmooth=v end})

RivalsTab:CreateSection("👥 Whitelist znajomych")

RivalsTab:CreateInput({
   Name="Nick znajomego", PlaceholderText="Wpisz nick...",
   RemoveTextAfterFocusLost=false, Flag="RivalsFriendInput",
   Callback=function(v) rivalsFriendInput=v end,
})

RivalsTab:CreateButton({
   Name = "➕ Dodaj znajomego",
   Callback = function()
      if rivalsFriendInput == "" then Rayfield:Notify({Title="Rivals",Content="Wpisz nick!",Duration=2}) return end
      for _, name in pairs(rivalsAimbotFriends) do
         if name:lower() == rivalsFriendInput:lower() then
            Rayfield:Notify({Title="Rivals",Content=rivalsFriendInput.." już jest na liście!",Duration=2}) return
         end
      end
      table.insert(rivalsAimbotFriends, rivalsFriendInput)
      Rayfield:Notify({Title="Rivals",Content="Dodano: "..rivalsFriendInput,Duration=2})
      if rivalsFriendLabel then rivalsFriendLabel:Set(getRivalsFriendListText()) end
      rivalsFriendInput = ""
   end,
})

RivalsTab:CreateButton({
   Name = "➖ Usuń ostatniego",
   Callback = function()
      if #rivalsAimbotFriends == 0 then Rayfield:Notify({Title="Rivals",Content="Lista jest pusta!",Duration=2}) return end
      local removed = table.remove(rivalsAimbotFriends)
      Rayfield:Notify({Title="Rivals",Content="Usunięto: "..removed,Duration=2})
      if rivalsFriendLabel then rivalsFriendLabel:Set(getRivalsFriendListText()) end
   end,
})

RivalsTab:CreateButton({
   Name = "🗑️ Wyczyść listę",
   Callback = function()
      rivalsAimbotFriends = {}
      Rayfield:Notify({Title="Rivals",Content="Lista wyczyszczona!",Duration=2})
      if rivalsFriendLabel then rivalsFriendLabel:Set("Lista pusta") end
   end,
})

rivalsFriendLabel = RivalsTab:CreateParagraph({Title="📋 Lista znajomych", Content="Lista pusta"})

-- =====================
-- SKIN TAB
-- =====================
SkinTab:CreateSection("👕 Gotowe skiny")

local skinNames = {}
for _, skin in ipairs(skinPresets) do table.insert(skinNames, skin.name) end

local selectedSkin = skinPresets[1]

SkinTab:CreateDropdown({
   Name="Wybierz skin", Options=skinNames,
   CurrentOption={skinPresets[1].name}, MultipleOptions=false, Flag="SkinPreset",
   Callback=function(Option)
      local chosen = type(Option) == "table" and Option[1] or Option
      for _, skin in ipairs(skinPresets) do
         if skin.name == chosen then selectedSkin = skin break end
      end
   end,
})

SkinTab:CreateButton({
   Name = "✅ Zastosuj wybrany skin",
   Callback = function()
      if selectedSkin then
         applySkin(selectedSkin.shirt, selectedSkin.pants)
         Rayfield:Notify({Title="Skin",Content="Zastosowano: "..selectedSkin.name,Duration=2})
      end
   end,
})

SkinTab:CreateSection("🎨 Własny skin (ID)")

local customShirtId = ""
local customPantsId = ""

SkinTab:CreateInput({Name="ID Koszuli",PlaceholderText="np. 6380832952",RemoveTextAfterFocusLost=false,Flag="CustomShirt",Callback=function(v) customShirtId=v end})
SkinTab:CreateInput({Name="ID Spodni",PlaceholderText="np. 6380834087",RemoveTextAfterFocusLost=false,Flag="CustomPants",Callback=function(v) customPantsId=v end})

SkinTab:CreateButton({
   Name = "✅ Zastosuj własny skin",
   Callback = function()
      if customShirtId == "" and customPantsId == "" then
         Rayfield:Notify({Title="Skin",Content="Wpisz przynajmniej jedno ID!",Duration=2}) return
      end
      local s = customShirtId ~= "" and ("rbxassetid://"..customShirtId) or ""
      local p = customPantsId ~= "" and ("rbxassetid://"..customPantsId) or ""
      applySkin(s, p)
      Rayfield:Notify({Title="Skin",Content="Zastosowano własny skin!",Duration=2})
   end,
})

SkinTab:CreateSection("🖌️ Kolor ciała")
local bodyR, bodyG, bodyB = 255, 200, 150

SkinTab:CreateSlider({Name="Czerwony (R)",Range={0,255},Increment=1,Suffix="",CurrentValue=255,Flag="BodyR",Callback=function(v) bodyR=v end})
SkinTab:CreateSlider({Name="Zielony (G)",Range={0,255},Increment=1,Suffix="",CurrentValue=200,Flag="BodyG",Callback=function(v) bodyG=v end})
SkinTab:CreateSlider({Name="Niebieski (B)",Range={0,255},Increment=1,Suffix="",CurrentValue=150,Flag="BodyB",Callback=function(v) bodyB=v end})

SkinTab:CreateButton({
   Name = "✅ Zastosuj kolor ciała",
   Callback = function()
      applyBodyColor(bodyR, bodyG, bodyB)
      Rayfield:Notify({Title="Skin",Content="Kolor ciała zmieniony!",Duration=2})
   end,
})

SkinTab:CreateButton({
   Name = "🔄 Reset skina",
   Callback = function()
      local char = localPlayer.Character
      if char then
         local shirt = char:FindFirstChildOfClass("Shirt")
         local pants = char:FindFirstChildOfClass("Pants")
         if shirt then shirt:Destroy() end
         if pants then pants:Destroy() end
      end
      Rayfield:Notify({Title="Skin",Content="Skin zresetowany!",Duration=2})
   end,
})

-- =====================
-- RUCH TAB
-- =====================
local currentSpeed = 16
Tab:CreateSlider({Name="Walk Speed",Range={16,500},Increment=1,Suffix="Speed",CurrentValue=16,Flag="WalkSpeed",
   Callback=function(v) currentSpeed=v local hum=getHumanoid() if hum then hum.WalkSpeed=v end end})

local currentJump = 50
Tab:CreateSlider({Name="Jump Power",Range={50,500},Increment=1,Suffix="Power",CurrentValue=50,Flag="JumpPower",
   Callback=function(v) currentJump=v local hum=getHumanoid() if hum then hum.JumpPower=v hum.JumpHeight=v/10 end end})

Tab:CreateToggle({Name="Infinite Jump",CurrentValue=false,Flag="InfiniteJump",
   Callback=function(v) infiniteJumpEnabled=v end})

Tab:CreateToggle({
   Name="Fly", CurrentValue=false, Flag="Fly",
   Callback=function(Value)
      flyEnabled=Value
      local char=localPlayer.Character
      if not char then return end
      local hrp=getRootPart()
      local hum=getHumanoid()
      if Value then
         hum.PlatformStand=true
         bodyVelocity=Instance.new("BodyVelocity")
         bodyVelocity.Velocity=Vector3.new(0,0,0)
         bodyVelocity.MaxForce=Vector3.new(1e9,1e9,1e9)
         bodyVelocity.Parent=hrp
         bodyGyro=Instance.new("BodyGyro")
         bodyGyro.MaxTorque=Vector3.new(1e9,1e9,1e9)
         bodyGyro.CFrame=hrp.CFrame
         bodyGyro.Parent=hrp
         flyConn=RunService.Heartbeat:Connect(function()
            if not flyEnabled then return end
            local md=Vector3.new(0,0,0)
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then md=md+camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then md=md-camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then md=md-camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then md=md+camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then md=md+Vector3.new(0,1,0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then md=md+Vector3.new(0,-1,0) end
            if md.Magnitude>0 then md=md.Unit end
            bodyVelocity.Velocity=md*flySpeed
            bodyGyro.CFrame=camera.CFrame
         end)
      else
         if flyConn then flyConn:Disconnect() flyConn=nil end
         if bodyVelocity then bodyVelocity:Destroy() bodyVelocity=nil end
         if bodyGyro then bodyGyro:Destroy() bodyGyro=nil end
         if hum then hum.PlatformStand=false end
      end
   end,
})

Tab:CreateSlider({Name="Fly Speed",Range={10,300},Increment=5,Suffix="Speed",CurrentValue=50,Flag="FlySpeed",
   Callback=function(v) flySpeed=v end})

Tab:CreateToggle({
   Name="Invisible", CurrentValue=false, Flag="Invisible",
   Callback=function(Value)
      invisibleEnabled=Value
      if localPlayer.Character then
         for _, part in pairs(localPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") or part:IsA("Decal") then part.Transparency=Value and 1 or 0 end
         end
         local hrp=getRootPart()
         if hrp then hrp.Transparency=1 end
      end
   end,
})

Tab:CreateButton({
   Name="Reset (Domyślne wartości)",
   Callback=function()
      currentSpeed=16 currentJump=50
      local hum=getHumanoid()
      if hum then hum.WalkSpeed=16 hum.JumpPower=50 end
      Rayfield:Notify({Title="Reset",Content="Przywrócono domyślne wartości!",Duration=3})
   end,
})

-- =====================
-- UTILITY TAB
-- =====================
UtilTab:CreateButton({
   Name="🔧 Załaduj BTools",
   Callback=function()
      loadstring(game:HttpGet("https://raw.githubusercontent.com/adenalinabon-pixel/Client-sided-btools-script/refs/heads/main/The%20btools"))()
      Rayfield:Notify({Title="BTools",Content="BTools zostały załadowane!",Duration=3})
   end,
})

UtilTab:CreateButton({
   Name="⛔ Unload skryptu",
   Callback=function()
      local hum=getHumanoid()
      if hum then hum.WalkSpeed=16 hum.JumpPower=50 hum.PlatformStand=false end
      if flyConn then flyConn:Disconnect() flyConn=nil end
      if bodyVelocity then bodyVelocity:Destroy() bodyVelocity=nil end
      if bodyGyro then bodyGyro:Destroy() bodyGyro=nil end
      disableESP()
      stopAimbot()
      stopRivalsAimbot()
      if fullbrightEnabled then disableFullbright() end
      resetSky()
      local char=localPlayer.Character
      if char then
         for _, part in pairs(char:GetDescendants()) do
            if part:IsA("BasePart") and part.Name~="HumanoidRootPart" then part.Transparency=0 end
            if part:IsA("Decal") then part.Transparency=0 end
         end
      end
      flyEnabled=false infiniteJumpEnabled=false invisibleEnabled=false
      espEnabled=false fullbrightEnabled=false aimbotEnabled=false rivalsAimbotEnabled=false
      Rayfield:Destroy()
   end,
})

-- =====================
-- PĘTLE I EVENTY
-- =====================
UserInputService.JumpRequest:Connect(function()
   if infiniteJumpEnabled then
      local hum=getHumanoid()
      if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
   end
end)

RunService.Heartbeat:Connect(function()
   local hum=getHumanoid()
   if hum then
      if currentSpeed~=16 then hum.WalkSpeed=currentSpeed end
      if currentJump~=50 then hum.JumpPower=currentJump end
   end
end)

localPlayer.CharacterAdded:Connect(function(char)
   task.wait(0.5)
   local hum=char:FindFirstChildOfClass("Humanoid")
   if hum then hum.WalkSpeed=currentSpeed hum.JumpPower=currentJump end
   if invisibleEnabled then
      for _, part in pairs(char:GetDescendants()) do
         if part:IsA("BasePart") or part:IsA("Decal") then part.Transparency=1 end
      end
   end
   flyEnabled=false
   if flyConn then flyConn:Disconnect() flyConn=nil end
   if bodyVelocity then bodyVelocity:Destroy() bodyVelocity=nil end
   if bodyGyro then bodyGyro:Destroy() bodyGyro=nil end
end)

Rayfield:LoadConfiguration()
