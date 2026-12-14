#!/usr/bin/env bash
set -u

[ -f /home/gitlab-runner/.telegram_env ] && source /home/gitlab-runner/.telegram_env

TIME=10
URL="https://api.telegram.org/bot$TELEGRAM_BOT_TOKEN/sendMessage"
TEXT="Pipeline status: $1%0A%0AProject:+$CI_PROJECT_NAME%0AURL:+$CI_PROJECT_URL/pipelines/$CI_PIPELINE_ID/%0ABranch:+$CI_COMMIT_REF_SLUG"

PROXY="${TELEGRAM_PROXY:-socks5h://10.0.2.2:10808}"
CURL_ARGS=(-s --max-time "$TIME")
if [ -n "$PROXY" ]; then
    CURL_ARGS+=(--proxy "$PROXY")
fi

curl "${CURL_ARGS[@]}" -d "chat_id=$TELEGRAM_USER_ID&disable_web_page_preview=1&text=$TEXT" "$URL" > /dev/null &&
    echo "notification sent" ||
    echo "notification failed"