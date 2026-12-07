(require (prefix-in helix. "helix/commands.scm"))

(provide lazygit-open)

;;@doc
;; show the lazygit float of this window, creating it first if needed
(define (lazygit-open)
  (helix.run-shell-command
   "(kitten @ launch --type=float-window --float-spec \"size=90%x90% anchor=center hidden=yes\" --var lazygit=$KITTY_WINDOW_ID --focus-existing=var:lazygit=$KITTY_WINDOW_ID --keep-focus --cwd=current lazygit; kitten @ focus-window --match var:lazygit=$KITTY_WINDOW_ID) >/dev/null 2>&1 &"))
