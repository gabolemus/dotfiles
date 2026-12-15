# dotfiles

Keep the active checkout at ~/dotfiles. Home files link individually, app
directories link under ~/.config, and personal commands link individually in
~/bin. Keep vendor downloads, credentials and host-specific state outside Git.
Use a local Git include or a separate sourced file for machine-specific settings.

## Set up and audit

Run from the repository root. Inspect the shell and Git configuration before
activating it on a new machine. The helper uses Python 3.

```sh
tools/links
tools/links --apply
tools/links
```

The first command previews missing links and reports conflicts. Back up any
conflicting path individually before applying. Existing links are left alone.
Only the active apps listed in tools/links are enabled. ohmyposh and wlogout
are available for manual setup. Add personal executables under bin/, review
them for private data, then rerun the helper. To retire a command, unlink its
home symlink before removing the tracked file. No PATH change is needed in zsh.

## Try a change live

Start with a clean working tree. Linked files follow the current branch.
Keep a working terminal open while testing shell or compositor changes.

```sh
git status --short
git switch main
git pull --ff-only
git switch -c try/kitty-font
# Edit ~/.config/kitty/kitty.conf and reload Kitty
git add -p config/kitty
git diff --cached
git commit -m 'kitty: try a larger font'
git switch main
```

Reload the app to see the original settings again. The experiment stays on
its branch. To keep it, run `git merge --ff-only try/kitty-font` on main
and `git push origin main`. If main advanced, review and merge the branch
normally. For a published change use `git revert <commit>` and push.

Commit or stash unfinished edits (including new files with `git stash push -u`)
before switching. Untracked files can stay active across branches. For an
isolated trial use `git worktree add -b try/editor ../dotfiles-editor main`.
Home links still point at the original checkout. Test with an app-specific
config path, e.g. `kitty --config ../dotfiles-editor/config/kitty/kitty.conf`.
Switching branches cannot undo runtime state, installed packages or external
files. Branches predating bin/ leave the new script links dangling until return.

## Arch packages

Use one name per line. pkgs/core.txt starts with the old lists intersected
with installed packages, including some dependencies. Review bootloader,
kernel, hardware and desktop choices before reuse. pkgs/legacy.txt preserves
old names absent at migration and is excluded from installation. Optional
means explicitly chosen for some machines. Review means undecided.

```sh
tools/packages
tools/packages review
tools/packages review --source foreign
tools/packages core qt6ct
tools/packages optional steam
git diff -- pkgs
tools/packages missing --source native
tools/packages missing --source foreign
tools/packages missing --profile optional
```

The examples change Git files only. Review covers explicitly installed
packages, excluding automatically installed dependencies unless curated.
Source is computed from the local pacman sync databases. Keep those current
with normal full upgrades. Foreign means absent from enabled repositories,
including possible AUR, local, discontinued or renamed packages. Verify each
before using an AUR helper. The tool never installs or removes packages.

On an existing Arch system with Python, review the native list first, then
install missing core packages with Bash or zsh.

```sh
tools/packages missing --source native > "$HOME/native-packages-review.txt"
cat "$HOME/native-packages-review.txt"
# After reviewing, if the file is nonempty
sudo pacman -S --needed - < "$HOME/native-packages-review.txt"
```

## Windows

### PowerShell 7

```pwsh
# Export installed Winget packages.
winget export -s winget -o $HOME\winget-pkgs.json
```

```pwsh
# Install Winget packages from file.
winget import $HOME\winget-pkgs.json
```

### CMD

```cmd
# Export installed Winget packages.
winget export -s winget -o %USERPROFILE%\winget-pkgs.json
```

```cmd
# Install Winget packages from file.
winget import %USERPROFILE%\winget-pkgs.json
```
