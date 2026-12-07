--!strict
-- ECLIPSE | Contextual profession action pose for gathering/planting prompts.
local ProximityPromptService=game:GetService("ProximityPromptService")
local Players=game:GetService("Players")
local player=Players.LocalPlayer
local activeToken=0
ProximityPromptService.PromptTriggered:Connect(function(prompt,who)
    if who and who~=player then return end
    local text=(prompt.ActionText or ""):lower()
    local kind=prompt.Parent and prompt.Parent:GetAttribute("GatherKind")
    local planting=text:find("plant",1,true)~=nil or kind=="Herb"
    if not planting and not text:find("coletar",1,true) and not text:find("cortar",1,true)
        and not text:find("minerar",1,true) and not text:find("pescar",1,true) then return end
    local character=player.Character
    if not character then return end
    activeToken+=1
    local token=activeToken
    character:SetAttribute("EclipsePlanting",true)
    task.delay(1.45,function()
        if activeToken==token and character.Parent then character:SetAttribute("EclipsePlanting",false) end
    end)
end)
player.CharacterAdded:Connect(function(character)
    character:SetAttribute("EclipsePlanting",false)
end)
