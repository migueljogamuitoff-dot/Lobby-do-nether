--!strict
-- ECLIPSE | Every boss drops its own crafting material; seasonal bosses declare exclusive materials.
local CollectionService=game:GetService("CollectionService")
local Players=game:GetService("Players")
local function materialFor(model:Model)
    local explicit=model:GetAttribute("EclipseBossMaterial")
    if typeof(explicit)=="string" then return explicit end
    local id=model:GetAttribute("MonsterId")
    if id=="AshenWarden" then return "AshenCore" end
    if id=="RuinKnight" then return "BossEssence" end
    return "BossEssence"
end
local function hook(model:Instance)
    if not model:IsA("Model") or model:GetAttribute("EclipseBossMaterialHooked")==true then return end
    local humanoid=model:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    model:SetAttribute("EclipseBossMaterialHooked",true)
    humanoid.Died:Connect(function()
        if model:GetAttribute("EclipseBossMaterialDropped")==true then return end
        model:SetAttribute("EclipseBossMaterialDropped",true)
        local userId=model:GetAttribute("LastDamagerUserId")
        local player=typeof(userId)=="number" and Players:GetPlayerByUserId(userId)
        if not player then return end
        local api=_G.EclipseProfileService
        local material=materialFor(model)
        if api and api.AddItem then
            local minimum=math.max(1,math.floor(tonumber(model:GetAttribute("EclipseBossMaterialMin")) or 1))
            local maximum=math.max(minimum,math.floor(tonumber(model:GetAttribute("EclipseBossMaterialMax")) or 3))
            local amount=Random.new():NextInteger(minimum,maximum)
            api.AddItem(player,material,amount)
            local bonusMaterial=model:GetAttribute("EclipseBossBonusMaterial")
            local bonusChance=math.clamp(tonumber(model:GetAttribute("EclipseBossBonusChance")) or 0,0,1)
            if typeof(bonusMaterial)=="string" and Random.new():NextNumber()<=bonusChance then
                local bonusMin=math.max(1,math.floor(tonumber(model:GetAttribute("EclipseBossBonusMin")) or 1))
                local bonusMax=math.max(bonusMin,math.floor(tonumber(model:GetAttribute("EclipseBossBonusMax")) or 2))
                api.AddItem(player,bonusMaterial,Random.new():NextInteger(bonusMin,bonusMax))
            end
            local remote=game:GetService("ReplicatedStorage"):FindFirstChild("EclipseEvents")
            local notice=remote and remote:FindFirstChild("Notice")
            if notice and notice:IsA("RemoteEvent") then
                notice:FireClient(player,"Material de chefe recebido: "..amount.."x "..material..".")
            end
        end
    end)
end
for _,boss in ipairs(CollectionService:GetTagged("EclipseBoss")) do hook(boss) end
CollectionService:GetInstanceAddedSignal("EclipseBoss"):Connect(function(boss)
    task.defer(hook,boss)
end)
print("[ECLIPSE] Universal boss-material drops online.")
