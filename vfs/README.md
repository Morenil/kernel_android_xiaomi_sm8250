# Hybrid Mount VFS kernel subsystem

This directory vendors Hybrid Mount's VFS kernel provider (`hybridmount`, protocol
`hm1`) for the 4.19 kernel built by this repository. The provider is built into
`Image` with `CONFIG_HYBRIDMOUNT=y`; no prebuilt `.ko` and no extra KernelSU module
are used.

## Source

- Taken from Hybrid Mount 6.3.0's `vfs/src` (`hybridmount.c`, `hybridmount.h`,
  `Kconfig`, `Makefile`, `LICENSE`, `PROVENANCE`, `UPSTREAM_README.md`).
- Derived from NoMount; see `src/PROVENANCE` for the upstream commit and the
  divergences that Hybrid Mount records.
- License: GPL-2.0-only. The original license text is in `src/LICENSE`.

## Local change for 4.19

The 4.19 tree compiles this source with GCC when the `struct path` zero
initializations are written in positional form and `-Werror=designated-init` is
active. Three of those initializations in `hybridmount.c` use designated fields
instead. No functional code was changed.

## Build integration

`.github/workflows/build.yml` runs `vfs/setup.sh` in the downloaded kernel source
tree. The script copies the sources into `fs/hybridmount`, adds the directory to
`fs/Makefile`, and sources its Kconfig from `fs/Kconfig`. The configure step then
enables `CONFIG_HYBRIDMOUNT=y` for both variants.

Hybrid Mount's own module is untouched. After booting a kernel with this change,
`hybrid-mount vfs doctor` should report the `hm1` provider built into the kernel.
