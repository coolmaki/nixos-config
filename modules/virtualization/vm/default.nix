{ config, lib, pkgs, ... }:
let
  user = config.host.user;
  home = "/home/${user}";
  dataDir = "${home}/.local/share/windows11";
  sharedDir = "${home}/Windows";

  w11-start = pkgs.writeShellScriptBin "w11-start" ''
    set -e
    CONTAINER="windows11"

    if ! ${pkgs.podman}/bin/podman container exists "$CONTAINER" 2>/dev/null; then
      echo "Creating Windows 11 VM container..."
      mkdir -p "${dataDir}" "${sharedDir}"
      ${pkgs.podman}/bin/podman create \
        --name "$CONTAINER" \
        --device /dev/kvm \
        --publish 8006:8006 \
        --publish 3389:3389 \
        --env VERSION=win11 \
        --env RAM_SIZE=8G \
        --env CPU_CORES=4 \
        --env DISK_SIZE=64G \
        --env USERNAME="${user}" \
        --env PASSWORD="windows" \
        --volume "${dataDir}:/storage" \
        --volume "${sharedDir}:/shared" \
        --stop-timeout 120 \
        docker.io/dockurr/windows
      echo "Container created. First start will download and install Windows 11."
    fi

    ${pkgs.podman}/bin/podman start "$CONTAINER"
    echo ""
    echo "Windows 11 VM starting..."
    echo "  Setup:  http://127.0.0.1:8006"
    echo "  RDP:    xfreerdp /v:127.0.0.1:3389"
  '';

  w11-stop = pkgs.writeShellScriptBin "w11-stop" ''
    if ${pkgs.podman}/bin/podman container exists windows11 2>/dev/null; then
      echo "Stopping Windows 11 VM (graceful shutdown, up to 2 min)..."
      ${pkgs.podman}/bin/podman stop windows11
      echo "Windows 11 VM stopped."
    else
      echo "Windows 11 VM container does not exist. Run w11-start first."
    fi
  '';

  w11-status = pkgs.writeShellScriptBin "w11-status" ''
    if ${pkgs.podman}/bin/podman container exists windows11 2>/dev/null; then
      ${pkgs.podman}/bin/podman ps \
        --filter name=windows11 \
        --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
    else
      echo "Windows 11 VM container does not exist."
    fi
  '';
in {
  boot.kernelModules = [ "kvm-intel" ];
  users.users.${user}.extraGroups = [ "kvm" ];

  environment.systemPackages = [
    w11-start
    w11-stop
    w11-status
    pkgs.freerdp
  ];
}
