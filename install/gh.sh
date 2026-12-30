# GitHub CLI, signed in through the browser.
#
# Runs before ssh-key, which uploads the key through gh and needs the
# admin:public_key scope for it.
pkg github-cli

if gh auth status --hostname github.com >/dev/null 2>&1; then
  skip "gh already logged in"
elif [[ ! -t 0 || ! -t 1 ]]; then
  skip "no terminal to log in from (run: ./install.sh gh)"
else
  # --skip-ssh-key: the ssh-key step creates and uploads the key.
  # Declining should not stop the steps after this one.
  info "logging in to GitHub (gh shows a code to enter in the browser)"
  if gh auth login --hostname github.com --git-protocol ssh --skip-ssh-key \
    --web --scopes admin:public_key; then
    ok "gh logged in"
  else
    warn "gh login did not finish (run: ./install.sh gh)"
  fi
fi
