# SigmaOS-driver-manager

GPU driver detection and management for SigmaOS — the Arch-native
equivalent of ubuntu-drivers or the Pop!_OS driver manager.

- **Category:** System
- **Kind:** system_tool
- **Language:** Bash

## Usage

```sh
sigmaos-driver-manager list          # GPUs, kernel driver, recommendation
sigmaos-driver-manager recommended   # recommended package names only
sigmaos-driver-manager status        # modules + installed driver packages
sigmaos-driver-manager install PKG…  # install via pacman (sudo)
```

Detection uses `lspci -nn` with a `/sys/class/drm` fallback, so it works on
hybrid-graphics laptops (Intel+NVIDIA, AMD+NVIDIA) and VMs. Recommendations
cover NVIDIA (open vs proprietary kernel modules), AMD (amdgpu+Mesa),
Intel (i915+Mesa), and virtio-gpu.

## See Also

- `sigmaos-doctor` — includes GPU/driver health checks
- `sigmaos-info` — system information display
- `sigmaos-settings` — desktop settings hub
