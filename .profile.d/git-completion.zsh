# Completion is managed by the oh-my-zsh plugin.
# But I don't want ORIG_HEAD to be matched, so:
zstyle ':completion:*:*:git*:*' ignored-patterns '*ORIG_HEAD'
