--[[pod_format="raw",created="2026-12-07 20:16:40",modified="2026-12-08 04:29:16",revision=6]]
function print_table(tbl, depth)
	depth = depth or 0
	
	local tab = "  "
	local spacing = string.rep(tab, depth)
	
	for k, v in pairs(tbl) do
		if type(v) == "table" then
			dbug.log(spacing .. tostring(k) .. ": ", depth + 1)
			print_table(v, depth + 1)
		else
			dbug.log(spacing .. tostring(k) .. ": " .. tostring(v), depth + 1)
		end
	end
end


function lerp(from, to, interpolant)
	return from + (to - from) * interpolant
end
