#!/usr/bin/env bash

# Unified palette matching:
# - starship.toml (Campbell)
# - wezterm.lua (Campbell (Gogh), translucent dark glass + blur)
# - nvim lualine.lua (campbell_bubbly)
# - aerospace.toml (JankyBorders: #CCCCCC active / #767676 inactive)

export BG="0xff0c0c0c"
export BG_BAR="0x00000000"         # Transparent bar for floating islands
export BG_PILL="0xcc0c0c0c"        # Translucent Campbell #0C0C0C (~80%)
export BG_POPUP="0xeb0c0c0c"       # Popup surface (~92%)
export BG_ALT="0xff1c1c1c"
export BG_HL="0xff262626"

export FG="0xffcccccc"
export FG_BRIGHT="0xfff2f2f2"
export MUTED="0xff767676"

export BORDER_ACTIVE="0xffcccccc"  # Matches JankyBorders active_color
export BORDER_MUTED="0xff767676"   # Matches JankyBorders inactive_color
export BORDER_SUBTLE="0x55767676"  # Soft pill outline

# Campbell accents
export RED="0xffe74856"
export DARK_RED="0xffc50f1f"
export GREEN="0xff16c60c"
export DARK_GREEN="0xff13a10e"
export YELLOW="0xfff9f1a5"
export DARK_YELLOW="0xffc19c00"
export BLUE="0xff3b78ff"
export DARK_BLUE="0xff0037da"
export MAGENTA="0xffb4009e"
export DARK_MAGENTA="0xff881798"
export CYAN="0xff61d6d6"
export DARK_CYAN="0xff3a96dd"

# Active workspace pill (monochrome matching JankyBorders)
export SPACE_ACTIVE_BG="0xffcccccc"
export SPACE_ACTIVE_FG="0xff0c0c0c"
export SPACE_OCCUPIED_BG="0x99262626"
export SPACE_OCCUPIED_FG="0xffcccccc"
export SPACE_EMPTY_FG="0xff767676"

# Fonts (verified installed family names)
export FONT="JetBrainsMono NF"
export APP_FONT="sketchybar-app-font"
