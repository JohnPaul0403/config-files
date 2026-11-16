return {
  "bobcowher/neovim-jupyter",
  build = "bash build.sh",
  config = function()
    require("nvim-jupyter").setup()
  end,
}
