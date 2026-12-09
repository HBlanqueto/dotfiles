# rebuild-nixos: build, switch or set the next boot from the dotfiles repo.
mode="${1:-sw}"
update=0
case "$mode" in
    sw | switch) mode="switch" ;;
    rb | boot) mode="boot" ;;
    build) mode="build" ;;
    update-sw)
        update=1
        mode="switch"
        ;;
    update-rb)
        update=1
        mode="boot"
        ;;
    *)
        echo "usage: rebuild-nixos [sw|rb|build|update-sw|update-rb]" >&2
        exit 2
        ;;
esac

repo="${SYSTEM_REPO:-}"
if [ -z "$repo" ]; then
    for candidate in "$PWD" "$HOME/Proyectos/dotfiles"; do
        if [ -e "$candidate/flake.nix" ] && [ -e "$candidate/system/users.nix" ]; then
            repo="$candidate"
            break
        fi
    done
fi

if [ -z "$repo" ] || [ ! -e "$repo/flake.nix" ]; then
    echo "dotfiles repo not found (set SYSTEM_REPO)." >&2
    exit 1
fi

if [ "$update" = 1 ]; then
    echo "== nix flake update ($repo) =="
    # Every input except nixpkgs-kernel: a new toolchain would rebuild the kernel.
    mapfile -t inputs < <(jq -r '.nodes.root.inputs | keys[] | select(. != "nixpkgs-kernel")' "$repo/flake.lock")
    nix flake update --flake "$repo" "${inputs[@]}"
fi

sudo=()
[ "$mode" = "build" ] || sudo=(--sudo)

echo "== nixos-rebuild $mode ($repo) =="
nixos-rebuild "$mode" --flake "$repo" "${sudo[@]}"
