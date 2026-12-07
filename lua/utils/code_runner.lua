-- Code Runner: floating window, same behaviour as the previous configuration.
require("code_runner").setup {
  mode = "float",
  focus = true,
  filetype = {
    python = "python3 -u",
  },
  float = {
    border = "rounded",
    height = 0.8,
    width = 0.8,
  },
}
