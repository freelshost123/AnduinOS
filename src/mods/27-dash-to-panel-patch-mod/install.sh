#!/usr/bin/env bash
set -euo pipefail

# --- Configuration ---
TARGET_FILE="/root/.local/share/gnome-shell/extensions/dash-to-panel@jderose9.github.com/panelPositions.js"

# --- Ensure target exists ---
if [[ ! -f "$TARGET_FILE" ]]; then
    print_warn "Target file not found: $TARGET_FILE"
    print_warn "Skipping dash-to-panel patch (extension may have different structure)"
    exit 0
fi

print_ok "Applying new panel layout patch"
sed -i '/export const defaults = \[/,/^\]$/c\
\/\/ AnduinOS custom default panel layout\
export const defaults = [\
  { element: LEFT_BOX, visible: true, position: STACKED_TL },\
  { element: CENTER_BOX, visible: true, position: CENTERED_MONITOR },\
  { element: TASKBAR, visible: true, position: CENTERED_MONITOR },\
  { element: RIGHT_BOX, visible: true, position: STACKED_BR },\
  { element: SYSTEM_MENU, visible: true, position: STACKED_BR },\
  { element: DATE_MENU, visible: true, position: STACKED_BR },\
  { element: DESKTOP_BTN, visible: true, position: STACKED_BR },\
];' \
  "$TARGET_FILE"
judge "Apply new panel layout patch"

# --- Verify success ---
if ! grep -q "AnduinOS custom default panel layout" "$TARGET_FILE"; then
    print_warn "Replacement verification failed (file may have different format)"
    exit 0
fi
print_ok "Patch applied successfully"
