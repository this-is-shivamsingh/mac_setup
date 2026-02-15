import os
import shutil
import argparse
from datetime import datetime, timedelta
from pathlib import Path

# Files and directories to ignore when checking for "recent" activity
IGNORE_LIST = {'.DS_Store', '.git', '.vscode', '__pycache__', 'node_modules', '.idea'}

def get_cutoff_date(count, unit):
    unit = unit.lower()
    count = int(count)
    if 'day' in unit:
        return datetime.now() - timedelta(days=count)
    elif 'month' in unit:
        return datetime.now() - timedelta(days=count * 30)
    elif 'year' in unit:
        return datetime.now() - timedelta(days=count * 365)
    else:
        raise ValueError("Units must be 'days', 'months', or 'years'")

def is_folder_stale(folder_path, cutoff_date, debug=False):
    """
    Checks if a folder is old. 
    If debug=True, it prints the first 'new' file it encounters.
    """
    for root, dirs, files in os.walk(folder_path):
        # Filter out ignored directories
        dirs[:] = [d for d in dirs if d not in IGNORE_LIST]
        
        for name in files:
            if name in IGNORE_LIST:
                continue
                
            full_path = Path(root) / name
            try:
                mtime_ts = full_path.stat().st_mtime
                mtime = datetime.fromtimestamp(mtime_ts)
                
                # If ANY file is newer than cutoff, the folder is NOT stale
                if mtime > cutoff_date:
                    if debug:
                        print(f"  [DEBUG] Keeping '{folder_path.name}' because of: {full_path.name}")
                        print(f"          (File modified: {mtime.strftime('%Y-%m-%d %H:%M')})")
                    return False 
            except OSError:
                continue 
    return True

def run_cleanup(paths, count, unit, dry_run=True, force=False, debug=False):
    cutoff = get_cutoff_date(count, unit)
    print(f"--- Threshold: Folders with no activity since {cutoff.strftime('%Y-%m-%d')} ---")
    if debug:
        print(f"--- Ignoring: {', '.join(IGNORE_LIST)} ---\n")

    for root_path in paths:
        p = Path(root_path)
        if not p.exists():
            print(f"Path not found: {root_path}")
            continue

        for entry in p.iterdir():
            if entry.is_dir():
                # Check if the folder is stale
                stale = is_folder_stale(entry, cutoff, debug=debug)
                
                if stale:
                    if dry_run:
                        print(f"[DRY RUN] Eligible for deletion: {entry}")
                    else:
                        confirm = 'y' if force else input(f"Delete '{entry}'? [y/N]: ").lower()
                        if confirm == 'y':
                            try:
                                shutil.rmtree(entry)
                                print(f"Deleted: {entry}")
                            except Exception as e:
                                print(f"Error: {e}")
                elif not debug:
                    # In normal mode, we just stay silent about skipped folders
                    pass

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--paths", nargs='+', required=True)
    parser.add_argument("--time", nargs=2, required=True)
    parser.add_argument("--dry-run", action="store_true")
    parser.add_argument("--delete", action="store_true")
    parser.add_argument("--force", action="store_true")
    parser.add_argument("--debug", action="store_true", help="Show why a folder was NOT deleted")

    args = parser.parse_args()
    
    if not args.dry_run and not args.delete:
        print("Error: Specify --dry-run or --delete")
        exit(1)

    run_cleanup(args.paths, args.time[0], args.time[1], 
                dry_run=args.dry_run, force=args.force, debug=args.debug)
