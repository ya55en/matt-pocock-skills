#!/bin/sh
# Specification of link-project-skills.sh, run against temporary projects.
# Usage: scripts/test-link-project-skills.sh
set -u

main() {
    repo=$(cd "$(dirname "$0")/.." && pwd)
    script="$repo/scripts/link-project-skills.sh"
    failures=0
    for check in \
        it_links_every_listed_skill_into_the_project \
        it_adds_each_link_to_the_git_exclude_file_once \
        it_never_writes_a_gitignore \
        it_leaves_an_existing_entry_alone_and_warns \
        it_works_in_a_linked_worktree \
        it_refuses_a_folder_that_is_not_a_git_working_tree; do
        scratch=$(mktemp -d)
        if (cd "$scratch" && "$check") >"$scratch.log" 2>&1; then
            echo "ok   $check"
        else
            echo "FAIL $check"; sed 's/^/     /' "$scratch.log"
            failures=$((failures + 1))
        fi
        rm -rf "$scratch" "$scratch.log"
    done
    [ "$failures" -eq 0 ]
}

it_links_every_listed_skill_into_the_project() {
    new_project p
    "$script" p >/dev/null
    for skill in $(listed_skill_paths); do
        name=$(basename "$skill")
        [ "$(readlink "p/.claude/skills/$name")" = "$repo/$skill" ] || die "$name not linked to $repo/$skill"
    done
    [ "$(ls p/.claude/skills | wc -l)" -eq "$(listed_skill_paths | wc -l)" ] || die "unexpected entries"
}

it_adds_each_link_to_the_git_exclude_file_once() {
    new_project p
    "$script" p >/dev/null
    "$script" p >/dev/null
    [ "$(grep -c '^/.claude/skills/code-review$' p/.git/info/exclude)" -eq 1 ] || die "code-review excluded not exactly once"
    [ "$(grep -c '^/.claude/skills/supervise-tickets$' p/.git/info/exclude)" -eq 1 ] || die "supervise-tickets excluded not exactly once"
    [ -z "$(git -C p status --porcelain)" ] || die "links show up in git status"
}

it_never_writes_a_gitignore() {
    new_project p
    "$script" p >/dev/null
    [ ! -e p/.gitignore ] || die ".gitignore was written"
}

it_leaves_an_existing_entry_alone_and_warns() {
    new_project p
    mkdir -p p/.claude/skills/tdd
    echo mine >p/.claude/skills/tdd/SKILL.md
    "$script" p >/dev/null 2>err || die "failed"
    [ "$(cat p/.claude/skills/tdd/SKILL.md)" = mine ] || die "existing tdd was changed"
    grep -qx "Warning: Left alone, as it already exists: $PWD/p/.claude/skills/tdd" err || die "no warning: $(cat err)"
    ! grep -qx '/.claude/skills/tdd' p/.git/info/exclude || die "the left-alone tdd was excluded"
    grep -qx '/.claude/skills/grilling' p/.git/info/exclude || die "grilling not excluded"
}

it_works_in_a_linked_worktree() {
    new_project p
    git -C p commit -q --allow-empty -m first
    git -C p worktree add -q ../w 2>/dev/null || git -C p worktree add -q "$PWD/w"
    "$script" w >/dev/null
    [ -L w/.claude/skills/tdd ] || die "tdd not linked in the worktree"
    [ -z "$(git -C w status --porcelain)" ] || die "links show up in the worktree's git status"
}

it_refuses_a_folder_that_is_not_a_git_working_tree() {
    mkdir plain
    if "$script" plain 2>err; then die "accepted a plain folder"; fi
    grep -qx "Error: Not a git working tree: $PWD/plain" err || die "message: $(cat err)"
    [ ! -e plain/.claude ] || die "wrote into the plain folder"
}

new_project() {
    git init -q "$1"
    git -C "$1" config user.email test@example.invalid
    git -C "$1" config user.name test
}

listed_skill_paths() {
    grep -v -e '^[[:space:]]*#' -e '^[[:space:]]*$' "$repo/project-skills.txt"
}

die() {
    echo "$*"; exit 1
}

main "$@"
