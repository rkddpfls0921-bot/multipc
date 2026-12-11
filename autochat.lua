local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TCS = game:GetService("TextChatService")
local RS = game:GetService("ReplicatedStorage")
local VU = game:GetService("VirtualUser")
local p = Players.LocalPlayer
while not p do task.wait() p = Players.LocalPlayer end

local env = (getgenv and getgenv()) or {}
if env.MC_AutoChat_Cleanup then pcall(env.MC_AutoChat_Cleanup) end

local parent = (gethui and gethui()) or p:WaitForChild("PlayerGui")
local conns = {}
local HOTKEY = Enum.KeyCode.J -- 단축키 (바꾸려면 여기만 수정)

-- 설정
local INTERVAL = 60                          -- 몇 초마다 한 줄씩 보낼지
local SAVE_FILE = "MultiControl_AutoChat.txt" -- 적어둔 채팅을 저장할 파일 (실행기가 지원할 때만)
local BTN_X = 20
local BTN_BOTTOM = 60                        -- 연속배트 버튼 바로 아래 칸
local PANEL_BOTTOM = 116                     -- 채팅 창 아래쪽 (연속배트 속도 슬라이더와 안 겹치게 그 위에 띄움)

local gui = Instance.new("ScreenGui")
gui.Name = "MultiControl_AutoChat"
gui.ResetOnSpawn = false
gui.Parent = parent

local btn = Instance.new("TextButton", gui)
btn.Size = UDim2.new(0, 140, 0, 40)
btn.Position = UDim2.new(0, BTN_X, 1, -BTN_BOTTOM)
btn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
btn.TextColor3 = Color3.fromRGB(255, 255, 255)
btn.Text = "자동채팅(" .. HOTKEY.Name .. ") : OFF"
btn.Font = Enum.Font.SourceSansBold
btn.TextSize = 13

-- 채팅 적는 창 (기능을 켜면 버튼 오른쪽 위, 연속배트 슬라이더 위에 나타남)
local panel = Instance.new("Frame", gui)
panel.Size = UDim2.new(0, 260, 0, 190)
panel.Position = UDim2.new(0, BTN_X + 150, 1, -PANEL_BOTTOM - 190)
panel.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
panel.BorderSizePixel = 0
panel.Visible = false

local title = Instance.new("TextLabel", panel)
title.Size = UDim2.new(1, -10, 0, 20)
title.Position = UDim2.new(0, 5, 0, 3)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.fromRGB(180, 180, 180)
title.Font = Enum.Font.SourceSansBold
title.TextSize = 12
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "한 줄에 채팅 하나씩 적으세요 (" .. INTERVAL .. "초마다 순서대로)"

local box = Instance.new("TextBox", panel)
box.Size = UDim2.new(1, -10, 1, -54)
box.Position = UDim2.new(0, 5, 0, 25)
box.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
box.BorderSizePixel = 0
box.TextColor3 = Color3.fromRGB(255, 255, 255)
box.PlaceholderColor3 = Color3.fromRGB(150, 150, 150)
box.PlaceholderText = "예)\n안녕하세요\n같이 놀아요"
box.Text = ""
box.Font = Enum.Font.SourceSans
box.TextSize = 13
box.MultiLine = true
box.ClearTextOnFocus = false
box.TextWrapped = true
box.TextXAlignment = Enum.TextXAlignment.Left
box.TextYAlignment = Enum.TextYAlignment.Top

local status = Instance.new("TextLabel", panel)
status.Size = UDim2.new(1, -10, 0, 22)
status.Position = UDim2.new(0, 5, 1, -25)
status.BackgroundTransparency = 1
status.TextColor3 = Color3.fromRGB(180, 180, 180)
status.Font = Enum.Font.SourceSans
status.TextSize = 12
status.TextXAlignment = Enum.TextXAlignment.Left
status.Text = ""

---------------------------------------------------------------
-- 저장 / 불러오기 (실행기에 writefile/readfile이 있을 때만)
---------------------------------------------------------------
pcall(function()
    if isfile and readfile and isfile(SAVE_FILE) then
        box.Text = readfile(SAVE_FILE)
    end
end)

table.insert(conns, box.FocusLost:Connect(function()
    pcall(function()
        if writefile then writefile(SAVE_FILE, box.Text) end
    end)
end))

---------------------------------------------------------------
-- 채팅 보내기 (새 채팅 / 옛날 채팅 둘 다 지원)
---------------------------------------------------------------
local function getLines()
    local lines = {}
    for line in string.gmatch(box.Text .. "\n", "([^\n]*)\n") do
        line = string.gsub(line, "^%s+", "")
        line = string.gsub(line, "%s+$", "")
        if line ~= "" then table.insert(lines, line) end
    end
    return lines
end

local function sendChat(msg)
    local ok = pcall(function()
        if TCS.ChatVersion == Enum.ChatVersion.TextChatService then
            local channels = TCS:FindFirstChild("TextChannels")
            local general = channels and channels:FindFirstChild("RBXGeneral")
            if not general then error("RBXGeneral 채널 없음") end
            general:SendAsync(msg)
        else
            local events = RS:FindFirstChild("DefaultChatSystemChatEvents")
            local say = events and events:FindFirstChild("SayMessageRequest")
            if not say then error("채팅 이벤트 없음") end
            say:FireServer(msg, "All")
        end
    end)
    return ok
end

---------------------------------------------------------------
-- 켜기/끄기
---------------------------------------------------------------
local chatOn = false
local index = 1
local nextAt = 0
local lastResult = ""

local function toggle()
    chatOn = not chatOn
    btn.Text = "자동채팅(" .. HOTKEY.Name .. ") : " .. (chatOn and "ON" or "OFF")
    btn.BackgroundColor3 = chatOn and Color3.fromRGB(30, 100, 30) or Color3.fromRGB(45, 45, 45)
    panel.Visible = chatOn
    if chatOn then
        index = 1
        nextAt = os.clock() -- 켜자마자 첫 줄 전송
        lastResult = ""
    end
end

table.insert(conns, btn.Activated:Connect(toggle))

---------------------------------------------------------------
-- 잠수 방지: 자동채팅이 켜져 있는 동안 20분 자리비움 강퇴를 막음
-- 로블록스가 자리비움을 감지하면(약 2분 무입력) 가짜 입력을 한 번 넣어 타이머를 초기화
---------------------------------------------------------------
local antiIdleCount = 0
table.insert(conns, p.Idled:Connect(function()
    if not chatOn then return end
    local ok = pcall(function()
        VU:CaptureController()
        VU:ClickButton2(Vector2.new())
    end)
    if ok then
        antiIdleCount += 1
    else
        warn("[AutoChat] 잠수 방지 입력 실패 (이 실행기에서는 VirtualUser를 쓸 수 없을 수 있어요)")
    end
end))
table.insert(conns, UIS.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == HOTKEY then toggle() end
end))

local alive = true
task.spawn(function()
    while alive do
        if chatOn then
            local lines = getLines()
            if #lines == 0 then
                status.Text = "보낼 채팅이 없어요. 위 칸에 적어 주세요."
            else
                if index > #lines then index = 1 end
                -- 채팅을 적는 중에는 보내지 않고 기다림
                if os.clock() >= nextAt and not box:IsFocused() then
                    local msg = lines[index]
                    local ok = sendChat(msg)
                    lastResult = ok and ("보냄 " .. index .. "/" .. #lines) or "전송 실패"
                    index = index % #lines + 1
                    nextAt = os.clock() + INTERVAL
                end
                local left = math.max(0, math.ceil(nextAt - os.clock()))
                status.Text = (antiIdleCount > 0 and ("잠수방지 " .. antiIdleCount .. "회 · ") or "")
                    .. (lastResult ~= "" and (lastResult .. " · ") or "")
                    .. "다음: " .. index .. "번째 줄, " .. left .. "초 후"
            end
        end
        task.wait(0.5)
    end
end)

env.MC_AutoChat_Cleanup = function()
    alive = false
    chatOn = false
    pcall(function()
        if writefile then writefile(SAVE_FILE, box.Text) end
    end)
    for _, c in ipairs(conns) do c:Disconnect() end
    gui:Destroy()
end
