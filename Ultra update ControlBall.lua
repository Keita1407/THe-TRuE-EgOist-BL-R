local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local humanoidRootPart = character:WaitForChild("HumanoidRootPart")
local camera = workspace.CurrentCamera
local animator = humanoid:WaitForChild("Animator")

-- Khởi tạo cài đặt Auto Dribble toàn cục
if not getgenv().AutoDribbleSettings then 
    getgenv().AutoDribbleSettings = {
        Enabled = false, 
        range = 30
    }
end
local S = getgenv().AutoDribbleSettings

-- Thử nạp hệ thống Animations an toàn (Chống sập script)
local AnimationsRequire = nil
local hasAnimations = false

local animSuccess, animError = pcall(function()
    local assets = ReplicatedStorage:WaitForChild("Assets", 5)
    if assets then
        local anims = assets:WaitForChild("Animations", 5)
        if anims then
            AnimationsRequire = require(anims)
            hasAnimations = true
        end
    end
end)

if not animSuccess or not hasAnimations then
    warn("⚠️ [Control Ball Hub]: Không thể nạp Animations của game! Tính năng Auto Dribble sẽ không chạy hoạt ảnh chuyển động.")
end

-- Thử tìm BallService an toàn
local BallServiceRE = nil
pcall(function()
    BallServiceRE = ReplicatedStorage:WaitForChild("Packages", 5)
        :WaitForChild("Knit", 5)
        :WaitForChild("Services", 5)
        :WaitForChild("BallService", 5)
        :WaitForChild("RE", 5)
        :WaitForChild("Dribble", 5)
end)

-- Thiết lập Animation cho Control Ball
local animation = Instance.new("Animation")
animation.AnimationId = "rbxassetid://125865269944406"
local loadedAnimation = animator:LoadAnimation(animation)

-- Các biến điều khiển logic Control Ball
local controlBallActive = false 
local v58 = false 
local v59 = false 
local v60 = 35    
local v61         
local v62         
local v63         
local v64 = 2.5   
local v65 = 70    

-- Cập nhật Character khi nhân vật hồi sinh (Reset)
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoid = newChar:WaitForChild("Humanoid")
    humanoidRootPart = newChar:WaitForChild("HumanoidRootPart")
    animator = humanoid:WaitForChild("Animator")
    loadedAnimation = animator:LoadAnimation(animation)
end)

-- Hàm tìm bóng trong Workspace
local function v66()
    return workspace:FindFirstChild("Football")
end

-- ==========================================
-- TẠO GIAO DIỆN GUI (MIDNIGHT CHASERS STYLE)
-- ==========================================

local guiScreen = Instance.new("ScreenGui")
guiScreen.Name = "ControlBallGUI"
guiScreen.ResetOnSpawn = false
guiScreen.IgnoreGuiInset = true
guiScreen.Parent = player.PlayerGui

-- Khung giao diện chính
local guiFrame = Instance.new("Frame")
guiFrame.Size = UDim2.new(0, 300, 0, 240)
guiFrame.Position = UDim2.new(0.5, -150, 0.5, -120)
guiFrame.BackgroundColor3 = Color3.fromRGB(16, 16, 18)
guiFrame.BorderSizePixel = 0
guiFrame.Parent = guiScreen
Instance.new("UICorner", guiFrame).CornerRadius = UDim.new(0, 14)

local frameStroke = Instance.new("UIStroke", guiFrame)
frameStroke.Color = Color3.fromRGB(44, 44, 50)
frameStroke.Thickness = 1.5

-- Tiêu đề GUI
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -24, 0, 30)
titleLabel.Position = UDim2.new(0, 12, 0, 10)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Control Ball HUB"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextSize = 17
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = guiFrame

local div1 = Instance.new("Frame")
div1.Size = UDim2.new(1, -24, 0, 1)
div1.Position = UDim2.new(0, 12, 0, 45)
div1.BackgroundColor3 = Color3.fromRGB(36, 36, 42)
div1.BorderSizePixel = 0
div1.Parent = guiFrame

-- Nút ON/OFF Control Ball
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(1, -24, 0, 40)
toggleBtn.Position = UDim2.new(0, 12, 0, 55)
toggleBtn.Text = "Control Ball: OFF"
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.TextSize = 14
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.BackgroundColor3 = Color3.fromRGB(42, 42, 46)
toggleBtn.BorderSizePixel = 0
toggleBtn.Parent = guiFrame
Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 8)

local toggleStroke = Instance.new("UIStroke", toggleBtn)
toggleStroke.Color = Color3.fromRGB(220, 55, 55)
toggleStroke.Thickness = 1.5

-- Nút ON/OFF Auto Dribble
local autoDribbleBtn = Instance.new("TextButton")
autoDribbleBtn.Size = UDim2.new(1, -24, 0, 40)
autoDribbleBtn.Position = UDim2.new(0, 12, 0, 105)
autoDribbleBtn.Text = "Auto Dribble: OFF"
autoDribbleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
autoDribbleBtn.TextSize = 14
autoDribbleBtn.Font = Enum.Font.GothamBold
autoDribbleBtn.BackgroundColor3 = Color3.fromRGB(42, 42, 46)
autoDribbleBtn.BorderSizePixel = 0
autoDribbleBtn.Parent = guiFrame
Instance.new("UICorner", autoDribbleBtn).CornerRadius = UDim.new(0, 8)

local autoDribbleStroke = Instance.new("UIStroke", autoDribbleBtn)
autoDribbleStroke.Color = Color3.fromRGB(220, 55, 55)
autoDribbleStroke.Thickness = 1.5

-- Nhãn hiển thị tốc độ
local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(1, -24, 0, 20)
speedLabel.Position = UDim2.new(0, 12, 0, 155)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = "Speed: 70"
speedLabel.TextColor3 = Color3.fromRGB(175, 175, 175)
speedLabel.TextSize = 14
speedLabel.Font = Enum.Font.GothamMedium
speedLabel.TextXAlignment = Enum.TextXAlignment.Left
speedLabel.Parent = guiFrame

-- Thanh trượt nền (Slider Background)
local sliderBg = Instance.new("Frame")
sliderBg.Size = UDim2.new(1, -24, 0, 8)
sliderBg.Position = UDim2.new(0, 12, 0, 185)
sliderBg.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
sliderBg.BorderSizePixel = 0
sliderBg.Parent = guiFrame
Instance.new("UICorner", sliderBg).CornerRadius = UDim.new(0, 4)

local sliderStroke = Instance.new("UIStroke", sliderBg)
sliderStroke.Color = Color3.fromRGB(44, 44, 50)
sliderStroke.Thickness = 1

-- Thanh trượt tiến trình (Slider Fill)
local sliderFill = Instance.new("Frame")
sliderFill.Size = UDim2.new(0, 0, 1, 0) 
sliderFill.BackgroundColor3 = Color3.fromRGB(220, 55, 55)
sliderFill.BorderSizePixel = 0
sliderFill.Parent = sliderBg
Instance.new("UICorner", sliderFill).CornerRadius = UDim.new(0, 4)

-- Nút kéo của thanh trượt (Slider Knob)
local sliderKnob = Instance.new("TextButton")
sliderKnob.Size = UDim2.new(0, 16, 0, 16)
sliderKnob.Position = UDim2.new(0, -8, 0.5, -8)
sliderKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
sliderKnob.Text = ""
sliderKnob.BorderSizePixel = 0
sliderKnob.Parent = sliderBg
Instance.new("UICorner", sliderKnob).CornerRadius = UDim.new(1, 0)

-- ==========================================
-- LOGIC ĐIỀU KHIỂN SCRIPT CONTROL BALL
-- ==========================================

local function v67()
    local v70 = 0
    local v71
    while true do
        if (v70 == 1) then
            v63 = Instance.new("BodyVelocity")
            v63.Velocity = Vector3.new(0, 25, 0)
            v70 = 2
        end
        if (v70 == 3) then
            v62 = RunService.Heartbeat:Connect(function(v97)
                local v98 = 0
                local v99, v100, v101, v102
                while true do
                    if (v98 == 0) then
                        if (not v58 or not v61 or not v61.Parent or v59) then
                            if v63 then v63:Destroy(); v63 = nil end
                            if v62 then v62:Disconnect(); v62 = nil end
                            return
                        end
                        v71 = v71 + (85 * v97)
                        v98 = 1
                    end
                    if (v98 == 3) then
                        v61.Velocity = v102 * 85
                        break
                    end
                    if (v98 == 2) then
                        v101 = Vector3.new(humanoidRootPart.Position.X + v99, v60 + 12, humanoidRootPart.Position.Z + v100)
                        v102 = (v101 - v61.Position).unit
                        v98 = 3
                    end
                    if (v98 == 1) then
                        v99 = math.cos(v71) * 5
                        v100 = math.sin(v71) * 5
                        v98 = 2
                    end
                end
            end)
            break
        end
        if (v70 == 0) then
            if (not v61 or v59) then return end
            v71 = 0
            v70 = 1
        end
        if (v70 == 2) then
            v63.MaxForce = Vector3.new(4000, 4000, 4000)
            v63.Parent = v61
            v70 = 3
        end
    end
end

local function v68()
    if not v61 then return end
    if v62 then v62:Disconnect(); v62 = nil end
    if v63 then v63:Destroy(); v63 = nil end
    
    camera.CameraSubject = v61
    local v73 = Instance.new("BodyVelocity")
    v73.MaxForce = Vector3.new(1000000, 1000000, 1000000)
    v73.Parent = v61
    
    local v76
    v76 = RunService.Heartbeat:Connect(function()
        if (not v59 or not v61 or not v61.Parent) then
            v73:Destroy()
            camera.CameraSubject = character
            if v76 then v76:Disconnect() end
            return
        end
        v73.Velocity = camera.CFrame.LookVector * v65
    end)
end

local function ToggleAscend()
    if v58 then 
        v58 = false
        loadedAnimation:Stop()
        if v62 then v62:Disconnect(); v62 = nil end
        if v63 then v63:Destroy(); v63 = nil end
    else 
        v58 = true
        loadedAnimation:Play()
        v61 = v66()
        if v61 then v67() end
    end
end

local function ToggleControl()
    v61 = v61 or v66()
    if not v61 then
        warn("No Ball Found!")
        return
    end
    v59 = not v59
    if v59 then
        v68()
    elseif v58 then
        v67()
    end
end

RunService.Heartbeat:Connect(function()
    if v58 then
        if (humanoidRootPart.Position.Y < v60) then
            humanoidRootPart.Velocity = Vector3.new(0, 25, 0)
        else
            humanoidRootPart.Velocity = Vector3.new(0, 0, 0)
            local v105 = humanoid.MoveDirection
            if (v105.Magnitude > 0) then
                humanoidRootPart.Position = humanoidRootPart.Position + ((v105 * v64) / 10)
            end
        end
    end
end)

-- ==========================================
-- LOGIC ĐIỀU KHIỂN SCRIPT AUTO DRIBBLE
-- ==========================================

local function LoadDribbleAnim(styleName)
    if hasAnimations and AnimationsRequire and AnimationsRequire.Dribbles and AnimationsRequire.Dribbles[styleName] then 
        local animInstance = Instance.new("Animation")
        animInstance.AnimationId = AnimationsRequire.Dribbles[styleName]
        return humanoid:LoadAnimation(animInstance)
    end 
end

local function IsTargetSlidingOrStopped(targetPlayer)
    if targetPlayer ~= player and targetPlayer.Character then 
        local targetChar = targetPlayer.Character 
        local slidingVal = targetChar:FindFirstChild("Values") and targetChar.Values:FindFirstChild("Sliding")
        local targetHum = targetChar:FindFirstChildOfClass("Humanoid")
        return (slidingVal and slidingVal.Value) or (targetHum and targetHum.MoveDirection.Magnitude > 0 and targetHum.WalkSpeed == 0)
    end 
end

local function IsOpponentTeam(targetPlayer)
    return player.Team and targetPlayer.Team and player.Team ~= targetPlayer.Team 
end

local function ExecuteDribble(distance)
    if S.Enabled and character:FindFirstChild("Values") and character.Values:FindFirstChild("HasBall") and character.Values.HasBall.Value then 
        if BallServiceRE then
            BallServiceRE:FireServer()
        end
        
        -- Chạy hoạt ảnh rê bóng nếu nạp thành công Animations
        if hasAnimations then
            local currentStyle = player:WaitForChild("PlayerStats"):WaitForChild("Style").Value 
            local activeAnim = LoadDribbleAnim(currentStyle)
            if activeAnim then 
                activeAnim:Play()
                activeAnim:AdjustSpeed(math.clamp(1 + (10 - distance) / 10, 1, 2))
            end 
        end
        
        local ball = workspace:FindFirstChild("Football")
        if ball then 
            ball.AssemblyLinearVelocity = Vector3.new()
            ball.CFrame = humanoidRootPart.CFrame * CFrame.new(0, -2.5, 0)
        end 
    end 
end

-- Vòng lặp quét đối thủ để kích hoạt Auto Dribble
RunService.Heartbeat:Connect(function()
    if S.Enabled and character and humanoidRootPart then 
        for _, otherPlayer in pairs(Players:GetPlayers()) do 
            if IsOpponentTeam(otherPlayer) and IsTargetSlidingOrStopped(otherPlayer) then 
                local otherRoot = otherPlayer.Character and otherPlayer.Character:FindFirstChild("HumanoidRootPart")
                if otherRoot then 
                    local distance = (otherRoot.Position - humanoidRootPart.Position).Magnitude 
                    if distance < S.range then 
                        ExecuteDribble(distance)
                        break 
                    end 
                end 
            end 
        end 
    end 
end)

-- ==========================================
-- XỬ LÝ SỰ KIỆN GIAO DIỆN & KÉO THẢ GUI
-- ==========================================

-- Tính năng kéo thả GUI chính
local dragging, dragInput, dragStart, startPos
local dragConnection

guiFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = guiFrame.Position
        if dragConnection then dragConnection:Disconnect() end
        dragConnection = input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then 
                dragging = false 
                if dragConnection then 
                    dragConnection:Disconnect()
                    dragConnection = nil 
                end
            end 
        end)
    end
end)

guiFrame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then 
        dragInput = input 
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        guiFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- Sự kiện Click nút Control Ball
toggleBtn.MouseButton1Click:Connect(function()
    controlBallActive = not controlBallActive
    if controlBallActive then
        toggleBtn.Text = "Control Ball: ON"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(26, 74, 36)
        toggleStroke.Color = Color3.fromRGB(100, 255, 150)
    else
        toggleBtn.Text = "Control Ball: OFF"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(42, 42, 46)
        toggleStroke.Color = Color3.fromRGB(220, 55, 55)
        
        if v58 then ToggleAscend() end
        if v59 then ToggleControl() end
    end
end)

-- Hiệu ứng Hover cho nút Control Ball
toggleBtn.MouseEnter:Connect(function()
    TweenService:Create(toggleBtn, TweenInfo.new(0.2), {Size = UDim2.new(1, -20, 0, 42), Position = UDim2.new(0, 10, 0, 54)}):Play()
end)
toggleBtn.MouseLeave:Connect(function()
    TweenService:Create(toggleBtn, TweenInfo.new(0.2), {Size = UDim2.new(1, -24, 0, 40), Position = UDim2.new(0, 12, 0, 55)}):Play()
end)

-- Sự kiện Click nút Auto Dribble
autoDribbleBtn.MouseButton1Click:Connect(function()
    S.Enabled = not S.Enabled
    if S.Enabled then 
        autoDribbleBtn.Text = "Auto Dribble: ON"
        autoDribbleBtn.BackgroundColor3 = Color3.fromRGB(26, 74, 36)
        autoDribbleStroke.Color = Color3.fromRGB(100, 255, 150)
    else 
        autoDribbleBtn.Text = "Auto Dribble: OFF"
        autoDribbleBtn.BackgroundColor3 = Color3.fromRGB(42, 42, 46)
        autoDribbleStroke.Color = Color3.fromRGB(220, 55, 55)
    end 
end)

-- Hiệu ứng Hover cho nút Auto Dribble
autoDribbleBtn.MouseEnter:Connect(function()
    TweenService:Create(autoDribbleBtn, TweenInfo.new(0.2), {Size = UDim2.new(1, -20, 0, 42), Position = UDim2.new(0, 10, 0, 104)}):Play()
end)
autoDribbleBtn.MouseLeave:Connect(function()
    TweenService:Create(autoDribbleBtn, TweenInfo.new(0.2), {Size = UDim2.new(1, -24, 0, 40), Position = UDim2.new(0, 12, 0, 105)}):Play()
end)

-- Xử lý kéo thanh trượt (Slider) tốc độ từ 70 - 360
local sliderDragging = false

local function updateSlider(input)
    local mousePos = input.Position.X
    local bgPosition = sliderBg.AbsolutePosition.X
    local bgWidth = sliderBg.AbsoluteSize.X
    local percentage = math.clamp((mousePos - bgPosition) / bgWidth, 0, 1)
    
    sliderFill.Size = UDim2.new(percentage, 0, 1, 0)
    sliderKnob.Position = UDim2.new(percentage, -8, 0.5, -8)
    
    v65 = math.floor(70 + (percentage * (360 - 70)))
    speedLabel.Text = "Speed: " .. tostring(v65)
end

sliderKnob.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        sliderDragging = true
        updateSlider(input)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if sliderDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        updateSlider(input)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        sliderDragging = false
    end
end)

-- Kết nối sự kiện gõ phím tắt (Chỉ hoạt động khi Control Ball ở trạng thái ON)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if not controlBallActive then return end 
    
    if input.KeyCode == Enum.KeyCode.Z then
        ToggleControl()
    elseif input.KeyCode == Enum.KeyCode.Y then
        ToggleAscend()
    end
end)