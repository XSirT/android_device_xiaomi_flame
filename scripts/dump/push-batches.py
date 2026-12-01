#!/usr/bin/env python3
"""Commit + push a directory to a branch in batches of at most ~LIMIT bytes.
Usage: push-batches.py <repo dir> <branch> <message prefix> [exclude-ext,...]"""
import os, subprocess, sys
repo, branch, msg = sys.argv[1], sys.argv[2], sys.argv[3]
skip = tuple(sys.argv[4].split(',')) if len(sys.argv) > 4 and sys.argv[4] else ()
LIMIT, MAXF = 350 * 1024 * 1024, 49 * 1024 * 1024
def run(*a): return subprocess.run(a, cwd=repo, check=False)
batch, size, n = [], 0, 0
def flush():
    global batch, size, n
    if not batch: return
    lst = os.path.join(repo, '.git', 'batch.txt')
    open(lst, 'w').write('\n'.join(batch) + '\n')
    run('git', 'add', '--pathspec-from-file=' + lst)
    n += 1
    run('git', 'commit', '-q', '-m', f'{msg} (part {n})')
    for _ in range(3):
        if run('git', 'push', '-q', 'origin', f'HEAD:refs/heads/{branch}').returncode == 0: break
    batch, size = [], 0
for root, dirs, files in os.walk(repo):
    dirs[:] = sorted(d for d in dirs if d != '.git')
    for f in sorted(files):
        p = os.path.join(root, f); rel = os.path.relpath(p, repo)
        if os.path.islink(p): continue
        s = os.path.getsize(p)
        if s > MAXF or (skip and f.endswith(skip)): os.remove(p); continue
        if size + s > LIMIT: flush()
        batch.append(rel); size += s
flush()
print(branch, n, 'commits')
