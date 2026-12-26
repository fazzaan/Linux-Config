## Git tools setup

### Set merge tool
sudo pacman -S meld
git config --global merge.tool meld
git config --global merge.conflictstyle zdiff3
git config --global mergetool.keepBackup false   # stops leaving *.orig clutter behind

If you prefer KDiff3:
sudo pacman -S kdiff3
and swap meld for kdiff3

KDiff3 is built for KDE/Qt and is great for auto-merging complex conflicts.

### Set diff tool
Meld (and KDiff3?) is also good as the diff tool too.

git config --global diff.tool meld
git config --global difftool.prompt false

### How to merge conflicts

1. Run your merge as usual:

git merge github/main   # or git pull ...

2. Launch the GUI for each conflicted file one by one:

git mergetool

    With zdiff3 enabled, Meld opens a 3-pane view:

- Left (LOCAL): your current branch.
- Middle (MERGED): the output file you're actually saving (with the common ancestor shown).
- Right (REMOTE): the incoming branch.

Click the little arrows to pull hunks from left/right into the middle pane (or edit the middle pane directly), then Save and Close Meld. Git automatically runs git add on the file when you close it cleanly.

3. Check status and finish the merge commit:

git status -sb
git commit

(Tip: if you realize mid-conflict you want to abort and start over, run git merge --abort.)

### Set text editor


### Set web browser


### Set default branch name ("main or master?")
