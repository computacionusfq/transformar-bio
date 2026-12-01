"""Where this repository lives, so that the site never hard-codes it.

The archive site (GitHub Pages) and the repository are on different hosts, so the
links from one to the other cannot be relative. Instead of writing the address down,
the site asks for it when it is built. In order:

1. `TRANSFORMAR_REPO_URL`, to force an address (a mirror, a preview);
2. `GITHUB_SERVER_URL` + `GITHUB_REPOSITORY`, which GitHub Actions always sets: the
   site published from a repository links to that same repository, whoever owns it;
3. the `origin` remote of the local clone;
4. `DEFAULT_REPO_URL`, the permanent home of the archive, only when nothing else is
   known (for example, a ZIP download without git).

Moving or renaming the repository therefore needs no change here: the next build
follows it. Links use the ref `HEAD`, which GitHub resolves to the default branch,
so they do not depend on the branch name either.

Standard library only.
"""
import os
import re
import subprocess

DEFAULT_REPO_URL = 'https://github.com/EL-BID/transformar-bio'
REF = 'HEAD'

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def normalize(url):
    """'git@github.com:owner/name.git', 'ssh://git@host/owner/name', 'https://user:token@host/owner/name.git/'
    → 'https://host/owner/name'. Returns None if it is not a recognisable repository address."""
    url = (url or '').strip()
    m = (re.match(r'^[\w.-]+@([\w.-]+):(.+)$', url)                                   # scp-like: git@host:path
         or re.match(r'^(?:https?|ssh|git)://(?:[^@/]+@)?([\w.-]+)(?::\d+)?/(.+)$', url))
    if not m:
        return None
    host, path = m.group(1), re.sub(r'(\.git)?/*$', '', m.group(2))
    if not re.fullmatch(r'[\w.-]+(/[\w.-]+)+', path):
        return None
    return f'https://{host}/{path}'


def resolve():
    """(url, where it came from)."""
    forced = normalize(os.environ.get('TRANSFORMAR_REPO_URL'))
    if forced:
        return forced, 'TRANSFORMAR_REPO_URL'
    if os.environ.get('GITHUB_REPOSITORY'):
        server = os.environ.get('GITHUB_SERVER_URL') or 'https://github.com'
        url = normalize(f'{server}/{os.environ["GITHUB_REPOSITORY"]}')
        if url:
            return url, 'GITHUB_REPOSITORY'
    try:
        out = subprocess.run(['git', '-C', ROOT, 'remote', 'get-url', 'origin'],
                             capture_output=True, text=True, timeout=10)
        url = normalize(out.stdout) if out.returncode == 0 else None
        if url:
            return url, 'git remote origin'
    except (OSError, subprocess.SubprocessError):
        pass
    return DEFAULT_REPO_URL, 'default'


def tree(url, path=''):
    """Link to a folder of the repository."""
    return f'{url}/tree/{REF}/{path}'.rstrip('/') if path else url


def blob(url, path):
    """Link to a file of the repository."""
    return f'{url}/blob/{REF}/{path}'


if __name__ == '__main__':
    print('%s  (%s)' % resolve())
