
local lastAppliedColor = nil
local isApplying = false

local RGB_PATH =
    "/sys/module/linuwu_sense/drivers/platform:acer-wmi/acer-wmi/four_zoned_kb/per_zone_mode"

local function applyColor(color)
    local hex = color:gsub("#", ""):lower()

    if not hex:match("^%x%x%x%x%x%x$") then
        noctalia.log("Invalid color: " .. color)
        return
    end

    local payload = string.format(
        "%s,%s,%s,%s,100",
        hex, hex, hex, hex
    )

    if isApplying then
        return
    end

    isApplying = true

    local command = string.format(
        "printf '%%s\\n' '%s' | sudo -n /usr/bin/tee '%s' >/dev/null",
        payload,
        RGB_PATH
    )

    local started = noctalia.runAsync(command, function(result)
        isApplying = false

        if result.exitCode == 0 then
            lastAppliedColor = color
            noctalia.log("Keyboard RGB updated: " .. color)
        else
            noctalia.log(
                "Failed to update keyboard RGB: " .. result.stderr
            )
        end
    end)

    if not started then
        isApplying = false
        noctalia.log("Failed to start RGB update process")
    end
end

function update()
    local color = noctalia.getColor("primary")

    if not color then
        return
    end

    if color ~= lastAppliedColor and not isApplying then
        noctalia.log("Primary color changed: " .. color)
        applyColor(color)
    end
end

noctalia.setUpdateInterval(1000)

-- Apply the current primary color on service startup.
update()
