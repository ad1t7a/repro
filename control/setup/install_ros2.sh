#!/bin/bash
#
# Minimal ROS 2 (Jazzy) installer for Ubuntu 24.04 (noble).
# - No project-specific tooling (no Anzu, no Bazel).
# - Uses HTTP for the ROS repo to avoid TLS cert mismatch.
# - Forces apt to prefer IPv4 to dodge broken IPv6 mirror.

set -euo pipefail

echo "=== Minimal ROS 2 Jazzy installer ==="

# Must NOT be run as root; we use sudo where needed.
if [[ "${EUID}" -eq 0 ]]; then
    echo "Do NOT run this script as root; it will use sudo as needed."
    exit 1
fi

# 0) Basic sanity: ensure we are on Ubuntu 24.04
. /etc/os-release
if [[ "${VERSION_ID}" != "24.04" ]]; then
    echo "This script only supports Ubuntu 24.04 (noble). Detected: ${VERSION_ID}"
    exit 1
fi

# 1) Basic tools needed for everything else.
echo "--- Installing minimal prerequisites ---"
sudo apt-get update -y
sudo apt-get install -y \
    software-properties-common \
    curl \
    gnupg \
    lsb-release \
    ca-certificates

# 2) Force apt to use IPv4 (avoid the IPv6 mirror with bad cert / host mapping).
echo "--- Configuring apt to prefer IPv4 ---"
sudo mkdir -p /etc/apt/apt.conf.d
echo 'Acquire::ForceIPv4 "true";' | sudo tee /etc/apt/apt.conf.d/99force-ipv4 >/dev/null

# 3) Add the ROS 2 apt repository (HTTP, not HTTPS).
echo "--- Adding ROS 2 apt repository over HTTP ---"

ROS_DISTRO="jazzy"
UBUNTU_CODENAME="$(lsb_release -sc)"

# Optional: still install the ROS key (even though we're using http). This
# allows apt to verify package signatures.
sudo curl -sSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.key \
    -o /usr/share/keyrings/ros-archive-keyring.gpg

echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/ros-archive-keyring.gpg] \
http://packages.ros.org/ros2/ubuntu ${UBUNTU_CODENAME} main" \
  | sudo tee /etc/apt/sources.list.d/ros2.list > /dev/null

# 4) Update and install ROS 2 Jazzy Desktop.
echo "--- Installing ROS 2 Jazzy Desktop ---"
sudo apt-get update -y
sudo apt-get install -y "ros-${ROS_DISTRO}-desktop"

sudo apt-get install -y \
  ros-jazzy-compressed-depth-image-transport \
  ros-jazzy-compressed-image-transport \
  ros-jazzy-theora-image-transport \
  ros-jazzy-rmw-cyclonedds-cpp \
  ros-jazzy-test-msgs
sudo apt-get install -y python3-toposort
# Optionally: basic dev tools (you can comment these out if you really want bare minimum).
sudo apt-get install -y \
    python3-rosdep \
    python3-colcon-common-extensions

# 5) Initialize rosdep (needed for building a lot of ROS-based packages).
echo "--- Initializing rosdep ---"
if [[ ! -f /etc/ros/rosdep/sources.list* ]]; then
    sudo rosdep init
fi
rosdep update --rosdistro="${ROS_DISTRO}"

# 6) Add environment setup & ros_distro variable to ~/.bashrc
echo "--- Updating ~/.bashrc with ROS environment ---"

if ! grep -q "/opt/ros/${ROS_DISTRO}/setup.bash" "${HOME}/.bashrc"; then
    echo "source /opt/ros/${ROS_DISTRO}/setup.bash" >> "${HOME}/.bashrc"
fi

if ! grep -q "export ros_distro=${ROS_DISTRO}" "${HOME}/.bashrc"; then
    echo "export ros_distro=${ROS_DISTRO}" >> "${HOME}/.bashrc"
fi

echo ""
echo "=== ROS 2 Jazzy installation complete ==="
echo "Open a new terminal, or run:"
echo "  source ~/.bashrc"
echo "Then try:"
echo "  echo \$ros_distro"
echo "  ros2 topic list"
