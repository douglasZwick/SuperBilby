---Discovers all .lua files in the project and catalogs them
function FindAllLuaFiles()

end


--[[

Useful API Stuff

ls(path?: string): string[] | nil
-- Returns the names only of immediate directory entries (not full paths). Defaults to current working directory, but a path can be specified

fstat(path: string): ("file" | "folder")?, number?, string?
-- Folder stats. Returns entry type, size, and filesystem origin (whatever that means)

fullpath(path: string): string | nil
-- Resolves a path to its canonical absolute form. Doesn't require that the file actually exist

add(tbl: table, val: any, index?: integer): who knows
Apparently equivalent to table.append. Appends an element to an array-style table, or if given an index, inserts it there. Return value not useful for my purposes here

See secs. 10.7 and 10.9 for more details:
https://www.lexaloffle.com/dl/docs/picotron_manual.html

]]
