import os
import shutil
import argparse
from datetime import datetime, timedelta
from pathlib import Path

# Files and directories to ignore when checking for "recent" activity
IGNORE_LIST = {'.DS_Store', '.git', '.vscode', '__pycache__', 'node_modules', '.idea'}

def get_cutoff_date(count, unit):
    try:
        count = int(count)
    except ValueError:
        return datetime.now() # Fallback
    
    unit = unit.lower()
    if 'day' in unit:
        return datetime.now() - timedelta(days=count)
    elif 'month' in unit:
        return datetime.now() - timedelta(days=count * 30)
    elif 'year' in unit:
        return datetime.now() - timedelta(days=count * 365)
    return datetime.now()

def check_folder(folder_path, cutoff_date, debug=False):
    for root, dirs, files in os.walk(folder_path):
        # Prune ignored directories from search
        dirs[:] = [d for d in dirs if d not in IGNORE_LIST]
        
        for name in files:
            if name in IGNORE_LIST:
                continue
                
            file_path = Path(root) / name
            try:
                mtime = datetime.fromtimestamp(file_path.stat().st_mtime)
                if mtime > cutoff_date:
                    if debug:
                        print(f"❌ KEEPING: {folder_path.name}")
                        print(f"   Reason: Recent file found -> {name}")
                        print(f"   Modified: {mtime.strftime('%Y-%m-%d')}")
                        print("-" * 30)
                    return False 
            except OSError:
                continue
    return True

def main():
    parser = argparse.ArgumentParser(
        description="Cleanup Tool: Deletes folders only if EVERY internal file is older than X time.",
        formatter_class=argparse.RawTextHelpFormatter
    )
    
    parser.add_argument(
        "--paths", 
        nargs='+', 
        required=True, 
        help="List of directories to scan (e.g., --paths /tmp /logs)"
    )
    
    parser.add_argument(
        "--time", 
        nargs=2, 
        required=True, 
        metavar=('NUMBER', 'UNIT'),
        help="Time threshold. Example: --time 6 months (Units: days, months, years)"
    )
    
    parser.add_argument(
        "--dry-run", 
        action="store_true", 
        help="List folders that would be deleted WITHOUT actually deleting them"
    )
    
    parser.add_argument(
        "--delete", 
        action="store_true", 
        help="Enable deletion mode (will ask for confirmation unless --force is used)"
    )
    
    parser.add_argument(
        "--force", 
        action="store_true", 
        help="Skip the Y/N confirmation prompt and delete immediately"
    )
    
    parser.add_argument(
        "--debug", 
        action="store_true", 
        help="Show exactly which 'new' file is preventing a folder from being deleted"
    )

    args = parser.parse_args()

    # Safety check: must choose a mode
    if not args.dry_run and not args.delete:
        print("❌ Error: You must choose either --dry-run or --delete")
        parser.print_help()
        return

    cutoff = get_cutoff_date(args.time[0], args.time[1])
    print(f"--- Scanning folders older than {cutoff.strftime('%Y-%m-%d')} ---\n")

    for p_str in args.paths:
        parent = Path(p_str)
        if not parent.exists():
            print(f"Path not found: {p_str}")
            continue

        for folder in parent.iterdir():
            if folder.is_dir():
                if check_folder(folder, cutoff, debug=args.debug):
                    if args.dry_run:
                        print(f"✅ READY TO DELETE: {folder}")
                    elif args.delete:
                        confirm = 'y' if args.force else input(f"Delete '{folder.name}'? [y/N]: ").lower()
                        if confirm == 'y':
                            shutil.rmtree(folder)
                            print(f"🗑️  Deleted: {folder.name}")

if __name__ == "__main__":
    main()
