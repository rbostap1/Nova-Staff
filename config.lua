----------------------
--    Nova Staff    --
----------------------

Config = {}

Config.StaffCommand = 'onlinestaff'
Config.ReportCommand = 'nreport'

Config.Badger = {
    Enabled = true,
    -- Optional guild ID passed to Badger exports when your setup uses a specific guild.
    GuildId = '',
    StaffRoleIds = {},
    RequestTimeout = 10
}

Config.Discord = {
    WebhookUrl = '',
    Username = 'Nova Staff Reports',
    AvatarUrl = ''
}

Config.ReportCategories = {
    { label = 'Bug', value = 'bug' },
    { label = 'Player Incident', value = 'player_incident' },
    { label = 'Staff Concern', value = 'staff_concern' },
    { label = 'Exploit / Cheating', value = 'exploit' },
    { label = 'Other', value = 'other' }
}

Config.Hud = {
    AutoHideMs = 12000
}