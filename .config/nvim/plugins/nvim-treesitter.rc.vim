lua <<EOF
require'nvim-treesitter.configs'.setup {
  ensure_installed = { "bash", "go", "hcl", "javascript", "json", "lua", "markdown", "python", "typescript", "vim", "vimdoc", "yaml" },
  sync_install = false,
  highlight = {
    enable = true,
  },
  indent = {
    enable = true,
  },
}
EOF
