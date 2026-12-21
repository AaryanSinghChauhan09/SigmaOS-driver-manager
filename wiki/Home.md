# SigmaOS-driver-manager

GPU driver detection and management — lists hardware, kernel driver in use, and recommended Arch packages; installs via pacman. Inspired by ubuntu-drivers / Pop!_OS driver manager.

## Overview

`SigmaOS-driver-manager` — GPU driver detection and management — lists hardware, kernel driver in use, and recommended Arch packages; installs via pacman. Inspired by ubuntu-drivers / Pop!_OS driver manager. It follows the fleet-wide
engineering principles: single responsibility, fail-fast errors, secure
defaults, AAA-tested code, and SigmaOS identity only.

## Component Contract

See `COMPONENT.toml` for the machine-readable contract (`provides`,
`depends_on`, maturity). See `AGENTS.md` for agent/contributor rules.

## See Also

- [SigmaOS](https://github.com/AaryanSinghChauhan09/SigmaOS) — fleet connector and registry
