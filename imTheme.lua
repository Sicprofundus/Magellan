local imgui = require("ImGui")
local imTheme = {}
local themeFile = "themes"

-- theme is a theme name, or a function returning the name of the theme to draw with each frame.
-- 'System' and names not in the theme file draw with the ImGui default colors.
function imTheme.new(theme, themeFunction)
   local success, loadedThemes = pcall(require, themeFile)
   if not success or type(loadedThemes) ~= "table" then
      printf("\ay[imTheme]\ax Theme file \aw%s\ax not found or invalid format. Using System theme.", themeFile)
      loadedThemes = {}
   end

   local currentName = nil
   local themeColors = {}

   return function()
      local themeName = type(theme) == "function" and theme() or theme
      if themeName ~= currentName then
         currentName = themeName
         themeColors = loadedThemes[themeName] or {}
         if not loadedThemes[themeName] and themeName ~= "System" then
            printf("\ay[imTheme]\ax Theme \aw%s\ax not found in the theme file. Using System theme.", themeName)
         end
      end

      local numThemeColors = 0
      for col, values in pairs(themeColors) do
         if ImGuiCol[col] then
            imgui.PushStyleColor(ImGuiCol[col], unpack(values))
            numThemeColors = numThemeColors + 1
         end
      end
      themeFunction()
      imgui.PopStyleColor(numThemeColors)
   end
end

function imTheme.getThemeNames(themeFile)
   local themeNames = {}
   local success, loadedThemes = pcall(require, themeFile)
   if success and type(loadedThemes) == "table" then
      for themeName, _ in pairs(loadedThemes) do
         table.insert(themeNames, themeName)
      end
   else
      error("Error loading theme file or invalid format.")
   end
   return themeNames
end

return imTheme