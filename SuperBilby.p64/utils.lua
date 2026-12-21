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


function USERDATA.__concat(a, b)
	return tostring(a) .. tostring(b)
end


if not table.sort then
	---@diagnostic disable-next-line: duplicate-set-field
	function table.sort(t, comp)
		comp = comp or function(a, b) return a < b end
		
		for i = 2, #t do
			local value = t[i]
			local j = i - 1

			while j >= 1 and comp(value, t[j]) do
				t[j + 1] = t[j]
				j -= 1
			end

			t[j + 1] = value
		end
	end
end
