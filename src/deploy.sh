#!/usr/bin/env bash
set -euo pipefail

TARGET="${DEPLOY_TARGET:-elinorco@10.10.0.2}"
DEST="${DEPLOY_DEST:-/usr/local/bin/DO}"
SSH_OPTS="-o BatchMode=yes -o StrictHostKeyChecking=accept-new"

scp $SSH_OPTS code-samples/DO "${TARGET}:${DEST}"
ssh $SSH_OPTS "${TARGET}" "chmod 755 ${DEST} && test -x ${DEST}"
echo "Deploy OK: ${TARGET}:${DEST}"

ssh $SSH_OPTS "${TARGET}" "${DEST} 6"