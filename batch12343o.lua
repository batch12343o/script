-- 0xencrypted Script GUI + Aimbot + ESP
local players = game:GetService("Players")
local localPlayer = players.LocalPlayer
local mouse = localPlayer:GetMouse()
local camera = workspace.CurrentCamera
local runService = game:GetService("RunService")
local userInput = game:GetService("UserInputService")

local aimbotEnabled = false
local espEnabled = false
local aiming = false
local espObjects = {}

-- Create GUI
local gui = Instance.new("ScreenGui", game.CoreGui)
gui.Name = "EncryptedUI"

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0, 200, 0, 150)
frame.Position = UDim2.new(0.5, -100, 0.5, -75)
frame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
frame.BorderSizePixel = 0
frame.Name = "MainFrame"

local uicorner = Instance.new("UICorner", frame)
uicorner.CornerRadius = UDim.new(0, 8)

local title = Instance.new("TextLabel", frame)
title.Text = "0xencrypted"
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 16

-- Aimbot toggle
local aimbotBtn = Instance.new("TextButton", frame)
aimbotBtn.Text = "Aimbot: OFF"
aimbotBtn.Size = UDim2.new(1, -20, 0, 30)
aimbotBtn.Position = UDim2.new(0, 10, 0, 40)
aimbotBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
aimbotBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
aimbotBtn.Font = Enum.Font.Gotham
aimbotBtn.TextSize = 14

aimbotBtn.MouseButton1Click:Connect(function()
    aimbotEnabled = not aimbotEnabled
    aimbotBtn.Text = "Aimbot: " .. (aimbotEnabled and "ON" or "OFF")
end)

-- Wallhack toggle
local espBtn = Instance.new("TextButton", frame)
espBtn.Text = "WallHack: OFF"
espBtn.Size = UDim2.new(1, -20, 0, 30)
espBtn.Position = UDim2.new(0, 10, 0, 80)
espBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
espBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
espBtn.Font = Enum.Font.Gotham
espBtn.TextSize = 14

espBtn.MouseButton1Click:Connect(function()
    espEnabled = not espEnabled
    espBtn.Text = "WallHack: " .. (espEnabled and "ON" or "OFF")
    if not espEnabled then
        for _, v in pairs(espObjects) do
            v.Visible = false
        end
    end
end)

-- Close button
local closeBtn = Instance.new("TextButton", frame)
closeBtn.Text = "X"
closeBtn.Size = UDim2.new(0, 20, 0, 20)
closeBtn.Position = UDim2.new(1, -25, 0, 5)
closeBtn.BackgroundColor3 = Color3.fromRGB(60, 0, 0)
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14

closeBtn.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

-- Minimize button
local miniBtn = Instance.new("TextButton", gui)
miniBtn.Text = "-"
miniBtn.Size = UDim2.new(0, 20, 0, 20)
miniBtn.Position = UDim2.new(1, -30, 0, 30)
miniBtn.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
miniBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
miniBtn.Font = Enum.Font.GothamBold
miniBtn.TextSize = 14
miniBtn.ZIndex = 100

miniBtn.MouseButton1Click:Connect(function()
    frame.Visible = not frame.Visible
end)

-- ESP Drawing
runService.RenderStepped:Connect(function()
    if not espEnabled then return end
    for _, player in pairs(players:GetPlayers()) do
        if player ~= localPlayer and player.Character and player.Character:FindFirstChild("Head") then
            local head = player.Character.Head
            local pos, onScreen = camera:WorldToViewportPoint(head.Position)

            if not espObjects[player] then
                local text = Drawing.new("Text")
                text.Size = 14
                text.Center = true
                text.Outline = true
                text.Font = 2
                text.Color = Color3.fromRGB(255, 0, 0)
                espObjects[player] = text
            end

            local esp = espObjects[player]
            if onScreen then
                esp.Position = Vector2.new(pos.X, pos.Y)
                esp.Text = player.Name
                esp.Visible = true
            else
                esp.Visible = false
            end
        elseif espObjects[player] then
            espObjects[player].Visible = false
        end
    end
end)

-- Aimbot Logic
userInput.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        aiming = true
    end
end)

userInput.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        aiming = false
    end
end)

local function getClosest()
    local closestPlayer = nil
    local shortestDistance = 9999
    local mousePos = userInput:GetMouseLocation()

    for _, player in pairs(players:GetPlayers()) do
        if player ~= localPlayer and player.Character and player.Character:FindFirstChild("Head") then
            local pos, onScreen = camera:WorldToViewportPoint(player.Character.Head.Position)
            if onScreen then
                local dist = (Vector2.new(pos.X, pos.Y) - Vector2.new(mousePos.X, mousePos.Y)).Magnitude
                if dist < shortestDistance then
                    closestPlayer = player
                    shortestDistance = dist
                end
            end
        end
    end

    return closestPlayer
end

runService.RenderStepped:Connect(function()
    if aimbotEnabled and aiming then
        local target = getClosest()
        if target and target.Character and target.Character:FindFirstChild("Head") then
            camera.CFrame = CFrame.new(camera.CFrame.Position, target.Character.Head.Position)
        end
    end
end)
