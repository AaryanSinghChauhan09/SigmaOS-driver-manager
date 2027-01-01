#!/usr/bin/env bash
# Smoke tests for sigmaos-driver-manager (SigmaOS-driver-manager)
# Verifies: syntax, help output, unknown-command rejection, PM detection.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TOOL="$ROOT/sigmaos-driver-manager"
FAIL=0

check() { # check <desc> <cmd...>
    local desc="$1"; shift
    if "$@" >/dev/null 2>&1; then
        echo "ok - $desc"
    else
        echo "not ok - $desc"
        FAIL=$((FAIL + 1))
    fi
}

check "bash -n syntax" bash -n "$TOOL"

out=$("$TOOL" --help 2>&1); rc=$?
if [ "$rc" -eq 0 ] && [ -n "$out" ]; then
    echo "ok - --help exits 0 with output"
else
    echo "not ok - --help (rc=$rc, out empty=$([ -z "$out" ] && echo yes || echo no))"
    FAIL=$((FAIL + 1))
fi

out=$("$TOOL" --version 2>&1); rc=$?
if [ "$rc" -eq 0 ] && echo "$out" | grep -q "sigmaos-driver-manager"; then
    echo "ok - --version exits 0 with name"
else
    echo "not ok - --version (rc=$rc output='$out')"
    FAIL=$((FAIL + 1))
fi

"$TOOL" __sigmaos_no_such_cmd__ >/dev/null 2>&1
rc=$?
if [ "$rc" -ne 0 ]; then
    echo "ok - unknown command rejected (rc=$rc)"
else
    echo "not ok - unknown command accepted"
    FAIL=$((FAIL + 1))
fi

# Verify Debian PM family: recommend_for_debian emits correct package names.
out=$(SIGMAOS_DRIVER_PM=apt-get SIGMAOS_DRIVER_PM_FAMILY=debian \
    SIGMAOS_DRIVER_LSPCI=/bin/false "$TOOL" recommended 2>&1); rc=$?
# Exit 2 means no GPU detected — that is expected in CI; just verify PM path worked.
if [ "$rc" -eq 2 ] || echo "$out" | grep -qiE "nvidia-driver|mesa-vulkan"; then
    echo "ok - debian PM family accepted (rc=$rc)"
else
    echo "not ok - debian PM family failed (rc=$rc out='$out')"
    FAIL=$((FAIL + 1))
fi

# Verify Arch PM family path is accepted.
out=$(SIGMAOS_DRIVER_PM=pacman SIGMAOS_DRIVER_PM_FAMILY=arch \
    SIGMAOS_DRIVER_LSPCI=/bin/false "$TOOL" recommended 2>&1); rc=$?
if [ "$rc" -eq 2 ] || echo "$out" | grep -qiE "mesa|nvidia-open"; then
    echo "ok - arch PM family accepted (rc=$rc)"
else
    echo "not ok - arch PM family failed (rc=$rc out='$out')"
    FAIL=$((FAIL + 1))
fi

# --- ARM SoC GPU detection tests via fake device-tree ------------------------

ARM_DT_DIR=$(mktemp -d)

# Mali Bifrost/Valhall (arm,mali-g52 matches arm,mali-g[0-9])
mkdir -p "$ARM_DT_DIR/gpu@ff300000"
printf 'arm,mali-g52\0' > "$ARM_DT_DIR/gpu@ff300000/compatible"

out=$(SIGMAOS_DRIVER_PM=apt-get SIGMAOS_DRIVER_PM_FAMILY=debian \
    SIGMAOS_DRIVER_LSPCI=/bin/false \
    SIGMAOS_DRIVER_DT_ROOT="$ARM_DT_DIR" \
    "$TOOL" recommended 2>&1); rc=$?
if echo "$out" | grep -qi "panfrost\|mesa"; then
    echo "ok - Mali Bifrost detected via fake DT (debian packages)"
else
    echo "not ok - Mali Bifrost DT detection failed (rc=$rc out='$out')"
    FAIL=$((FAIL + 1))
fi

out2=$(SIGMAOS_DRIVER_PM=pacman SIGMAOS_DRIVER_PM_FAMILY=arch \
    SIGMAOS_DRIVER_LSPCI=/bin/false \
    SIGMAOS_DRIVER_DT_ROOT="$ARM_DT_DIR" \
    "$TOOL" recommended 2>&1)
if echo "$out2" | grep -qi "mesa"; then
    echo "ok - Mali Bifrost detected via fake DT (arch packages)"
else
    echo "not ok - Mali Bifrost arch packages failed (out='$out2')"
    FAIL=$((FAIL + 1))
fi

rm -rf "$ARM_DT_DIR"

# VideoCore VI (Raspberry Pi 4/5 — brcm,bcm2712-v3d)
VC_DT_DIR=$(mktemp -d)
mkdir -p "$VC_DT_DIR/v3d@7ec04000"
printf 'brcm,bcm2712-v3d\0' > "$VC_DT_DIR/v3d@7ec04000/compatible"

out=$(SIGMAOS_DRIVER_PM=apt-get SIGMAOS_DRIVER_PM_FAMILY=debian \
    SIGMAOS_DRIVER_LSPCI=/bin/false \
    SIGMAOS_DRIVER_DT_ROOT="$VC_DT_DIR" \
    "$TOOL" recommended 2>&1); rc=$?
if echo "$out" | grep -qi "libraspberrypi\|mesa"; then
    echo "ok - VideoCore VI detected via fake DT (debian)"
else
    echo "not ok - VideoCore VI DT detection failed (rc=$rc out='$out')"
    FAIL=$((FAIL + 1))
fi

rm -rf "$VC_DT_DIR"

# VideoCore IV (Raspberry Pi 1/2/3 — brcm,bcm2835-vc4)
VC4_DT_DIR=$(mktemp -d)
mkdir -p "$VC4_DT_DIR/vc4@7e400000"
printf 'brcm,bcm2835-vc4\0' > "$VC4_DT_DIR/vc4@7e400000/compatible"

out=$(SIGMAOS_DRIVER_PM=apt-get SIGMAOS_DRIVER_PM_FAMILY=debian \
    SIGMAOS_DRIVER_LSPCI=/bin/false \
    SIGMAOS_DRIVER_DT_ROOT="$VC4_DT_DIR" \
    "$TOOL" recommended 2>&1); rc=$?
if echo "$out" | grep -qi "libraspberrypi\|mesa"; then
    echo "ok - VideoCore IV detected via fake DT (debian)"
else
    echo "not ok - VideoCore IV DT detection failed (rc=$rc out='$out')"
    FAIL=$((FAIL + 1))
fi

rm -rf "$VC4_DT_DIR"

# Mali Utgard (arm,mali-400 -> lima driver)
UTGARD_DT_DIR=$(mktemp -d)
mkdir -p "$UTGARD_DT_DIR/gpu@1c40000"
printf 'arm,mali-400\0' > "$UTGARD_DT_DIR/gpu@1c40000/compatible"

out=$(SIGMAOS_DRIVER_PM=apt-get SIGMAOS_DRIVER_PM_FAMILY=debian \
    SIGMAOS_DRIVER_LSPCI=/bin/false \
    SIGMAOS_DRIVER_DT_ROOT="$UTGARD_DT_DIR" \
    "$TOOL" recommended 2>&1); rc=$?
if echo "$out" | grep -qi "mesa\|lima"; then
    echo "ok - Mali Utgard detected via fake DT (debian)"
else
    echo "not ok - Mali Utgard DT detection failed (rc=$rc out='$out')"
    FAIL=$((FAIL + 1))
fi

rm -rf "$UTGARD_DT_DIR"

# Apple AGX (apple,agx-t8103 — M1 GPU)
APPLE_DT_DIR=$(mktemp -d)
mkdir -p "$APPLE_DT_DIR/gpu"
printf 'apple,agx-t8103\0' > "$APPLE_DT_DIR/gpu/compatible"

out=$(SIGMAOS_DRIVER_PM=apt-get SIGMAOS_DRIVER_PM_FAMILY=debian \
    SIGMAOS_DRIVER_LSPCI=/bin/false \
    SIGMAOS_DRIVER_DT_ROOT="$APPLE_DT_DIR" \
    "$TOOL" recommended 2>&1); rc=$?
if echo "$out" | grep -qi "mesa"; then
    echo "ok - Apple AGX detected via fake DT (debian)"
else
    echo "not ok - Apple AGX DT detection failed (rc=$rc out='$out')"
    FAIL=$((FAIL + 1))
fi

rm -rf "$APPLE_DT_DIR"

if [ "$FAIL" -eq 0 ]; then
    echo "PASS: all smoke tests passed"
else
    echo "FAIL: $FAIL smoke test(s) failed"
fi
exit "$FAIL"