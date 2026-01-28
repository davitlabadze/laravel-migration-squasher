# Laravel Migration Squasher

Smart & interactive migration squashing for Laravel. Clean up your migration history without losing active feature files. Supports **Bash** (Linux/macOS) and **PowerShell** (Windows).

![Laravel](https://img.shields.io/badge/Laravel-FF2D20?style=for-the-badge&logo=laravel&logoColor=white)
![Bash](https://img.shields.io/badge/GNU%20Bash-4EAA25?style=for-the-badge&logo=gnu-bash&logoColor=white)
![PowerShell](https://img.shields.io/badge/PowerShell-%235391FE.svg?style=for-the-badge&logo=powershell&logoColor=white)

## The Problem

As your Laravel project grows, the `database/migrations` folder becomes cluttered. Laravel provides `schema:dump --prune`, but it deletes **everything**. 

This tool allows you to interactively **select specific migrations to KEEP** (e.g., active feature branches) while squashing the rest.

## Prerequisites

1. **[fzf](https://github.com/junegunn/fzf)** (Required) - Fuzzy finder.
2. **[bat](https://github.com/sharkdp/bat)** (Optional) - Better preview with syntax highlighting.

## Global Installation & Usage

You don't need to copy this script into every project. Set it up once globally and run it anywhere.

### Linux / macOS (Bash/Zsh)

1.  Save `squash.sh` to your home directory (e.g., `~/msquasher.sh`).
2.  Make it executable:
    ```bash
    chmod +x ~/msquasher.sh
    ```
3.  **Create an Alias** (optional but recommended):
    Add this to your `.bashrc` or `.zshrc`:
    ```bash
    alias msquash='~/msquasher.sh'
    ```
4.  **Usage:**
    Go to your Laravel project root and run:
    ```bash
    msquash
    ```

### Windows (PowerShell)

1.  Create a folder for your scripts (e.g., `C:\Tools\Scripts`) and save `squash.ps1` there.
2.  **Create a Profile Alias**:
    Open your PowerShell profile by running:
    ```powershell
    notepad $PROFILE
    ```
    Add the following function to the file:
    ```powershell
    function msquash {
        & "C:\Tools\Scripts\squash.ps1"
    }
    ```
    *Save and restart PowerShell.*

3.  **Usage:**
    Go to any Laravel project root and run:
    ```powershell
    msquash
    ```

## How it works

1.  **Validation:** Checks if `artisan` exists in the current folder.
2.  **Selection:** Uses `fzf` to let you select files (TAB to multi-select).
3.  **Protection:** Moves selected files to a temporary folder.
4.  **Squashing:** Runs `php artisan schema:dump --prune`.
5.  **Restoration:** Moves your protected files back to `database/migrations`.

## Contributing

Feel free to submit Pull Requests or open Issues.

## License

This project is open-sourced software licensed under the [MIT license](https://opensource.org/licenses/MIT).
