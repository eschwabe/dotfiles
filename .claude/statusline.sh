#!/bin/bash
# Claude Code status line: forwards session data to Orca, then prints a
# Starship-style line plus model and context usage.
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
input=$(cat)

# Orca feed (backgrounded so it never delays the display)
orca="$HOME/.claude/statusline-orca.sh"
if [ -r "$orca" ]; then
  printf '%s' "$input" | /bin/sh "$orca" >/dev/null 2>&1 &
fi

{ IFS= read -r dir; IFS= read -r model; IFS= read -r pct; IFS= read -r tokens; } < <(
  settings="$HOME/.claude/settings.json"
  jq empty "$settings" 2>/dev/null || settings=/dev/null
  printf '%s' "$input" | jq -r --slurpfile settings "$settings" '
    def h: if . >= 999500 then "\(. / 100000 | round / 10)M"
           elif . >= 1000 then "\(. / 1000 | round)k" else tostring end;
    # Parse 400000, "400000", "400k" or "1M"; anything else (e.g. "auto") is null
    def n: tostring | ascii_downcase
           | (capture("^(?<d>[0-9.]+)(?<s>[km]?)$")
              | (.d | tonumber) * ({k: 1000, m: 1000000}[.s] // 1)) // null;
    (.workspace.current_dir // .cwd // ""),
    (.model.display_name // ""),
    (.context_window.used_percentage // "" | if type == "number" then floor else . end),
    # Tokens used / auto-compact limit, which is what used_percentage is based
    # on. The limit is not in the input, so take it from the environment or user
    # settings, else the 400k default. Show the full window instead when only
    # that agrees with used_percentage (e.g. auto-compact is off).
    ((.model.id // "" | sub("\\[1m\\]$"; "")) as $id
     | .context_window as $c | $c.current_usage as $u | $c.context_window_size as $size
     | if $u and $size then
         (($u.input_tokens // 0) + ($u.cache_creation_input_tokens // 0)
          + ($u.cache_read_input_tokens // 0)) as $t
         | ($settings[0] // {}) as $s
         | ([env.CLAUDE_CODE_AUTO_COMPACT_WINDOW, $s.modelSettings[$id].autoCompactWindow,
             $s.autoCompactWindow | values] | first | n // 400000) as $w
         | ([$w, $size] | min) as $limit
         | def fits($max): ($t * 100 / $max - ($c.used_percentage // 0)) | fabs <= 1;
           (if (fits($limit) | not) and fits($size) then $size else $limit end) as $max
         | "\($t | h)/\($max | h)"
       else "" end)' 2>/dev/null)
[ -n "$dir" ] && cd "$dir" 2>/dev/null

# Render with Starship itself, so ~/.config/starship.toml changes carry over
unset STARSHIP_SHELL
dim=$'\033[2m' reset=$'\033[0m'
sep=" ${dim}│${reset} "
trim() { local s=${1//$'\n'/}; printf '%s' "${s%"${s##*[! ]}"}"; }

if command -v starship >/dev/null; then
  out=$(trim "$(starship module directory 2>/dev/null)")
  git=
  for m in git_branch git_state git_status; do
    part=$(trim "$(starship module "$m" 2>/dev/null)")
    [ "$m" = git_branch ] && part=${part#on }  # separator replaces Starship's "on"
    [ -n "$part" ] && git+="${git:+ }$part"
  done
  [ -n "$git" ] && out+="$sep$git"
else
  out="${PWD/#$HOME/~}"
fi

[ -n "$model" ] && out+="$sep"$'\033[36m'"$model$reset"

# Context meter: ▰▰▰▰▱▱▱▱▱▱ 42% 84k/200k
if [ -n "$pct" ]; then
  color=$'\033[32m'
  [ "$pct" -ge 50 ] && color=$'\033[33m'
  [ "$pct" -ge 80 ] && color=$'\033[31m'
  filled=$(( (pct + 5) / 10 ))
  [ "$filled" -gt 10 ] && filled=10
  full= empty=
  for ((i = 0; i < 10; i++)); do
    if [ "$i" -lt "$filled" ]; then full+=▰; else empty+=▱; fi
  done
  out+="$sep$color$full$reset$dim$empty$reset $color$pct%$reset${tokens:+ $dim$tokens$reset}"
fi
printf '%s\n' "$out"
