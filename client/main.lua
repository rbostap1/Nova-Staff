local hudVisible = false
local reportVisible = false

local function setHudVisible(state)
    hudVisible = state
    SetNuiFocus(reportVisible, reportVisible)
    SendNUIMessage({ action = 'setHudVisible', visible = state })
end

local function setReportVisible(state)
    reportVisible = state
    SetNuiFocus(state, state)
    if state then
        SendNUIMessage({
            action = 'setReportCategories',
            categories = Config.ReportCategories or {}
        })
    end
    SendNUIMessage({ action = 'setReportVisible', visible = state })
end

RegisterCommand(Config.StaffCommand, function()
    TriggerServerEvent('nova-staff:requestOnlineStaff')
end, false)

RegisterCommand(Config.ReportCommand, function()
    setReportVisible(true)
end, false)

RegisterNetEvent('nova-staff:receiveOnlineStaff', function(staffMembers)
    SendNUIMessage({
        action = 'showStaff',
        staffMembers = staffMembers or {}
    })
    setHudVisible(true)

    local autoHideMs = tonumber(Config.Hud.AutoHideMs) or 12000
    if autoHideMs > 0 then
        local expectedRequest = GetGameTimer()
        CreateThread(function()
            Wait(autoHideMs)
            if hudVisible and GetGameTimer() >= expectedRequest + autoHideMs then
                setHudVisible(false)
            end
        end)
    end
end)

RegisterNUICallback('closeHud', function(_, cb)
    setHudVisible(false)
    cb('ok')
end)

RegisterNUICallback('closeReport', function(_, cb)
    setReportVisible(false)
    cb('ok')
end)

RegisterNUICallback('submitReport', function(data, cb)
    TriggerServerEvent('nova-staff:submitReport', data or {})
    cb('ok')
end)

RegisterNetEvent('nova-staff:reportSent', function(message)
    SendNUIMessage({
        action = 'reportStatus',
        message = message or 'Report sent.'
    })
end)

RegisterNetEvent('nova-staff:reportFailed', function(message)
    SendNUIMessage({
        action = 'reportStatus',
        message = message or 'Unable to send report.'
    })
end)

CreateThread(function()
    while true do
        if hudVisible or reportVisible then
            Wait(0)
            if IsControlJustReleased(0, 322) then
                if reportVisible then
                    setReportVisible(false)
                else
                    setHudVisible(false)
                end
            end
        else
            Wait(500)
        end
    end
end)

CreateThread(function()
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'setHudVisible', visible = false })
    SendNUIMessage({ action = 'setReportVisible', visible = false })
end)