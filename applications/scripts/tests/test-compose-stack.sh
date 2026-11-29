#!/bin/bash
# Integration test for applications/scripts/compose-stack.sh.
#
# Runs the real script against a throwaway git repository with real git and
# docker, and fakes for the host-level tools (systemctl, iptables, ip6tables,
# ufw, firewall-cmd) so nothing on this machine changes but a few containers,
# which are removed again. No root needed.
#
#   bash applications/scripts/tests/test-compose-stack.sh

set -euo pipefail

SCRIPT="$(cd "$(dirname "$0")/.." && pwd)/compose-stack.sh"
ROOT=$(mktemp -d)
NAME="cstest-$$"
PASS=0
FAIL=0

cleanup() {
  docker compose --project-name "$NAME" --profile extra down --remove-orphans --volumes >/dev/null 2>&1 || true
  docker ps -aq --filter "label=com.docker.compose.project=${NAME}c" | xargs -r docker rm -f >/dev/null 2>&1 || true
  docker volume rm "${NAME}_data" "${NAME}c_data" >/dev/null 2>&1 || true
  docker image rm "$NAME-app" >/dev/null 2>&1 || true
  rm -rf "$ROOT"
}
trap cleanup EXIT

ok() { PASS=$((PASS + 1)); echo "  ok   $1"; }
bad() { FAIL=$((FAIL + 1)); echo "  FAIL $1"; }
check() { if eval "$2"; then ok "$1"; else bad "$1"; fi; }

# --- fakes ------------------------------------------------------------------
FAKES="$ROOT/fakes"
mkdir -p "$FAKES"
export FAKE_LOG="$ROOT/calls.log" FAKE_FW="$ROOT/fw"
mkdir -p "$FAKE_FW"

cat >"$FAKES/systemctl" <<'EOF'
#!/bin/bash
echo "systemctl $*" >>"$FAKE_LOG"
EOF

# iptables emulation: keeps INPUT rules in a file, in `iptables -S` form.
cat >"$FAKES/iptables" <<'EOF'
#!/bin/bash
f="$FAKE_FW/$(basename "$0").rules"; touch "$f"
echo "$(basename "$0") $*" >>"$FAKE_LOG"
op=$1 chain=$2; shift 2
case "$op" in
  -S) grep -- "^-A $chain " "$f" || true ;;
  -I) shift; { echo "-A $chain $*"; cat "$f"; } >"$f.new"; mv "$f.new" "$f" ;;
  -D) grep -vxF -- "-A $chain $*" "$f" >"$f.new" || true; mv "$f.new" "$f" ;;
esac
EOF
cp "$FAKES/iptables" "$FAKES/ip6tables"

cat >"$FAKES/ufw" <<'EOF'
#!/bin/bash
echo "Status: inactive"
EOF
cat >"$FAKES/firewall-cmd" <<'EOF'
#!/bin/bash
exit 252
EOF
chmod +x "$FAKES"/*

# --- a stack repository -------------------------------------------------------
REPO="$ROOT/repo"
mkdir -p "$REPO/deploy"
cat >"$REPO/deploy/compose.yaml" <<'EOF'
services:
  app:
    build: .
    image: ${IMAGE_NAME}
    command: [sh, -c, "sleep 3600"]
    environment:
      GREETING: ${GREETING:-none}
    volumes:
      - data:/data
  extra:
    image: docker.io/library/busybox:1.36
    profiles: [extra]
    command: [sleep, "3600"]
volumes:
  data:
EOF
# An alternative compose file, chosen by COMPOSE_FILE in the .env
cat >"$REPO/deploy/compose.alt.yaml" <<'EOF'
include:
  - compose.yaml
services:
  app:
    labels:
      stack.test: alt
EOF
# A launcher of the repo's own, for command stacks: records where it ran and its arguments
cat >"$REPO/deploy/launch.sh" <<'EOF'
#!/bin/sh
printf '%s\n' "$PWD" "$@" >"${OUT:-/dev/null}"
EOF
chmod +x "$REPO/deploy/launch.sh"
echo 'FROM docker.io/library/busybox:1.36' >"$REPO/deploy/Dockerfile"
echo '.env' >"$REPO/.gitignore"
git -C "$REPO" init -q -b main
git -C "$REPO" -c user.email=t@t -c user.name=t add -A
git -C "$REPO" -c user.email=t@t -c user.name=t commit -qm one

ENVFILE="$ROOT/app.env"
run() {
  PATH="$FAKES:$PATH" \
    APP_ACTION="${ACTION:-up}" APP_ENV_FILE="$ENVFILE" \
    STACK_NAME="${TEST_NAME:-$NAME}" STACK_REPOSITORY="$REPO" STACK_REF=main STACK_PATH=deploy \
    STACK_DIRECTORY="${TEST_DIR:-$ROOT/opt/stacks/$NAME}" STACK_PORTS="${PORTS:-}" \
    STACK_STATE_DIR="$ROOT/state" STACK_UNIT_DIR="$ROOT/units" STACK_LIB_DIR="$ROOT/lib" \
    STACK_LOCK_DIR="$ROOT/lock" STACK_SKIP_PACKAGES=1 \
    bash "$SCRIPT"
}
mkdir -p "$ROOT/units"
CHECKOUT="$ROOT/opt/stacks/$NAME"
app_id() { docker compose --project-name "$NAME" ps -q app; }
fw_rules() { grep -c -- "--comment stack:$NAME " "$FAKE_FW/iptables.rules" 2>/dev/null || true; }

echo "compose-stack.sh integration test ($NAME)"

# --- first deploy ----------------------------------------------------------------
printf "IMAGE_NAME='%s'\nGREETING='hello'\nCOMPOSE_PROFILES='extra'\n" "$NAME-app" >"$ENVFILE"
PORTS="51000-51001/udp 8443/tcp" run >"$ROOT/out1" 2>&1 || { cat "$ROOT/out1"; bad "first up exits 0"; exit 1; }
check "first up builds" "grep -q 'source or environment changed' '$ROOT/out1'"
check "app container running" "[ -n \"\$(app_id)\" ]"
check "profiled service running (COMPOSE_PROFILES from .env)" "[ -n \"\$(docker compose --project-name '$NAME' ps -q extra)\" ]"
check ".env installed from APP_ENV_FILE" "cmp -s '$ENVFILE' '$CHECKOUT/deploy/.env'"
check ".env is private" "[ \"\$(stat -c %a '$CHECKOUT/deploy/.env')\" = 600 ]"
check "environment reaches the container" "docker inspect \"\$(app_id)\" --format '{{.Config.Env}}' | grep -q GREETING=hello"
check "firewall: one rule per port, tagged" "[ \"\$(fw_rules)\" = 2 ]"
check "firewall: ip6tables too" "[ \"\$(grep -c 'stack:$NAME ' '$FAKE_FW/ip6tables.rules')\" = 2 ]"
check "firewall: range uses iptables syntax" "grep -q -- '--dport 51000:51001' '$FAKE_FW/iptables.rules'"
check "unit installed" "[ -f '$ROOT/units/stack-$NAME.service' ]"
check "unit re-applies the firewall before start" "grep -q 'ExecStartPre=$ROOT/lib/compose-stack.sh firewall $NAME' '$ROOT/units/stack-$NAME.service'"
check "unit starts the stack in the project dir" "grep -q 'WorkingDirectory=$CHECKOUT/deploy' '$ROOT/units/stack-$NAME.service'"
check "unit enabled and started" "grep -q 'systemctl enable stack-$NAME.service' '$FAKE_LOG' && grep -q 'systemctl start stack-$NAME.service' '$FAKE_LOG'"
check "script installed for the unit" "[ -x '$ROOT/lib/compose-stack.sh' ]"

# --- converge with nothing new ------------------------------------------------------
ID1=$(app_id)
: >"$FAKE_LOG"
PORTS="51000-51001/udp 8443/tcp" run >"$ROOT/out2" 2>&1 || { cat "$ROOT/out2"; bad "second up exits 0"; }
check "no-op run does not rebuild" "! grep -q 'source or environment changed' '$ROOT/out2'"
check "no-op run keeps the container" "[ \"\$(app_id)\" = '$ID1' ]"
check "no-op run leaves the unit alone" "! grep -q daemon-reload '$FAKE_LOG'"
check "no-op run does not duplicate firewall rules" "[ \"\$(fw_rules)\" = 2 ]"

# --- environment change ---------------------------------------------------------------
sed -i "s/hello/bye/" "$ENVFILE"
PORTS="51000-51001/udp" run >"$ROOT/out3" 2>&1 || { cat "$ROOT/out3"; bad "env change up exits 0"; }
check "environment change rebuilds" "grep -q 'source or environment changed' '$ROOT/out3'"
check "environment change recreates the container" "docker inspect \"\$(app_id)\" --format '{{.Config.Env}}' | grep -q GREETING=bye"
check "removed port is closed" "[ \"\$(fw_rules)\" = 1 ] && ! grep -q 8443 '$FAKE_FW/iptables.rules'"

# --- new commit -------------------------------------------------------------------------
echo "# two" >>"$REPO/deploy/Dockerfile"
git -C "$REPO" -c user.email=t@t -c user.name=t commit -qam two
PORTS="51000-51001/udp" run >"$ROOT/out4" 2>&1 || { cat "$ROOT/out4"; bad "new commit up exits 0"; }
check "new commit is checked out" "[ \"\$(git -C '$CHECKOUT' rev-parse HEAD)\" = \"\$(git -C '$REPO' rev-parse HEAD)\" ]"
check "new commit rebuilds" "grep -q 'checked out main' '$ROOT/out4' && grep -q 'source or environment changed' '$ROOT/out4'"
check "untracked .env survives the checkout" "grep -q bye '$CHECKOUT/deploy/.env'"

# --- COMPOSE_FILE from the .env -------------------------------------------------------------
# SSM runs the script from a directory of its own, and compose resolves
# COMPOSE_FILE against the working directory, so run it from somewhere else.
echo "COMPOSE_FILE='compose.alt.yaml'" >>"$ENVFILE"
(cd "$ROOT" && PORTS="51000-51001/udp" run) >"$ROOT/out6" 2>&1 || { cat "$ROOT/out6"; bad "COMPOSE_FILE up exits 0"; }
check "COMPOSE_FILE from .env picks the compose file, from any working directory" "[ \"\$(docker inspect \"\$(app_id)\" --format '{{index .Config.Labels \"stack.test\"}}')\" = alt ]"

# --- secrets ----------------------------------------------------------------------------------
# A fake aws CLI serving secrets from files: $FAKE_SECRETS/<name part of the ARN>
export FAKE_SECRETS="$ROOT/secrets"
mkdir -p "$FAKE_SECRETS/platformer/test/huggingface"
cat >"$FAKES/aws" <<'EOF'
#!/bin/bash
echo "aws $1 $2" >>"$FAKE_LOG"
[ "$1 $2" = "secretsmanager get-secret-value" ] || exit 2
while [ $# -gt 0 ]; do case "$1" in --secret-id) id=$2; shift ;; --region) region=$2; shift ;; esac; shift; done
[ "$region" = us-test-1 ] || { echo "wrong region" >&2; exit 254; }
f="$FAKE_SECRETS/${id##*:secret:}"
[ -f "$f" ] || { echo "ResourceNotFoundException" >&2; exit 254; }
cat "$f"
EOF
chmod +x "$FAKES/aws"
SECRET="$FAKE_SECRETS/platformer/test/huggingface/hf_token-AbCd"
ARN="arn:aws:secretsmanager:us-test-1:123456789012:secret:platformer/test/huggingface/hf_token-AbCd"
srun() { STACK_SECRETS="HF_TOKEN=$ARN" STACK_REGION=us-test-1 PORTS="51000-51001/udp" run; }

printf 'hf_s3cr3t' >"$SECRET"
srun >"$ROOT/out_s1" 2>&1 || { cat "$ROOT/out_s1"; bad "secrets up exits 0"; }
check "secrets: the value is appended to the .env" "grep -qx \"HF_TOKEN='hf_s3cr3t'\" '$CHECKOUT/deploy/.env' && grep -q '^GREETING=' '$CHECKOUT/deploy/.env'"
check "secrets: the .env stays private" "[ \"\$(stat -c %a '$CHECKOUT/deploy/.env')\" = 600 ]"
check "secrets: the value never reaches the output" "! grep -q hf_s3cr3t '$ROOT/out_s1' && grep -q 'secret HF_TOKEN: platformer/test/huggingface/hf_token-AbCd' '$ROOT/out_s1'"
check "secrets: a new secret counts as a changed environment" "grep -q 'source or environment changed' '$ROOT/out_s1'"
srun >"$ROOT/out_s2" 2>&1 || { cat "$ROOT/out_s2"; bad "secrets no-op exits 0"; }
check "secrets: an unchanged secret changes nothing" "! grep -q 'source or environment changed' '$ROOT/out_s2'"
printf 'hf_r0tated' >"$SECRET"
srun >"$ROOT/out_s3" 2>&1 || { cat "$ROOT/out_s3"; bad "secrets rotation exits 0"; }
check "secrets: a rotated secret is picked up and recreates the stack" "grep -qx \"HF_TOKEN='hf_r0tated'\" '$CHECKOUT/deploy/.env' && grep -q 'source or environment changed' '$ROOT/out_s3'"
check "secrets: no region fails" "! STACK_SECRETS=\"HF_TOKEN=$ARN\" run >/dev/null 2>&1"
check "secrets: an unreadable secret fails" "! STACK_SECRETS=\"HF_TOKEN=${ARN}x\" STACK_REGION=us-test-1 run >/dev/null 2>&1"
printf "it's" >"$SECRET"
check "secrets: a value the .env can't hold fails" "! srun >/dev/null 2>&1"
rm -f "$FAKES/aws"

# --- unit entry points ------------------------------------------------------------------------
PATH="$FAKES:$PATH" STACK_STATE_DIR="$ROOT/state" bash "$ROOT/lib/compose-stack.sh" unfirewall "$NAME"
check "unfirewall removes the rules" "[ \"\$(fw_rules)\" = 0 ]"
PATH="$FAKES:$PATH" STACK_STATE_DIR="$ROOT/state" bash "$ROOT/lib/compose-stack.sh" firewall "$NAME" >/dev/null
check "firewall re-applies them" "[ \"\$(fw_rules)\" = 1 ]"

# --- bad input ----------------------------------------------------------------------------------
check "bad port spec fails" "! PORTS='51000:51001' run >/dev/null 2>&1"
check "bad stack name fails" "! TEST_NAME='Bad Name' run >/dev/null 2>&1"
mkdir -p "$ROOT/occupied" && touch "$ROOT/occupied/file"
check "refuses a non-empty, non-git directory" "! TEST_DIR='$ROOT/occupied' run >/dev/null 2>&1 && [ -f '$ROOT/occupied/file' ]"

# --- teardown ------------------------------------------------------------------------------------
: >"$FAKE_LOG"
ACTION=down run >"$ROOT/out5" 2>&1 || { cat "$ROOT/out5"; bad "down exits 0"; }
check "down removes all containers, profiled ones too" "[ -z \"\$(docker compose --project-name '$NAME' --profile extra ps -aq)\" ]"
check "down keeps named volumes" "docker volume inspect '${NAME}_data' >/dev/null 2>&1"
check "down closes the firewall" "[ \"\$(fw_rules)\" = 0 ]"
check "down disables and removes the unit" "grep -q 'systemctl disable --now stack-$NAME.service' '$FAKE_LOG' && [ ! -f '$ROOT/units/stack-$NAME.service' ]"
check "down removes the checkout and state" "[ ! -e '$CHECKOUT' ] && [ ! -e '$ROOT/state/$NAME' ]"
ACTION=down run >/dev/null 2>&1
check "down is idempotent" "[ \$? -eq 0 ]"

# --- command stacks ------------------------------------------------------------------------------
# A repo with its own launcher: the unit runs STACK_COMMAND in the foreground.
CNAME="${NAME}c"
CDIR="$ROOT/opt/stacks/$CNAME"
CSTATE="$ROOT/state/$CNAME"
CUNIT="$ROOT/units/stack-$CNAME.service"
ENVFILE="$ROOT/cmd.env"
printf "IMAGE_NAME='%s'\nGREETING='hi'\n" "$NAME-app" >"$ENVFILE"
cmd_run() { TEST_NAME="$CNAME" TEST_DIR="$CDIR" STACK_COMMAND="$1" STACK_STOP_COMMAND="${2:-}" run; }
cmd_containers() { docker ps -aq --filter "label=com.docker.compose.project=$CNAME"; }

: >"$FAKE_LOG"
cmd_run "./launch.sh --alpha 'two words'" "./launch.sh stop" >"$ROOT/out7" 2>&1 || { cat "$ROOT/out7"; bad "command up exits 0"; }
check "command: unit runs the start script in the foreground, kept running" "grep -q '^Type=simple' '$CUNIT' && grep -qx 'ExecStart=/bin/bash $CSTATE/start' '$CUNIT' && grep -qx 'Restart=always' '$CUNIT'"
check "command: unit stops with the stop command, then reaps and closes the firewall" "grep -qx 'ExecStop=/bin/bash $CSTATE/stop' '$CUNIT' && grep -qx 'ExecStopPost=$ROOT/lib/compose-stack.sh reap $CNAME' '$CUNIT' && grep -qx 'ExecStopPost=$ROOT/lib/compose-stack.sh unfirewall $CNAME' '$CUNIT'"
check "command: the .env and the project name reach the command" "grep -qx 'EnvironmentFile=-$CDIR/deploy/.env' '$CUNIT' && grep -qx 'Environment=COMPOSE_PROJECT_NAME=$CNAME' '$CUNIT'"
check "command: the script itself starts no containers" "[ -z \"\$(cmd_containers)\" ]"
check "command: first run (re)starts the unit" "grep -q 'systemctl restart stack-$CNAME.service' '$FAKE_LOG'"
OUT="$ROOT/launched" bash "$CSTATE/start"
check "command: runs from the project dir, arguments as written" "[ \"\$(cat '$ROOT/launched')\" = \"\$(printf '%s\n' '$CDIR/deploy' --alpha 'two words')\" ]"

: >"$FAKE_LOG"
cmd_run "./launch.sh --alpha 'two words'" "./launch.sh stop" >"$ROOT/out8" 2>&1 || { cat "$ROOT/out8"; bad "command no-op exits 0"; }
check "command: no-op run only makes sure the unit is started" "grep -q 'systemctl start stack-$CNAME.service' '$FAKE_LOG' && ! grep -q 'systemctl restart' '$FAKE_LOG'"

: >"$FAKE_LOG"
cmd_run "./launch.sh --beta" >"$ROOT/out9" 2>&1 || { cat "$ROOT/out9"; bad "command change exits 0"; }
check "command: a new command restarts the unit" "grep -q 'systemctl restart stack-$CNAME.service' '$FAKE_LOG' && grep -qx -- './launch.sh --beta' '$CSTATE/start'"
check "command: without a stop command there is no ExecStop" "! grep -q '^ExecStop=' '$CUNIT' && [ ! -e '$CSTATE/stop' ]"

# Compose labels every container of a project, `compose run` one-offs included
docker run -d --label "com.docker.compose.project=$CNAME" --label com.docker.compose.oneoff=True docker.io/library/busybox:1.36 sleep 3600 >/dev/null
PATH="$FAKES:$PATH" bash "$ROOT/lib/compose-stack.sh" reap "$CNAME" >/dev/null
check "reap removes the project's leftover containers" "[ -z \"\$(cmd_containers)\" ]"

: >"$FAKE_LOG"
TEST_NAME="$CNAME" TEST_DIR="$CDIR" run >"$ROOT/out10" 2>&1 || { cat "$ROOT/out10"; bad "switch to compose exits 0"; }
check "switching to a compose stack stops the command unit first" "grep -q 'systemctl stop stack-$CNAME.service' '$FAKE_LOG' && grep -qx 'Type=oneshot' '$CUNIT' && [ -n \"\$(cmd_containers)\" ]"
: >"$FAKE_LOG"
cmd_run "./launch.sh --alpha" "./launch.sh stop" >"$ROOT/out11" 2>&1 || { cat "$ROOT/out11"; bad "switch to command exits 0"; }
check "switching back stops the compose unit first" "grep -q 'systemctl stop stack-$CNAME.service' '$FAKE_LOG' && grep -qx 'Type=simple' '$CUNIT'"

: >"$FAKE_LOG"
ACTION=down cmd_run "./launch.sh --alpha" "./launch.sh stop" >"$ROOT/out12" 2>&1 || { cat "$ROOT/out12"; bad "command down exits 0"; }
check "command down: unit disabled, leftovers reaped, checkout and state removed" "grep -q 'systemctl disable --now stack-$CNAME.service' '$FAKE_LOG' && [ -z \"\$(cmd_containers)\" ] && [ ! -e '$CDIR' ] && [ ! -e '$CSTATE' ]"

echo
echo "$PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
