#!/bin/sh
# Bring the Claude Code sessions back after a reboot (hooks of tmux-resurrect, see tmux.conf).
#   save:    for every running Claude (from ~/.cache/claude-status, written by claude-status-hook),
#            remember its tmux pane, folder, config dir (~/.claude, ~/.claude-work, ...) and session id.
#   restore: once nvim is back in that pane, open a new nvim tab with a terminal: claude --resume <id>.
#   dry-run: print what restore would type, without typing it.
list=${XDG_DATA_HOME:-$HOME/.local/share}/tmux/resurrect/claude-sessions.txt
status=${XDG_CACHE_HOME:-$HOME/.cache}/claude-status

save() {
	tmp=$list.tmp
	: >"$tmp"
	for f in "$status"/*; do
		[ -f "$f" ] || continue
		read -r _ pid pane <"$f"
		kill -0 "$pid" 2>/dev/null || continue # Claude is gone
		target=$(tmux display -p -t "$pane" '#{session_name}:#{window_index}.#{pane_index}' 2>/dev/null) || continue
		cwd=$(readlink "/proc/$pid/cwd") || continue
		conf=$(tr '\0' '\n' <"/proc/$pid/environ" | sed -n 's/^CLAUDE_CONFIG_DIR=//p')
		printf '%s\t%s\t%s\t%s\n' "$target" "$cwd" "${conf:--}" "${f##*/}" >>"$tmp"
	done
	mv "$tmp" "$list"
}

restore() {
	[ -f "$list" ] || exit 0
	while IFS="$(printf '\t')" read -r target cwd conf id; do
		env=
		[ "$conf" = - ] || env="CLAUDE_CONFIG_DIR=$conf "
		cmd=":tabnew | lcd $cwd | terminal ${env}claude --resume $id"
		if [ "$1" = dry ]; then
			echo "$target: $cmd"
			continue
		fi
		# wait (up to 20 s) for nvim to be running in that pane, then give it a moment to load
		i=0
		while [ "$(tmux display -p -t "$target" '#{pane_current_command}' 2>/dev/null)" != nvim ] && [ $i -lt 20 ]; do
			sleep 1
			i=$((i + 1))
		done
		sleep 2
		tmux send-keys -t "$target" Escape
		tmux send-keys -t "$target" -l "$cmd"
		tmux send-keys -t "$target" Enter
	done <"$list"
}

case $1 in
	save) save ;;
	restore) setsid "$0" restore-now >/dev/null 2>&1 & ;; # detached, so tmux isn't blocked while nvim starts
	restore-now) restore ;;
	dry-run) restore dry ;;
	*) echo "usage: $0 save|restore|dry-run" >&2; exit 1 ;;
esac
