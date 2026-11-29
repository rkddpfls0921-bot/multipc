-- 스크립트 파일들을 올려 둔 주소 (아이디/저장소 이름을 본인 것으로 바꾸세요)
local BASE = "https://raw.githubusercontent.com/rkddpfls0921-bot/multipc/main/"

local files = {
    "노클립.lua",      -- 모션가속 + 모션고정
    "모션가속.lua",         -- 플라잉
    "스피드, 점프.lua",   -- 스피드업 + 점프높이
    "추적.lua",      -- 필터제거
    "플라잉.lua",      -- 플레이어추적
    "필터제거.lua",      -- 노클립
    "airwalk.lua",     -- 공중걷기
    "batcombo.lua",    -- 연속배트 + 핑
    "BringHitbox.lua",        -- 아이템 드롭
    "fling.lua"
}

for _, name in ipairs(files) do
    task.spawn(function()
        local ok, err = pcall(function()
            loadstring(game:HttpGet(BASE .. name .. "?t=" .. os.time()))()
        end)
        if not ok then
            warn("[MultiControl] " .. name .. " 로드 실패: " .. tostring(err))
        end
    end)
end
