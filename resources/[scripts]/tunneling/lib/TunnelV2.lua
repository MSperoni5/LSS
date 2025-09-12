-- this file describe a two way proxy between the server and the clients (request system)
local IDManager = module("lib/IDManager")

function DumpTable(table, nb)
	if nb == nil then
		nb = 0
	end

	if type(table) == 'table' then
		local s = ''
		for i = 1, nb + 1, 1 do
			s = s .. "    "
		end

		s = '{\n'
		for k,v in pairs(table) do
			if type(k) ~= 'number' then k = '"'..k..'"' end
			for i = 1, nb, 1 do
				s = s .. "    "
			end
			s = s .. '['..k..'] = ' .. DumpTable(v, nb + 1) .. ',\n'
		end

		for i = 1, nb, 1 do
			s = s .. "    "
		end

		return s .. '}'
	else
		return tostring(table)
	end
end

local ignoreEvents = {
	["InitInventories"] = true
}


local TriggerRemoteEvent = nil
local RegisterLocalEvent = nil
if SERVER then

    TriggerRemoteEvent = TriggerClientEvent
    RegisterLocalEvent = RegisterServerEvent

else
	TriggerRemoteEvent = TriggerServerEvent
	RegisterLocalEvent = RegisterNetEvent
end

local Tunnel = {}


local function tunnel_resolve(itable,key)
  local mtable = getmetatable(itable)
  local iname = mtable.name
  local ids = mtable.tunnel_ids
  local callbacks = mtable.tunnel_callbacks
  local identifier = mtable.identifier

  local fname = key
  local no_wait = false
  if string.sub(key,1,1) == "_" then
    fname = string.sub(key,2)
    no_wait = true
  end

  local fcall = function(...)
    local args = {...}

    local r = nil
    local dest = nil
    if SERVER then
		dest = args[1]
		args = table.unpack(args, 2, table_maxn(args))
		if dest >= 0 and not no_wait then
			r = async()
		end
    elseif not no_wait then
      	r = async()
    end

    -- send request
    local rid = -1
    if r then
		rid = ids:gen()
		callbacks[rid] = r
    end

    if SERVER then
     	TriggerRemoteEvent(iname..":tunnel_req", dest,fname,args,identifier,rid)
    else
        TriggerRemoteEvent(iname..":tunnel_req", fname, args, identifier, rid)
    end

    if r then
      	return r:wait()
    end
  end

  itable[key] = fcall
  return fcall
end


function Tunnel.bindInterface(name,interface)
	RegisterLocalEvent(name..":tunnel_req")
	AddEventHandler(name..":tunnel_req",function(member,args,identifier,rid) 
		local src = source
		local f = interface[member]
		local rets = {}
		if type(f) == "function" then -- call bound function

			if ignoreEvents[member] then
				goto skip
			end

			::skip::

			rets = {f(table.unpack(args, 1, table_maxn(args)))}
			-- CancelEvent() -- cancel event doesn't seem to cancel the event for the other handlers, but if it does, uncomment this
		end

		if rid >= 0 then
			if SERVER then
				TriggerRemoteEvent(name..":"..identifier..":tunnel_res", src, rid, rets)
			else
				TriggerRemoteEvent(name..":"..identifier..":tunnel_res",rid, rets)
			end
		end
	end)
end

function Tunnel.getInterface(name,identifier)
	if not identifier then identifier = GetCurrentResourceName() end
	
	local ids = IDManager()
	local callbacks = {}

	local r = setmetatable({},{ __index = tunnel_resolve, name = name, tunnel_ids = ids, tunnel_callbacks = callbacks, identifier = identifier })

	RegisterLocalEvent(name..":"..identifier..":tunnel_res")
	AddEventHandler(name..":"..identifier..":tunnel_res",function(rid,args)

		local callback = callbacks[rid]
		if callback then   
			ids:free(rid)
			callbacks[rid] = nil
			callback(table.unpack(args, 1, table_maxn(args)))    
		end
	end)

	return r
end

return Tunnel