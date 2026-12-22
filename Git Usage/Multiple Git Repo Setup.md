## Template for setting up one local repo with multiple remotes
on GitLab, GitHub, and Radicle.
Radicle is a P2P git syncer.

### Install the packages you want
sudo pacman -S glab github-cli radicle

### Initialise each git service
#### GitLab
glab auth login   # choose gitlab.com, SSH protocol

#### GitHub
gh auth login     # choose GitHub.com, SSH protocol

#### Radicle
Initialise your identity with `rad auth`. 
This should also launch radicle-node.
Then run `rad self` to get identity & node details. 


### Code (for fish)

set -l REPO "REPO_NAME"
set -l VISIBILITY "--private"   # or "--public"
set -l GL_URL "git@gitlab.com:fazzaan/$REPO.git"
set -l GH_URL "git@github.com:fazzaan/$REPO.git"

#### 1. Init local repo with main and SHA-1 (GitHub still requires SHA-1)
git init -b main --object-format=sha1
git add .
git commit -m "Initial commit"

#### 2. Create empty remote repos on GitLab and GitHub (no README/license)
glab repo create $REPO $VISIBILITY
gh repo create fazzaan/$REPO $VISIBILITY

#### 3. Initialize the repo on Radicle (also adds the `rad` git remote automatically)
rad init --name $REPO --default-branch main $VISIBILITY

#### 4. Set up remotes: origin fetches from GitLab, pushes to GitLab + GitHub
git remote add origin $GL_URL
git remote set-url --add --push origin $GL_URL
git remote set-url --add --push origin $GH_URL

#### 5. Add the Radicle push URL to origin as well, so one `git push` updates all three
set -l RAD_URL (git remote get-url rad)
git remote set-url --add --push origin $RAD_URL

#### 6. Keep a separate github remote if you ever want to pull/fetch from GitHub directly
git remote add github $GH_URL

#### 7. Verify remotes (origin: 1 fetch on gitlab, 3 push on gitlab + github + rad)
git remote -v

#### 8. Push main to GitLab, GitHub, and Radicle, and track GitLab (origin/main)
git push -u origin main
