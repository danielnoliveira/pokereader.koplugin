
-- PokéReader - Pokémon para KOReader
-- MVP: encontros automáticos, Pokédex, equipe, XP, níveis e conquistas.

local DataStorage = require("datastorage")
local InfoMessage = require("ui/widget/infomessage")
local LuaSettings = require("luasettings")
local UIManager = require("ui/uimanager")
local WidgetContainer = require("ui/widget/container/widgetcontainer")
local Menu = require("ui/widget/menu")
local ConfirmBox = require("ui/widget/confirmbox")
local lfs = require("libs/libkoreader-lfs")
local ImageWidget     = require("ui/widget/imagewidget")
local TextBoxWidget   = require("ui/widget/textboxwidget")
local HorizontalGroup = require("ui/widget/horizontalgroup")
local CenterContainer = require("ui/widget/container/centercontainer")
local FrameContainer  = require("ui/widget/container/framecontainer")
local InputContainer  = require("ui/widget/container/inputcontainer")
local Screen          = require("device").screen
local Font          = require("ui/font")
local HorizontalSpan = require("ui/widget/horizontalspan")
local VerticalGroup = require("ui/widget/verticalgroup")
local VerticalSpan = require("ui/widget/verticalspan")
local Blitbuffer = require("ffi/blitbuffer")
local _ = require("localizer")

local Pokereader = WidgetContainer:extend{
    name = "pokereader",
    settings_file = DataStorage:getSettingsDir() .. "/pokereader.lua",
}

local TEAM_SIZE = 6
local XP_PER_PAGE = 2
local DEFAULT_INTERVAL = 20
local MIN_INTERVAL = 10
local MAX_INTERVAL = 100

local INTERVAL_OPTIONS = {
    10, 20, 30, 40, 50, 60, 70, 80, 90, 100,
}

local ACHIEVEMENTS = {
    { id = "capture_1", title = "First Partner", target = 1 },
    { id = "capture_10", title = "Beginner Trainer", target = 10 },
    { id = "capture_25", title = "Collector", target = 25 },
    { id = "capture_50", title = "Experienced Trainer", target = 50 },
    { id = "capture_100", title = "Pokémon Veteran", target = 100 },
    { id = "capture_200", title = "Specialist", target = 200 },
    { id = "capture_300", title = "Regional Master", target = 300 },
    { id = "capture_400", title = "Grand Collector", target = 400 },
    { id = "capture_500", title = "Legendary Trainer", target = 500 },
    { id = "capture_600", title = "Pokémon Explorer", target = 600 },
    { id = "capture_700", title = "Diversity Master", target = 700 },
    { id = "capture_800", title = "Pokédex Guardian", target = 800 },
    { id = "capture_900", title = "Almost a Legend", target = 900 },
    { id = "capture_1000", title = "Extraordinary Collection", target = 1000 },
    { id = "pokemon_master", title = "Pokémon Master", target = 0 },
    { id = "pages_100", title = "Curious Reader", target = 100, field = "pages" },
    { id = "pages_1000", title = "Relentless Reader", target = 1000, field = "pages" },
    { id = "pages_5000", title = "Walking Library", target = 5000, field = "pages" },
    { id = "get_all_achievements", title = "Supreme PokéReader Master", target = 0, field = "achievements" },
    -- { id = "team_full", title = "Time Completo", target = 6, field = "team" },
    -- { id = "level_10", title = "Treinamento Intenso", target = 10, field = "highest_level" },
}

local LANGUAGE_OPTIONS = {
    { code = "af_ZA", name = "Afrikaans" },
    { code = "ar", name = "Arabic" },
    { code = "be", name = "Belarusian" },
    { code = "bg_BG", name = "Bulgarian" },
    { code = "bn", name = "Bengali" },
    { code = "ca", name = "Catalan" },
    { code = "cs", name = "Czech" },
    { code = "cy", name = "Welsh" },
    { code = "da", name = "Danish" },
    { code = "de", name = "German" },
    { code = "el", name = "Greek" },
    { code = "en", name = "English" },
    { code = "en_GB", name = "English (United Kingdom)" },
    { code = "eo", name = "Esperanto" },
    { code = "es", name = "Spanish" },
    { code = "et", name = "Estonian" },
    { code = "eu", name = "Basque" },
    { code = "fa", name = "Persian" },
    { code = "fi", name = "Finnish" },
    { code = "fr", name = "French" },
    { code = "ga", name = "Irish" },
    { code = "gl", name = "Galician" },
    { code = "hi", name = "Hindi" },
    { code = "hr", name = "Croatian" },
    { code = "hu", name = "Hungarian" },
    { code = "hy", name = "Armenian" },
    { code = "ia", name = "Interlingua" },
    { code = "id", name = "Indonesian" },
    { code = "ie", name = "Interlingue" },
    { code = "it_IT", name = "Italian" },
    { code = "ja", name = "Japanese" },
    { code = "kab", name = "Kabyle" },
    { code = "ka", name = "Georgian" },
    { code = "kn", name = "Kannada" },
    { code = "ko_KR", name = "Korean" },
    { code = "lt_LT", name = "Lithuanian" },
    { code = "lv", name = "Latvian" },
    { code = "mk", name = "Macedonian" },
    { code = "ms", name = "Malay" },
    { code = "nb_NO", name = "Norwegian Bokmål" },
    { code = "nl_NL", name = "Dutch" },
    { code = "nn", name = "Norwegian Nynorsk" },
    { code = "or", name = "Odia" },
    { code = "pl", name = "Polish" },
    { code = "pt_BR", name = "Português (Brasil)" },
    { code = "pt_PT", name = "Português (Portugal)" },
    { code = "ro", name = "Romanian" },
    { code = "ro_MD", name = "Romanian (Moldova)" },
    { code = "ru", name = "Russian" },
    { code = "si", name = "Sinhala" },
    { code = "sk", name = "Slovak" },
    { code = "sl", name = "Slovenian" },
    { code = "sr", name = "Serbian" },
    { code = "sv", name = "Swedish" },
    { code = "th", name = "Thai" },
    { code = "tr", name = "Turkish" },
    { code = "uk", name = "Ukrainian" },
    { code = "ur", name = "Urdu" },
    { code = "uz", name = "Uzbek" },
    { code = "vi", name = "Vietnamese" },
    { code = "zh_CN", name = "Chinese (Simplified)" },
    { code = "zh_TW", name = "Chinese (Traditional)" },
}

local function number(value)
    return tonumber(value) or 0
end

local function trim(value)
    return (tostring(value or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

-- A forma vazia (incluindo o valor " " do CSV) mantém a chave antiga:
-- "001". Formas diferentes recebem chaves independentes: "001|alola".
local function pokemonKey(id, form)
    if type(id) == "table" then
        form = id.form
        id = id.id
    end

    local base = tostring(id)
    local normalized_form = trim(form):lower()

    if normalized_form == "" then
        return base
    end

    return base .. "|" .. normalized_form
end

local function pokemonFormLabel(form)
    local value = trim(form)
    return value ~= "" and value or "Padrão"
end

local function formFilename(form)
    local value = trim(form):lower()
    if value == "" then
        return nil
    end

    value = value:gsub("%s+", "-")
    value = value:gsub("[^%w%-_]", "")
    return value ~= "" and value or nil
end

-- Parser CSV que respeita campos entre aspas.
local function parseCSVLine(line)
    local result = {}
    local field = ""
    local inside_quotes = false
    local i = 1

    while i <= #line do
        local char = line:sub(i, i)

        if char == '"' then
            if inside_quotes and line:sub(i + 1, i + 1) == '"' then
                field = field .. '"'
                i = i + 1
            else
                inside_quotes = not inside_quotes
            end
        elseif char == "," and not inside_quotes then
            table.insert(result, field)
            field = ""
        else
            field = field .. char
        end

        i = i + 1
    end

    table.insert(result, field)
    return result
end

local function defaultProgress()
    return {
        pokemon = {},
        team = {},
        pages = 0,
        total_xp = 0,
        encounters = 0,
        captures = 0,
        duplicates = 0,
        empty_encounters = 0,
        pages_since_encounter = 0,
        encounters_since_rare = 0,
        unlocked_achievements = {},
        last_page = nil,
        last_doc = nil,
    }
end

function Pokereader:init()
    self.settings = LuaSettings:open(self.settings_file)

    self.config = self.settings:readSetting("config", {
        encounter_interval = DEFAULT_INTERVAL,
        capture_mode = "automatic",
    })

    if self.config.language and self.config.language ~= "" then
        _.setLanguage(self.config.language)
    end

    self.progress_dir = DataStorage:getDataDir() .. "/data/pokereader"
    self.progress_file = self.progress_dir .. "/pokemon_progress.lua"

    if lfs.attributes(self.progress_dir, "mode") ~= "directory" then
        lfs.mkdir(self.progress_dir)
    end

    self.progress_settings = LuaSettings:open(self.progress_file)
    self.data = self.progress_settings:readSetting("progress", nil)
        or defaultProgress()

    self.data.pokemon = self.data.pokemon or {}
    self.data.team = self.data.team or {}
    for index, id in ipairs(self.data.team) do
        self.data.team[index] = tostring(id)
    end
    self.data.unlocked_achievements =
        self.data.unlocked_achievements or {}

    self.pokemon_data_dir = self.path .. "/pokemon_data"
    self.csv_file = self.pokemon_data_dir .. "/pokemon.csv"
    self.sprites_dir = self.pokemon_data_dir .. "/sprites"

    self.pokemon_list = {}
    self.pokemon_by_id = {}

    self:loadPokemonCSV()

    math.randomseed(os.time())

    self.ui.menu:registerToMainMenu(self)
end

function Pokereader:save()
    self.progress_settings:saveSetting("progress", self.data)
    self.progress_settings:flush()

    self.settings:saveSetting("config", self.config)
    self.settings:flush()
end
function Pokereader:loadPokemonCSV()
    local file = io.open(self.csv_file, "r")

    if not file then
        self.csv_error = string.format(
            _("Unable to open:\n%s"),
            self.csv_file
        )
        return
    end

    local header_line = file:read("*l")

    if not header_line then
        file:close()
        self.csv_error = _("The pokemon.csv file is empty.")
        return
    end

    header_line = header_line:gsub("^\239\187\191", "")
    local headers = parseCSVLine(header_line)
    local header_map = {}

    for index, name in ipairs(headers) do
        header_map[name] = index
    end

    local required = {
        "ID", "Name", "Form", "Type1", "Type2",
        "Total", "HP", "Attack", "Defense",
        "Sp. Atk", "Sp. Def", "Speed", "Generation",
    }

    for key, name in ipairs(required) do
        if not header_map[name] then
            file:close()
            self.csv_error = string.format(
                _("Missing CSV column: %s"),
                name
            )
            return
        end
    end

    for line in file:lines() do
        if line ~= "" then
            local values = parseCSVLine(line)

            local function get(name)
                return values[header_map[name]] or ""
            end

            local pokemon = {
                id = number(get("ID")),
                name = get("Name"),
                form = get("Form"),
                type1 = get("Type1"),
                type2 = get("Type2"),
                total = number(get("Total")),
                hp = number(get("HP")),
                attack = number(get("Attack")),
                defense = number(get("Defense")),
                sp_attack = number(get("Sp. Atk")),
                sp_defense = number(get("Sp. Def")),
                speed = number(get("Speed")),
                generation = number(get("Generation")),
            }

            if pokemon.id > 0 and pokemon.name ~= "" then
                local key = pokemonKey(pokemon)

                -- Avoid exact ID+form duplicates while preserving distinct forms.
                if not self.pokemon_by_id[key] then
                    table.insert(self.pokemon_list, pokemon)
                    self.pokemon_by_id[key] = pokemon
                end
            end
        end
    end

    file:close()

    table.sort(self.pokemon_list, function(a, b)
        if a.id ~= b.id then
            return a.id < b.id
        end
        return trim(a.form):lower() < trim(b.form):lower()
    end)
end

function Pokereader:getPokemonName(id, form)
    local key
    if type(id) == "table" then
        key = pokemonKey(id)
    elseif form ~= nil then
        key = pokemonKey(id, form)
    else
        -- Também aceita diretamente uma chave composta, usada pelo time.
        key = tostring(id)
    end

    local pokemon = self.pokemon_by_id[key]
    if pokemon then
        local form_label = trim(pokemon.form)
        if form_label ~= "" then
            return pokemon.name .. " (" .. form_label .. ")"
        end
        return pokemon.name
    end

    return "Pokémon #" .. tostring(id)
end

function Pokereader:getSpritePath(pokemon_or_id, form)
    local id
    if type(pokemon_or_id) == "table" then
        id = pokemon_or_id.id
        form = pokemon_or_id.form
    else
        id = tonumber(pokemon_or_id) or pokemon_or_id
    end

    local base_filename
    if tonumber(id) and tonumber(id) < 1000 then
        base_filename = string.format("%03d.png", tonumber(id))
    else
        base_filename = tostring(id) .. ".png"
    end

    local base_path = self.sprites_dir .. "/" .. base_filename
    local suffix = formFilename(form)

    if suffix then
        local stem = base_filename:gsub("%.png$", "")
        local form_path = self.sprites_dir .. "/" .. stem .. "-" .. suffix .. ".png"

        local attributes = lfs.attributes(form_path)

        if attributes then
            return form_path
        else
            print("File not founded")
        end
    end

    -- Se não houver sprite específico da forma, usa o sprite base.
    return base_path
end

function Pokereader:getRegisteredCount()
    local count = 0

    for _ in pairs(self.data.pokemon) do
        count = count + 1
    end

    return count
end

function Pokereader:getTeamCount()
    return #self.data.team
end

function Pokereader:getHighestLevel()
    local highest = 1

    for key, pokemon in pairs(self.data.pokemon) do
        highest = math.max(highest, pokemon.level or 1)
    end

    return highest
end

function Pokereader:getXPNeeded(level)
    return level * 100
end

function Pokereader:updatePokemonStats(pokemon_id)
    local key = tostring(pokemon_id)
    local base = self.pokemon_by_id[key]
    local progress = self.data.pokemon[key]

    if not base or not progress then
        return
    end

    local growth = (progress.level or 1) - 1

    -- Crescimento simplificado: um ponto por nível.
    -- Pode ser substituído por fórmulas específicas dos jogos Pokémon.
    progress.stats = {
        hp = base.hp + growth,
        attack = base.attack + growth,
        defense = base.defense + growth,
        sp_attack = base.sp_attack + growth,
        sp_defense = base.sp_defense + growth,
        speed = base.speed + growth,
    }
end

function Pokereader:addXP(pokemon_id, amount)
    local key = tostring(pokemon_id)
    local progress = self.data.pokemon[key]

    if not progress then
        return
    end

    progress.xp = (progress.xp or 0) + amount

    while progress.xp >= self:getXPNeeded(progress.level) do
        progress.xp = progress.xp - self:getXPNeeded(progress.level)
        progress.level = progress.level + 1
        local message = string.format(
            _("%s reached level %d!"),
            pokemon.id,
            pokemon.level
        )
        UIManager:show(InfoMessage:new{
            text =  message
        })
    end

    self:updatePokemonStats(pokemon_id)
end

function Pokereader:giveTeamXP(pages)
    local total = pages * XP_PER_PAGE

    for key, id in ipairs(self.data.team) do
        self:addXP(id, total)
    end

    self.data.total_xp = (self.data.total_xp or 0) + total * #self.data.team
end

function Pokereader:getRarityWeight(pokemon)
    -- O CSV não informa a raridade oficial.
    -- Total é usado como aproximação de raridade.
    local total = pokemon.total

    if total >= 600 then
        return 0.15
    elseif total >= 550 then
        return 0.30
    elseif total >= 500 then
        return 0.50
    elseif total >= 450 then
        return 0.75
    elseif total >= 400 then
        return 1.00
    else
        return 1.50
    end
end

function Pokereader:chooseEncounter()
    if #self.pokemon_list == 0 then
        return nil
    end

    -- Chance de encontro vazio: começa em 3%.
    -- Diminui gradualmente se vários encontros forem vazios.
    local empty_chance = math.max(
        0,
        3 - (self.data.empty_encounters or 0) * 0.5
    )

    if math.random(1, 10000) <= empty_chance * 100 then
        self.data.empty_encounters =
            (self.data.empty_encounters or 0) + 1
        return nil
    end

    local pool = {}
    local total_weight = 0
    local rare_pity = math.min(
        self.data.encounters_since_rare or 0,
        30
    )

    for key, pokemon in ipairs(self.pokemon_list) do
        local weight = self:getRarityWeight(pokemon)

        -- Proteção contra azar: espécies de maior Total
        -- recebem peso crescente após encontros sem raros.
        if pokemon.total >= 550 then
            weight = weight * (1 + rare_pity * 0.05)
        end

        table.insert(pool, {
            pokemon = pokemon,
            weight = weight,
        })

        total_weight = total_weight + weight
    end

    local roll = math.random() * total_weight
    local accumulated = 0

    for key, entry in ipairs(pool) do
        accumulated = accumulated + entry.weight

        if roll <= accumulated then
            if entry.pokemon.total >= 550 then
                self.data.encounters_since_rare = 0
            else
                self.data.encounters_since_rare =
                    (self.data.encounters_since_rare or 0) + 1
            end

            return entry.pokemon
        end
    end

    return pool[#pool].pokemon
end

function Pokereader:checkAchievements()
    local registered = self:getRegisteredCount()
    local values = {
        captures = self.data.captures or 0,
        pages = self.data.pages or 0,
        team = self:getTeamCount(),
        highest_level = self:getHighestLevel(),
    }
    local check_unlocked_achievements = false
    for key, achievement in ipairs(ACHIEVEMENTS) do
        if not self.data.unlocked_achievements[achievement.id] then
            local unlocked = false

            if achievement.id == "pokemon_master" then
                unlocked = registered >= #self.pokemon_list
                    and #self.pokemon_list > 0
            elseif achievement.id == "get_all_achievements" then
                check_unlocked_achievements = true
            elseif achievement.field then
                unlocked = (values[achievement.field] or 0)
                    >= achievement.target
            else
                unlocked = (self.data.captures or 0)
                    >= achievement.target
            end

            if unlocked then
                self.data.unlocked_achievements[achievement.id] = true

                UIManager:show(InfoMessage:new{
                    text = _("ACHIEVEMENT UNLOCKED!") .. "\n\n"
                        .. _(achievement.title),
                })
            end
        end
    end
    local totalUnlockedAchievements = 0

    for key, unlocked in pairs(self.data.unlocked_achievements) do
        if unlocked == true then
            totalUnlockedAchievements = totalUnlockedAchievements + 1
        end
    end

    local totalAchievements = #ACHIEVEMENTS

    if totalUnlockedAchievements == totalAchievements - 1 then
        if not self.data.unlocked_achievements["get_all_achievements"] then
            self.data.unlocked_achievements["get_all_achievements"] = true

            UIManager:show(InfoMessage:new{
                text = _("ACHIEVEMENT UNLOCKED!") .. "\n\n"
                    .. _(achievement.title),
            })
        end
    end
end

function Pokereader:capturePokemon(pokemon)
    if not pokemon then
        self:save()
        return
    end

    self.data.encounters = (self.data.encounters or 0) + 1

    local key = pokemonKey(pokemon)
    local existing = self.data.pokemon[key]

    if existing then
        existing.copies = (existing.copies or 1) + 1
        self.data.duplicates = (self.data.duplicates or 0) + 1
    else
        self.data.pokemon[key] = {
            level = 1,
            xp = 0,
            copies = 1,
            caught_at = os.time(),
            stats = {},
        }

        self:updatePokemonStats(key)
        self.data.captures = (self.data.captures or 0) + 1
    end

    self:checkAchievements()
    self:save()

    -- Localiza o sprite.
    local spritePath = self:getSpritePath(pokemon)
    local hasSprite = false

    if spritePath then
        local f = io.open(spritePath, "rb")
        if f then
            f:close()
            hasSprite = true
        end
    end

    -- Monta título e informações.
    local title
    local info

    if existing then
        title = _("POKÉMON ALREADY OWNED")

        info = self:getPokemonName(key)
            .. "\n"
            .. string.format(_("No. %d"), pokemon.id)
            .. "\n\n"
            .. _("You already own this Pokémon.")
            .. "\n\n"
            .. string.format(
                _("Copies: %d"),
                self.data.pokemon[key].copies
            )
    else
        title = _("NEW POKÉMON!")

        info = self:getPokemonName(key)
            .. "\n"
            .. string.format(_("No. %d"), pokemon.id)
            .. "\n"
            .. string.format(
                _("Form: %s"),
                pokemonFormLabel(pokemon.form)
            )
            .. "\n\n"
            .. _("New Pokémon added to your Pokédex. Congratulations!")
            .. "\n\n"
            .. string.format(_("Level: %d"), 1)
            .. "\n"
            .. string.format(_("XP: %d"), 0)
    end

    -- Conteúdo vertical: título, sprite e informações.
    local content

    if hasSprite then
        content = VerticalGroup:new{
            align = "center",

            TextBoxWidget:new{
                text = title,
                face = Font:getFace("cfont", 20),
                width = Screen:scaleBySize(280),
            },

            VerticalSpan:new{
                height = Screen:scaleBySize(12),
            },

            ImageWidget:new{
                file = spritePath,
                width = Screen:scaleBySize(180),
                height = Screen:scaleBySize(180),
                alpha = true,
            },

            VerticalSpan:new{
                height = Screen:scaleBySize(12),
            },

            TextBoxWidget:new{
                text = info,
                face = Font:getFace("cfont", 16),
                width = Screen:scaleBySize(280),
            },
        }
    else
        content = VerticalGroup:new{
            align = "center",

            TextBoxWidget:new{
                text = title,
                face = Font:getFace("cfont", 20),
                width = Screen:scaleBySize(280),
            },

            VerticalSpan:new{
                height = Screen:scaleBySize(12),
            },

            TextBoxWidget:new{
                text = info,
                face = Font:getFace("cfont", 16),
                width = Screen:scaleBySize(280),
            },
        }
    end

    -- Cria o diálogo.
    local dialog = InputContainer:new{
        dimen = Screen:getSize(),
    }

    dialog[1] = CenterContainer:new{
        dimen = Screen:getSize(),

        FrameContainer:new{
            padding = Screen:scaleBySize(12),
            margin = Screen:scaleBySize(4),
            background = Blitbuffer.COLOR_WHITE,

            -- IMPORTANTE: conteúdo como argumento posicional.
            content,
        },
    }

    -- Tocar na tela fecha o diálogo.
    dialog:registerTouchZones({
        {
            id = "close",
            ges = "tap",
            screen_zone = {
                ratio_x = 0,
                ratio_y = 0,
                ratio_w = 1,
                ratio_h = 1,
            },
            handler = function()
                UIManager:close(dialog)
                return true
            end,
        },
    })

    UIManager:show(dialog)
    UIManager:setDirty(dialog, "full")
end


function Pokereader:processEncounter()
    self.data.pages_since_encounter = 0

    local pokemon = self:chooseEncounter()

    -- Se não houver Pokémon, não mostramos nada.
    if not pokemon then
        self:save()
        return
    end

    self:capturePokemon(pokemon)
end

function Pokereader:onReaderReady()
    if not self.document then
        return
    end

    local props = self.ui.doc_props or {}
    local doc = props.display_title or props.title or "livro"

    if self.data.last_doc ~= doc then
        self.data.last_doc = doc
        self.data.last_page = nil
        self:save()
    end
end

function Pokereader:onPageUpdate(page)
    if not self.document or type(page) ~= "number" then
        return
    end

    if self.data.last_page == nil then
        self.data.last_page = page
        self:save()
        return
    end

    if page > self.data.last_page then
        -- Limita saltos grandes para evitar XP artificial.
        local delta = math.min(page - self.data.last_page, 3)

        self.data.pages = (self.data.pages or 0) + delta
        self.data.pages_since_encounter =
            (self.data.pages_since_encounter or 0) + delta

        self:giveTeamXP(delta)

        while self.data.pages_since_encounter
            >= self.config.encounter_interval do
            self:processEncounter()
        end

        self:checkAchievements()
    end

    self.data.last_page = page
    self:save()
end



function Pokereader:showMenu(title, items)
    self.menu_instance = Menu:new{
        title = title,
        item_table = items,
        is_popout = false,
    }

    UIManager:show(self.menu_instance)
end



function Pokereader:showMainMenu()
    self:showMenu("PokéReader", {
        -- to future
        -- {
        --     text = "My team",
        --     callback = function() self:showTeam() end,
        -- },
        {
            text = _("General status"),
            callback = function() self:showGeneralStatus() end,
        },
        {
            text = _("Pokédex"),
            callback = function() self:showPokedex() end,
        },
        {
            text = _("Settings"),
            callback = function() self:showSettings() end,
        },
        {
            text = _("Achievements"),
            callback = function() self:showAchievements() end,
        },
        {
            text = _("Help"),
            callback = function() self:showHelp() end,
        },
    })
end


function Pokereader:showTeam()
    local items = {}

    for key, raw_key in ipairs(self.data.team) do
        local key = tostring(raw_key)
        local progress = self.data.pokemon[key]

        table.insert(items, {
            text = self:getPokemonName(key)
                .. " - Nv. " .. (progress and progress.level or 1)
                .. " (remover)",

            keep_menu_open = true,

            callback = function()
                for index, team_key in ipairs(self.data.team) do
                    if tostring(team_key) == key then
                        table.remove(self.data.team, index)
                        break
                    end
                end

                self:save()

                if self.team_menu then
                    UIManager:close(self.team_menu)
                    self.team_menu = nil
                end

                self:showTeam()
            end,
        })
    end

    table.insert(items, {
        text = "Adicionar Pokémon ao time",
        keep_menu_open = true,
        callback = function()
            self:showTeamSelection()
        end,
    })

    if #self.data.team == 0 then
        table.insert(items, {
            text = "Seu time está vazio. Capture Pokémon para começar.",
            enabled = false,
        })
    end

    self.team_menu = Menu:new{
        title = "My team (" .. #self.data.team .. "/6)",
        item_table = items,
    }

    UIManager:show(self.team_menu)
end

function Pokereader:showTeamSelection()
    self.data.team = self.data.team or {}
    self.data.pokemon = self.data.pokemon or {}

    -- A seleção temporária guarda chaves ID+forma, não apenas o número.
    local selected_team = {}
    for key, key in ipairs(self.data.team) do
        table.insert(selected_team, tostring(key))
    end

    local function isSelected(key)
        for key, selected_key in ipairs(selected_team) do
            if selected_key == key then
                return true
            end
        end
        return false
    end

    local function countSelected()
        return #selected_team
    end

    local pokemon_keys = {}
    for key in pairs(self.data.pokemon) do
        if self.pokemon_by_id[tostring(key)] then
            table.insert(pokemon_keys, tostring(key))
        end
    end

    table.sort(pokemon_keys, function(a, b)
        local pa = self.pokemon_by_id[a]
        local pb = self.pokemon_by_id[b]
        if pa.id ~= pb.id then
            return pa.id < pb.id
        end
        return trim(pa.form):lower() < trim(pb.form):lower()
    end)

    local items = {}

    for key, key in ipairs(pokemon_keys) do
        local progress = self.data.pokemon[key]
        local pokemon = self.pokemon_by_id[key]

        if progress and pokemon then
            local form_label = trim(pokemon.form)
            local display_name = string.format("%03d - %s", pokemon.id, pokemon.name)
            if form_label ~= "" then
                display_name = display_name .. " (" .. form_label .. ")"
            end

            table.insert(items, {
                text = display_name .. " - Lv. " .. (progress.level or 1),

                checked_func = function()
                    return isSelected(key)
                end,

                keep_menu_open = true,

                callback = function()
                    if isSelected(key) then
                        for i, selected_key in ipairs(selected_team) do
                            if selected_key == key then
                                table.remove(selected_team, i)
                                break
                            end
                        end
                    else
                        if countSelected() >= TEAM_SIZE then
                            UIManager:show(InfoMessage:new{
                                text = "Seu time já possui 6 Pokémon!",
                            })
                            return
                        end
                        table.insert(selected_team, key)
                    end
                end,
            })
        end
    end

    table.insert(items, {
        text_func = function()
            return "Selecionados: " .. countSelected() .. "/" .. TEAM_SIZE
        end,
        enabled = false,
    })

    table.insert(items, {
        text = "Confirmar seleção",
        keep_menu_open = true,
        callback = function()
            self.data.team = {}
            for key, key in ipairs(selected_team) do
                table.insert(self.data.team, key)
            end

            self:save()

            if self.team_selection_menu then
                UIManager:close(self.team_selection_menu)
                self.team_selection_menu = nil
            end

            if self.team_menu then
                UIManager:close(self.team_menu)
                self.team_menu = nil
            end

            self:showTeam()
        end,
    })

    table.insert(items, {
        text = "Cancelar",
        keep_menu_open = true,
        callback = function()
            if self.team_selection_menu then
                UIManager:close(self.team_selection_menu)
                self.team_selection_menu = nil
            end
        end,
    })

    self.team_selection_menu = Menu:new{
        title = "Selecione seus Pokémon",
        item_table = items,
    }

    UIManager:show(self.team_selection_menu)
end

function Pokereader:showGeneralStatus()
    local achievements = 0

    for key, achievement in ipairs(ACHIEVEMENTS) do
        if self.data.unlocked_achievements[achievement.id] then
            achievements = achievements + 1
        end
    end

    local text = string.format(
        _("GENERAL STATUS") .. "\n\n"
        .. _("Pages read: %d") .. "\n"
        .. _("Registered Pokémon: %d / %d") .. "\n"
        .. _("Pokémon captured: %d") .. "\n"
        .. _("Duplicate copies: %d") .. "\n"
        .. _("Encounters: %d") .. "\n"
        .. _("Achievements: %d / %d") .. "\n\n"
        .. _("Next encounter in: %d page(s)"),
        self.data.pages or 0,
        self:getRegisteredCount(),
        #self.pokemon_list,
        self.data.captures or 0,
        self.data.duplicates or 0,
        self.data.encounters or 0,
        achievements,
        #ACHIEVEMENTS,
        math.max(
            0,
            self.config.encounter_interval
                - (self.data.pages_since_encounter or 0)
        )
    )

    UIManager:show(InfoMessage:new{
        text = text
    })
end


function Pokereader:showPokemonDetails(pokemon)
    local progress   = self.data.pokemon[pokemonKey(pokemon)]
    local registered = progress ~= nil

    local typeStr
    if pokemon.type1 ~= " " and pokemon.type2 ~= " " then
        typeStr = pokemon.type1 .. " / " .. pokemon.type2
    elseif pokemon.type1 ~= " " then
        typeStr = pokemon.type1
    else
        typeStr = "-"
    end

    local info = string.format(
        "%s  " .. _("No. %d") .. "\n"
        .. _("Form: %s") .. "\n"
        .. _("Type: %s") .. "\n"
        .. _("Generation: %d") .. "\n\n"
        .. _("BASE STATS") .. "\n"
        .. _("HP %d · ATK %d · DEF %d") .. "\n"
        .. _("SpA %d · SpD %d · SPD %d") .. "\n"
        .. _("TOTAL %d"),
        pokemon.name,
        pokemon.id,
        pokemonFormLabel(pokemon.form),
        typeStr,
        pokemon.generation,
        pokemon.hp,
        pokemon.attack,
        pokemon.defense,
        pokemon.sp_attack,
        pokemon.sp_defense,
        pokemon.speed,
        pokemon.total
    )

    local spritePath = self:getSpritePath(pokemon)
    local hasSprite  = false

    if registered then
        info = info .. string.format(
            "\n\n" .. _("YOUR POKÉMON") .. "\n"
            .. _("Lv. %d · XP %d/%d · Copies: %d"),
            progress.level or 1,
            progress.xp or 0,
            self:getXPNeeded(progress.level or 1),
            progress.copies or 1
        )
    else
        info = info .. "\n\n" .. _("Not registered in your Pokédex yet.")
    end

    if spritePath then
        local f = io.open(spritePath, "r")
        if f then
            f:close()
            hasSprite = true
        end
    end

    local textWidget = TextBoxWidget:new{
        text  = info,
        face  = Font:getFace("cfont", 16),
        width = Screen:scaleBySize(280),
    }

    local content

    if hasSprite then
        content = VerticalGroup:new{
            align = "center",

            ImageWidget:new{
                file   = spritePath,
                width  = Screen:scaleBySize(180),
                height = Screen:scaleBySize(180),
                alpha  = true,
            },

            VerticalSpan:new{
                height = Screen:scaleBySize(12),
            },

            textWidget,
        }
    else
        content = VerticalGroup:new{
            align = "center",
            textWidget,
        }
    end

    local dialog = InputContainer:new{
        dimen = Screen:getSize()
    }

    dialog[1] = CenterContainer:new{
        dimen = Screen:getSize(),

        FrameContainer:new{
            padding    = Screen:scaleBySize(12),
            margin     = Screen:scaleBySize(4),
            background = Blitbuffer.COLOR_WHITE,
            content,
        },
    }

    -- Tap anywhere to close
    dialog:registerTouchZones({
        {
            id          = "close",
            ges         = "tap",
            screen_zone = {
                ratio_x = 0,
                ratio_y = 0,
                ratio_w = 1,
                ratio_h = 1
            },
            handler = function()
                UIManager:close(dialog)
                return true
            end,
        },
    })

    UIManager:show(dialog)
    UIManager:setDirty(dialog, "full")
end



function Pokereader:showPokedex()
    if self.csv_error then
        UIManager:show(InfoMessage:new{
            text = self.csv_error
        })
        return
    end

    local items = {}

    for key, pokemon in ipairs(self.pokemon_list) do
        local key = pokemonKey(pokemon)
        local registered = self.data.pokemon[key] ~= nil

        local form = trim(pokemon.form)

        local pokemonName = string.format(
            "%04d - %s%s",
            pokemon.id,
            pokemon.name,
            form ~= "" and (" (" .. form .. ")") or ""
        )

        items[#items + 1] = {
            text = (registered and "[OK] " or "[ ] ")
                .. pokemonName,

            callback = function()
                self:showPokemonDetails(pokemon)
            end,
        }
    end

    self:showMenu("Pokédex", items)
end


function Pokereader:showAchievements()
    local items = {}

    for key, achievement in ipairs(ACHIEVEMENTS) do
        local unlocked =
            self.data.unlocked_achievements[achievement.id] == true

        table.insert(items, {
            text = (unlocked and "[OK] " or "[ ] ")
                .. _(achievement.title),
            callback = function()
                local description

                if achievement.id == "pokemon_master" then
                    description = _("Register every Pokémon in the Pokédex.")
                elseif achievement.id == "get_all_achievements" then
                    description = _("Earn all achievements.")
                elseif achievement.field then
                    description = string.format(
                        _("Reach %d in %s."),
                        achievement.target,
                        _(achievement.field)
                    )
                else
                    description = string.format(
                        _("Capture %d Pokémon."),
                        achievement.target
                    )
                end

                UIManager:show(InfoMessage:new{
                    text = _(achievement.title) .. "\n\n" .. description
                        .. "\n\n"
                        .. string.format(
                            _("Status: %s"),
                            unlocked and _("Unlocked!") or _("Locked")
                        ),
                })
            end,
        })
    end

    self:showMenu(_("Achievements"), items)
end

function Pokereader:showSettings()
    local items = {}

    table.insert(items, {
        text = string.format(
            _("Encounter interval: %d pages"),
            self.config.encounter_interval
        ),
        sub_item_table = (function()
            local options = {}

            for key, value in ipairs(INTERVAL_OPTIONS) do
                table.insert(options, {
                    text = string.format(_("%d pages"), value),
                    radio = true,
                    checked_func = function()
                        return self.config.encounter_interval == value
                    end,
                    callback = function()
                        self.config.encounter_interval = value
                        self:save()

                        if self.menu_instance then
                            UIManager:close(self.menu_instance)
                            self.menu_instance = nil
                        end

                        self:showSettings()
                    end,
                })
            end

            return options
        end)(),
    })

    table.insert(items, {
        text = _("Capture mode: Automatic"),
        enabled = false,
    })

    table.insert(items, {
        text = _("Language"),
        sub_item_table = (function()
            local options = {}

            for key, language in ipairs(LANGUAGE_OPTIONS) do
                table.insert(options, {
                    text = language.name,
                    radio = true,
                    checked_func = function()
                        return (self.config.language or "en") == language.code
                    end,
                    callback = function()
                        _.setLanguage(language.code)
                        self.config.language = language.code
                        
                        self:save()

                        UIManager:show(InfoMessage:new{
                            text = _("Language changed. Restart PokéReader to apply.")
                        })
                    end,
                })
            end

            return options
        end)(),
    })

    -- table.insert(items, {
    --     text = _("Capture with 3 attempts: coming soon"),
    --     enabled = false,
    -- })

    -- table.insert(items, {
    --     text = _("Team size: 6 (fixed)"),
    --     enabled = false,
    -- })

    -- table.insert(items, {
    --     text = _("XP per page: 2 for each Pokémon on your team"),
    --     enabled = false,
    -- })

    table.insert(items, {
        text = _("Reset PokéReader"),
        callback = function()
            UIManager:show(ConfirmBox:new{
                text = _("Are you sure you want to erase your progress?")
                    .. "\n\n"
                    .. _("This will erase Pokémon, levels, XP, team and achievements."),
                ok_text = _("Reset"),
                ok_callback = function()
                    self.data = defaultProgress()
                    self:save()

                    UIManager:show(InfoMessage:new{
                        text = _("PokéReader progress has been reset."),
                    })
                end,
            })
        end,
    })

    local plugin_path = debug.getinfo(1, "S").source:match("@(.*/)") 
    local meta = dofile(plugin_path .. "_meta.lua")

    table.insert(items, {
        text = string.format("PokéReader v%s", meta.version),
        enabled = false,
    })

    self:showMenu(_("Settings"), items)
end

function Pokereader:showHelp()
    self:showMenu(_("Help"), {
        {
            text = _("How it works?"),
            callback = function()
                UIManager:show(InfoMessage:new{
                    text = _("HOW POKÉREADER WORKS") .. "\n\n"
                        .. string.format(
                            _("Every %d pages read, a Pokémon encounter may occur."),
                            self.config.encounter_interval
                        ) .. "\n\n"
                        .. _("With automatic capture, a new Pokémon is immediately registered in your Pokédex.")
                        -- .. "\n\n"
                        -- .. _("Each Pokémon on your team receives 2 XP per page read.")
                        -- .. "\n\n"
                        -- .. _("All Pokémon start at level 1. The XP required increases with each level.")
                        -- .. "\n\n"
                        -- .. _("Your team can have up to 6 Pokémon."),
                })
            end,
        },
        {
            text = _("How can I back up?"),
            callback = function()
                UIManager:show(InfoMessage:new{
                    text = _("HOW TO BACK UP") .. "\n\n"
                        .. _("To preserve your progress, copy these files:")
                        .. "\n\n"
                        .. "1. settings/pokereader.lua\n"
                        .. "   " .. _("Stores the plugin settings.")
                        .. "\n\n"
                        .. "2. data/pokereader/pokemon_progress.lua\n"
                        .. "   " .. _("Stores your Pokédex, team, levels, XP, captures and achievements.")
                        .. "\n\n"
                        .. _("The pokemon_data folder contains the CSV catalog and sprites. It does not store your progress.")
                        .. "\n\n"
                        .. _("Recommendation: back up the entire data/pokereader folder and the settings/pokereader.lua file."),
                })
            end,
        },
    })
end

function Pokereader:addToMainMenu(menu_items)
    menu_items.pokereader = {
        text = "PokéReader",
        sorting_hint = "tools",
        callback = function()
            self:showMainMenu()
        end,
    }
end

return Pokereader