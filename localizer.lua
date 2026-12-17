
-- PokéReader local translation wrapper
-- Automatic language normalization, dictionary validation and fallback.

local source = debug.getinfo(1, "S").source

local plugin_dir = source:sub(1, 1) == "@"
    and source:sub(2):match("^(.*)/[^/]+$")
    or "."

local M = {}

local translations = {}
local fallback_translations = {}

local current_language
local selected_file

local DEBUG = true

local function log(...)
    if DEBUG then
        print("[PokéReader i18n]", ...)
    end
end

-- Available language dictionaries.
local available_languages = {
    af_ZA = true, ar = true, be = true, bg_BG = true,
    bn = true, ca = true, cs = true, cy = true,
    da = true, de = true, el = true, en = true,
    en_GB = true, eo = true, es = true, et = true,
    eu = true, fa = true, fi = true, fr = true,
    ga = true, gl = true, hr = true, hu = true,
    hy = true, ia = true, id = true, ie = true,
    it_IT = true, ja = true, kab = true, ka = true,
    kn = true, ko_KR = true, lt_LT = true, lv = true,
    mk = true, ms = true, nb_NO = true, nl_NL = true,
    nn = true, ["or"] = true, pl = true, pt_BR = true,
    pt_PT = true, ro = true, ro_MD = true, ru = true,
    si = true, sk = true, sl = true, sr = true,
    sv = true, th = true, tr = true, uk = true,
    ur = true, uz = true, vi = true, zh_CN = true,
    zh_TW = true,
}

-- Language aliases.
local aliases = {
    pt = "pt_BR",

    en_US = "en",
    en_AU = "en",
    en_CA = "en",
    en_NZ = "en",

    it = "it_IT",
    nl = "nl_NL",
    ko = "ko_KR",

    nb = "nb_NO",
    no = "nb_NO",

    zh = "zh_CN",
    zh_Hans = "zh_CN",
    zh_SG = "zh_CN",
    zh_Hant = "zh_TW",
    zh_HK = "zh_TW",
    zh_MO = "zh_TW",

    bg = "bg_BG",
    af = "af_ZA",
    lt = "lt_LT",
}

-- Normalize language identifiers.
local function normalizeLanguage(language)
    language = tostring(language or "")

    language = language:gsub("@.*$", "")
    language = language:gsub("%..*$", "")
    language = language:gsub("-", "_")

    local parts = {}

    for part in language:gmatch("[^_]+") do
        parts[#parts + 1] = part
    end

    if #parts == 0 then
        return ""
    end

    parts[1] = parts[1]:lower()

    for i = 2, #parts do
        if #parts[i] == 4 then
            parts[i] = parts[i]:sub(1, 1):upper()
                .. parts[i]:sub(2):lower()
        else
            parts[i] = parts[i]:upper()
        end
    end

    return table.concat(parts, "_")
end

-- Count valid dictionary entries.
local function countEntries(dictionary)
    local count = 0
    local invalid = 0

    for key, value in pairs(dictionary) do
        if type(key) == "string"
            and type(value) == "string"
            and value ~= "" then
            count = count + 1
        else
            invalid = invalid + 1
            log("Entrada inválida:", tostring(key), type(value))
        end
    end

    return count, invalid
end

-- Load and validate a language dictionary.
local function loadLanguage(language)
    local path = plugin_dir .. "/l10n/" .. language .. ".lua"

    log("Carregando arquivo:", path)

    local chunk, err = loadfile(path)

    if not chunk then
        log("ERRO ao localizar arquivo:", tostring(err))
        return nil
    end

    local ok, result = pcall(chunk)

    if not ok then
        log("ERRO ao executar arquivo:", tostring(result))
        return nil
    end

    if type(result) ~= "table" then
        log("ERRO: arquivo não retornou uma tabela:", language)
        return nil
    end

    -- Copy only valid string keys and values.
    local dictionary = {}

    for key, value in pairs(result) do
        if type(key) == "string" and type(value) == "string" then
            dictionary[key] = value
        else
            log("Entrada ignorada:", tostring(key), type(value))
        end
    end

    local count, invalid = countEntries(result)

    log("Dicionário carregado:", language)
    log("Total de entradas válidas:", count)
    log("Entradas inválidas:", invalid)

    return dictionary
end

-- Resolve the best available language.
local function resolveLanguage(language)
    local requested = normalizeLanguage(language)

    log("Idioma recebido:", tostring(language))
    log("Idioma normalizado:", requested)

    if available_languages[requested] then
        return requested, "correspondência exata"
    end

    local alias = aliases[requested]

    if alias and available_languages[alias] then
        return alias, "alias"
    end

    local base = requested:match("^([^_]+)")

    if base and available_languages[base] then
        return base, "idioma base"
    end

    if base then
        local candidates = {}

        for file in pairs(available_languages) do
            if file:match("^" .. base .. "_") then
                candidates[#candidates + 1] = file
            end
        end

        -- Deterministic regional fallback.
        table.sort(candidates)

        if candidates[1] then
            return candidates[1], "variante regional disponível"
        end
    end

    return "en", "fallback padrão"
end

-- Detect system language.
local function detectLanguage()
    local candidates = {
        os.getenv("LC_ALL"),
        os.getenv("LC_MESSAGES"),
        os.getenv("LANG"),
    }

    for _, value in ipairs(candidates) do
        if value and value ~= "" then
            log("Idioma detectado pelo sistema:", value)
            return value
        end
    end

    return "en"
end

-- Set active language.
function M.setLanguage(language)
    local requested = normalizeLanguage(language)

    if requested == "" then
        requested = normalizeLanguage(detectLanguage())
    end

    local resolved, reason = resolveLanguage(requested)

    log("--------------------------------")
    log("Idioma solicitado:", requested)
    log("Arquivo selecionado:", resolved)
    log("Motivo:", reason)

    local loaded = loadLanguage(resolved)

    -- Fallback if selected dictionary cannot be loaded.
    if not loaded and resolved ~= "en" then
        log("Falha no idioma selecionado. Tentando en.lua.")

        resolved = "en"
        loaded = loadLanguage("en")
    end

    translations = loaded or {}

    -- Always load English as secondary fallback.
    if resolved ~= "en" then
        fallback_translations = loadLanguage("en") or {}
    else
        fallback_translations = {}
    end

    current_language = requested
    selected_file = resolved

    local primary_count = countEntries(translations)
    local fallback_count = countEntries(fallback_translations)

    log("Idioma ativo:", current_language)
    log("Arquivo carregado:", selected_file)
    log("Traduções principais:", primary_count)
    log("Traduções fallback:", fallback_count)
    log("Dicionário principal ativo:", next(translations) ~= nil)
    log("--------------------------------")

    return selected_file
end

-- Return requested language.
function M.getLanguage()
    return current_language
end

-- Return loaded dictionary filename.
function M.getLoadedFile()
    return selected_file
end

-- Return active dictionary.
function M.getTranslations()
    return translations
end

-- Return English fallback dictionary.
function M.getFallbackTranslations()
    return fallback_translations
end

-- Translate message.
function M.translate(message)
    if type(message) ~= "string" then
        return message
    end

    -- 1. Search selected dictionary.
    local translated = translations[message]

    if type(translated) == "string" and translated ~= "" then
        return translated
    end

    -- 2. Search English fallback.
    translated = fallback_translations[message]

    if type(translated) == "string" and translated ~= "" then
        log("[FALLBACK EN]", message, "=>", translated)
        return translated
    end

    -- 3. Return original message.
    log("[NÃO ENCONTRADO]", message)

    return message
end

-- Check whether a key exists.
function M.hasTranslation(message)
    if type(message) ~= "string" then
        return false
    end

    local primary = translations[message]

    if type(primary) == "string" and primary ~= "" then
        return true
    end

    local fallback = fallback_translations[message]

    return type(fallback) == "string" and fallback ~= ""
end

-- Get translation statistics.
function M.getStats()
    local primary = countEntries(translations)
    local fallback = countEntries(fallback_translations)

    return {
        language = current_language,
        file = selected_file,
        primary_entries = primary,
        fallback_entries = fallback,
    }
end

-- Initial language detection.
log("Inicializando localizer")

M.setLanguage(detectLanguage())

return setmetatable(M, {
    __call = function(_, message)
        return M.translate(message)
    end,
})
