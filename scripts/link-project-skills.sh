#!/bin/sh
# Links the skills named in project-skills.txt into <project>/.claude/skills/
# and adds each link to the project's .git/info/exclude (never to .gitignore).
# An existing entry with the same name is left alone, with a warning, and is
# not excluded.
#
# Usage: scripts/link-project-skills.sh PROJECT_FOLDER
set -eu

main() {
    [ $# -eq 1 ] || fail "Usage: $0 PROJECT_FOLDER"
    repo=$(cd "$(dirname "$0")/.." && pwd)
    project=$(cd "$1" 2>/dev/null && pwd) || fail "No such folder: $1"
    exclude_file=$(git_exclude_file_of "$project")
    mkdir -p "$project/.claude/skills" "$(dirname "$exclude_file")"
    listed_skills "$repo/project-skills.txt" | while read -r skill_path; do
        name=$(basename "$skill_path")
        if link_skill "$repo/$skill_path" "$project/.claude/skills"; then
            exclude_once "/.claude/skills/$name" "$exclude_file"
        fi
    done
}

git_exclude_file_of() {
    path=$(git -C "$1" rev-parse --git-path info/exclude 2>/dev/null) ||
        fail "Not a git working tree: $1"
    case $path in
        /*) printf '%s\n' "$path" ;;
        *) printf '%s\n' "$1/$path" ;;
    esac
}

listed_skills() {
    grep -v -e '^[[:space:]]*#' -e '^[[:space:]]*$' "$1"
}

# Succeeds when the entry is a link to the skill (made now or already right);
# fails when an existing entry was left alone.
link_skill() {
    source=$1
    link="$2/$(basename "$source")"
    [ -f "$source/SKILL.md" ] || fail "Listed skill has no SKILL.md: $source"
    if [ -L "$link" ] && [ "$(readlink "$link")" = "$source" ]; then
        return 0
    fi
    if [ -e "$link" ] || [ -L "$link" ]; then
        warn "Left alone, as it already exists: $link"
        return 1
    fi
    ln -s "$source" "$link"
    echo "Linked $link"
}

exclude_once() {
    grep -qxF "$1" "$2" 2>/dev/null || printf '%s\n' "$1" >>"$2"
}

warn() {
    echo "Warning: $*" >&2
}

fail() {
    echo "Error: $*" >&2
    exit 1
}

main "$@"
