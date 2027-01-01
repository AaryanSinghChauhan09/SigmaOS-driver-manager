# Changelog

## Unreleased

## Unreleased

### Added
- **ARM SoC GPU detection** (`detect_arm_gpus`): probes `/proc/device-tree`
  compatible strings for Mali Bifrost/Valhall (panfrost), Mali Midgard
  (panfrost), Mali Utgard (lima), VideoCore IV (vc4), VideoCore VI/VII (v3d),
  and Apple AGX (drm/asahi); falls back to platform sysfs DRM driver names.
- **ARM recommendations** on both Arch and Debian: Mali Bifrost/Midgard →
  mesa (panfrost); Mali Utgard → mesa (lima); VideoCore IV → vc4 + libraspberrypi;
  VideoCore VI/VII → v3d + mesa-vulkan-drivers + libraspberrypi; Apple AGX →
  mesa Asahi stack.
- `SIGMAOS_DRIVER_DT_ROOT` env var for testing with a fake device-tree root.
- `vendor_name` / `kernel_driver_for` extended for all ARM SoC GPU tokens.
- `cmd_status` now includes `panfrost|lima|vc4|v3d|agx` in kernel module filter.
- `list_installed_driver_pkgs` includes `libraspberrypi` on Debian/Arch.
- 7 new ARM SoC smoke tests (Mali Bifrost/Arch, Mali Bifrost/Debian, VC4,
  VC6, Mali Utgard, Apple AGX); total: 13 smoke tests, all pass.

- initial SigmaOS-driver-manager component (2026-12-06, `c7acab2`)

### Fixed

- repair UTF-8 mojibake in Cargo.toml description (2026-12-21, `767ab82`)
