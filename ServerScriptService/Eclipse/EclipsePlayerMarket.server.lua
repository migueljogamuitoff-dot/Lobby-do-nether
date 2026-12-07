--!strict
-- ECLIPSE | Player marketplace with escrow, global listings and offline seller payouts.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local DataStoreService=game:GetService("DataStoreService")
local HttpService=game:GetService("HttpService")
local Workspace=game:GetService("Workspace")
local Catalog=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EclipseCatalog"))
local listingStore=DataStoreService:GetDataStore("EclipsePlayerMarket_v1")
local payoutStore=DataStoreService:GetDataStore("EclipseMarketPayouts_v1")
local folder=ReplicatedStorage:FindFirstChild("EclipseMarket") or Instance.new("Folder")
folder.Name="EclipseMarket";folder.Parent=ReplicatedStorage
local function remote(name:string,className:string)
 local r=folder:FindFirstChild(name) or Instance.new(className);r.Name=name;r.Parent=folder;return r
end
local GetListings=remote("GetListings","RemoteFunction") :: RemoteFunction
local Action=remote("Action","RemoteEvent") :: RemoteEvent
local Notice=remote("Notice","RemoteEvent") :: RemoteEvent
local function api() return _G.EclipseProfileService end
local function readAll()
 local ok,data=pcall(function() return listingStore:GetAsync("active") end)
 return ok and typeof(data)=="table" and data or {}
end
local function notify(p:Player,msg:string) Notice:FireClient(p,msg) end
local function createBooth()
 local root=Workspace:FindFirstChild("EclipseGeneratedWorld")
 local spawn=root and root:FindFirstChild("SpawnLocation",true)
 local pos=spawn and spawn:IsA("BasePart") and spawn.Position+Vector3.new(14,2,0) or Vector3.new(14,4,0)
 local model=Workspace:FindFirstChild("EclipsePlayerMarketBooth")
 if model then return end
 model=Instance.new("Model");model.Name="EclipsePlayerMarketBooth";model.Parent=Workspace
 local base=Instance.new("Part");base.Name="Counter";base.Size=Vector3.new(12,1,7);base.Position=pos; base.Anchored=true;base.Material=Enum.Material.WoodPlanks;base.Color=Color3.fromRGB(105,70,48);base.Parent=model
 local roof=Instance.new("Part");roof.Name="Canopy";roof.Size=Vector3.new(13,0.5,7.5);roof.Position=pos+Vector3.new(0,5,0);roof.Anchored=true;roof.Material=Enum.Material.Fabric;roof.Color=Color3.fromRGB(89,55,118);roof.Parent=model
 local sign=Instance.new("Part");sign.Name="Sign";sign.Size=Vector3.new(8,2,0.3);sign.Position=pos+Vector3.new(0,3.6,-3.7);sign.Anchored=true;sign.Color=Color3.fromRGB(31,23,43);sign.Parent=model
 local sg=Instance.new("SurfaceGui");sg.Face=Enum.NormalId.Front;sg.Parent=sign
 local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,1);label.BackgroundTransparency=1;label.Text="MERCADO DOS AVENTUREIROS";label.TextColor3=Color3.fromRGB(255,225,177);label.Font=Enum.Font.GothamBlack;label.TextScaled=true;label.Parent=sg
 local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Abrir barraca";prompt.ObjectText="Mercado dos jogadores";prompt.MaxActivationDistance=16;prompt.RequiresLineOfSight=false;prompt.Parent=base
 prompt.Triggered:Connect(function(p) folder:SetAttribute("MarketOpenFor_"..p.UserId,true);Notice:FireClient(p,"Mercado aberto. Consulte anúncios ou crie sua barraca.") end)
end
task.spawn(function() local w=Workspace:WaitForChild("EclipseGeneratedWorld",120);if w then task.wait(2);createBooth() end end)
GetListings.OnServerInvoke=function()
 local all=readAll();local result={}
 for id,item in pairs(all) do
  if typeof(item)=="table" and (tonumber(item.ExpiresAt) or 0)>os.time() then
   table.insert(result,{Id=id,ItemId=item.ItemId,Amount=item.Amount,Price=item.Price,Seller=item.SellerName})
  end
 end
 table.sort(result,function(a,b) return a.Price<b.Price end)
 return result
end
local function countSeller(all:any,userId:number)
 local n=0;for _,listing in pairs(all) do if listing.SellerId==userId then n+=1 end end;return n
end
Action.OnServerEvent:Connect(function(player:Player,action:string,payload:any)
 local service=api();if not service or typeof(payload)~="table" then return end
 if action=="Create" then
  local id=payload.ItemId;local amount=math.clamp(math.floor(tonumber(payload.Amount) or 0),1,999)
  local price=math.clamp(math.floor(tonumber(payload.Price) or 0),1,1000000)
  local def=typeof(id)=="string" and (Catalog.Items[id] or Catalog.Weapons[id])
  if not def or not service.GetItemAmount or service.GetItemAmount(player,id)<amount then notify(player,"Você não possui essa quantidade do item.");return end
  if def.Type=="Title" or id=="LaunchFounderTitle" then notify(player,"Títulos exclusivos não podem ser vendidos.");return end
  local all=readAll();if countSeller(all,player.UserId)>=5 then notify(player,"Limite de 5 anúncios ativos por jogador.");return end
  if not service.RemoveItem(player,id,amount) then notify(player,"Não foi possível reservar o item.");return end
  local listingId=HttpService:GenerateGUID(false)
  local listing={ItemId=id,Amount=amount,Price=price,SellerId=player.UserId,SellerName=player.DisplayName,CreatedAt=os.time(),ExpiresAt=os.time()+604800}
  local ok=pcall(function() listingStore:UpdateAsync("active",function(old)
   old=typeof(old)=="table" and old or {};old[listingId]=listing;return old
  end) end)
  if not ok then service.AddItem(player,id,amount);notify(player,"Falha ao publicar; seus itens foram devolvidos.");return end
  notify(player,"Barraca publicada! O anúncio dura 7 dias.")
 elseif action=="Buy" then
  local id=payload.Id;if typeof(id)~="string" then return end
  local all=readAll();local listing=all[id]
  if typeof(listing)~="table" or (tonumber(listing.ExpiresAt) or 0)<=os.time() then notify(player,"Esse anúncio expirou ou não existe.");return end
  if listing.SellerId==player.UserId then notify(player,"Você não pode comprar seu próprio anúncio.");return end
  local removed
  local ok=pcall(function() listingStore:UpdateAsync("active",function(old)
   old=typeof(old)=="table" and old or {};local current=old[id]
   if typeof(current)=="table" and current.SellerId==listing.SellerId and current.ItemId==listing.ItemId then removed=current;old[id]=nil end
   return old
  end) end)
  if not ok or not removed then notify(player,"Outro jogador comprou primeiro.");return end
  if not service.SpendGold(player,listing.Price) then
   pcall(function() listingStore:UpdateAsync("active",function(old) old=typeof(old)=="table" and old or {};old[id]=removed;return old end) end)
   notify(player,"Ouro insuficiente.");return
  end
  if not service.AddItem(player,listing.ItemId,listing.Amount) then
   service.AddGold(player,listing.Price)
   pcall(function() listingStore:UpdateAsync("active",function(old) old=typeof(old)=="table" and old or {};old[id]=removed;return old end) end)
   notify(player,"Falha ao entregar o item; compra estornada.");return
  end
  local seller=Players:GetPlayerByUserId(listing.SellerId)
  if seller then service.AddGold(seller,listing.Price)
  else pcall(function() payoutStore:UpdateAsync("u_"..listing.SellerId,function(old) return (tonumber(old) or 0)+listing.Price end) end) end
  notify(player,"Compra concluída: "..listing.Amount.."x "..listing.ItemId..".")
  if seller then notify(seller,"Sua barraca vendeu "..listing.Amount.."x "..listing.ItemId.." por "..listing.Price.." ouro.") end
 elseif action=="Cancel" then
  local id=payload.Id;if typeof(id)~="string" then return end
  local removed
  pcall(function() listingStore:UpdateAsync("active",function(old)
   old=typeof(old)=="table" and old or {};local current=old[id]
   if typeof(current)=="table" and current.SellerId==player.UserId then removed=current;old[id]=nil end
   return old
  end) end)
  if removed then service.AddItem(player,removed.ItemId,removed.Amount);notify(player,"Anúncio cancelado; item devolvido.") end
 end
end)
Players.PlayerAdded:Connect(function(player)
 task.delay(5,function()
  if not player.Parent then return end
  local amount=0
  local ok=pcall(function() payoutStore:UpdateAsync("u_"..player.UserId,function(old) amount=tonumber(old) or 0;return 0 end) end)
  if ok and amount>0 then local service=api();if service then service.AddGold(player,amount);notify(player,"Você recebeu "..amount.." ouro de vendas offline.") end end
 end)
end)
print("[ECLIPSE] Player marketplace and seller escrow initialized.")
