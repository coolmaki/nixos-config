# Windows 11 VM

Windows 11 virtual machine via [dockur/windows](https://github.com/dockur/windows)
running inside podman with KVM acceleration.

## Quick start

```sh
# Start the VM (first run downloads ~8 GB and installs Windows 11)
w11-start

# Check status
w11-status

# Connect via RDP (after Windows is installed)
xfreerdp /v:127.0.0.1:3389 /u:maki /p:windows /cert:ignore +clipboard /dynamic-resolution

# Graceful shutdown
w11-stop
```

## First-run setup

On first run, dockur downloads the Windows 11 ISO and runs an unattended
install. Watch progress at `http://127.0.0.1:8006` in a browser. This takes
10-15 minutes. Once the Windows desktop appears in the browser, you can
connect via RDP.

## Recreating the container

If you change container config (RAM, CPU, password, etc.):

```sh
w11-stop
podman rm windows11
w11-start
```

The VM disk (`~/.local/share/windows11/`) persists across recreates.

## Storage

| Path | Purpose |
|------|---------|
| `~/.local/share/windows11/` | VM disk image (sparse qcow2) |
| `~/Windows/` | Shared folder (bidirectional with VM) |

## Configuration

Edit `modules/virtualization/vm/default.nix` to change:

| Env | Default | Description |
|-----|---------|-------------|
| `RAM_SIZE` | 8G | VM memory |
| `CPU_CORES` | 4 | vCPU count |
| `DISK_SIZE` | 64G | Virtual disk size |
| `PASSWORD` | windows | RDP login password |
