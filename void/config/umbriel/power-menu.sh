#!/usr/bin/env bash
set -eu
action=$(printf '%s\n' Lock Suspend Logout Reboot Shutdown | rofi -dmenu -no-custom -p Power) || exit 0
case "$action" in
    Lock) exec noctalia msg session lock ;;
    Suspend) exec loginctl suspend ;;
    Logout|Reboot|Shutdown)
        answer=$(printf '%s\n' Cancel "$action" | rofi -dmenu -no-custom -p 'Confirm') || exit 0
        [[ $answer == "$action" ]] || exit 0 ;;
esac
case "$action" in
    Logout) exec umbriel msg session-quit skip-confirmation ;;
    Reboot) exec loginctl reboot ;;
    Shutdown) exec loginctl poweroff ;;
esac
