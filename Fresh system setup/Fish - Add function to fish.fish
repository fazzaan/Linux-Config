# fish function to live-symlink fish function files into .config/fish/functions
# Suitable for situations where you have a bunch of .fish files lying around (e.g. in Git) that you don't want to keep copying over into Fish's function directory.

function addfunc
    for file in $argv
        set -l full_path (realpath "$file")
        ln -sf "$full_path" ~/.config/fish/functions/(basename "$full_path")
        echo "Tracked: "(basename "$full_path")
    end
end

function rmfunc
    if contains -- --clean $argv
        for link in ~/.config/fish/functions/*.fish
            if test -L "$link" -a ! -e "$link"
                set -l name (basename "$link" .fish)
                rm "$link"
                functions -e "$name"
                echo "Cleaned broken link: $name"
            end
        end
        return
    end

    for item in $argv
        # Works whether you pass "my_func" or "my_func.fish"
        set -l name (string replace -r '\.fish$' '' (basename "$item"))
        set -l target ~/.config/fish/functions/"$name.fish"

        if test -L "$target"
            rm "$target"
            functions -e "$name"
            echo "Removed: $name"
        else
            echo "Not a tracked symlink (skipped): $name"
        end
    end
end

funcsave addfunc
funcsave rmfunc

mkdir -p ~/.config/fish/completions
echo '
function __rmfunc_completions
    for link in ~/.config/fish/functions/*.fish
        if test -L "$link"
            basename "$link" .fish
        end
    end
end

complete -c rmfunc -f -a "(__rmfunc_completions)"
complete -c rmfunc -f -l clean -d "Remove all broken symlinks"
' > ~/.config/fish/completions/rmfunc.fish
