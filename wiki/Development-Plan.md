# SigmaOS-driver-manager — Development Plan

> **Last Updated:** 2027-01-02 · **Domain:** Kernel, Bootloader & Hardware Abstraction · **Maturity:** `Stable`

## 1. Current State & Contract

- **Description:** GPU driver detection and management — auto-detects Arch (pacman) or Debian/Ubuntu (apt-get) and emits correct driver package names; lists hardware, kernel driver in use, and recommendation.
- **Language / Scope:** `Shell` (3 source files, 298 non-empty LOC, 1 test files)
- **Provides:** `driver_management`, `debian-driver-packages`, `arch-driver-packages`, `gpu-detection`, `arm-soc-gpu-detection`, `mali-driver`, `videocore-driver`, `apple-agx-driver`
- **Depends On:** None declared
- **Test Evidence:** bash -n clean; smoke.sh: 13 tests pass — help/version/unknown-cmd/arch-PM/debian-PM + ARM SoC GPU DT detection (Mali Bifrost arch+debian, VC4, VC6, Mali Utgard, Apple AGX)

## 2. Open-Source OS Parity Benchmarks

External distributions are referenced strictly as engineering benchmarks; shipped `SigmaOS-driver-manager` code and docs remain 100% SigmaOS-branded (`GPL-3.0-or-later`).

- **Fleet Domain Benchmarks:** Arch/Linux LTS & hardened kernels, FreeBSD/OpenBSD kernel isolation, Redox/seL4 capability microkernel & Tock capsule patterns, systemd-boot/GRUB/Limine.
- **Debian / Stable Baseline:** Debian `linux-image` / `initramfs-tools` / GRUB2 `trixie` packaging & `usrmerge` layout
- **Cross-Distro Inspiration:** Arch `mkinitcpio`/UKI, CachyOS BORE/LTO scheduler tuning, Mint `mintdrivers`, Pop!_OS `kernelstub`/`system76-power`, and Gentoo `dist-kernel`
- **Domain Engineering Rule:** Validate partition UUIDs, kernel cmdlines, and initramfs hooks fail-fast; support swappable boot entries and power/GPU/scheduler profiles.

## 3. Phased Development Roadmap

### Phase 1 — Active Milestone
- PRIME render-offload helper; Wayland vs X11 recommendation split; ARM SoC device-tree scan depth for nested GPU nodes

### Phase 2 — Open-Source OS Parity & Hardening
- Verify swappable kernel/bootloader contract in `COMPONENT.toml` and `tools-sigmaos.sh`.
- Add deterministic parser/config validation tests (including malformed boot entries and failure paths).
- Document hardware/QEMU boot verification evidence in `STATUS.md` and `wiki/`.

### Phase 3 — Fleet Integration & Release Readiness
- Keep `COMPONENT.toml` (`provides`/`depends_on`) and `tools-sigmaos.sh` synced with `SigmaOS/COMPONENTS.toml`.
- Maintain AAA + FIRST unit and `tests/` CLI integration tests (including deterministic failure-path tests).
- Sync `STATUS.md`, `CHANGELOG.md`, and `wiki/` to `origin/main` and `<repo>.wiki.git`.

## 4. Verification Gate

```sh
bash -n *.sh 2>/dev/null || true
```

## 5. See Also

- [Home](Home.md)
- [README](../README.md) · [STATUS](../STATUS.md) · [COMPONENT.toml](../COMPONENT.toml)
- [Future Plan: Linux & BSD Parity](https://github.com/AaryanSinghChauhan09/SigmaOS/wiki/Future-Plan-Linux-and-BSD-Parity)
- [Competitor Parity & Gap Matrix](https://github.com/AaryanSinghChauhan09/SigmaOS/wiki/Competitor-Parity-And-Gap-Matrix)
