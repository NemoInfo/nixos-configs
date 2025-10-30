#!/run/current-system/sw/bin/bash

CONFIG="$HOME/.config/syncthing/config.xml"
API_KEY=$(grep -oPm1 "(?<=<apikey>)[^<]+" "$CONFIG")
SINCE=0
while true; do
  RESP=$(curl -s -H "X-API-Key: $API_KEY" "http://127.0.0.1:8384/rest/events?since=$SINCE&limit=1")
  MAXID=$(echo "$RESP" | jq -r 'map(.id) | max // 0')
  if [[ $MAXID -gt $SINCE ]]; then
    SINCE=$MAXID
  fi
  echo "$RESP" | jq -r '
    .[]
    | select(.type == "FolderCompletion")
    | "Folder “\(.data.folder)” completed at \(.time)"' \
    | while IFS= read -r msg; do
        notify-send "Syncthing" "$msg"
      done
  sleep 5
done
