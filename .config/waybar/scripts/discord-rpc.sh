#!/usr/bin/env bash
# Waybar chip for Discord: live Rich Presence (from RpcBridge) + unread count.
# Empty text when Discord has nothing to show, so the chip hides.
rpc=~/.cache/discord-rpc.json
inbox=~/.cache/discord-inbox.json

unread=0; mentions=0
[[ -f $inbox ]] && read -r unread mentions < <(jq -r '[([.channels[]?.unread // 0] | add // 0), ([.channels[]?.mentions // 0] | add // 0)] | @tsv' "$inbox" 2>/dev/null || echo "0 0")

name=""; tip="Discord"
if [[ -f $rpc ]]; then
    name=$(jq -r '.name // ""' "$rpc" 2>/dev/null)
    tip=$(jq -r '[.name, .details, .state] | map(select(. != "")) | join("\n")' "$rpc" 2>/dev/null)
fi

ico=$'\uf392'
text=""
[[ -n $name ]] && text="$ico $name"
(( unread > 0 )) && text="${text:-$ico} $unread"
# Discord running but quiet: show bare icon so the hover chip stays put
[[ -z $text ]] && pgrep -x Discord >/dev/null && text="$ico"
class=idle; (( mentions > 0 )) && class=mention

jq -cn --arg t "$text" --arg tip "$tip" --arg c "$class" '{text:$t, tooltip:$tip, class:$c}'
