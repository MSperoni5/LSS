SERVER = IsDuplicityVersion()
CLIENT = not SERVER

-- table.maxn replacement
function table_maxn(t)
  local max = 0
  for k,v in pairs(t) do
    local n = tonumber(k)
    if n and n > max then max = n end
  end

  return max
end

local modules = {}
function module(rsc, path) -- load a LUA resource file as module
  if path == nil then -- shortcut, can omit the resource parameter
    path = rsc
    rsc = "tunneling"
  end

  local key = rsc..path

  if modules[key] then -- cached module
    return table.unpack(modules[key])
  else
    -- print(rsc)
    -- print(path..".lua")
    local f,err = load(LoadResourceFile(rsc, path..".lua"))
    if f then
      local ar = {pcall(f)}
      if ar[1] then
        table.remove(ar,1)
        modules[key] = ar
        return table.unpack(ar)
      else
        modules[key] = nil
      end
    end
  end
end

-- generate a task metatable (helper to return delayed values with timeout)
--- dparams: default params in case of timeout or empty cbr()
--- timeout: milliseconds, default 5000
function Task(callback, dparams, timeout) 
  if timeout == nil then timeout = 5000 end

  local r = {}
  r.done = false

  local finish = function(params) 
    if not r.done then
      if params == nil then params = dparams or {} end
      r.done = true
      callback(table.unpack(params))
    end
  end

  setmetatable(r, {__call = function(t,params) finish(params) end })
  SetTimeout(timeout, function() finish(dparams) end)

  return r
end

-- Luaoop class

local Luaoop = module("tunneling", "lib/Luaoop")
class = Luaoop.class

-- Luaseq like for FiveM

local function wait(self)
  local rets = Citizen.Await(self.p)
  if not rets then
    if self.r then
      rets = self.r
    else
      error("async wait(): Citizen.Await returned (nil) before the areturn call.")
    end
  end

  return table.unpack(rets, 1, table_maxn(rets))
end

local function areturn(self, ...)
  self.r = {...}
  self.p:resolve(self.r)
end

-- create an async returner or a thread (Citizen.CreateThreadNow)
-- func: if passed, will create a thread, otherwise will return an async returner
function async(func)
  if func then
    Citizen.CreateThreadNow(func)
  else
    return setmetatable({ wait = wait, p = promise.new() }, { __call = areturn })
  end
end