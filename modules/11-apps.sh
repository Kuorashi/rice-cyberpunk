#!/usr/bin/env bash
RICE_DIR="${RICE_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$RICE_DIR/lib/common.sh"

# ── Dunst ─────────────────────────────────────────────────────────────────────
step "11. Dunst"
mkdir -p "$HOME/.config/dunst"
backup_file "$HOME/.config/dunst/dunstrc"
cat <<'EOF' > "$HOME/.config/dunst/dunstrc"
[global]
    monitor            = 0
    follow             = mouse
    width              = 300
    height             = 200
    origin             = top-right
    offset             = 12x28
    notification_limit = 5
    highlight           = "#00F5FF"
    progress_bar              = true
    progress_bar_height       = 8
    progress_bar_frame_width  = 1
    progress_bar_min_width    = 260
    progress_bar_max_width    = 260
    progress_bar_corner_radius = 0
    frame_width        = 1
    frame_color        = "#FF003C"
    gap_size           = 6
    padding            = 10
    horizontal_padding = 12
    font               = JetBrainsMono Nerd Font 10
    markup             = full
    format             = "<b>%s</b>\n%b"
    alignment          = left
    corner_radius      = 0
    icon_theme         = "Papirus-Dark"
    enable_recursive_icon_lookup = true
    max_icon_size      = 28
    mouse_left_click   = close_current
    mouse_right_click  = close_all

[urgency_low]
    background  = "#0D0D0D"
    foreground  = "#80FCEE0A"
    frame_color = "#2A2A2A"
    timeout     = 3

[urgency_normal]
    background  = "#0D0D0D"
    foreground  = "#FCEE0A"
    frame_color = "#FF003C"
    timeout     = 4

[urgency_critical]
    background  = "#1A0008"
    foreground  = "#FF003C"
    frame_color = "#FF003C"
    timeout     = 0

[volume]
    appname     = "volume"
    background  = "#0D0D0D"
    foreground  = "#FCEE0A"
    frame_color = "#FF003C"
    highlight   = "#00F5FF"
    timeout     = 2

EOF
ok "dunstrc écrit (cyberpunk)"

# ── Fastfetch ─────────────────────────────────────────────────────────────────
step "11. Fastfetch"
if ! command -v fastfetch &>/dev/null; then
    sudo apt install -y fastfetch 2>/dev/null || {
        FF_VER="2.63.1"
        info "Installation fastfetch depuis GitHub..."
        curl -fsSL -o /tmp/fastfetch.deb \
            "https://github.com/fastfetch-cli/fastfetch/releases/download/${FF_VER}/fastfetch-linux-amd64.deb" \
            && sudo dpkg -i /tmp/fastfetch.deb && rm /tmp/fastfetch.deb \
            || warn "fastfetch install échoué"
    }
fi

mkdir -p "$HOME/.config/fastfetch"
backup_file "$HOME/.config/fastfetch/config.jsonc"
cat <<'EOF' > "$HOME/.config/fastfetch/config.jsonc"
{
  "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
  "logo": { "source": "ubuntu", "color": { "1": "blue", "2": "cyan" } },
  "display": { "separator": "  ", "color": "blue" },
  "modules": [
    { "type": "title",  "color": { "user": "blue", "at": "cyan", "host": "blue" } },
    "separator",
    { "type": "os",     "key": "  OS",     "keyColor": "blue" },
    { "type": "kernel", "key": "  Kernel", "keyColor": "blue" },
    { "type": "wm",     "key": "  WM",     "keyColor": "cyan" },
    { "type": "shell",  "key": "  Shell",  "keyColor": "cyan" },
    { "type": "term",   "key": "  Term",   "keyColor": "cyan" },
    { "type": "cpu",    "key": "  CPU",    "keyColor": "magenta" },
    { "type": "memory", "key": "  RAM",    "keyColor": "magenta" },
    { "type": "disk",   "key": "  Disk",   "keyColor": "magenta" },
    { "type": "uptime", "key": "  Up",     "keyColor": "yellow" },
    "separator",
    { "type": "colors", "symbol": "circle" }
  ]
}
EOF
ok "fastfetch configuré"

# ── Redshift ──────────────────────────────────────────────────────────────────
step "11. Redshift"
backup_file "$HOME/.config/redshift.conf"
cat <<'EOF' > "$HOME/.config/redshift.conf"
[redshift]
temp-day=6500
temp-night=3200
brightness-day=1.0
brightness-night=0.85
fade=1
location-provider=manual

; ── Mets tes coordonnées GPS ici ──────────────────
; Paris : lat=48.9  lon=2.3
; Montréal : lat=45.5  lon=-73.6
; Recherche : https://www.latlong.net
[manual]
lat=48.9
lon=2.3
EOF
ok "~/.config/redshift.conf écrit (édite lat/lon si besoin)"

# ── Neovim ────────────────────────────────────────────────────────────────────
step "11. Neovim"
mkdir -p "$HOME/.config/nvim"
backup_file "$HOME/.config/nvim/init.lua"
cat <<'EOF' > "$HOME/.config/nvim/init.lua"
-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    vim.fn.system({ "git", "clone", "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git", "--branch=stable", lazypath })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
    -- Colorscheme Tokyo Night
    { "folke/tokyonight.nvim", priority = 1000, opts = { style = "night" },
        config = function() vim.cmd.colorscheme("tokyonight-night") end },
    -- Statusline
    { "nvim-lualine/lualine.nvim",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        opts = { options = { theme = "tokyonight", globalstatus = true } } },
    -- Syntax highlighting
    { "nvim-treesitter/nvim-treesitter", build = ":TSUpdate",
        config = function()
            require("nvim-treesitter.configs").setup({
                ensure_installed = { "lua", "python", "bash", "javascript",
                                     "typescript", "json", "yaml", "markdown" },
                auto_install = true,
                highlight = { enable = true },
            })
        end },
    -- Fuzzy finder
    { "nvim-telescope/telescope.nvim",
        dependencies = { "nvim-lua/plenary.nvim" },
        keys = {
            { "<leader>ff", "<cmd>Telescope find_files<cr>",  desc = "Find files" },
            { "<leader>fg", "<cmd>Telescope live_grep<cr>",   desc = "Live grep" },
            { "<leader>fb", "<cmd>Telescope buffers<cr>",     desc = "Buffers" },
        } },
    -- File tree
    { "nvim-tree/nvim-tree.lua",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        keys = { { "<leader>e", "<cmd>NvimTreeToggle<cr>" } },
        opts = {} },
    -- Git
    { "lewis6991/gitsigns.nvim", opts = {} },
    -- Auto-pairs & comments
    { "windwp/nvim-autopairs", event = "InsertEnter", opts = {} },
    { "numToStr/Comment.nvim", opts = {} },
    -- Indent guides
    { "lukas-reineke/indent-blankline.nvim", main = "ibl",
        opts = { indent = { char = "│" } } },
    -- Which-key
    { "folke/which-key.nvim", event = "VeryLazy", opts = {} },
}, { ui = { border = "rounded" } })

-- Options
local o = vim.opt
o.number = true;         o.relativenumber = true
o.tabstop = 4;           o.shiftwidth = 4;       o.expandtab = true
o.termguicolors = true;  o.signcolumn = "yes";   o.cursorline = true
o.wrap = false;          o.scrolloff = 8;        o.splitright = true
o.ignorecase = true;     o.smartcase = true;     o.undofile = true
o.clipboard = "unnamedplus"

vim.g.mapleader = " "
vim.g.loaded_netrw = 1;  vim.g.loaded_netrwPlugin = 1

-- Keymaps
local map = vim.keymap.set
map("n", "<Esc>",      "<cmd>nohlsearch<cr>")
map("n", "<leader>w",  "<cmd>w<cr>")
map("n", "<leader>q",  "<cmd>q<cr>")
map("n", "<C-h>",      "<C-w>h")
map("n", "<C-j>",      "<C-w>j")
map("n", "<C-k>",      "<C-w>k")
map("n", "<C-l>",      "<C-w>l")
map("n", "<leader>bn", "<cmd>bnext<cr>")
map("n", "<leader>bp", "<cmd>bprev<cr>")
map("n", "<leader>bd", "<cmd>bdelete<cr>")
EOF
ok "~/.config/nvim/init.lua écrit (lazy.nvim + Tokyo Night)"
