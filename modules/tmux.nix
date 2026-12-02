{
  flake.modules.hjem.tmux = {pkgs, ...}: let
    window_status_format = ''#I: #{?#{m:ssh*,#{pane_current_command}},#(ps -t #{pane_tty} -o args= | grep '^ssh ' | sed 's/.* //'),#W}'';
    zoomed_icon = "  ";
  in {
    xdg.config.files."tmux/tmux.conf".text =
      # tmux
      ''
        set -g default-terminal "screen-256color"
        set -g base-index 1
        setw -g pane-base-index 1
        set -g default-shell "${pkgs.nushell}/bin/nu"

        set -g status-keys emacs
        set -g mode-keys emacs

        unbind C-b
        set -g prefix C-a
        bind -N "Send the prefix key through to the application" C-a send-prefix

        set -g mouse on
        set -g focus-events on
        setw -g aggressive-resize on
        setw -g clock-mode-style 24
        set -s escape-time 0
        set -g history-limit 50000

        # From tmux-sensible
        set -g display-time 4000
        set -g status-interval 5
        bind C-p previous-window
        bind C-n next-window
        bind R source-file '~/.config/tmux/tmux.conf'
        bind a last-window
        # vi navigation
        bind-key h select-pane -L
        bind-key j select-pane -D
        bind-key k select-pane -U
        bind-key l select-pane -R
        # Split using - and | keys
        bind-key \- split-window
        bind-key \\ split-window -h
        # Theme settings
        set -g status-position top
        set -g status-style bg=default,fg=default
        set -g status-justify left
        set -g status-left "[   #{session_name} ] "
        set -g status-left-style "fg=blue"
        set -g status-left-length 32
        set -g status-right "%Y-%m-%d ❬ %H:%M"
        set -g status-right-style "fg=cyan"
        set -g window-status-format "[ ${window_status_format} ]"
        set -g window-status-current-format "[ ${window_status_format}#{?window_zoomed_flag,${zoomed_icon},} ]"
        set -g window-status-current-style "fg=brightyellow,bold"
        set -g window-status-separator "  "
      '';
  };
}
