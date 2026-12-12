# ~/.config/fish/conf.d/00-env.fish
# Prevent /usr/share/fish/vendor_conf.d/mise-activate.fish from running on every non-interactive shell.
# Interactive shells activate mise once in config.fish; non-interactive shells use shims via PATH.
set -gx MISE_FISH_AUTO_ACTIVATE 0

# Sonar Scanner (only if installed)
if test -d /opt/sonar-scanner/bin
    set -gx SONAR_SCANNER_HOME /opt/sonar-scanner
    fish_add_path -g /opt/sonar-scanner/bin
end

# Idempotent, deduplicated PATH entries (only if directories exist)
for dir in \
    "$HOME/.local/share/mise/shims" \
    "$HOME/.local/bin" \
    "$HOME/.cargo/bin" \
    "$HOME/.bun/bin" \
    "$HOME/.opencode/bin" \
    "$HOME/go/bin"
    if test -d "$dir"
        fish_add_path -g "$dir"
    end
end
