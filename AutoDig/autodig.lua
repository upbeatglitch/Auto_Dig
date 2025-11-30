-- Addon Information
_addon.name = 'AutoDig'
_addon.author = 'Upbeat'
_addon.version = '1.2.0'
_addon.commands = {'dig'}
_addon.description = 'Adds a command to use /dig and an auto-digging loop.'

-- Default settings
local delay = 5 -- Default delay in seconds
local looping = false

-- The main digging action function
local function dig_action()
    -- If the loop was stopped by the user, do not continue.
    if not looping then
        return
    end

    -- Perform the dig
    windower.send_command('input /dig')

    -- Schedule the next dig action
    coroutine.schedule(dig_action, delay)
end

-- Event handler for the addon command
windower.register_event('addon command', function(...)
    local args = {...}
    
    -- If no arguments are provided (e.g., just "//dig"), do a single dig.
    if #args == 0 then
        windower.send_command('input /dig')
        return
    end

    local sub_command = args[1]:lower()

    if sub_command == 'start' then
        if looping then
            windower.add_to_chat(8, '[AutoDig] Auto-digging is already running.')
        else
            looping = true
            windower.add_to_chat(8, '[AutoDig] Starting auto-digging with a '..delay..' second delay.')
            -- Start the first dig action, which will schedule the next ones.
            dig_action()
        end
    elseif sub_command == 'stop' then
        if looping then
            looping = false
            windower.add_to_chat(8, '[AutoDig] Loop stopped.')
        else
            windower.add_to_chat(8, '[AutoDig] Auto-digging is not currently running.')
        end
    else
        -- Check if the argument is a number to set the delay
        local new_delay = tonumber(sub_command)
        if new_delay and new_delay > 0 then
            delay = new_delay
            windower.add_to_chat(8, '[AutoDig] Dig delay set to '..delay..' seconds.')
        else
            windower.add_to_chat(8, '[AutoDig] Invalid command. Usage: //dig [start|stop|<seconds>]')
        end
    end
end)

