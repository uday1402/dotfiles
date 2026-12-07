# Created by newuser for 5.9
#the line below sources the openrouter api key which is stored inside a local file
# ----------------------------
# History
# ----------------------------
HISTFILE=$HOME/.zsh_history
HISTSIZE=100000
SAVEHIST=100000

setopt APPEND_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_FIND_NO_DUPS
setopt SHARE_HISTORY
setopt AUTO_CD
# Show directories with a trailing slash in filename generation and completion.
setopt MARK_DIRS
setopt INTERACTIVE_COMMENTS

# ----------------------------
# Completion (cached for 24h to avoid ~135ms compinit on every shell launch)
# ----------------------------
autoload -Uz compinit
_zcompdump="${ZDOTDIR:-$HOME}/.zcompdump"
_zcomp_stale=( "$_zcompdump"(N.mh+24) )
if [[ ! -f "$_zcompdump" || ${#_zcomp_stale} -gt 0 ]]; then
    compinit -d "$_zcompdump"
    touch "$_zcompdump"
else
    compinit -C -d "$_zcompdump"
fi
unset _zcompdump _zcomp_stale

# ----------------------------
# Better navigation
# ---------------------------
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS

# ----------------------------
# Editor
# ----------------------------
# export EDITOR=nvim
# export VISUAL=nvim

# ----------------------------
# Aliases
# ----------------------------
alias notes='cd "/mnt/c/Users/udays_5dfwue0/Developer/Obsidian Vault/ApexOS/" && nvim'
alias vaultSync='cd "/mnt/c/Users/udays_5dfwue0/Developer/Obsidian Vault/AlphaOS/" && git add . && git commit -a -m "Vault Sync" && git push && z'
alias jupyter='uv run jupyter lab'
alias ml="z ml && source .venv/bin/activate && echo 'Run Jupyter? (type jupyter)'"

# Eza / ls configuration
if command -v eza &>/dev/null; then
    alias ls='eza --icons --group-directories-first'
    alias ll='eza -lah --icons --group-directories-first --git'
    alias la='eza -a --icons --group-directories-first'
    alias lt='eza --tree --level=2 --icons'
    alias ltree='eza --tree --icons'
else
    alias ls="ls -hp"
    alias ll="ls -lah"
    alias la="ls -A"
    alias l="ls -C"
fi

# fd-find (find substitute)
if command -v fdfind &>/dev/null && ! command -v fd &>/dev/null; then
    alias fd='fdfind'
fi
# ----------------------------
# help (bash-like help for shell builtins)
# ---------------------------
# zsh has no `help` builtin (it is bash-specific), and on WSL the Windows
# directory /mnt/c/Windows/Help shadows the name via the case-insensitive
# /mnt/c mount, so `help` fails with "permission denied". This function
# resolves before PATH lookup, defeating the shadow, and prints zsh's
# per-builtin help text from $HELPDIR (falling back to run-help/man).
autoload -Uz run-help
autoload -Uz run-help-btrfs run-help-git run-help-ip run-help-openssl \
    run-help-p4 run-help-sudo run-help-svk run-help-svn
HELPDIR=${HELPDIR:-/usr/share/zsh/help}
help() {
    emulate -L zsh
    if [[ $# -eq 0 ]]; then
        print -- "Usage: help [pattern ...]"
        print -- "Builtins with help text:"
        print -rC1 $HELPDIR/*(:t)
        return 0
    fi
    local t="$1"
    [[ $t == "." ]] && t=dot
    [[ $t == ":" ]] && t=colon
    if [[ -r "$HELPDIR/$t" ]]; then
        cat "$HELPDIR/$t"
        return 0
    fi
    run-help "$@"
}

# ----------------------------
# Prompt (Async Starship via zle -F + zero-fork instant render)
# ---------------------------
autoload -Uz colors
colors

# Remove legacy stty workaround hooks if re-sourcing an older shell
autoload -Uz add-zsh-hook
add-zsh-hook -d precmd __zsh_noecho_precmd 2>/dev/null
add-zsh-hook -d preexec __zsh_echo_preexec 2>/dev/null

if command -v starship &>/dev/null && [[ "$TERM" != "dumb" ]]; then
    zmodload zsh/parameter zsh/datetime zsh/mathfunc
    export STARSHIP_SHELL="zsh"
    STARSHIP_SESSION_KEY="${RANDOM}${RANDOM}${RANDOM}${RANDOM}${RANDOM}0000000000000000"
    export STARSHIP_SESSION_KEY=${STARSHIP_SESSION_KEY:0:16}
    VIRTUAL_ENV_DISABLE_PROMPT=1
    RPROMPT=""
    PROMPT2="%F{#b5bd68}∙%f "

    typeset -g _STARSHIP_BIN="$(whence -p starship)"
    typeset -g _STARSHIP_ASYNC_FD=""
    typeset -g _STARSHIP_LAST_PWD=""
    typeset -g _STARSHIP_LAST_VENV=""
    typeset -g _STARSHIP_LAST_PROMPT=""
    typeset -gF _STARSHIP_LAST_REFRESH=0

    _starship_instant_prompt() {
        local st="${STARSHIP_CMD_STATUS:-0}"
        local chev_color="181;189;104"
        (( st != 0 )) && chev_color="204;102;102"
        local venv=""
        [[ -n ${VIRTUAL_ENV:-} ]] && venv="%{\e[1;38;2;138;190;183m%}(${VIRTUAL_ENV:t}) %{\e[0m%}"
        PROMPT="%{\e[1;38;2;3;136;252m%}%3~%{\e[0m%} ${venv}%{\e[1;38;2;${chev_color}m%}❯%{\e[0m%}  "
    }

    _starship_async_callback() {
        local fd="$1"
        local data=""
        if [[ -z $2 || $2 == hup ]]; then
            IFS= read -r -d '' -u "$fd" data
        fi
        zle -F "$fd" 2>/dev/null
        { exec {fd}<&-; } 2>/dev/null
        if [[ "$fd" == "$_STARSHIP_ASYNC_FD" ]]; then
            _STARSHIP_ASYNC_FD=""
            if [[ -n $data ]]; then
                _STARSHIP_LAST_PROMPT="$data"
                if [[ "$PROMPT" != "$data" ]]; then
                    PROMPT="$data"
                    zle && zle reset-prompt
                fi
            fi
        fi
    }

    _starship_trigger_async() {
        if [[ -n $_STARSHIP_ASYNC_FD ]]; then
            zle -F "$_STARSHIP_ASYNC_FD" 2>/dev/null
            { exec {_STARSHIP_ASYNC_FD}<&-; } 2>/dev/null
            _STARSHIP_ASYNC_FD=""
        fi
        _STARSHIP_LAST_REFRESH=$EPOCHREALTIME
        exec {_STARSHIP_ASYNC_FD}< <(
            "$_STARSHIP_BIN" prompt \
                --terminal-width="${COLUMNS:-80}" \
                --keymap="${KEYMAP:-}" \
                --status="${STARSHIP_CMD_STATUS:-}" \
                --pipestatus="${STARSHIP_PIPE_STATUS[*]:-}" \
                --cmd-duration="${STARSHIP_DURATION:-}" \
                --jobs="${STARSHIP_JOBS_COUNT:-0}" 2>/dev/null
        )
        zle -F "$_STARSHIP_ASYNC_FD" _starship_async_callback
    }

    prompt_starship_precmd() {
        STARSHIP_CMD_STATUS=$? STARSHIP_PIPE_STATUS=(${pipestatus[@]})
        if (( ${+STARSHIP_START_TIME} )); then
            (( STARSHIP_CAPTURED_TIME = int(rint(EPOCHREALTIME * 1000)) ))
            STARSHIP_DURATION=$(( STARSHIP_CAPTURED_TIME - STARSHIP_START_TIME ))
            unset STARSHIP_START_TIME
        else
            unset STARSHIP_DURATION STARSHIP_CMD_STATUS STARSHIP_PIPE_STATUS
        fi
        STARSHIP_JOBS_COUNT="${#jobstates[*]}"

        if [[ "$PWD" == "$_STARSHIP_LAST_PWD" && "${VIRTUAL_ENV:-}" == "$_STARSHIP_LAST_VENV" && -n $_STARSHIP_LAST_PROMPT ]]; then
            local p="$_STARSHIP_LAST_PROMPT"
            if (( ${STARSHIP_CMD_STATUS:-0} != 0 )); then
                p="${p//181;189;104/204;102;102}"
            else
                p="${p//204;102;102/181;189;104}"
            fi
            PROMPT="$p"
        else
            _STARSHIP_LAST_PWD="$PWD"
            _STARSHIP_LAST_VENV="${VIRTUAL_ENV:-}"
            _starship_instant_prompt
        fi

        if [[ -t 0 ]]; then
            _starship_trigger_async
        fi
    }

    prompt_starship_preexec() {
        (( STARSHIP_CAPTURED_TIME = int(rint(EPOCHREALTIME * 1000)) ))
        STARSHIP_START_TIME=$STARSHIP_CAPTURED_TIME
    }

    add-zsh-hook precmd prompt_starship_precmd
    add-zsh-hook preexec prompt_starship_preexec
fi

# Handle empty-line Enter inside ZLE so PTY ECHO never turns on (eliminates rapid-Enter blank gaps)
if [[ -t 0 && "$TERM" != "dumb" ]]; then
    _zsh_fast_empty_enter() {
        if [[ -z $BUFFER && -z $PREBUFFER && -w /dev/tty ]]; then
            if (( ${+STARSHIP_CMD_STATUS} )) && (( STARSHIP_CMD_STATUS != 0 )); then
                unset STARSHIP_CMD_STATUS STARSHIP_PIPE_STATUS STARSHIP_DURATION
                PROMPT="${PROMPT//204;102;102/181;189;104}"
                _STARSHIP_LAST_PROMPT="$PROMPT"
            fi
            print -rn -- $'\n' >/dev/tty
            zle reset-prompt
            # Refresh git/prompt asynchronously if >1s since last refresh
            if (( $+functions[_starship_trigger_async] )) && (( EPOCHREALTIME - _STARSHIP_LAST_REFRESH > 1.0 )); then
                _starship_trigger_async
            fi
            return 0
        fi
        zle .accept-line
    }
    zle -N accept-line _zsh_fast_empty_enter
fi

# fzf
if [[ -f /usr/share/doc/fzf/examples/completion.zsh || -f /usr/share/doc/fzf/examples/key-bindings.zsh ]]; then
    [[ -f /usr/share/doc/fzf/examples/completion.zsh ]] && source /usr/share/doc/fzf/examples/completion.zsh
    [[ -f /usr/share/doc/fzf/examples/key-bindings.zsh ]] && source /usr/share/doc/fzf/examples/key-bindings.zsh
elif command -v fzf &>/dev/null && fzf --zsh &>/dev/null; then
    source <(fzf --zsh)
fi

# zsh plugins (MANUAL_REBIND avoids ~18ms widget re-binding on every single precmd)
ZSH_AUTOSUGGEST_MANUAL_REBIND=1
[[ -f /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]] && source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
[[ -f /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

autoload -Uz select-word-style
select-word-style shell

bindkey '^H' backward-kill-word

# Ctrl+Arrow key bindings for word-by-word navigation
bindkey '^[[1;5D' backward-word # Ctrl+Left
bindkey '^[[1;5C' forward-word  # Ctrl+Right
# Alternative key codes for different terminals
bindkey '^[[5D' backward-word   # Ctrl+Left (alternative)
bindkey '^[[5C' forward-word    # Ctrl+Right (alternative)
bindkey '^[[1;3D' backward-word # Alt+Left (some terminals)
bindkey '^[[1;3C' forward-word  # Alt+Right (some terminals)

[[ -f "$HOME/.local/bin/env" ]] && . "$HOME/.local/bin/env"

# openrouter claude cli integration
export PATH="$HOME/.npm-global/bin:$PATH"
[[ -f "$HOME/.config/secrets/env.zsh" ]] &&
    source "$HOME/.config/secrets/env.zsh"

if command -v zoxide &>/dev/null; then
    _zoxide_bin="$(whence -p zoxide)"
    _zoxide_cache="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zoxide_init.zsh"
    if [[ ! -f "$_zoxide_cache" || "$_zoxide_bin" -nt "$_zoxide_cache" ]]; then
        mkdir -p "${_zoxide_cache:h}"
        zoxide init zsh > "$_zoxide_cache"
    fi
    source "$_zoxide_cache"
    unset _zoxide_bin _zoxide_cache
fi

# Hermes Agent command
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH" ;; esac


# Obsidian: copy files to AlphaOS vault inbox
obcp() {
  local dest="/mnt/c/Users/udays_5dfwue0/Developer/Obsidian Vault/AlphaOS/00_inbox"
  if [[ $# -eq 0 ]]; then
    echo "Usage: obcp <file>..." >&2
    return 1
  fi
  cp "$@" "$dest/" && echo "Copied to AlphaOS/00_inbox/"
}

# Yazi shell wrapper (changes cwd on exit)
function y() {
	local tmp cwd
	tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
	command yazi "$@" --cwd-file="$tmp"
	IFS= read -r -d '' cwd < "$tmp"
	[ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd" || builtin true
	command rm -f -- "$tmp"
}
