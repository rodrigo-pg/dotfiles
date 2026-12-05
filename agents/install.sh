#!/usr/bin/env bash
set -euo pipefail

manifest="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)/skills.tsv"
skills_dir="$HOME/.agents/skills"
data_dir="${XDG_DATA_HOME:-$HOME/.local/share}/dotfiles/agent-skills"

install_skill() (
  name="$1" url="$2" commit="$3" path="$4"
  target="$skills_dir/$name"
  versions="$data_dir/$name"
  source_dir="$versions/$commit"

  if [[ -e "$target" || -L "$target" ]]; then
    current=''
    if [[ -L "$target" ]]; then current="$(readlink "$target")"; fi
    if [[ "${current%/*}" != "$versions" || ! "${current##*/}" =~ ^[0-9a-f]{40}$ ]]; then
      printf 'Leaving existing skill untouched: %s\n' "$target" >&2
      return
    fi
    if [[ "$current" == "$source_dir" && -f "$target/SKILL.md" ]]; then
      printf 'Skill already installed: %s\n' "$target"
      return
    fi
  fi

  if [[ ! -f "$source_dir/SKILL.md" ]]; then
    mkdir -p "$versions"
    tmp="$(mktemp -d "$versions/.install.XXXXXXXX")"
    trap 'rm -rf -- "$tmp"' EXIT
    git init -q "$tmp/upstream"
    git -C "$tmp/upstream" fetch -q --depth=1 "$url" "$commit"
    [[ "$(git -C "$tmp/upstream" rev-parse FETCH_HEAD)" == "$commit" ]]
    mkdir "$tmp/skill"
    git -C "$tmp/upstream" archive "$commit:$path" | tar -xf - -C "$tmp/skill"
    [[ -f "$tmp/skill/SKILL.md" ]]
    if git -C "$tmp/upstream" cat-file -e "$commit:LICENSE"; then
      git -C "$tmp/upstream" show "$commit:LICENSE" > "$tmp/skill/LICENSE.upstream"
    fi

    if [[ "$name" == ui-ux-pro-max ]]; then
      # Outside the Claude plugin, resolve scripts from the installed SKILL.md.
      sed 's|${CLAUDE_PLUGIN_ROOT}/\.claude/skills/ui-ux-pro-max|<skill-dir>|g; s|do not assume a particular working directory:|replace `<skill-dir>` with the absolute path of the directory containing this `SKILL.md`:|' \
        "$tmp/skill/SKILL.md" > "$tmp/SKILL.md"
      mv "$tmp/SKILL.md" "$tmp/skill/SKILL.md"
    fi

    if [[ -e "$source_dir" || -L "$source_dir" ]]; then
      printf 'Incomplete skill directory; remove it before retrying: %s\n' "$source_dir" >&2
      return 1
    fi
    mv "$tmp/skill" "$source_dir"
  fi

  mkdir -p "$skills_dir"
  ln -sfn "$source_dir" "$target"
  printf 'Skill installed: %s\n' "$target"
)

while IFS=$'\t' read -r name url commit path extra <&3; do
  [[ -z "$name" || "$name" == \#* ]] && continue
  if [[ ! "$name" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ || ! "$commit" =~ ^[0-9a-f]{40}$ || -z "$url" || -z "$path" || -n "$extra" ]]; then
    printf 'Invalid skill entry in %s: %s\n' "$manifest" "$name" >&2
    exit 1
  fi
  install_skill "$name" "$url" "$commit" "$path"
done 3< "$manifest"
