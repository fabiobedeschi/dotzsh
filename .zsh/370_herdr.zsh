# Herdr restores the saved session on launch; focus (or create) a workspace in the launch dir instead.
if (( $+commands[herdr] && $+commands[jq] )); then
	function herdr() {
		if (( $# )) || [[ -n $HERDR_ENV ]]; then
			command herdr "$@"
			return
		fi
		local dir=${PWD:A}
		{
			local ws i
			for i in {1..30}; do
				[[ -n $(command herdr workspace list 2>/dev/null | jq -r '.result.workspaces[0].workspace_id // empty') ]] && break
				sleep 0.1
			done
			ws=$(command herdr pane list | jq -r --arg d "$dir" 'first(.result.panes[] | select(.cwd == $d) | .workspace_id) // empty')
			if [[ -n $ws ]]; then
				command herdr workspace focus "$ws"
			else
				command herdr workspace create --cwd "$dir" --focus
			fi
		} &>/dev/null &!
		command herdr
	}
fi
