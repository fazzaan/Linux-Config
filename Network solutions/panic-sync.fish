# panic-sync.fish
# Designed for quickly connecting to a second computer to replicate your folder over to the other computer.
# Intended for power-outage scenarios, where the internet is inaccessible and your devices are due to run out of battery.
# This can be run after using the Quick Direct Connection commands (ethernet, maybe hotspot), also in this repo.

# Usage:
########
# This will overwrite whatever files are in the target folder on the second computer!!!
# Run in terminal inside the root directory of your Git repo.
# Ensure that the local dir and the target dir have the same URL - /home/farran/Git/$REPO/
#
# panic-sync → assumes aelaerion.local, falls back to Quick Direct Ethernet ip addr
# pacnic-sync 192.168.43.120 → uses whatever volatile hotspot IP you pass in.

# ~/.config/fish/functions/panic-sync.fish
function panic-sync --description "Rsync the current git repo root (including .git and uncommitted work) to HP"
    set -l REPO_ROOT (git rev-parse --show-toplevel 2>/dev/null)
    if test -z "$REPO_ROOT"
        echo "Error: not inside a git repository."
        return 1
    end

    set -l TARGET $argv[1]
    if test -z "$TARGET"
        if getent hosts aelaerion.local >/dev/null 2>&1
            set TARGET "aelaerion.local"
        else
            read -P "HP IP or hostname: " TARGET
            if test -z "$TARGET"
                echo "Error: no target provided."
                return 1
            end
        end
    end

    set -l REPO_NAME (basename "$REPO_ROOT")
    set -l REMOTE_DIR "~/Git/$REPO_NAME"
    echo "Syncing $REPO_ROOT -> farran@$TARGET:$REMOTE_DIR/"

    rsync -avz --delete --progress \
        --rsync-path="mkdir -p $REMOTE_DIR && rsync" \
        --exclude 'node_modules' \
        --exclude 'target' \
        "$REPO_ROOT/" "farran@$TARGET:$REMOTE_DIR/"
end
