#!/bin/bash

# Claude Code Configurations Installer
# Installs configurations to ~/.claude/

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="${HOME}/.claude"

# Print colored output
print_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
print_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
print_warning() { echo -e "${YELLOW}[WARNING]${NC} $1"; }
print_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Show usage
usage() {
    cat << EOF
Claude Code Configurations Installer

Usage: ./install.sh [OPTIONS]

Options:
    --all               Install all repo-tracked configurations
    --agents            Install custom agents
    --commands          Install slash commands
    --skills            Install repo-tracked skills
    --external-skills   Install third-party community skills (3D/visualization) & deps
    --hooks             Install hooks (copies examples)
    --guardrails        Install guardrails
    --templates         Install CLAUDE.md templates
    --mcp               Install MCP server configurations
    --settings          Install global settings.json + plugin marketplace configs
    --activity-db       Install activity-db CLI (required for v2 daily skills)
    --symlink           Use symlinks instead of copying (for development)
    --dry-run           Show what would be installed without installing
    --uninstall         Remove installed configurations
    -h, --help          Show this help message

Examples:
    ./install.sh --all                  # Install all repo-tracked configs
    ./install.sh --commands --skills    # Install commands and skills
    ./install.sh --external-skills      # Install external community skills & deps
    ./install.sh --symlink --all        # Symlink all configs (for development)
EOF
    exit 0
}

# Create directory if it doesn't exist
ensure_dir() {
    if [[ ! -d "$1" ]]; then
        mkdir -p "$1"
        print_info "Created directory: $1"
    fi
}

# Copy or symlink files
install_files() {
    local src="$1"
    local dest="$2"
    local use_symlink="$3"
    local dry_run="$4"

    if [[ ! -d "$src" ]]; then
        print_warning "Source directory not found: $src"
        return
    fi

    ensure_dir "$dest"

    for file in "$src"/*; do
        if [[ -f "$file" ]]; then
            local filename=$(basename "$file")
            local dest_file="$dest/$filename"

            if [[ "$dry_run" == "true" ]]; then
                if [[ "$use_symlink" == "true" ]]; then
                    echo "Would symlink: $file -> $dest_file"
                else
                    echo "Would copy: $file -> $dest_file"
                fi
            else
                if [[ "$use_symlink" == "true" ]]; then
                    ln -sf "$file" "$dest_file"
                    print_info "Symlinked: $filename"
                else
                    cp "$file" "$dest_file"
                    print_info "Copied: $filename"
                fi
            fi
        elif [[ -d "$file" ]]; then
            local dirname=$(basename "$file")
            install_files "$file" "$dest/$dirname" "$use_symlink" "$dry_run"
        fi
    done
}

# Install commands
install_commands() {
    print_info "Installing slash commands..."
    install_files "$SCRIPT_DIR/commands" "$CLAUDE_DIR/commands" "$USE_SYMLINK" "$DRY_RUN"
    print_success "Slash commands installed"
}

# Install custom agents
install_agents() {
    print_info "Installing custom agents..."
    install_files "$SCRIPT_DIR/agents" "$CLAUDE_DIR/agents" "$USE_SYMLINK" "$DRY_RUN"
    print_success "Custom agents installed"
}

# Install skills (directory-based: skills/<name>/SKILL.md)
install_skills() {
    print_info "Installing skills..."
    local src="$SCRIPT_DIR/skills"
    local dest="$CLAUDE_DIR/skills"

    ensure_dir "$dest"

    for skill_dir in "$src"/*/; do
        [[ ! -d "$skill_dir" ]] && continue
        local name=$(basename "$skill_dir")
        local dest_dir="$dest/$name"

        if [[ "$DRY_RUN" == "true" ]]; then
            if [[ "$USE_SYMLINK" == "true" ]]; then
                echo "Would symlink: $skill_dir -> $dest_dir"
            else
                echo "Would copy: $skill_dir -> $dest_dir"
            fi
        else
            # Remove existing (symlink or directory) before installing
            rm -rf "$dest_dir"
            if [[ "$USE_SYMLINK" == "true" ]]; then
                ln -sf "$skill_dir" "$dest_dir"
                print_info "Symlinked: $name"
            else
                cp -r "$skill_dir" "$dest_dir"
                print_info "Copied: $name"
            fi
        fi
    done
    print_success "Skills installed"
}

# Install external third-party community skills (not vendored in git)
install_external_skills() {
    print_info "Installing external community skills..."
    local dest="$CLAUDE_DIR/skills"
    local -a github_skills=(
        "elvarofficial/teardown"
        "wheresryan22/anatomy"
        "AirsupHQ/factory-skill"
        "Aryanutkarsh/SeeCode"
        "Garinmckayl/anima"
        "AirsupHQ/machine-skill"
    )

    if [[ "$DRY_RUN" == "true" ]]; then
        for repo in "${github_skills[@]}"; do
            echo "Would run: npx -y skills add $repo -g -a claude-code -y"
        done
        echo "Would download & extract: https://april-zhu.com/tinycharts/tinycharts.tar.gz -> $dest/tinycharts"
        echo "Would install npm & Playwright Chromium dependencies for teardown, machine, factory, and anima/ani"
        return
    fi

    if ! command -v npx &> /dev/null || ! command -v npm &> /dev/null; then
        print_error "Node.js / npm / npx (Node 20+) is required for --external-skills"
        return 1
    fi

    ensure_dir "$dest"

    for repo in "${github_skills[@]}"; do
        print_info "Installing $repo..."
        npx -y skills add "$repo" -g -a claude-code -y
    done

    # TinyCharts (tarball release)
    if command -v curl &> /dev/null && command -v tar &> /dev/null; then
        print_info "Installing tinycharts from april-zhu.com..."
        local tmp_archive
        tmp_archive="$(mktemp /tmp/tinycharts.XXXXXX.tar.gz)"
        curl -fsSL "https://april-zhu.com/tinycharts/tinycharts.tar.gz" -o "$tmp_archive"
        tar -xzf "$tmp_archive" -C "$dest"
        rm -f "$tmp_archive"
    else
        print_warning "curl/tar not found; skipping tinycharts."
    fi

    # Per-skill npm & Playwright dependencies
    if [[ -f "$dest/teardown/package.json" ]]; then
        print_info "Installing teardown dependencies & Playwright Chromium..."
        npm install --prefix "$dest/teardown"
        "$dest/teardown/node_modules/.bin/playwright" install chromium
    fi

    if [[ -f "$dest/machine/package.json" ]]; then
        print_info "Installing machine dependencies & Playwright Chromium..."
        npm install --prefix "$dest/machine"
        "$dest/machine/node_modules/.bin/playwright" install chromium
    fi

    if [[ -d "$dest/factory" ]]; then
        print_info "Installing Playwright for factory capture/record scripts..."
        npm install --prefix "$dest/factory" playwright
    fi

    if [[ -f "$dest/anima/ani/package.json" ]]; then
        print_info "Installing anima (.ani CLI) dependencies..."
        npm ci --prefix "$dest/anima/ani"
    fi

    print_success "External community skills installed"
    print_info "Tip: Run 'npx skills update -g' periodically to update GitHub-hosted skills."
}

# Install hooks
install_hooks() {
    print_info "Installing hooks..."
    ensure_dir "$CLAUDE_DIR/hooks"
    install_files "$SCRIPT_DIR/hooks" "$CLAUDE_DIR/hooks" "$USE_SYMLINK" "$DRY_RUN"
    print_warning "Hooks are examples only. You'll need to configure them in your settings."
    print_success "Hook examples installed"
}

# Install guardrails
install_guardrails() {
    print_info "Installing guardrails..."
    install_files "$SCRIPT_DIR/guardrails" "$CLAUDE_DIR/guardrails" "$USE_SYMLINK" "$DRY_RUN"
    print_info "Append guardrails to your CLAUDE.md: cat ~/.claude/guardrails/no-secrets.md >> CLAUDE.md"
    print_success "Guardrails installed"
}

# Install templates
install_templates() {
    print_info "Installing CLAUDE.md templates..."
    install_files "$SCRIPT_DIR/templates" "$CLAUDE_DIR/templates" "$USE_SYMLINK" "$DRY_RUN"
    print_info "Copy a template to your project: cp ~/.claude/templates/typescript-node/CLAUDE.md ./CLAUDE.md"
    print_success "Templates installed"
}

# Install MCP configurations
install_mcp() {
    print_info "Installing MCP server configurations..."
    install_files "$SCRIPT_DIR/mcp-servers" "$CLAUDE_DIR/mcp-servers" "$USE_SYMLINK" "$DRY_RUN"
    print_warning "MCP configs need to be added to your Claude settings manually."
    print_success "MCP configurations installed"
}

# Install settings (global settings.json + plugin marketplace configs)
install_settings() {
    print_info "Installing global settings..."
    local src="$SCRIPT_DIR/settings"

    if [[ ! -d "$src" ]]; then
        print_warning "settings/ directory not found in repo. Skipping."
        return
    fi

    # Map: source file → destination path
    local -a mappings=(
        "global-settings.json:$CLAUDE_DIR/settings.json"
        "global-CLAUDE.md:$CLAUDE_DIR/CLAUDE.md"
        "known_marketplaces.json:$CLAUDE_DIR/plugins/known_marketplaces.json"
        "installed_plugins.json:$CLAUDE_DIR/plugins/installed_plugins.json"
    )

    for mapping in "${mappings[@]}"; do
        local filename="${mapping%%:*}"
        local dest="${mapping##*:}"
        local file="$src/$filename"

        [[ ! -f "$file" ]] && { print_warning "Missing $filename in settings/, skipping."; continue; }

        ensure_dir "$(dirname "$dest")"

        if [[ "$DRY_RUN" == "true" ]]; then
            echo "Would install: $file -> $dest"
            continue
        fi

        # Backup existing if present and content differs
        if [[ -f "$dest" ]] && ! cmp -s "$file" "$dest"; then
            local backup="${dest}.bak.$(date +%Y%m%d-%H%M%S)"
            cp "$dest" "$backup"
            print_warning "Backed up existing $dest -> $backup"
            print_warning "  Review your backup if you had local customizations (e.g., extra plugins enabled, custom permissions)"
        fi

        if [[ "$USE_SYMLINK" == "true" ]]; then
            ln -sf "$file" "$dest"
            print_info "Symlinked: $filename -> $dest"
        else
            cp "$file" "$dest"
            print_info "Copied: $filename -> $dest"
        fi
    done

    print_success "Settings installed"
    print_info "Note: settings.json is device-specific. If you had local plugins enabled, restore them from the .bak file."
}

# Install activity-db CLI
install_activity_db() {
    print_info "Installing activity-db CLI..."
    local dest="$CLAUDE_DIR/bin/activity-db"

    if [[ "$DRY_RUN" == "true" ]]; then
        echo "Would copy: activity-db/main.py -> $dest/main.py"
        echo "Would copy: activity-db/transcript_parser.py -> $dest/transcript_parser.py"
        echo "Would copy: activity-db/pyproject.toml -> $dest/pyproject.toml"
        return
    fi

    ensure_dir "$dest"

    if [[ "$USE_SYMLINK" == "true" ]]; then
        ln -sf "$SCRIPT_DIR/activity-db/main.py" "$dest/main.py"
        ln -sf "$SCRIPT_DIR/activity-db/transcript_parser.py" "$dest/transcript_parser.py"
        ln -sf "$SCRIPT_DIR/activity-db/pyproject.toml" "$dest/pyproject.toml"
        print_info "Symlinked: main.py, transcript_parser.py, pyproject.toml"
    else
        cp "$SCRIPT_DIR/activity-db/main.py" "$dest/main.py"
        cp "$SCRIPT_DIR/activity-db/transcript_parser.py" "$dest/transcript_parser.py"
        cp "$SCRIPT_DIR/activity-db/pyproject.toml" "$dest/pyproject.toml"
        print_info "Copied: main.py, transcript_parser.py, pyproject.toml"
    fi

    # Install Python dependencies if uv is available
    if command -v uv &> /dev/null; then
        print_info "Installing Python dependencies with uv..."
        (cd "$dest" && uv sync 2>/dev/null) && print_success "Python dependencies installed" || print_warning "Failed to install Python dependencies. Run 'cd $dest && uv sync' manually."
    else
        print_warning "uv not found. Install it (brew install uv) then run: cd $dest && uv sync"
    fi

    # Initialize the database
    if command -v uv &> /dev/null && [[ -f "$dest/.venv/bin/python" || -f "$dest/.venv/bin/python3" ]]; then
        print_info "Initializing database..."
        (cd "$dest" && uv run python main.py init 2>/dev/null) && print_success "Database initialized at ~/.claude/activity.db" || print_warning "Database init failed. Run 'cd $dest && uv run python main.py init' manually."
    fi

    print_success "activity-db CLI installed"
    print_info "For Turso sync setup, see: activity-db/README.md"
}

# Uninstall
uninstall() {
    print_warning "This will remove Claude configurations from $CLAUDE_DIR"
    read -p "Are you sure? (y/N) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        local dirs=("agents" "commands" "skills" "hooks" "guardrails" "templates" "mcp-servers")
        for dir in "${dirs[@]}"; do
            if [[ -d "$CLAUDE_DIR/$dir" ]]; then
                rm -rf "$CLAUDE_DIR/$dir"
                print_info "Removed: $CLAUDE_DIR/$dir"
            fi
        done
        print_success "Configurations uninstalled"
    else
        print_info "Uninstall cancelled"
    fi
}

# Parse arguments
USE_SYMLINK="false"
DRY_RUN="false"
INSTALL_ALL="false"
INSTALL_AGENTS="false"
INSTALL_COMMANDS="false"
INSTALL_SKILLS="false"
INSTALL_EXTERNAL_SKILLS="false"
INSTALL_HOOKS="false"
INSTALL_GUARDRAILS="false"
INSTALL_TEMPLATES="false"
INSTALL_MCP="false"
INSTALL_SETTINGS="false"
INSTALL_ACTIVITY_DB="false"
DO_UNINSTALL="false"

if [[ $# -eq 0 ]]; then
    usage
fi

while [[ $# -gt 0 ]]; do
    case $1 in
        --all)
            INSTALL_ALL="true"
            shift
            ;;
        --agents)
            INSTALL_AGENTS="true"
            shift
            ;;
        --commands)
            INSTALL_COMMANDS="true"
            shift
            ;;
        --skills)
            INSTALL_SKILLS="true"
            shift
            ;;
        --external-skills)
            INSTALL_EXTERNAL_SKILLS="true"
            shift
            ;;
        --hooks)
            INSTALL_HOOKS="true"
            shift
            ;;
        --guardrails)
            INSTALL_GUARDRAILS="true"
            shift
            ;;
        --templates)
            INSTALL_TEMPLATES="true"
            shift
            ;;
        --mcp)
            INSTALL_MCP="true"
            shift
            ;;
        --settings)
            INSTALL_SETTINGS="true"
            shift
            ;;
        --activity-db)
            INSTALL_ACTIVITY_DB="true"
            shift
            ;;
        --symlink)
            USE_SYMLINK="true"
            shift
            ;;
        --dry-run)
            DRY_RUN="true"
            shift
            ;;
        --uninstall)
            DO_UNINSTALL="true"
            shift
            ;;
        -h|--help)
            usage
            ;;
        *)
            print_error "Unknown option: $1"
            usage
            ;;
    esac
done

# Execute
if [[ "$DO_UNINSTALL" == "true" ]]; then
    uninstall
    exit 0
fi

if [[ "$DRY_RUN" == "true" ]]; then
    print_info "Dry run mode - no changes will be made"
fi

if [[ "$USE_SYMLINK" == "true" ]]; then
    print_info "Using symlinks (development mode)"
fi

echo ""
print_info "Installing to: $CLAUDE_DIR"
echo ""

# Always create a symlink to the source repo so skills/scripts can find it
# regardless of where it was cloned. Used by /sync-from-global.
if [[ "$DRY_RUN" != "true" ]]; then
    ensure_dir "$CLAUDE_DIR"
    ln -sfn "$SCRIPT_DIR" "$CLAUDE_DIR/configs-repo"
    print_info "Linked: $CLAUDE_DIR/configs-repo -> $SCRIPT_DIR"
fi
echo ""

if [[ "$INSTALL_ALL" == "true" ]]; then
    install_agents
    install_commands
    install_skills
    install_hooks
    install_guardrails
    install_templates
    install_mcp
    install_settings
    install_activity_db
    [[ "$INSTALL_EXTERNAL_SKILLS" == "true" ]] && install_external_skills
else
    [[ "$INSTALL_AGENTS" == "true" ]] && install_agents
    [[ "$INSTALL_COMMANDS" == "true" ]] && install_commands
    [[ "$INSTALL_SKILLS" == "true" ]] && install_skills
    [[ "$INSTALL_EXTERNAL_SKILLS" == "true" ]] && install_external_skills
    [[ "$INSTALL_HOOKS" == "true" ]] && install_hooks
    [[ "$INSTALL_GUARDRAILS" == "true" ]] && install_guardrails
    [[ "$INSTALL_TEMPLATES" == "true" ]] && install_templates
    [[ "$INSTALL_MCP" == "true" ]] && install_mcp
    [[ "$INSTALL_SETTINGS" == "true" ]] && install_settings
    [[ "$INSTALL_ACTIVITY_DB" == "true" ]] && install_activity_db
fi

echo ""
print_success "Installation complete!"
echo ""
print_info "Next steps:"
echo "  1. Restart Claude Code to load new configurations"
echo "  2. Use /command-name to invoke slash commands"
echo "  3. Copy templates to your projects as needed"
echo ""
