-- Hook profiler for tracking down frame drops.
--
--     rm2_profile [seconds]      client hooks (FPS problems)
--     rm2_profile_sv [seconds]   server hooks (listen-server host or admin)
--
-- Every hook function is wrapped with a timer for the given duration, then
-- the slowest hooks are printed to console with the frame rate over the same
-- window. If Lua's share of the frame time is small, the drop is coming from
-- the engine (model/material loading, shadows, rendering), not Lua.

RM2.Profiler = RM2.Profiler or {}
local Profiler = RM2.Profiler

local TOP_COUNT = 20

local function Describe(func)
	local info = debug.getinfo(func, "S")
	return info and (info.short_src .. ":" .. info.linedefined) or "?"
end

function Profiler.Run(seconds, report)
	if Profiler.Active then
		report("[RM2 profile] Already running.")
		return
	end
	Profiler.Active = true

	local stats = {}
	local originals = {}

	for event, hooks in pairs(hook.GetTable()) do
		for name, func in pairs(hooks) do
			if not isfunction(func) then continue end

			local key = event .. " / " .. tostring(name)
			local stat = { key = key, source = Describe(func), time = 0, calls = 0, worst = 0 }
			stats[#stats + 1] = stat
			originals[#originals + 1] = { event = event, name = name, func = func }

			hook.Add(event, name, function(...)
				local start = SysTime()
				local a, b, c, d, e, f = func(...)
				local elapsed = SysTime() - start
				stat.time = stat.time + elapsed
				stat.calls = stat.calls + 1
				if elapsed > stat.worst then stat.worst = elapsed end
				return a, b, c, d, e, f
			end)
		end
	end

	local frames, worstFrame = 0, 0
	local lastFrame = SysTime()
	local started = lastFrame

	if CLIENT then
		hook.Add("PostRender", "RM2.Profiler.Frames", function()
			local now = SysTime()
			local frameTime = now - lastFrame
			lastFrame = now
			frames = frames + 1
			if frameTime > worstFrame then worstFrame = frameTime end
		end)
	end

	report(string.format("[RM2 profile] Timing %d hooks for %d seconds. Transform now.", #stats, seconds))

	timer.Simple(seconds, function()
		hook.Remove("PostRender", "RM2.Profiler.Frames")

		-- Restore the originals, unless something replaced the hook meanwhile.
		for _, original in ipairs(originals) do
			local current = hook.GetTable()[original.event]
			if current and current[original.name] then
				hook.Add(original.event, original.name, original.func)
			end
		end
		Profiler.Active = nil

		local elapsed = SysTime() - started
		local luaTotal = 0
		for _, stat in ipairs(stats) do luaTotal = luaTotal + stat.time end
		table.SortByMember(stats, "time")

		report("[RM2 profile] ---- results (" .. (SERVER and "server" or "client") .. ") ----")
		if CLIENT and frames > 0 then
			report(string.format("[RM2 profile] %d frames, average %.0f FPS, worst frame %.1f ms",
				frames, frames / elapsed, worstFrame * 1000))
		end
		report(string.format("[RM2 profile] Lua hooks used %.1f ms of %.1f ms (%.1f%%)",
			luaTotal * 1000, elapsed * 1000, luaTotal / elapsed * 100))
		report("[RM2 profile]   total ms | calls | worst ms | hook | defined at")

		for index = 1, math.min(TOP_COUNT, #stats) do
			local stat = stats[index]
			if stat.calls == 0 then break end
			report(string.format("[RM2 profile] %10.2f | %5d | %8.2f | %s | %s",
				stat.time * 1000, stat.calls, stat.worst * 1000, stat.key, stat.source))
		end
	end)
end

local function ParseSeconds(args)
	return math.Clamp(tonumber(args[1]) or 8, 1, 60)
end

if CLIENT then
	concommand.Add("rm2_profile", function(_, _, args)
		Profiler.Run(ParseSeconds(args), print)
	end)
end

if SERVER then
	concommand.Add("rm2_profile_sv", function(ply, _, args)
		if IsValid(ply) and not (ply:IsListenServerHost() or ply:IsAdmin()) then return end

		Profiler.Run(ParseSeconds(args), function(line)
			print(line)
			if IsValid(ply) then ply:PrintMessage(HUD_PRINTCONSOLE, line) end
		end)
	end)
end
