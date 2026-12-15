# ~/.bashrc 에서 source 한다 (install.sh 가 한 줄 추가).

# Load Starship when the native WSL binary is available.
if command -v starship >/dev/null 2>&1; then
    eval "$(starship init bash)"
    if [[ -n "${WT_SESSION:-}" && -z "${starship_precmd_user_func:-}" ]]; then
        # Let Windows Terminal open a duplicate pane in this directory.
        _wt_report_directory() {
            local windows_path
            [[ "${_wt_last_directory:-}" != "$PWD" ]] || return 0
            windows_path=$(wslpath -w "$PWD" 2>/dev/null) || return 0
            [[ "$windows_path" != *[[:cntrl:]]* ]] || return 0
            printf '\e]9;9;%s\e\\' "$windows_path"
            _wt_last_directory=$PWD
        }
        starship_precmd_user_func=_wt_report_directory
    fi
fi
