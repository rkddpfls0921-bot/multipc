local BASE = "https://raw.githubusercontent.com/rkddpfls0921-bot/multipc/main/"

-- 괄호 안은 켜기/끄기 단축키 (각 파일 위쪽의 HOTKEY 줄에서 바꿀 수 있음)
local files = {
    "motion.lua",        -- 모션가속(Q) + 모션고정(E)
    "fly.lua",           -- 플라잉(F)
    "speedjump.lua",     -- 스피드업(Z) + 점프높이(X)
    "bright.lua",        -- 필터제거(V)
    "follow.lua",        -- 플레이어추적(T)
    "noclip.lua",        -- 노클립(C)
    "airwalk.lua",       -- 공중걷기(G)
    "batcombo.lua",      -- 연속배트(B) + 핑
    "fling.lua",         -- 플링(U)
    "bringhitbox.lua",   -- 타겟고정(Y)
    "motionsearch.lua",  -- 모션검색(R)
    "autochat.lua",      -- 자동채팅(J)
    "antiafk.lua",       -- 잠수방지(H)
    "respawn.lua",       -- 리스폰고정(P)
    "antiknock.lua",     -- 넉백방지(K)
    "hideui.lua",        -- 버튼 숨기기(M) (기능은 그대로 켜 둔 채 버튼만 숨김)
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
