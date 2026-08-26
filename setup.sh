#!/usr/bin/env bash

set -Eeuo pipefail

# ============================================================
# Gitea Local Setup Automation
# Task 2 - Automate Local Project Setup
# ============================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CURRENT_DIR="$(pwd)"

PORT=3000
LOCAL_URL="http://localhost:${PORT}"

# ------------------------------------------------------------
# Colors / status helpers
# ------------------------------------------------------------

print_status() {
    echo
    echo "[INFO] $1"
}

print_success() {
    echo "[SUCCESS] $1"
}

print_error() {
    echo "[ERROR] $1" >&2
}

# ------------------------------------------------------------
# Error handling
# ------------------------------------------------------------

error_handler() {
    local exit_code=$?
    print_error "Setup failed at line $1."
    print_error "Command: $2"
    print_error "Exit code: $exit_code"
    exit "$exit_code"
}

trap 'error_handler "$LINENO" "$BASH_COMMAND"' ERR

# ------------------------------------------------------------
# Project directory verification
# ------------------------------------------------------------

print_status "Checking project directory..."

if [[ "$CURRENT_DIR" != "$SCRIPT_DIR" ]]; then
    print_error "Incorrect project directory."
    print_error "Please run this script from the Gitea project directory:"
    print_error "$SCRIPT_DIR"
    exit 1
fi

if [[ ! -f "$CURRENT_DIR/go.mod" ]]; then
    print_error "go.mod was not found."
    print_error "This does not appear to be a valid Gitea source directory."
    exit 1
fi

if [[ ! -f "$CURRENT_DIR/Makefile" ]]; then
    print_error "Makefile was not found."
    print_error "This does not appear to be a valid Gitea source directory."
    exit 1
fi

if [[ ! -d "$CURRENT_DIR/cmd" ]]; then
    print_error "Gitea source directory 'cmd' was not found."
    exit 1
fi

PROJECT_ROOT="$CURRENT_DIR"
BINARY="$PROJECT_ROOT/gitea"

print_success "Gitea project directory verified."
echo "         Project: $PROJECT_ROOT"
# ------------------------------------------------------------
# Required tools
# ------------------------------------------------------------

print_status "Checking required tools..."

REQUIRED_TOOLS=("go" "make" "git")

for tool in "${REQUIRED_TOOLS[@]}"; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        print_error "Required tool '$tool' is not installed or not available in PATH."
        exit 1
    fi

    print_success "$tool is installed."
done

# ------------------------------------------------------------
# Dependency versions
# ------------------------------------------------------------

print_status "Checking dependency versions..."

echo
echo "Go:"
go version

echo
echo "Make:"
make --version | head -n 1

echo
echo "Git:"
git --version

# ------------------------------------------------------------
# Build Gitea
# ------------------------------------------------------------

print_status "Building Gitea from source..."

cd "$PROJECT_ROOT"

if ! make build; then
    print_error "Gitea build failed."
    exit 1
fi

print_success "Gitea build completed."

# ------------------------------------------------------------
# Verify binary
# ------------------------------------------------------------

print_status "Verifying Gitea binary..."

if [[ ! -f "$BINARY" ]]; then
    print_error "Gitea binary was not created at:"
    print_error "$BINARY"
    exit 1
fi

if [[ ! -x "$BINARY" ]]; then
    print_error "Gitea binary exists but is not executable."
    exit 1
fi

print_success "Gitea binary created successfully."
echo "         Binary: $BINARY"

# ------------------------------------------------------------
# Check port 3000
# ------------------------------------------------------------

print_status "Checking whether port $PORT is already in use..."

if command -v ss >/dev/null 2>&1; then
    if ss -ltn "( sport = :$PORT )" 2>/dev/null | grep -q ":$PORT"; then
        print_error "Port $PORT is already in use."
        print_error "Stop the process using port $PORT and run the script again."
        exit 1
    fi
elif command -v lsof >/dev/null 2>&1; then
    if lsof -iTCP:"$PORT" -sTCP:LISTEN -t >/dev/null 2>&1; then
        print_error "Port $PORT is already in use."
        print_error "Stop the process using port $PORT and run the script again."
        exit 1
    fi
else
    print_error "Neither 'ss' nor 'lsof' is available to check port $PORT."
    exit 1
fi

print_success "Port $PORT is available."

# ------------------------------------------------------------
# Start Gitea
# ------------------------------------------------------------

print_status "Starting Gitea web server..."

cd "$PROJECT_ROOT"

"$BINARY" web &
GITEA_PID=$!

print_success "Gitea web server started."
echo "         PID: $GITEA_PID"
echo
echo "============================================================"
echo " Gitea is running locally"
echo " URL: $LOCAL_URL"
echo " PID: $GITEA_PID"
echo "============================================================"
echo

# ------------------------------------------------------------
# Keep script alive while Gitea is running
# ------------------------------------------------------------

wait "$GITEA_PID"
