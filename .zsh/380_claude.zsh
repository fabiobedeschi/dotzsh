if (( $+commands[claude] )); then
	typeset -gA _cl_models=(h haiku s sonnet o opus f fable)
	# 'M' quoted: it is a global alias (030_global_aliases.zsh)
	typeset -gA _cl_efforts=(l low m medium h high x xhigh 'M' max)

	# _cl <model code or ''> [-i] [claude args]; -i asks for what is not preset
	function _cl() {
		local m=$1 e
		shift
		if [[ $1 == -i ]]; then
			shift
			if [[ -z $m ]]; then
				read -k1 "m?model: (h)aiku (s)onnet (o)pus (f)able [o]: "
				[[ $m == $'\n' ]] && m=o || echo
				(( $+_cl_models[$m] )) || { print -u2 "cl: unknown model '$m'"; return 1 }
			fi
			read -k1 "e?effort: (l)ow (m)edium (h)igh (x)high (M)ax [h]: "
			[[ $e == $'\n' ]] && e=h || echo
			(( $+_cl_efforts[$e] )) || { print -u2 "cl: unknown effort '$e'"; return 1 }
		fi
		claude ${m:+--model} ${m:+$_cl_models[$m]} ${e:+--effort} ${e:+$_cl_efforts[$e]} "$@"
	}

	function cl() { _cl '' "$@" }

	# cl[model][effort], e.g. clo = opus, cloh = opus high effort
	() {
		local m e
		for m in ${(k)_cl_models}; do
			alias cl$m="_cl $m"
			for e in ${(k)_cl_efforts}; do
				alias cl$m$e="claude --model $_cl_models[$m] --effort $_cl_efforts[$e]"
			done
		done
	}
fi
