#!/bin/bash
# Fails if a Nav2 library or executable needs a shared library missing from the image
install_dir="${1:-/root/nav2_ws/install}"

# Nothing to check when Nav2 was not built (BUILD=false)
[ -f "${install_dir}/setup.bash" ] || exit 0

. "/opt/ros/${ROS_DISTRO}/setup.bash"
. "${install_dir}/setup.bash"

missing=$(find "${install_dir}" -type f \( -name '*.so*' -o -perm /111 \) \
  -exec sh -c 'ldd "$1" 2>/dev/null | grep "not found" | sed "s|^|$1:|"' _ {} \;)

if [ -n "${missing}" ]; then
  echo "Missing shared libraries:"
  echo "${missing}"
  exit 1
fi
