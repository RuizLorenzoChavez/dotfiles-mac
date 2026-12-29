#!/usr/bin/env bash

# Maps macOS app names to sketchybar-app-font ligature names
# Verified against installed sketchybar-app-font.ttf (v3.0.57)
__icon_map() {
  local app_lc
  app_lc="$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')"
  case "$app_lc" in
    "finder")                              icon_result=":finder:" ;;
    "firefox")                             icon_result=":firefox:" ;;
    "firefox developer edition")           icon_result=":firefox_developer_edition:" ;;
    "safari")                              icon_result=":safari:" ;;
    "google chrome" | "chrome")            icon_result=":google_chrome:" ;;
    "brave browser" | "brave")             icon_result=":brave_browser:" ;;
    "arc")                                 icon_result=":arc:" ;;
    "zen" | "zen browser")                 icon_result=":zen_browser:" ;;
    "wezterm")                             icon_result=":wezterm:" ;;
    "ghostty")                             icon_result=":ghostty:" ;;
    "iterm2" | "iterm")                    icon_result=":iterm:" ;;
    "kitty")                               icon_result=":kitty:" ;;
    "alacritty")                           icon_result=":alacritty:" ;;
    "terminal")                            icon_result=":terminal:" ;;
    "code" | "visual studio code")         icon_result=":code:" ;;
    "xcode")                               icon_result=":xcode:" ;;
    "obsidian")                            icon_result=":obsidian:" ;;
    "notion")                              icon_result=":notion:" ;;
    "notes")                               icon_result=":notes:" ;;
    "goodnotes")                           icon_result=":goodnotes:" ;;
    "discord")                             icon_result=":discord:" ;;
    "slack")                               icon_result=":slack:" ;;
    "messages")                            icon_result=":messages:" ;;
    "mail")                                icon_result=":mail:" ;;
    "docker" | "docker desktop")           icon_result=":docker:" ;;
    "spotify")                             icon_result=":spotify:" ;;
    "music")                               icon_result=":music:" ;;
    "preview")                             icon_result=":preview:" ;;
    "calendar")                            icon_result=":calendar:" ;;
    "raycast")                             icon_result=":raycast:" ;;
    "karabiner-elements")                  icon_result=":karabiner_elements:" ;;
    "system settings")                     icon_result=":default:" ;;
    *)                                     icon_result=":default:" ;;
  esac
}
