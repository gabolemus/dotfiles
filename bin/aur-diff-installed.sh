#!/usr/bin/env bash
set -Eeuo pipefail

usage() {
    echo "Usage:"
    echo "  $0 <package> [package...]"
    echo "  $0 --updates"
}

aur_version_at_commit() {
    local commit="$1"

    git show "$commit:.SRCINFO" 2>/dev/null |
        awk '
            $1 == "epoch"  { epoch=$3 }
            $1 == "pkgver" { pkgver=$3 }
            $1 == "pkgrel" { pkgrel=$3 }
            END {
                if (pkgver && pkgrel) {
                    if (epoch) print epoch ":" pkgver "-" pkgrel
                    else print pkgver "-" pkgrel
                }
            }
        '
}

diff_package() {
    local pkg="$1"
    local installed_version repo_dir old_commit

    installed_version="$(pacman -Q "$pkg" | awk '{print $2}')"
    repo_dir="${XDG_CACHE_HOME:-$HOME/.cache}/yay/$pkg"

    if [[ ! -d "$repo_dir/.git" ]]; then
        git clone "https://aur.archlinux.org/${pkg}.git" "$repo_dir"
    fi

    git -C "$repo_dir" fetch origin master
    git -C "$repo_dir" checkout -q master
    git -C "$repo_dir" reset -q --hard origin/master

    cd "$repo_dir"

    old_commit="$(
        while read -r commit; do
            ver="$(aur_version_at_commit "$commit")"
            if [[ "$ver" == "$installed_version" ]]; then
                echo "$commit"
                break
            fi
        done < <(git log --format='%H' -- .SRCINFO)
    )"

    if [[ -z "$old_commit" ]]; then
        echo "Could not find AUR commit for $pkg version $installed_version"
        return 1
    fi

    echo
    echo "=== $pkg ==="
    echo "Installed version: $installed_version"
    echo "Installed-version commit: $old_commit"
    echo

    git diff --stat "$old_commit"..HEAD
    echo

    if command -v delta >/dev/null 2>&1; then
        git diff "$old_commit"..HEAD | delta
    else
        git diff "$old_commit"..HEAD
    fi
}

if [[ $# -lt 1 ]]; then
    usage
    exit 1
fi

if [[ "$1" == "--updates" ]]; then
    mapfile -t packages < <(yay -Qua | awk '{print $1}')
else
    packages=("$@")
fi

for pkg in "${packages[@]}"; do
    diff_package "$pkg"
done
