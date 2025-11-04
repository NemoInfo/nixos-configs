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

  echo "$RESP" | jq -c '.[] | select(.type == "FolderCompletion")' | while IFS= read -r event; do
    FOLDER=$(echo "$event" | jq -r '.data.folder')
    TIME=$(echo "$event" | jq -r '.time')
    DEVICE_ID=$(echo "$event" | jq -r '.data.device')
    DEVICE_NAME=$(/home/aaron/.nix-profile/bin/syncthing cli config devices "$DEVICE_ID" name get 2>/dev/null)
    DEVICE_NAME=${DEVICE_NAME:-Unknown Device}
    notify-send -i /home/aaron/.icons/Qogir/scalable/places/samba.svg \
      "$FOLDER synced with $DEVICE_NAME" "$TIME $DEVICE_ID"
  done

  sleep 5
done
