# Sourced by the Linux automation scripts.
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
godot="${GODOT:-$root/.tools/Godot_v4.6.3-stable_linux.x86_64}"
local_bin="$root/.tools/sys/usr/bin"
export PATH="$local_bin:$PATH"
export LD_LIBRARY_PATH="$root/.tools/sys/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export LIBGL_ALWAYS_SOFTWARE=1
export LP_NUM_THREADS="${LP_NUM_THREADS:-4}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$root/.tools/data}"
export XDG_CONFIG_HOME="$root/.tools/config"
export XDG_CACHE_HOME="$root/.tools/cache"
mkdir -p "$XDG_DATA_HOME" "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME"
