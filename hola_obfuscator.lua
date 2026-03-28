local function random_name(len)
    local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"
    local name = ""
    for i = 1, len do
        local r = math.random(#chars)
        name = name .. chars:sub(r, r)
    end
    return name
end

local function encode_string(str)
    local out = {}
    for i = 1, #str do
        table.insert(out, "\\" .. string.byte(str, i))
    end
    return table.concat(out)
end

local function obfuscate(code)
    math.randomseed(os.time())

    -- renomear variáveis simples
    local vars = {}
    code = code:gsub("local%s+(%w+)", function(v)
        local new = random_name(8)
        vars[v] = new
        return "local " .. new
    end)

    for k,v in pairs(vars) do
        code = code:gsub(k, v)
    end

    -- codificar strings
    code = code:gsub("\"(.-)\"", function(str)
        return "\"" .. encode_string(str) .. "\""
    end)

    -- junk code
    local junk = ""
    for i=1,5 do
        junk = junk .. "local " .. random_name(6) .. "=" .. math.random(1,9999) .. ";"
    end

    -- wrap com load
    local final = junk .. "loadstring(\"" .. encode_string(code) .. "\")()"

    return final
end

-- uso
local input_file = "input.lua"
local output_file = "output.lua"

local f = io.open(input_file, "r")
local content = f:read("*a")
f:close()

local obf = obfuscate(content)

local out = io.open(output_file, "w")
out:write(obf)
out:close()

print("Obfuscado com Hola Obfuscator")
