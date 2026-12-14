(require (prefix-in helix. "helix/commands.scm"))

(provide lazygit-open)

;;@doc
;; show the lazygit float of this window, creating it first if needed
(define (lazygit-open)
  (helix.run-shell-command
   "(
      match='var:lazygit=^'$KITTY_WINDOW_ID'$'
      kitten @ launch \\
        --type=float-window \\
        --float-spec 'size=90%x90% anchor=center hidden=yes' \\
        --match window_id:$KITTY_WINDOW_ID \\
        --next-to id:$KITTY_WINDOW_ID \\
        --source-window id:$KITTY_WINDOW_ID \\
        --var lazygit=$KITTY_WINDOW_ID \\
        --focus-existing=$match \\
        --keep-focus \\
        --cwd=current \\
        lazygit
      kitten @ focus-window --match $match
    ) >/dev/null 2>&1 &"))
