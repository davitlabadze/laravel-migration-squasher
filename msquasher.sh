#!/bin/bash

# Current Working Directory is where the user runs the command from
CURRENT_DIR=$(pwd)

# 1. Environment Check
if [ ! -f "$CURRENT_DIR/artisan" ]; then
    echo -e "\033[0;31mError: Please run this script from the Laravel root directory.\033[0m"
    exit 1
fi

# Check for fzf dependency
if ! command -v fzf &> /dev/null; then
    echo -e "\033[0;31mError: 'fzf' is not installed. Please install it first.\033[0m"
    exit 1
fi

# 2. Setup Temporary Directory
TEMP_DIR="$CURRENT_DIR/temp_migrations_backup"
MIGRATIONS_DIR="$CURRENT_DIR/database/migrations"
mkdir -p "$TEMP_DIR"

# 3. Select Preview Command
PREVIEW_CMD="cat"
if command -v batcat &> /dev/null; then 
    PREVIEW_CMD="batcat --color=always"
elif command -v bat &> /dev/null; then
    PREVIEW_CMD="bat --color=always"
fi

# 4. Interactive Selection via fzf
echo "Fetching migration files..."
# Navigate to migrations dir to list files cleanly, then return
cd "$MIGRATIONS_DIR" || exit
SELECTED_FILES=$(ls | fzf -m \
    --header "SELECT files to KEEP (Press TAB to select, ENTER to confirm)" \
    --preview "$PREVIEW_CMD {}" \
    --preview-window=right:65%:wrap)
cd "$CURRENT_DIR" || exit

if [ -z "$SELECTED_FILES" ]; then
    echo -e "\033[0;33mNo files selected. Process aborted safely.\033[0m"
    rm -rf "$TEMP_DIR"
    exit 0
fi

# 5. Stash Selected Files
echo -e "\033[0;36mStashing selected files to temporary location...\033[0m"
while read -r filename; do
    if [ -n "$filename" ] && [ -f "$MIGRATIONS_DIR/$filename" ]; then
        mv "$MIGRATIONS_DIR/$filename" "$TEMP_DIR/"
        echo " [PROTECTED] -> $filename"
    fi
done <<< "$SELECTED_FILES"

# 6. Run Laravel Schema Dump
echo "--------------------------------------------------------"
echo "Running: php artisan schema:dump --prune"
php artisan schema:dump --prune
echo "--------------------------------------------------------"

# 7. Restore Stashed Files
echo -e "\033[0;36mRestoring protected files...\033[0m"
mkdir -p "$MIGRATIONS_DIR"

if [ -d "$TEMP_DIR" ] && [ "$(ls -A "$TEMP_DIR")" ]; then
    for file in "$TEMP_DIR"/*; do
        if [ -f "$file" ]; then
            mv "$file" "$MIGRATIONS_DIR/"
            echo " [RESTORED] -> $(basename "$file")"
        fi
    done
fi

# 8. Cleanup
rm -rf "$TEMP_DIR"

echo "--------------------------------------------------------"
echo -e "\033[0;32mMigration squashing completed successfully!\033[0m"