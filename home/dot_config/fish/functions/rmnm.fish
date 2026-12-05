function rmnm
    if not test -d node_modules
        return 0
    end
    set -l timestamp (date '+%Y%m%d-%H%M%S')
    set -l dest "/tmp/node_modules-$timestamp"
    echo "Moving node_modules to $dest..."
    if mv node_modules "$dest"
        echo "Successfully moved node_modules to $dest"
    end
end
