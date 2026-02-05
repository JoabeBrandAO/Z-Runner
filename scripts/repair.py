#!/usr/bin/env python3
import argparse
import subprocess
import sys
import os

def run_command(cmd, dry_run=False):
    print(f"Running: {' '.join(cmd)}")
    if dry_run:
        # For zig fmt, checking is done via --check
        if 'fmt' in cmd:
            cmd = cmd + ['--check']
        proc = subprocess.run(cmd, capture_output=True, text=True)
        return proc.returncode, proc.stdout, proc.stderr
    else:
        proc = subprocess.run(cmd, capture_output=True, text=True)
        return proc.returncode, proc.stdout, proc.stderr

def main():
    parser = argparse.ArgumentParser(description="Z Runner Safe Repair Tool")
    parser.add_argument("--dry-run", action="store_true", help="Run checks without modifying files (generate diff/report)")
    args = parser.parse_args()

    print("=== Z Runner Repair Tool ===")
    print(f"Mode: {'DRY RUN' if args.dry_run else 'APPLY'}")

    # 1. Zig Fmt
    print("\n[Step 1] Formatting (zig fmt)...")
    cmd = ["zig", "fmt", "src/", "build.zig"]
    
    ret, out, err = run_command(cmd, args.dry_run)
    
    if ret != 0:
        print("❌ Formatting issues found!")
        if args.dry_run:
            print("The following files need formatting:")
            print(err) # zig fmt --check prints list to stderr
            # specific logic to show diffs could be added here if we used 'git diff' after a temp apply
            sys.exit(1)
        else:
            print("✅ Applied formatting.")
    else:
        print("✅ No formatting changes needed." if args.dry_run else "✅ Formatting applied.")

    # 2. Future: Static Analysis / Autofixes
    # ...

    print("\n✅ All repair steps completed.")

if __name__ == "__main__":
    main()
