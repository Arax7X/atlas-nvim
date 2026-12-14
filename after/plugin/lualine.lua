local ok, lualine = pcall(require, "lualine")
if ok then
  lualine.setup({
    options = {
      theme = "auto",
      section_separators = "",
      component_separators = "",
    },
  })
end
