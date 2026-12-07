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
            local amount=Random.new():NextInteger(1,3)
            api.AddItem(player,material,amount)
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
