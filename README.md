# pi-hole

Isolated Docker sandbox for `pi` with a custom OpenAI-compatible endpoint and host file export.

see [Pi documentation](https://docs.pi.dev/latest)

Requirements

- Docker
- OpenAI compatible LLM endpoint

## First Use

```sh
chmod +x run setup
./setup
# Edit .env with your endpoint, model ID, and API key
./run
```

Docker must be running for setup. Edit the generated `.env` with your endpoint,
model ID, and API key before starting Pi.

## Usage

```sh
./run                                       # launch Pi

./run 'ls -la /workspace'                   # run one-off command

docker compose run --rm --entrypoint sh pi  # shell

```

Exit Pi with `Ctrl+C` or `Ctrl+D`. Inspect a live container in another tab via `docker ps` + `docker exec -it <name> sh`.

## Host vs. Container

| Host               | Container                                          |
| ------------------ | -------------------------------------------------- |
| `workspace/`       | `/workspace` — files you work on                   |
| `pi-state/` volume | `/pi-state/home` — Pi settings and session history |
| `.env`             | API endpoint, model, and key configuration         |

The container starts in `/workspace` with `HOME=/pi-state/home`. After changing `.env` or models, rerun `./run` (Docker Compose rebuilds the image). Reset Pi state with `docker compose down -v`; remove a stuck container with `docker rm -f pi-dev`. Keep API keys out of Git; `.env` is ignored.

## Pi Usage

### Prompting & Files

- **Send:** `Enter` (`Shift+Enter` for newline, `Ctrl+G` for external editor)
- **Reference files:** `@` to search, `Tab` to autocomplete
- **Images:** paste or drag into terminal
- **Toggle views:** `Ctrl+O` tool outputs, `Ctrl+T` thinking blocks

### Running Bash Commands

Prefix a command with `!` to run it and send its output to Pi, or use `!!` to run it without sending the output to Pi.

```text
!pwd
!ls -la
!!git status --short
```

### Controlling Mid-Task

- **Steer next step:** type + `Enter`
- **Queue follow-up:** type + `Alt+Enter` (`Alt+Up` to pull back)
- **Stop:** `Escape`

### Slash Commands

- `/model` (`Ctrl+L`) — switch models
- `/thinking` (`Shift+Tab`) — cycle reasoning level
- `/new` / `/resume` / `/name` — manage sessions
- `/compact` — trim conversation history
- `/session` — token usage, cost, session ID
- `/tree`, `/fork`, `/clone` — branch session
- `/copy` (`Ctrl+X`) — copy last response
- `/export` — save session (HTML/JSONL)

## Git in the Workspace

`workspace/` is a separate Git repository mounted at `/workspace` in the
container. The parent project ignores `workspace/`, so check the workspace
repository rather than the parent for your files. Its Git history lives in
`workspace/.git` on the host and persists when the Pi state volume is removed.

On first setup, container Git initializes the repository if `workspace/.git`
does not exist. Setup copies `workspace.gitignore` to `workspace/.gitignore`
if absent and commits only that file in the new repository. Existing ignore
files are left unchanged, and setup does not commit to an existing repository.

### Git Identity

Commits default to `Pi Agent <pi-agent@localhost>`. Override in `.env`:

```dotenv
GIT_AUTHOR_NAME=Your Name
GIT_AUTHOR_EMAIL=you@example.com
```

`GIT_COMMITTER_NAME` and `GIT_COMMITTER_EMAIL` default to the author. These
variables override container Git configuration; restart Pi after changing them.
For the initial commit, create and edit `.env` from `.env.example` before
`./setup`, which preserves existing `.env` files.

### Reviewing Changes

Git detects new files as **untracked**, but does not automatically stage them.
In Pi, use `!!` to run Git commands without sending their output to the model:

```text
!!git status                     # list untracked, staged, and modified files
!!git diff                       # review unstaged changes to tracked files
!!git add -- example.txt         # stage a new or changed file
!!git add .                      # stage all files in current dir
!!git diff --cached              # review staged changes, including new files
!!git commit -m "Describe changes"
!!git log                        # show commit history
```

`git diff` does not show untracked files; after staging a new file, use `git diff --cached` to review it.

The workspace `.gitignore` excludes common generated and sensitive files, but
review staged changes before committing.

If Git is installed on the host, `git -C workspace status` checks the same
workspace repository.

### Reverting Changes

```text
!!git restore --staged -- example.txt  # unstage; keep working-file changes
!!git restore -- example.txt           # discard unstaged changes to the file
!!git revert HEAD                      # undo the latest commit with a new commit
```

Replace `example.txt` with your file. **Discarded changes cannot be recovered
through Git.** `git restore` does not remove untracked files. Reverting a merge
commit requires additional options. Unstaging and reverting require an existing
commit.

To return tracked files to an earlier commit without rewriting history, start
with a clean working tree. For a linear history, replace `COMMIT_HASH` with the
earlier commit's hash:

```text
!!git revert --no-commit COMMIT_HASH..HEAD
!!git commit -m "Revert to earlier commit"
```

This reverts the commits after `COMMIT_HASH` and records the result as a new
commit. Resolve any conflicts before committing.

### Hard Reset

**Warning:** A hard reset moves the branch to an earlier commit and discards
staged and unstaged tracked changes. It may also delete untracked files that
obstruct the reset. Avoid resetting shared history.

```text
!!git reset --hard COMMIT_HASH
```

Replace `COMMIT_HASH` with the commit to return to.
