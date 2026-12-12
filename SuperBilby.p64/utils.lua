--[[pod_format="raw",created="2026-12-07 20:16:40",modified="2026-12-08 04:29:16",revision=6]]
---Pretty-prints the given table, optionally indented by the given depth
---@param tbl table
---@param depth integer?
function PrintTable(tbl, depth)
	depth = depth or 0
	
	local tab = "  "
	local spacing = string.rep(tab, depth)
	
	for k, v in pairs(tbl) do
		if type(v) == "table" then
			Debug.Log(spacing .. tostring(k) .. ": ", depth + 1)
			PrintTable(v, depth + 1)
		else
			Debug.Log(spacing .. tostring(k) .. ": " .. tostring(v), depth + 1)
		end
	end
end


---Linear interpolation from one value to another
---@generic T
---@param from T
---@param to T
---@param t number
---@return T
function Lerp(from, to, t)
	return from + (to - from) * t
end


---Smooth interpolation from one value to another
---@generic T
---@param from T
---@param to T
---@param t number
---@return T
function Smoothstep(from, to, t)
	if t < 0 then return from end
	if t > 1 then return to end
	local tSq = t * t
	local curved = 3 * tSq - 2 * t * tSq
	return Lerp(from, to, curved)
end
