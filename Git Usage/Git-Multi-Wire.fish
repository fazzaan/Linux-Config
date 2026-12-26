# ~/.config/fish/functions/git-multi-wire.fish
function git-multi-wire --description "Configure origin (GitLab fetch, GL+GH+optional Rad push) for current repo"
    set -l REPO (basename (pwd))
    set -l GL_URL "git@gitlab.com:fazzaan/$REPO.git"
    set -l GH_URL "git@github.com:fazzaan/$REPO.git"

    git remote remove origin 2>/dev/null
    git remote add origin $GL_URL
    git remote set-url --add --push origin $GL_URL
    git remote set-url --add --push origin $GH_URL

    if git remote get-url --push rad >/dev/null 2>&1
        set -l RAD_URL (git remote get-url --push rad)
        git remote set-url --add --push origin $RAD_URL
    end

    git remote remove github 2>/dev/null
    git remote add github $GH_URL

    git remote -v
end
