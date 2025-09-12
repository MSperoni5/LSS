function debug(...)
    if not Config.Debug then return end
    print("[DEBUG] ", ...)
end