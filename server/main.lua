local function stripDiscordPrefix(identifier)
    if not identifier then
        return nil
    end

    return identifier:gsub('^discord:', '')
end

local function getPlayerDiscordId(playerId)
    for _, identifier in ipairs(GetPlayerIdentifiers(playerId)) do
        if identifier:sub(1, 8) == 'discord:' then
            return stripDiscordPrefix(identifier)
        end
    end

    return nil
end

local function normalizeDiscordId(value)
    if type(value) == 'string' then
        return value:gsub('^discord:', '')
    end

    if type(value) == 'number' then
        return tostring(value)
    end

    if type(value) == 'table' then
        return normalizeDiscordId(value.id or value.user_id or value.discord_id or value.discordId)
    end

    return nil
end

local function replaceTemplate(value, replacements)
    local output = value
    for key, replacement in pairs(replacements) do
        output = output:gsub('{' .. key .. '}', replacement or '')
    end
    return output
end

local function safeJsonDecode(body)
    if not body or body == '' then
        return nil
    end

    local ok, decoded = pcall(json.decode, body)
    if ok then
        return decoded
    end

    return nil
end

local function collectOnlineDiscordIds()
    local ids = {}
    for _, playerId in ipairs(GetPlayers()) do
        local discordId = getPlayerDiscordId(tonumber(playerId))
        if discordId then
            ids[discordId] = {
                serverId = tonumber(playerId),
                name = GetPlayerName(tonumber(playerId)) or ('Player %s'):format(playerId)
            }
        end
    end

    return ids
end

local function getPlayerRolesFromBadger(sourceId)
    if not exports or not exports.Badger_Discord_API then
        print('[Nova-Staff] Badger_Discord_API export is not available.')
        return {}
    end

    local ok, roles = pcall(function()
        if Config.Badger.GuildId ~= '' then
            return exports.Badger_Discord_API:GetDiscordRoles(sourceId, Config.Badger.GuildId)
        end

        return exports.Badger_Discord_API:GetDiscordRoles(sourceId)
    end)

    if not ok or type(roles) ~= 'table' then
        return {}
    end

    return roles
end

local function getOnlineStaff(callback)
    local staffRoleIds = Config.Badger.StaffRoleIds or {}

    if not Config.Badger.Enabled or #staffRoleIds == 0 then
        print('[Nova-Staff] Badger lookup is disabled or unconfigured; no online staff will be shown.')
        callback({})
        return
    end

    local results = {}

    for _, playerIdString in ipairs(GetPlayers()) do
        local playerId = tonumber(playerIdString)
        if playerId then
            local playerRoles = getPlayerRolesFromBadger(playerId)
            local matchedRole = nil

            for _, roleId in ipairs(playerRoles) do
                for _, staffRoleId in ipairs(staffRoleIds) do
                    if tostring(roleId) == tostring(staffRoleId) then
                        matchedRole = tostring(staffRoleId)
                        break
                    end
                end

                if matchedRole then
                    break
                end
            end

            if matchedRole then
                local discordId = getPlayerDiscordId(playerId) or 'Not linked'
                results[#results + 1] = {
                    serverId = playerId,
                    name = GetPlayerName(playerId) or ('Player %s'):format(playerIdString),
                    discordId = discordId,
                    roleId = matchedRole
                }
            end
        end
    end

    table.sort(results, function(left, right)
        return left.name:lower() < right.name:lower()
    end)

    callback(results)
end

local function sanitizeText(value, maxLength)
    if type(value) ~= 'string' then
        return ''
    end

    value = value:gsub('[\r\n]+', ' '):gsub('%s%s+', ' '):gsub('^%s+', ''):gsub('%s+$', '')
    if maxLength and #value > maxLength then
        return value:sub(1, maxLength)
    end

    return value
end

local function sendDiscordWebhook(payload, callback)
    local webhookUrl = Config.Discord.WebhookUrl or ''
    if webhookUrl == '' then
        callback(false, 'Discord webhook URL is not configured.')
        return
    end

    PerformHttpRequest(webhookUrl, function(status)
        if status >= 200 and status < 300 then
            callback(true)
        else
            callback(false, ('Discord webhook returned status %s'):format(status))
        end
    end, 'POST', json.encode(payload), {
        ['Content-Type'] = 'application/json'
    })
end

RegisterNetEvent('nova-staff:requestOnlineStaff', function()
    local sourceId = source
    getOnlineStaff(function(staffMembers)
        TriggerClientEvent('nova-staff:receiveOnlineStaff', sourceId, staffMembers)
    end)
end)

RegisterNetEvent('nova-staff:submitReport', function(report)
    local sourceId = source
    report = report or {}

    local category = sanitizeText(report.category or report.type or 'other', 40)
    local title = sanitizeText(report.title or report.subject or 'No title provided', 120)
    local details = sanitizeText(report.details or report.description or 'No details provided.', 1500)

    local playerName = GetPlayerName(sourceId) or ('Player %s'):format(sourceId)
    local discordId = getPlayerDiscordId(sourceId) or 'Not linked'
    local embedColor = 3447003

    local payload = {
        username = Config.Discord.Username or 'Nova Staff Reports',
        avatar_url = Config.Discord.AvatarUrl or '',
        embeds = {
            {
                title = 'New Incident Report',
                color = embedColor,
                fields = {
                    { name = 'Reporter', value = playerName, inline = true },
                    { name = 'Server ID', value = tostring(sourceId), inline = true },
                    { name = 'Discord ID', value = discordId, inline = true },
                    { name = 'Category', value = category, inline = true },
                    { name = 'Title', value = title, inline = false },
                    { name = 'Details', value = details, inline = false }
                },
                footer = {
                    text = 'Nova-Staff'
                },
                timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ')
            }
        }
    }

    sendDiscordWebhook(payload, function(ok, err)
        if ok then
            TriggerClientEvent('nova-staff:reportSent', sourceId, 'Your report was sent to staff.')
        else
            TriggerClientEvent('nova-staff:reportFailed', sourceId, err or 'Unable to send report.')
        end
    end)
end)