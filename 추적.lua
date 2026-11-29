local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local rs = game:GetService("RunService")
local p = Players.LocalPlayer
while not p do task.wait() p = Players.LocalPlayer end

local env = (getgenv and getgenv()) or {}
if env.MC_Follow_Cleanup then pcall(env.MC_Follow_Cleanup) end

local parent = (gethui and gethui()) or p:WaitForChild("PlayerGui")
local conns = {}

local gui = Instance.new("ScreenGui")
gui.Name = "MultiControl_Follow"
gui.ResetOnSpawn = false
gui.Parent = parent

local btn = Instance.new("TextButton", gui)
btn.Size = UDim2.new(0, 140, 0, 40)
btn.Position = UDim2.new(1, -160, 0, 270)
btn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
btn.TextColor3 = Color3.fromRGB(255, 255, 255)
btn.Text = "플레이어추적 : OFF"
btn.Font = Enum.Font.SourceSansBold
btn.TextSize = 13

local followWf = Instance.new("Frame", gui)
followWf.Size = UDim2.new(0, 190, 0, 270)
followWf.Position = UDim2.new(1, -360, 0, 270)
followWf.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
followWf.BorderSizePixel = 0
followWf.Visible = false

-- 드래그용 제목 줄
local titleBar = Instance.new("Frame", followWf)
titleBar.Size = UDim2.new(1, 0, 0, 30)
titleBar.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
titleBar.BorderSizePixel = 0
titleBar.Active = true

local wfTitle = Instance.new("TextLabel", titleBar)
wfTitle.Size = UDim2.new(1, 0, 1, 0)
wfTitle.BackgroundTransparency = 1
wfTitle.Text = "== 추적 대상 선택 (드래그) =="
wfTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
wfTitle.TextSize = 12
wfTitle.Font = Enum.Font.SourceSansBold

-- PC: 마우스 좌표는 UIS:GetMouseLocation() 기준으로 계산
local dragging = false
local dragStart, startPos

table.insert(conns, titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = UIS:GetMouseLocation()
        startPos = followWf.Position
    end
end))

table.insert(conns, UIS.InputChanged:Connect(function(input)
    if not dragging then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        local delta = UIS:GetMouseLocation() - dragStart
        followWf.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end))

table.insert(conns, UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end))

local searchBox = Instance.new("TextBox", followWf)
searchBox.Size = UDim2.new(1, -10, 0, 30)
searchBox.Position = UDim2.new(0, 5, 0, 34)
searchBox.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
searchBox.TextColor3 = Color3.fromRGB(255, 255, 255)
searchBox.PlaceholderColor3 = Color3.fromRGB(150, 150, 150)
searchBox.PlaceholderText = "유저 검색 (이름 입력)..."
searchBox.Text = ""
searchBox.TextSize = 13
searchBox.Font = Enum.Font.SourceSans
searchBox.ClearTextOnFocus = false

local scroll = Instance.new("ScrollingFrame", followWf)
scroll.Size = UDim2.new(1, -10, 1, -74)
scroll.Position = UDim2.new(0, 5, 0, 70)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.ScrollBarThickness = 5

local uiList = Instance.new("UIListLayout", scroll)
uiList.SortOrder = Enum.SortOrder.LayoutOrder
uiList.Padding = UDim.new(0, 4)

table.insert(conns, uiList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    scroll.CanvasSize = UDim2.new(0, 0, 0, uiList.AbsoluteContentSize.Y + 10)
end))

local followOn = false
local selectedTarget = nil
local followDistance = 0.5

local refreshFollowList
refreshFollowList = function()
    for _, child in ipairs(scroll:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end

    local autoBtn = Instance.new("TextButton", scroll)
    autoBtn.Size = UDim2.new(1, 0, 0, 32)
    autoBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
    autoBtn.BorderSizePixel = 0
    autoBtn.TextSize = 13
    autoBtn.Font = Enum.Font.SourceSansBold
    autoBtn.LayoutOrder = 0
    if selectedTarget == nil then
        autoBtn.Text = "✔ [자동] 가장 가까운 유저"
        autoBtn.TextColor3 = Color3.fromRGB(0, 255, 0)
    else
        autoBtn.Text = "✖ [자동] 가장 가까운 유저"
        autoBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
    end
    autoBtn.Activated:Connect(function()
        selectedTarget = nil
        refreshFollowList()
    end)

    local searchText = string.lower(searchBox.Text)
    local index = 1
    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= p and other.Parent then
            local playerName = other.Name
            local displayName = other.DisplayName

            if searchText == ""
                or string.find(string.lower(playerName), searchText, 1, true)
                or string.find(string.lower(displayName), searchText, 1, true) then

                local pBtn = Instance.new("TextButton", scroll)
                pBtn.Size = UDim2.new(1, 0, 0, 32)
                pBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
                pBtn.BorderSizePixel = 0
                pBtn.TextSize = 13
                pBtn.Font = Enum.Font.SourceSans
                pBtn.LayoutOrder = index

                if selectedTarget == other then
                    pBtn.Text = "✔ " .. playerName
                    pBtn.TextColor3 = Color3.fromRGB(0, 255, 0)
                else
                    pBtn.Text = "👤 " .. playerName
                    pBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
                end

                pBtn.Activated:Connect(function()
                    selectedTarget = other
                    refreshFollowList()
                end)
                index += 1
            end
        end
    end
end

table.insert(conns, searchBox:GetPropertyChangedSignal("Text"):Connect(refreshFollowList))

table.insert(conns, btn.Activated:Connect(function()
    followOn = not followOn
    btn.Text = followOn and "플레이어추적 : ON" or "플레이어추적 : OFF"
    btn.BackgroundColor3 = followOn and Color3.fromRGB(30, 100, 30) or Color3.fromRGB(45, 45, 45)
    followWf.Visible = followOn
    if followOn then
        searchBox.Text = ""
        refreshFollowList()
    end
end))

table.insert(conns, Players.PlayerAdded:Connect(function()
    if followOn then refreshFollowList() end
end))

table.insert(conns, Players.PlayerRemoving:Connect(function(leaving)
    if leaving == selectedTarget then selectedTarget = nil end
    task.delay(0.1, function()
        if followOn then refreshFollowList() end
    end)
end))

local function aliveHrp(plr)
    local ch = plr and plr.Character
    local tHrp = ch and ch:FindFirstChild("HumanoidRootPart")
    local tHum = ch and ch:FindFirstChildOfClass("Humanoid")
    if tHrp and tHum and tHum.Health > 0 then return tHrp end
    return nil
end

table.insert(conns, rs.RenderStepped:Connect(function(dt)
    if not followOn then return end
    local c = p.Character
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    local hum = c and c:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return end

    -- 선택한 대상이 살아있으면 그 대상, 아니면 가장 가까운 유저
    local targetHrp = selectedTarget and aliveHrp(selectedTarget) or nil

    if not targetHrp then
        local shortest = math.huge
        for _, other in ipairs(Players:GetPlayers()) do
            if other ~= p then
                local oHrp = aliveHrp(other)
                if oHrp then
                    local d = (hrp.Position - oHrp.Position).Magnitude
                    if d < shortest then
                        shortest = d
                        targetHrp = oHrp
                    end
                end
            end
        end
    end

    if targetHrp then
        local alpha = 1 - 0.8 ^ (dt * 60) -- 60FPS 기준 0.2와 동일
        local targetCFrame = targetHrp.CFrame * CFrame.new(0, 0, followDistance)
        hrp.CFrame = hrp.CFrame:Lerp(targetCFrame, alpha)
        hrp.AssemblyLinearVelocity = Vector3.zero
    end
end))

env.MC_Follow_Cleanup = function()
    followOn = false
    for _, c in ipairs(conns) do c:Disconnect() end
    gui:Destroy()
end
