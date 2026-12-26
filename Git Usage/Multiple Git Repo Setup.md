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


# STOP!!!
Are you adding a project that already has data stored in a repository online?
If so, STOP! 
You must clone the repository instead! Scroll to the end to read about that.


### Making a NEW REPOSITORY
(for fish)
```
set -l REPO "REPO_NAME"
set -l VISIBILITY "--private"   # or "--public"
set -l GL_URL "git@gitlab.com:fazzaan/$REPO.git"
set -l GH_URL "git@github.com:fazzaan/$REPO.git"
```

#### 1. Init local repo with main and SHA-1 (GitHub still requires SHA-1)
This is ONLY for if you are starting a new project and there isn't yet anything in a remote repo.
`-b main` names the primary branch as "main", in line with the future version 3.0 of Git.
```
git init -b main --object-format=sha1
git add .
git commit -m "Initial commit"
```

#### 2. Create empty remote repos on GitLab and GitHub (no README/license)
```
glab repo create $REPO $VISIBILITY
gh repo create fazzaan/$REPO $VISIBILITY
```

#### 3. Initialize the repo on Radicle (also adds the `rad` git remote automatically)
`rad init --name $REPO --default-branch main $VISIBILITY`

#### 4. Set up remotes: origin fetches from GitLab, pushes to GitLab + GitHub
```
git remote remove origin 2>/dev/null
git remote add origin $GL_URL
git remote set-url --add --push origin $GL_URL
git remote set-url --add --push origin $GH_URL
```

#### 5. Add the Radicle PUSH URL (with your node DID) to origin
set -l RAD_URL (git remote get-url --push rad)
git remote set-url --add --push origin $RAD_URL

#### 6. Keep a separate github remote if you ever want to pull/fetch from GitHub directly
git remote remove github 2>/dev/null
git remote add github $GH_URL

#### 7. Verify remotes (origin: 1 fetch on gitlab, 3 push on gitlab + github + rad)
git remote -v

#### 8. Push main to GitLab, GitHub, and Radicle, and track GitLab (origin/main)
git push -u origin main


## Pulling
### from gitlab
git pull              # same as: git pull origin main

### from github
git pull github main

### from radicle
rad sync              # fetch from P2P network into your local Radicle node
git pull rad main     # merge from your local Radicle node into your working tree

### Fetch all 3 (inspect before merging)
If you want to download updates from all three without immediately merging anything:

rad sync
git fetch --all --prune
git log --oneline --graph --decorate --all -n 15



## Pushing
git add .
git commit -m "comment"
git push


## Cloning an existing repository
You must run `git clone $URL` first!
I'll add more steps later. This makes my brain ache.
