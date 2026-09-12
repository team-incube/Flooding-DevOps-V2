#!/usr/bin/env bash
# create-pgbouncer-secret.sh — gsmsv-1에서 실행.
# PostgreSQL 비밀번호 md5 해시를 계산해 pgbouncer-userlist Secret을 생성한다.
# 사용법: bash infra/create-pgbouncer-secret.sh
#
# PgBouncer userlist.txt 형식: "username" "md5<md5(password+username)>"

set -euo pipefail

NAMESPACE="flooding"

# postgres-secret에서 비밀번호 읽기
PGPASS=$(kubectl get secret postgres-secret -n "${NAMESPACE}" \
  -o jsonpath='{.data.POSTGRES_PASSWORD}' | base64 -d)

# md5(password + username) 계산 — PgBouncer md5 인증 형식
HASH=$(printf '%s' "${PGPASS}flooding" | md5sum | cut -d' ' -f1)
USERLIST="\"flooding\" \"md5${HASH}\""

echo "=== pgbouncer-userlist Secret 생성 ==="
kubectl create secret generic pgbouncer-userlist \
  --from-literal=userlist.txt="${USERLIST}" \
  --namespace="${NAMESPACE}" \
  --dry-run=client -o yaml | kubectl apply -f -

echo "✅ pgbouncer-userlist 생성 완료"
